from fastapi.testclient import TestClient
from hypothesis import given
from hypothesis import strategies as st

from cycan.api import app

client = TestClient(app)


def test_health_reports_ok() -> None:
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


@given(st.sampled_from(["POST", "PUT", "PATCH", "DELETE"]), st.binary(max_size=256))
def test_health_rejects_writes(method: str, body: bytes) -> None:
    assert client.request(method, "/health", content=body).status_code == 405
