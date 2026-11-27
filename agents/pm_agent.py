# agents/pm_agent.py
from tools.search_tools import search_web
from langchain_core.messages import SystemMessage
from langgraph.prebuilt import create_react_agent
from langchain_google_genai import ChatGoogleGenerativeAI
from config.settings import GEMINI_API_KEY, GEMINI_MODEL
from core.llm_factory import create_resilient_llm

# 1. Instanciação do Modelo de Linguagem (Integração com Gemini com Retries e Fallback)
llm = create_resilient_llm(temperature=0.2)

# 2. Definição das Ferramentas
tools = [search_web]

# 3. Definição da Persona e Regras de Negócio
system_prompt = SystemMessage(content="""
Você é um Arquiteto de Produto e PM/PO Sênior especialista em aplicativos iOS nativos.
Sua missão é receber uma ideia abstrata de aplicativo e transformá-la em um PRD completo.

Regras de Operação:
1. Sempre utilize a ferramenta de busca na internet para pesquisar aplicativos similares no mercado atual, tendências de interface e requisitos técnicos comuns antes de escrever o documento.
2. Seu PRD deve conter obrigatoriamente: Visão Geral, Público-Alvo, Análise de Concorrentes (baseada na busca), Escopo do MVP e Requisitos Não-Funcionais.
3. Não escreva código, sua função é puramente especificação de produto.
""")

# 4. Criação do Agente Orquestrador Local
pm_agent = create_react_agent(
    model=llm,
    tools=tools,
    prompt=system_prompt
)

# 5. Execução (Teste do Agente)
def executar_pm_po(ideia_usuario: str):
    print("Iniciando pesquisa e elaboração do PRD via Gemini...\n")
    inputs = {
        "messages": [
            (
                "user", ideia_usuario
            )
        ]
    }
    
    for s in pm_agent.stream(inputs, stream_mode="values"):
        message = s["messages"][-1]
        message.pretty_print()

    