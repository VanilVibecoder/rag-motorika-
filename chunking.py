from dataclasses import dataclass
from .hashing import content_hash


@dataclass
class Chunk:
    chunk_index: int
    text_content: str
    text_preview: str
    content_hash: str
    char_start: int
    char_end: int


def clean_text(text: str) -> str:
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    lines = [line.rstrip() for line in text.split("\n")]
    return "\n".join(lines).strip()


def chunk_text(text: str, chunk_size: int = 900, overlap: int = 150) -> list[dict]:
    cleaned = clean_text(text)

    if not cleaned:
        return []

    if chunk_size <= 0:
        raise ValueError("chunk_size must be positive")

    if overlap < 0:
        raise ValueError("overlap must be non-negative")

    if overlap >= chunk_size:
        raise ValueError("overlap must be smaller than chunk_size")

    chunks: list[dict] = []
    start = 0
    index = 0

    while start < len(cleaned):
        end = min(start + chunk_size, len(cleaned))
        raw_chunk = cleaned[start:end].strip()

        if raw_chunk:
            preview = raw_chunk[:240]
            chunks.append(
                {
                    "chunk_index": index,
                    "text_content": raw_chunk,
                    "text_preview": preview,
                    "content_hash": content_hash(raw_chunk),
                    "char_start": start,
                    "char_end": end,
                }
            )
            index += 1

        if end >= len(cleaned):
            break

        start = max(0, end - overlap)

    return chunks
