# tools/xcode_tools.py
import json
import os
import shutil
import subprocess
from pathlib import Path
from langchain_core.tools import tool
from tools.file_system_tools import _resolve_safe_path


def _resolve_xcode_env() -> tuple[dict[str, str], str]:
    env = os.environ.copy()
    candidates = []

    if "DEVELOPER_DIR" in env and env["DEVELOPER_DIR"]:
        candidates.append(env["DEVELOPER_DIR"])

    candidates.extend([
        "/Applications/Xcode.app/Contents/Developer",
        "/Applications/Xcode-26.1.app/Contents/Developer",
    ])

    selected_dir = ""
    for candidate in candidates:
        if Path(candidate).exists():
            selected_dir = candidate
            break

    if not selected_dir:
        probe = subprocess.run(
            ["xcode-select", "-p"],
            capture_output=True,
            text=True,
            check=False,
        )
        selected_dir = probe.stdout.strip()

    if selected_dir:
        env["DEVELOPER_DIR"] = selected_dir

    version_proc = subprocess.run(
        ["xcodebuild", "-version"],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    version_info = " | ".join(
        line.strip() for line in version_proc.stdout.splitlines() if line.strip()
    )
    if not version_info:
        version_info = "Xcode toolchain desconhecido"

    return env, version_info


def _resolve_simulator_destination(env: dict[str, str]) -> tuple[str, str]:
    probe = subprocess.run(
        ["xcrun", "simctl", "list", "devices", "available", "-j"],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )

    if probe.returncode != 0 or not probe.stdout.strip():
        return (
            "generic/platform=iOS Simulator",
            "generic/platform=iOS Simulator (fallback)",
        )

    try:
        payload = json.loads(probe.stdout)
        devices_by_runtime = payload.get("devices", {})
        candidates: list[tuple[str, int, str, str]] = []

        for runtime_id, device_list in devices_by_runtime.items():
            if "iOS" not in runtime_id:
                continue
            for device in device_list:
                if not device.get("isAvailable", False):
                    continue
                name = device.get("name", "")
                udid = device.get("udid", "")
                state = device.get("state", "")
                if "iPhone" in name and udid:
                    boot_priority = 1 if state == "Booted" else 0
                    candidates.append((runtime_id, boot_priority, name, udid))

        if not candidates:
            return (
                "generic/platform=iOS Simulator",
                "generic/platform=iOS Simulator (nenhum iPhone disponivel)",
            )

        candidates.sort(key=lambda item: (item[0], item[1], item[2]), reverse=True)
        runtime_id, _, name, udid = candidates[0]
        destination = f"platform=iOS Simulator,id={udid}"
        description = f"{name} ({udid}) [{runtime_id.split('.')[-1]}]"
        return destination, description
    except (json.JSONDecodeError, KeyError, TypeError):
        return (
            "generic/platform=iOS Simulator",
            "generic/platform=iOS Simulator (erro ao consultar simctl)",
        )


def _extract_compiler_diagnostics(raw_output: str, max_blocks: int = 40) -> str:
    lines = raw_output.splitlines()
    blocks: list[str] = []
    seen: set[str] = set()

    error_markers = (
        ": error:",
        ": fatal error:",
        "xcodebuild: error:",
        "Command CompileSwiftSources failed",
        "Command SwiftCompile failed",
        "Undefined symbols for architecture",
    )

    for idx, line in enumerate(lines):
        stripped = line.strip()
        if not stripped:
            continue

        if any(marker in stripped for marker in error_markers):
            snippet = [stripped]
            for offset in (1, 2):
                if idx + offset < len(lines):
                    next_line = lines[idx + offset].rstrip()
                    if next_line and not next_line.startswith("/"):
                        snippet.append(f"    {next_line}")

            block = "\n".join(snippet)
            if block not in seen:
                seen.add(block)
                blocks.append(block)
                if len(blocks) >= max_blocks:
                    break

    if not blocks:
        tail = [line.rstrip() for line in lines[-40:] if line.strip()]
        return "\n".join(tail)

    return "\n".join(blocks)


@tool
def generate_xcode_project(project_dir: str = "GatoVac") -> str:
    """Gera o arquivo .xcodeproj a partir de um project.yml usando XcodeGen dentro do workspace."""
    if not shutil.which("xcodegen"):
        return (
            "XCODEGEN_STATUS: FAILED\n"
            "DIAGNOSTIC: Binario 'xcodegen' nao esta instalado no macOS."
        )

    try:
        target_dir = _resolve_safe_path(project_dir)
    except ValueError as exc:
        return f"XCODEGEN_STATUS: FAILED\nDIAGNOSTIC: {exc}"

    spec_file = target_dir / "project.yml"
    if not spec_file.exists():
        return (
            "XCODEGEN_STATUS: FAILED\n"
            f"DIAGNOSTIC: Manifesto 'project.yml' nao encontrado em '{project_dir}/'."
        )

    env, _ = _resolve_xcode_env()

    try:
        result = subprocess.run(
            ["xcodegen", "generate"],
            cwd=str(target_dir),
            capture_output=True,
            text=True,
            timeout=60,
            env=env,
            check=False,
        )
        combined = f"{result.stdout}\n{result.stderr}".strip()
        if result.returncode == 0:
            return f"XCODEGEN_STATUS: SUCCESS\n{combined}"
        return f"XCODEGEN_STATUS: FAILED\nEXIT_CODE: {result.returncode}\n{combined}"
    except subprocess.TimeoutExpired:
        return "XCODEGEN_STATUS: FAILED\nDIAGNOSTIC: Timeout de 60s ao executar xcodegen generate."


@tool
def build_ios_project(project_dir: str = "GatoVac", scheme: str = "GatoVac") -> str:
    """Regenera o projeto Xcode e executa clean build rigoroso no simulador iOS."""
    try:
        target_dir = _resolve_safe_path(project_dir)
    except ValueError as exc:
        return f"DETERMINISTIC_BUILD_STATUS: FAILED\nDIAGNOSTIC: {exc}"

    if not target_dir.exists() or not target_dir.is_dir():
        return (
            "DETERMINISTIC_BUILD_STATUS: FAILED\n"
            f"DIAGNOSTIC: Diretorio '{project_dir}/' nao encontrado no workspace."
        )

    env, xcode_version = _resolve_xcode_env()

    spec_file = target_dir / "project.yml"
    if spec_file.exists():
        if not shutil.which("xcodegen"):
            return (
                "DETERMINISTIC_BUILD_STATUS: FAILED\n"
                "DIAGNOSTIC: Binario 'xcodegen' nao encontrado para gerar o projeto."
            )
        gen_proc = subprocess.run(
            ["xcodegen", "generate"],
            cwd=str(target_dir),
            capture_output=True,
            text=True,
            timeout=60,
            env=env,
            check=False,
        )
        if gen_proc.returncode != 0:
            gen_output = f"{gen_proc.stdout}\n{gen_proc.stderr}".strip()
            return (
                "DETERMINISTIC_BUILD_STATUS: FAILED\n"
                f"TOOLCHAIN: {xcode_version}\n"
                "STAGE: xcodegen generate\n"
                f"DIAGNOSTICS:\n{gen_output}"
            )

    xcodeproj = target_dir / f"{scheme}.xcodeproj"
    if not xcodeproj.exists():
        return (
            "DETERMINISTIC_BUILD_STATUS: FAILED\n"
            f"TOOLCHAIN: {xcode_version}\n"
            f"DIAGNOSTIC: Projeto '{scheme}.xcodeproj' nao encontrado em '{project_dir}/'."
        )

    destination, destination_desc = _resolve_simulator_destination(env)
    derived_data = target_dir / ".build"
    derived_data.mkdir(parents=True, exist_ok=True)

    cmd = [
        "xcodebuild",
        "-project", f"{scheme}.xcodeproj",
        "-scheme", scheme,
        "-configuration", "Debug",
        "-sdk", "iphonesimulator",
        "-destination", destination,
        "-derivedDataPath", str(derived_data),
        "SWIFT_STRICT_CONCURRENCY=complete",
        "CODE_SIGNING_ALLOWED=NO",
        "clean",
        "build",
    ]

    try:
        result = subprocess.run(
            cmd,
            cwd=str(target_dir),
            capture_output=True,
            text=True,
            timeout=240,
            env=env,
            check=False,
        )

        combined_output = f"{result.stdout}\n{result.stderr}"
        build_succeeded = (
            result.returncode == 0 and "** BUILD SUCCEEDED **" in combined_output
        )

        if build_succeeded:
            return (
                "DETERMINISTIC_BUILD_STATUS: SUCCESS\n"
                f"TOOLCHAIN: {xcode_version}\n"
                f"DESTINATION: {destination_desc}\n"
                "RESULT: ** BUILD SUCCEEDED **"
            )

        diagnostics = _extract_compiler_diagnostics(combined_output)
        return (
            "DETERMINISTIC_BUILD_STATUS: FAILED\n"
            f"TOOLCHAIN: {xcode_version}\n"
            f"DESTINATION: {destination_desc}\n"
            f"EXIT_CODE: {result.returncode}\n"
            f"DIAGNOSTICS:\n{diagnostics}"
        )
    except subprocess.TimeoutExpired:
        return (
            "DETERMINISTIC_BUILD_STATUS: FAILED\n"
            f"TOOLCHAIN: {xcode_version}\n"
            f"DESTINATION: {destination_desc}\n"
            "DIAGNOSTIC: Timeout de 240s excedido durante xcodebuild clean build."
        )