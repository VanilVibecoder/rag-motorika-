from fastapi import FastAPI, File, Form, UploadFile
from pydantic import BaseModel, Field

from .chunking import clean_text, chunk_text
from .hashing import sha256_text

app = FastAPI(title="Motorika RAG Chunking Service")


class TextChunkRequest(BaseModel):
    text: str
    source_key: str
    title: str
    file_name: str
    category: str = "general"
    chunk_size: int = Field(default=900, ge=100, le=5000)
    overlap: int = Field(default=150, ge=0, le=2000)


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.post("/documents/chunk-text")
def chunk_text_endpoint(payload: TextChunkRequest) -> dict:
    cleaned = clean_text(payload.text)
    chunks = chunk_text(cleaned, payload.chunk_size, payload.overlap)

    return {
        "source_key": payload.source_key,
        "title": payload.title,
        "file_name": payload.file_name,
        "category": payload.category,
        "file_sha256": sha256_text(cleaned),
        "text_length": len(cleaned),
        "chunk_count": len(chunks),
        "chunks": chunks,
    }


@app.post("/documents/chunk-file")
async def chunk_file_endpoint(
    file: UploadFile = File(...),
    source_key: str = Form(...),
    title: str = Form(...),
    category: str = Form("general"),
    chunk_size: int = Form(900),
    overlap: int = Form(150),
) -> dict:
    raw = await file.read()
    text = raw.decode("utf-8", errors="replace")
    cleaned = clean_text(text)
    chunks = chunk_text(cleaned, chunk_size, overlap)

    return {
        "source_key": source_key,
        "title": title,
        "file_name": file.filename,
        "category": category,
        "file_sha256": sha256_text(cleaned),
        "text_length": len(cleaned),
        "chunk_count": len(chunks),
        "chunks": chunks,
    }
