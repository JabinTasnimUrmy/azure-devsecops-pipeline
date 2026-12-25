from fastapi import FastAPI
import os

app = FastAPI(title="DevSecOps Release Service", version="1.0.0")

@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "environment": os.getenv("APP_ENV", "local"),
        "version": "1.0.0"
    }

@app.get("/api/v1/status")
def service_status():
    return {"service": "compliance-gateway", "security_gate": "passed"}
