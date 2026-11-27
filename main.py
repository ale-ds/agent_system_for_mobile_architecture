# main.py
import argparse
import time
from orchestrator.human_in_the_loop import run_with_governance_gate

DEFAULT_IDEA = (
    "Quero criar um aplicativo iOS nativo para catalogar e lembrar de dar vacinas em gatos. "
    "Precisa suportar múltiplos pets e alertas."
)
DEFAULT_THREAD_ID = "gatovac-mvp-session-02"

def main():
    parser = argparse.ArgumentParser(description="Agentic iOS Framework - Orquestrador de Desenvolvimento")
    parser.add_argument("--thread-id", type=str, default=DEFAULT_THREAD_ID, help="ID da sessão/thread rastreada")
    parser.add_argument("--ideia", "--idea", type=str, default=DEFAULT_IDEA, help="Ideia inicial para o aplicativo")
    parser.add_argument("--new", "--reset", action="store_true", help="Inicia uma nova sessão com ID único")
    args = parser.parse_args()

    thread_id = f"gatovac-mvp-session-{int(time.time())}" if args.new else args.thread_id
    ideia = args.ideia
    
    inputs = {
        "messages": [("user", ideia)],
        "ideia_inicial": ideia,
        "prd_document": "",
        "architecture_doc": "",
        "ui_spec_doc": "",
        "a11y_audit_doc": "",
        "current_agent": "system",
        "review_status": "",
        "review_feedback": "",
        "revision_count": 0,
        "a11y_status": "",
        "a11y_feedback": "",
        "ui_revision_count": 0,
        "human_approved": False,
        "human_feedback": "",
        "build_status": "",
        "build_attempts": 0,
        "code_summary": ""
    }
    
    run_with_governance_gate(initial_inputs=inputs, thread_id=thread_id)

if __name__ == "__main__":
    main()
