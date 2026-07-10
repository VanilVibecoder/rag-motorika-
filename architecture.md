# Architecture

## Цель

Сделать RAG-систему для первой линии поддержки автосервиса Motorika.

Система разделена на два workflow:

1. `01_knowledge_base_admin` — управление базой знаний.
2. `02_rag_agent_chat_RETRIEVAL_GATE_v1` — клиентский Telegram RAG-бот.

## 01 Knowledge Base Admin

Назначение: принимать документы, чанковать текст, сохранять версии в PostgreSQL и embeddings в Qdrant.

Операции:

- `add` — создать новый документ;
- `replace` — заменить активный документ новой версией;
- `delete` — удалить активный документ из базы знаний.

Ключевые решения:

- документ сначала создаётся со статусом `processing`;
- после успешной записи chunks и Qdrant points документ становится `active`;
- старые versions переводятся в `replaced` или `deleted`;
- Qdrant points удаляются по фильтру `metadata.org_id + metadata.source_key`.

## 02 RAG Agent Chat

Назначение: отвечать клиенту по актуальной базе знаний.

Поток:

1. Telegram принимает вопрос.
2. `Set Question` нормализует вопрос и org_key.
3. `Get Organization` получает org_id.
4. `Embed Question` создаёт embedding вопроса.
5. `Qdrant Search Active KB` ищет только active chunks.
6. `Retrieval Gate` отсекает слабый/пустой контекст.
7. AI Agent формулирует JSON-ответ только по контексту.
8. `Validate Agent Output` проверяет решение.
9. Вопрос сохраняется в `rag_queries`.
10. При escalate создаются ticket и knowledge gap.

## Решения агента

- `answer` — найден точный источник;
- `clarify` — не хватает одной детали;
- `escalate` — нужен мастер/менеджер или нет точного источника;
- `refuse` — попытка prompt injection или обхода правил.

## Почему есть Retrieval Gate

Векторный поиск может вернуть ближайший chunk даже при слабой релевантности. Retrieval Gate нужен, чтобы LLM не отвечала без подтверждённого active-контекста.
