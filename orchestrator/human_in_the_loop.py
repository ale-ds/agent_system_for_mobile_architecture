# orchestrator/human_in_the_loop.py
from orchestrator.graph import app_orchestrator

def _stream_execution(stream_input, config: dict):
    for output in app_orchestrator.stream(stream_input, config):
        for node_name, node_state in output.items():
            print(f"\n--- Nó Concluído: {node_name} ---")
            if isinstance(node_state, dict):
                if node_name == "TechLead":
                    print(f"Status Arquitetural: {node_state.get('review_status')}")
                elif node_name == "A11y":
                    print(f"Status Acessibilidade: {node_state.get('a11y_status')}")
                elif node_name == "Developer":
                    print(f"Status de Build: {node_state.get('build_status')}")

def run_with_governance_gate(initial_inputs: dict, thread_id: str):
    """Executa o grafo com retomada automática de checkpoints interrompidos e gate de aprovação humana."""
    config = {"configurable": {"thread_id": thread_id}}
    snapshot = app_orchestrator.get_state(config)
    
    if not snapshot.values:
        print(f"Iniciando nova sessão rastreada (Thread ID: {thread_id})...\n")
        _stream_execution(initial_inputs, config)
    elif snapshot.next and "Developer" not in snapshot.next:
        print(f"Checkpoint interrompido localizado para Thread ID '{thread_id}' (próximo nó: {snapshot.next}). Retomando execução...\n")
        _stream_execution(None, config)
    else:
        print(f"Checkpoint localizado para Thread ID '{thread_id}'. Estado atual: {snapshot.next or 'Finalizado'}.\n")
        
    snapshot = app_orchestrator.get_state(config)
    
    if snapshot.next and "Developer" in snapshot.next:
        print("\n============================================================")
        print("GOVERNANCE GATE: APROVAÇÃO HUMANA NECESSÁRIA")
        print("============================================================")
        print("Os seguintes artefatos foram gerados e auditados no workspace/:")
        print("- PRD.md")
        print("- ARCHITECTURE.md")
        print("- UI_SPEC.md")
        print("- A11Y_AUDIT.md")
        print("\nInspecione os arquivos antes de autorizar a geração de código.")
        
        decisao = input("\nDeseja aprovar as especificações e liberar o agente Developer? [s/n]: ").strip().lower()
        
        if decisao == "s":
            app_orchestrator.update_state(
                config,
                {"human_approved": True, "human_feedback": "", "build_attempts": 0}
            )
            print("\n[Governance Gate] -> Aprovação registrada. Retomando execução do grafo...\n")
            _stream_execution(None, config)
        else:
            motivo = input("Informe o motivo da reprovação ou ajustes desejados: ").strip()
            app_orchestrator.update_state(
                config,
                {"human_approved": False, "human_feedback": motivo}
            )
            print(f"\n[Governance Gate] -> Execução mantida em pausa. Estado salvo no checkpoint '{thread_id}'.")
    elif not snapshot.next:
        build_status = snapshot.values.get("build_status", "")
        if build_status == "FAILED":
            print("\n[Orquestrador] -> A última execução desta sessão encerrou com falha no build.")
            retentar = input("Deseja reexecutar apenas o agente Developer aproveitando os arquivos do workspace? [s/n]: ").strip().lower()
            if retentar == "s":
                app_orchestrator.update_state(
                    config,
                    {"human_approved": True, "build_attempts": 0, "a11y_status": "APPROVED"},
                    as_node="A11y"
                )
                print("\n[Orquestrador] -> Estado reposicionado antes do Developer. Retomando execução...\n")
                _stream_execution(None, config)
        else:
            print("\nPipeline concluído com sucesso para esta sessão.")