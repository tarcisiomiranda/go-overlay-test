from fastapi.middleware.cors import CORSMiddleware
from scalar_fastapi import get_scalar_api_reference
from fastapi import FastAPI
from .db import get_version

app = FastAPI(docs_url=None, redoc_url=None)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/api/health")
def health():
    return {"status": "healthy"}

@app.get("/api/users")
def get_users():
    return [
        {"id": 1, "name": "Timo"},
        {"id": 2, "name": "Astra"}
    ]

@app.get("/")
def root():
    return {"message": "Go Overlay Demo"}


@app.get("/api/db-test")
def db_test():
    try:
        version = get_version()
        return {"ok": True, "version": version}
    except Exception as e:
        return {"ok": False, "error": str(e)}

app.mount(
    "/docs",
    get_scalar_api_reference(
        openapi_url="/openapi.json",
        title="API Reference",
    ),
)
