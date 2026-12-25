import os

from fastapi import FastAPI

VERSION = os.getenv("APP_VERSION", "dev")
ENVIRONMENT = os.getenv("APP_ENV", "local")

app = FastAPI(title="DevSecOps Release Service", version=VERSION)


@app.get("/health")
def health_check():
    return {"status": "healthy", "environment": ENVIRONMENT, "version": VERSION}


@app.get("/api/v1/status")
def service_status():
    return {"service": "devsecops-service", "version": VERSION}
