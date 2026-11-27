# orchestrator/graph.py
from langgraph.graph import StateGraph, END
from core.state import AppDevelopmentState
from agents.pm_agent import pm_agent
from agents.tech_lead_agent import tech_lead_agent
from agents.ui_ux_agent import ui_ux_agent
from agents.a11y_agent import a11y_agent
from agents.developer_agent import create_developer_agent
from tools.file_system_tools import save_workspace_file, read_workspace_file
from tools.xcode_tools import build_ios_project
from memory.short_term import get_short_term_checkpointer


MAX_REVISIONS = 2
MAX_BUILD_ATTEMPTS = 3


def _extract_text(content) -> str:
    if isinstance(content, list):
        parts = [
            block.get("text", "")
            for block in content
            if isinstance(block, dict) and "text" in block
        ]
        return "\n".join(parts).strip()
    return str(content)


def pm_node(state: AppDevelopmentState):
    revision = state.get("revision_count", 0)
    feedback = state.get("review_feedback", "")

    print(f"\n[Orquestrador] -> Roteando para: PM/PO (Iteração {revision + 1})")

    if feedback:
        prompt_correcao = (
            f"O Tech Lead revisou o PRD anterior e solicitou ajustes:\n{feedback}\n\n"
            "Leia o 'PRD.md' atual ou revise sua proposta anterior para corrigir todos os pontos apontados e gere a versão atualizada completa."
        )
        entradas = {"messages": state["messages"] + [("user", prompt_correcao)]}
    else:
        entradas = {"messages": state["messages"]}

    mensagens_geradas = []
    for s in pm_agent.stream(entradas, stream_mode="values"):
        ultima_msg = s["messages"][-1]
        ultima_msg.pretty_print()
        mensagens_geradas = s["messages"]

    novo_prd = _extract_text(mensagens_geradas[-1].content)

    print("\n[Orquestrador] -> Persistindo PRD.md no workspace...")
    resultado_gravacao = save_workspace_file.invoke({"filename": "PRD.md", "content": novo_prd})
    print(f"[Sistema de Arquivos] {resultado_gravacao}")

    return {
        "messages": mensagens_geradas,
        "prd_document": novo_prd,
        "current_agent": "pm_po",
        "revision_count": revision + 1,
    }


def tech_lead_node(state: AppDevelopmentState):
    print("\n[Orquestrador] -> Roteando para: Tech Lead")

    instrucao = (
        "Leia 'PRD.md' no workspace e avalie a viabilidade técnica e completude dos requisitos. "
        "Se houver falhas críticas ou ambiguidades bloqueantes, responda iniciando com 'VERDICT: REJECTED' "
        "seguido dos pontos de ajuste. Caso contrário, elabore a arquitetura técnica completa do aplicativo iOS, "
        "salve o documento em 'ARCHITECTURE.md' e finalize com 'VERDICT: APPROVED'."
    )
    entradas = {"messages": [("user", instrucao)]}

    mensagens_geradas = []
    for s in tech_lead_agent.stream(entradas, stream_mode="values"):
        ultima_msg = s["messages"][-1]
        ultima_msg.pretty_print()
        mensagens_geradas = s["messages"]

    resposta_final = _extract_text(mensagens_geradas[-1].content)

    if "VERDICT: REJECTED" in resposta_final:
        status = "REJECTED"
        feedback = resposta_final.replace("VERDICT: REJECTED", "").strip()
        arch_doc = ""
    else:
        status = "APPROVED"
        feedback = ""
        arch_doc = read_workspace_file.invoke({"filename": "ARCHITECTURE.md"})

    return {
        "architecture_doc": arch_doc,
        "current_agent": "tech_lead",
        "review_status": status,
        "review_feedback": feedback,
    }


def ui_ux_node(state: AppDevelopmentState):
    ui_revision = state.get("ui_revision_count", 0)
    a11y_feedback = state.get("a11y_feedback", "")

    print(f"\n[Orquestrador] -> Roteando para: UI/UX (Iteração {ui_revision + 1})")

    if a11y_feedback:
        instrucao = (
            f"O especialista de acessibilidade revisou o 'UI_SPEC.md' anterior e apontou ajustes obrigatórios:\n{a11y_feedback}\n\n"
            "Leia 'PRD.md', 'ARCHITECTURE.md' e o 'UI_SPEC.md' atual no workspace, corrija todos os problemas de acessibilidade "
            "apontados e salve a versão atualizada em 'UI_SPEC.md'."
        )
    else:
        instrucao = (
            "Leia 'PRD.md' e 'ARCHITECTURE.md' no workspace e elabore a especificação completa de interface e experiência do usuário, "
            "salvando o resultado em 'UI_SPEC.md'."
        )

    entradas = {"messages": [("user", instrucao)]}

    for s in ui_ux_agent.stream(entradas, stream_mode="values"):
        ultima_msg = s["messages"][-1]
        ultima_msg.pretty_print()

    ui_spec = read_workspace_file.invoke({"filename": "UI_SPEC.md"})

    return {
        "ui_spec_doc": ui_spec,
        "current_agent": "ui_ux",
        "ui_revision_count": ui_revision + 1,
    }


def a11y_node(state: AppDevelopmentState):
    print("\n[Orquestrador] -> Roteando para: A11y")

    instrucao = (
        "Inicie a auditoria de acessibilidade. Leia 'PRD.md' e 'UI_SPEC.md' no workspace, "
        "grave o relatório técnico em 'A11Y_AUDIT.md' e emita seu veredito."
    )
    entradas = {"messages": [("user", instrucao)]}

    mensagens_geradas = []
    for s in a11y_agent.stream(entradas, stream_mode="values"):
        ultima_msg = s["messages"][-1]
        ultima_msg.pretty_print()
        mensagens_geradas = s["messages"]

    resposta_final = _extract_text(mensagens_geradas[-1].content)
    audit_doc = read_workspace_file.invoke({"filename": "A11Y_AUDIT.md"})

    if "VERDICT: REJECTED" in resposta_final:
        status = "REJECTED"
        feedback = resposta_final.replace("VERDICT: REJECTED", "").strip()
    else:
        status = "APPROVED"
        feedback = ""

    return {
        "a11y_audit_doc": audit_doc,
        "current_agent": "a11y",
        "a11y_status": status,
        "a11y_feedback": feedback,
    }


def developer_node(state: AppDevelopmentState):
    attempt = state.get("build_attempts", 0) + 1
    print(f"\n[Orquestrador] -> Roteando para: Developer (Tentativa de Build {attempt}/{MAX_BUILD_ATTEMPTS})")

    if not state.get("human_approved", False):
        raise PermissionError("Execução bloqueada: aprovação humana obrigatória não registrada no estado.")

    prior_report = state.get("code_summary", "")
    if attempt > 1 and "DETERMINISTIC_BUILD_STATUS: FAILED" in prior_report:
        instrucao = (
            "A verificação determinística anterior do compilador Xcode falhou. "
            "Leia apenas os arquivos citados nos diagnósticos abaixo em 'GatoVac/', corrija todos os erros "
            "respeitando rigorosamente Swift 6, @MainActor, SwiftUI e CoreGraphics, grave em lote via "
            "'save_multiple_workspace_files' e execute 'build_ios_project' com project_dir='GatoVac' e scheme='GatoVac'.\n\n"
            f"{prior_report}"
        )
    else:
        instrucao = (
            "As especificações foram aprovadas no Governance Gate. Primeiro liste os arquivos existentes em 'GatoVac/' "
            "com 'list_workspace_files'. Em seguida, use 'read_multiple_workspace_files' para ler ['PRD.md', 'ARCHITECTURE.md', "
            "'UI_SPEC.md', 'A11Y_AUDIT.md'] e os arquivos existentes em 'GatoVac/'. Atualize 'GatoVac/project.yml' com "
            "SWIFT_STRICT_CONCURRENCY=complete, corrija qualquer erro de Swift 6, @MainActor, SwiftUI e CoreGraphics "
            "(incluindo PDFExportService.swift), gere o .xcodeproj e execute 'build_ios_project' até obter "
            "DETERMINISTIC_BUILD_STATUS: SUCCESS."
        )

    entradas = {"messages": [("user", instrucao)]}
    active_developer_agent = create_developer_agent()

    mensagens_geradas = []
    for s in active_developer_agent.stream(
        entradas,
        config={"recursion_limit": 80},
        stream_mode="values",
    ):
        ultima_msg = s["messages"][-1]
        ultima_msg.pretty_print()
        mensagens_geradas = s["messages"]

    resposta_modelo = _extract_text(mensagens_geradas[-1].content)

    print("\n[Orquestrador] -> Executando Gate Determinístico de Build (xcodebuild clean build)...")
    deterministic_report = build_ios_project.invoke({
        "project_dir": "GatoVac",
        "scheme": "GatoVac",
    })
    print(f"[Gate Determinístico]\n{deterministic_report}")

    build_status = (
        "SUCCESS"
        if "DETERMINISTIC_BUILD_STATUS: SUCCESS" in deterministic_report
        else "FAILED"
    )

    resumo_consolidado = (
        f"BUILD_STATUS: {build_status}\n\n"
        f"{deterministic_report}\n\n"
        f"Resumo do Agente:\n{resposta_modelo}"
    )

    return {
        "current_agent": "developer",
        "build_status": build_status,
        "build_attempts": attempt,
        "code_summary": resumo_consolidado,
    }


def route_after_developer(state: AppDevelopmentState) -> str:
    status = state.get("build_status", "FAILED")
    attempts = state.get("build_attempts", 1)

    if status == "SUCCESS":
        print("\n[Orquestrador] -> Compilação iOS concluída com sucesso (DETERMINISTIC_BUILD_STATUS: SUCCESS).")
        return END

    if attempts < MAX_BUILD_ATTEMPTS:
        print(
            f"\n[Orquestrador] -> Build reprovado no Gate Determinístico (Tentativa {attempts}/{MAX_BUILD_ATTEMPTS}). "
            "Reiniciando Developer com os diagnósticos reais do compilador..."
        )
        return "Developer"

    print("\n[Orquestrador] -> Limite de tentativas de build atingido com falha. Encerrando para análise manual.")
    return END


def route_after_tech_lead(state: AppDevelopmentState) -> str:
    status = state.get("review_status", "APPROVED")
    revisions = state.get("revision_count", 1)

    if status == "REJECTED":
        if revisions < MAX_REVISIONS:
            print(f"\n[Orquestrador] -> PRD reprovado pelo Tech Lead. Devolvendo ao PM/PO (Revisão {revisions}/{MAX_REVISIONS}).")
            return "PM"
        else:
            print("\n[Orquestrador] -> Limite máximo de revisões do PRD atingido. Encerrando para intervenção humana.")
            return END

    print("\n[Orquestrador] -> Arquitetura aprovada pelo Tech Lead. Avançando para UI/UX.")
    return "UI_UX"


def route_after_a11y(state: AppDevelopmentState) -> str:
    status = state.get("a11y_status", "APPROVED")
    ui_revisions = state.get("ui_revision_count", 1)

    if status == "REJECTED":
        if ui_revisions < MAX_REVISIONS:
            print(f"\n[Orquestrador] -> UI_SPEC reprovada pelo A11y. Devolvendo ao UI/UX (Revisão {ui_revisions}/{MAX_REVISIONS}).")
            return "UI_UX"
        else:
            print("\n[Orquestrador] -> Limite máximo de revisões de UI/A11y atingido. Encerrando para intervenção humana.")
            return END

    print("\n[Orquestrador] -> Especificação de interface aprovada pelo A11y. Encaminhando para Governance Gate.")
    return "Developer"


# Construção do Grafo
workflow = StateGraph(AppDevelopmentState)

workflow.add_node("PM", pm_node)
workflow.add_node("TechLead", tech_lead_node)
workflow.add_node("UI_UX", ui_ux_node)
workflow.add_node("A11y", a11y_node)
workflow.add_node("Developer", developer_node)

workflow.set_entry_point("PM")
workflow.add_edge("PM", "TechLead")

workflow.add_conditional_edges(
    "TechLead",
    route_after_tech_lead,
    {
        "PM": "PM",
        "UI_UX": "UI_UX",
        END: END,
    },
)

workflow.add_edge("UI_UX", "A11y")

workflow.add_conditional_edges(
    "A11y",
    route_after_a11y,
    {
        "UI_UX": "UI_UX",
        "Developer": "Developer",
        END: END,
    },
)

workflow.add_conditional_edges(
    "Developer",
    route_after_developer,
    {
        "Developer": "Developer",
        END: END,
    },
)

# Compilação com Checkpointer Persistente e Interrupção antes do Developer
checkpointer = get_short_term_checkpointer()
app_orchestrator = workflow.compile(
    checkpointer=checkpointer,
    interrupt_before=["Developer"],
)