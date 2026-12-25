from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_health_check():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {
        "status": "healthy",
        "environment": "local",
        "version": "dev",
    }


def test_service_status():
    response = client.get("/api/v1/status")
    assert response.status_code == 200
    assert response.json()["service"] == "devsecops-service"
