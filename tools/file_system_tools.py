# tools/file_system_tools.py
from pathlib import Path
from langchain_core.tools import tool

WORKSPACE_DIR = (Path(__file__).resolve().parent.parent / "workspace").resolve()

IGNORED_DIRS = {".build", ".git", "xcuserdata", "DerivedData"}

def _resolve_safe_path(filename: str) -> Path:
    WORKSPACE_DIR.mkdir(parents=True, exist_ok=True)
    target_path = (WORKSPACE_DIR / filename).resolve()
    if not str(target_path).startswith(str(WORKSPACE_DIR)):
        raise ValueError(f"Acesso negado: tentativa de acesso fora do workspace ({filename}).")
    return target_path

@tool
def save_workspace_file(filename: str, content: str) -> str:
    """Salva um único documento ou arquivo de código dentro da pasta workspace."""
    file_path = _resolve_safe_path(filename)
    file_path.parent.mkdir(parents=True, exist_ok=True)
    
    with open(file_path, "w", encoding="utf-8") as f:
        f.write(content)
        
    return f"Sucesso: Arquivo gravado fisicamente em {file_path}"

@tool
def save_multiple_workspace_files(files: list[dict[str, str]]) -> str:
    """Salva múltiplos arquivos no workspace em uma única operação em lote.
    
    Args:
        files: Lista de dicionários, cada um contendo 'filename' (caminho relativo ao workspace)
               e 'content' (conteúdo textual completo do arquivo).
    """
    if not files:
        return "Erro: Nenhum arquivo informado para gravação em lote."
        
    saved_paths = []
    for item in files:
        filename = item.get("filename", "").strip()
        content = item.get("content", "")
        if not filename:
            continue
        file_path = _resolve_safe_path(filename)
        file_path.parent.mkdir(parents=True, exist_ok=True)
        with open(file_path, "w", encoding="utf-8") as f:
            f.write(content)
        saved_paths.append(str(file_path.relative_to(WORKSPACE_DIR)))
        
    return f"Sucesso: {len(saved_paths)} arquivos gravados em lote:\n" + "\n".join(f"- {p}" for p in saved_paths)

@tool
def read_workspace_file(filename: str) -> str:
    """Lê o conteúdo de um arquivo existente dentro da pasta workspace."""
    file_path = _resolve_safe_path(filename)
    if not file_path.exists():
        return f"Erro: O arquivo '{filename}' não foi encontrado no workspace."
        
    with open(file_path, "r", encoding="utf-8") as f:
        return f.read()

@tool
def read_multiple_workspace_files(filenames: list[str]) -> str:
    """Lê múltiplos arquivos do workspace em uma única operação em lote.
    
    Args:
        filenames: Lista de caminhos relativos ao workspace (ex: ['PRD.md', 'ARCHITECTURE.md']).
    """
    if not filenames:
        return "Erro: Nenhum arquivo informado para leitura em lote."
        
    sections = []
    for filename in filenames:
        clean_name = filename.strip()
        if not clean_name:
            continue
        file_path = _resolve_safe_path(clean_name)
        if not file_path.exists():
            sections.append(f"=== ARQUIVO: {clean_name} (NÃO ENCONTRADO) ===")
            continue
        with open(file_path, "r", encoding="utf-8") as f:
            sections.append(f"=== ARQUIVO: {clean_name} ===\n{f.read()}")
            
    return "\n\n".join(sections)

@tool
def list_workspace_files(subpath: str = "") -> str:
    """Lista os arquivos existentes dentro do workspace ou de um subdiretório específico."""
    base_dir = _resolve_safe_path(subpath) if subpath else WORKSPACE_DIR
    if not base_dir.exists():
        return f"Erro: Diretório '{subpath}' não encontrado no workspace."
        
    files = []
    for path in sorted(base_dir.rglob("*")):
        if any(part in IGNORED_DIRS or part.endswith(".xcodeproj") for part in path.parts):
            continue
        if path.is_file():
            files.append(str(path.relative_to(WORKSPACE_DIR)))
            
    if not files:
        return "Nenhum arquivo encontrado no diretório especificado."
    return "\n".join(files)