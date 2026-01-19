import os

import psycopg
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI(title="CRUD API")


class Item(BaseModel):
    name: str
    description: str | None = None

def _get_conn():
    db_url = os.environ.get("DATABASE_URL")
    if not db_url:
        raise RuntimeError("DATABASE_URL is not set")
    return psycopg.connect(db_url)


@app.on_event("startup")
def startup():
    with _get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS items (
                  id SERIAL PRIMARY KEY,
                  name TEXT NOT NULL,
                  description TEXT NULL
                );
                """
            )
        conn.commit()


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/items")
def create_item(item: Item):
    with _get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "INSERT INTO items (name, description) VALUES (%s, %s) RETURNING id",
                (item.name, item.description),
            )
            (item_id,) = cur.fetchone()
        conn.commit()
    return {"id": item_id, **item.model_dump()}


@app.get("/items/{item_id}")
def read_item(item_id: int):
    with _get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT name, description FROM items WHERE id=%s", (item_id,))
            row = cur.fetchone()
    if not row:
        raise HTTPException(status_code=404, detail="Not found")
    name, description = row
    return {"id": item_id, "name": name, "description": description}


@app.put("/items/{item_id}")
def update_item(item_id: int, item: Item):
    with _get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "UPDATE items SET name=%s, description=%s WHERE id=%s",
                (item.name, item.description, item_id),
            )
            updated = cur.rowcount
        conn.commit()
    if updated == 0:
        raise HTTPException(status_code=404, detail="Not found")
    return {"id": item_id, **item.model_dump()}


@app.delete("/items/{item_id}")
def delete_item(item_id: int):
    with _get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("DELETE FROM items WHERE id=%s", (item_id,))
            deleted = cur.rowcount
        conn.commit()
    if deleted == 0:
        raise HTTPException(status_code=404, detail="Not found")
    return {"status": "deleted"}
