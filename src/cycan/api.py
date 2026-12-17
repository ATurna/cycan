"""HTTP API for the dashboard."""

from typing import Literal

from fastapi import FastAPI
from pydantic import BaseModel


class Health(BaseModel):
    """Liveness of the API process."""

    status: Literal["ok"] = "ok"


app = FastAPI(title="Cycan")


@app.get("/health")
def health() -> Health:
    """Report that the API process is serving requests."""
    return Health()
