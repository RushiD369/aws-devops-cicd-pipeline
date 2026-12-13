from fastapi import FastAPI

app = FastAPI(
    title="SafeAI Assignment Service",
    description="A small local HTTP service for the SafeAI DevOps take-home assignment.",
    version="1.0.0",
)


@app.get("/health", tags=["operations"])
def health() -> dict[str, str]:
    """Report that the process is ready to serve requests."""
    return {"status": "healthy"}


@app.get("/", tags=["service"])
def root() -> dict[str, str]:
    """Return basic service information."""
    return {"service": "safeai-assignment", "message": "Service is running."}
