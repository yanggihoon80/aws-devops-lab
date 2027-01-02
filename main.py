from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def home():
    return {"message": "AWS CI/CD Lab", "version": "1.0"}


@app.get("/health")
def health():
    return {"status": "ok"}
