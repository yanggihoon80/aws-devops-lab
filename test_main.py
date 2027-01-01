from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_status_code():
    response = client.get("/")
    assert response.status_code == 200

def test_message():
    response = client.get("/")
    assert response.json()["message"] == "Hello DevOps"

def test_version():
    response = client.get("/")
    assert response.json()["version"] == "2.0"
