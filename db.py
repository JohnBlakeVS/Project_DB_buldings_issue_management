import os
import pandas as pd
from sqlalchemy import create_engine, text

def get_engine():
    url = os.getenv("DATABASE_URL")
    if not url:
        raise RuntimeError(
            "DATABASE_URL manquant. Exemple: postgresql+psycopg2://admin:admin@localhost:5432/buildings_db"
        )
    return create_engine(url, pool_pre_ping=True)

def df_query(sql: str, params: dict | None = None) -> pd.DataFrame:
    engine = get_engine()
    with engine.connect() as conn:
        return pd.read_sql(text(sql), conn, params=params or {})
