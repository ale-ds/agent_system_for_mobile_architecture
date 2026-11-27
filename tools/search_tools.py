"""Ferramentas de busca web e pesquisa de mercado/documentação."""

from ddgs import DDGS
from langchain_core.tools import tool


@tool
def search_web(query: str) -> str:
    """Busca informações na web para pesquisa de mercado, concorrentes e documentação técnica.

    Args:
        query: Termos de pesquisa.

    Returns:
        Resultados textuais relevantes encontrados na web.
    """
    backends = ["api", "html"]
    for backend in backends:
        try:
            with DDGS() as ddgs:
                results = list(ddgs.text(query, backend=backend, max_results=5))
                if results:
                    formatted = []
                    for r in results:
                        title = r.get("title", "")
                        body = r.get("body", "")
                        href = r.get("href", "")
                        formatted.append(f"- **{title}**: {body} ({href})")
                    return "\n\n".join(formatted)
        except Exception:
            continue

    return "Nenhum resultado adicional encontrado para a busca especificada."
