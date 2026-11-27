# core/llm_factory.py
from langchain_google_genai import ChatGoogleGenerativeAI
from config.settings import GEMINI_API_KEY, GEMINI_MODEL

def create_resilient_llm(temperature: float = 0.2):
    """Instancia o modelo principal com timeout de rede e failover rápido entre modelos."""
    primary_llm = ChatGoogleGenerativeAI(
        model=GEMINI_MODEL,
        temperature=temperature,
        api_key=GEMINI_API_KEY,
        timeout=90,
        max_retries=1,
    )
    fallback_36 = ChatGoogleGenerativeAI(
        model="gemini-3.6-flash",
        temperature=temperature,
        api_key=GEMINI_API_KEY,
        timeout=90,
        max_retries=1,
    )
    fallback_lite = ChatGoogleGenerativeAI(
        model="gemini-3.5-flash-lite",
        temperature=temperature,
        api_key=GEMINI_API_KEY,
        timeout=90,
        max_retries=1,
    )
    return primary_llm.with_fallbacks([fallback_36, fallback_lite])