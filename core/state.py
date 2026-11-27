# core/state.py
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import BaseMessage

class AppDevelopmentState(TypedDict):
    messages: Annotated[list[BaseMessage], add_messages]
    
    # Artefatos persistidos
    ideia_inicial: str
    prd_document: str
    architecture_doc: str
    ui_spec_doc: str
    a11y_audit_doc: str
    
    # Controle de fluxo e governança (Produto / Arquitetura)
    current_agent: str
    review_status: str
    review_feedback: str
    revision_count: int
    
    # Controle de fluxo e governança (UI/UX / A11y)
    a11y_status: str
    a11y_feedback: str
    ui_revision_count: int
    
    # Governance Gate (Aprovação Humana)
    human_approved: bool
    human_feedback: str
    
    # Resultado da Implementação
    build_status: str
    build_attempts: int
    code_summary: str