# memory/short_term.py
import sqlite3
from pathlib import Path
from langgraph.checkpoint.sqlite import SqliteSaver

def get_short_term_checkpointer() -> SqliteSaver:
    """Inicializa o checkpointer SQLite para persistência do estado entre execuções."""
    db_dir = Path(__file__).resolve().parent
    db_dir.mkdir(parents=True, exist_ok=True)
    db_path = db_dir / "checkpoints.db"
    
    conn = sqlite3.connect(str(db_path), check_same_thread=False)
    return SqliteSaver(conn)