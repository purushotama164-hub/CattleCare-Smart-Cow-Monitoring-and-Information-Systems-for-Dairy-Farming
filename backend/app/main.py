from fastapi import FastAPI

app = FastAPI(
    title="CattleCare API",
    description="Smart Cow Monitoring and Information System for Dairy Farming",
    version="1.0.0",
)


@app.get("/")
def read_root():
    return {
        "message": "Welcome to CattleCare API",
        "status": "Online",
        "project": "CattleCare: Smart Cow Monitoring and Information System",
    }


@app.get("/health")
def health_check():
    return {"status": "healthy"}