# RAG-агент поддержки автосервиса Motorika

Портфолио-кейс: система первой линии поддержки и продаж для автосервиса.  
Бот отвечает клиентам по базе знаний, передаёт сложные вопросы мастеру, фиксирует пробелы базы знаний и позволяет администратору обновлять документы без ручной чистки Qdrant.

## Что автоматизирует

- ответы клиентам в Telegram по FAQ, прайсу и правилам сервиса;
- поиск по базе знаний через Qdrant;
- контроль релевантности через Retrieval Gate;
- логирование вопросов и решений в PostgreSQL/Supabase;
- создание тикетов при сложных вопросах;
- фиксацию knowledge gaps, если база не знает ответ;
- управление базой знаний через admin API: `add`, `replace`, `delete`.

## Бизнес-ценность

| Было | Стало |
|---|---|
| Менеджер вручную отвечает на повторяющиеся вопросы | Бот отвечает по базе знаний |
| Обновление базы знаний требует ручной чистки | Есть add/replace/delete workflow |
| Сложные вопросы теряются в чате | Создаётся тикет для мастера |
| Неполная база знаний не улучшается | Пробелы сохраняются в `rag_knowledge_gaps` |

## Стек

- n8n self-hosted
- PostgreSQL / Supabase
- Qdrant
- Ollama
- Python FastAPI
- Telegram Bot

## Архитектура

```mermaid
flowchart LR
  TG[Telegram] --> SQ[Set Question]
  SQ --> ORG[Get Organization]
  ORG --> EMB[Embed Question]
  EMB --> QS[Qdrant Search Active KB]
  QS --> RG[Retrieval Gate]
  RG -->|context found| LLM[AI Agent]
  RG -->|no context| NC[Build No Context Response]
  LLM --> VAL[Validate Agent Output]
  NC --> SAVE[Save Query]
  VAL --> SW[Decision Switch]
  SW -->|answer/clarify/refuse| SAVE
  SW -->|escalate| TICKET[Create Ticket]
  TICKET --> GAP[Save Knowledge Gap]
  GAP --> SAVE
  SAVE --> RESP[Telegram Response]
```

Admin API:

```mermaid
flowchart LR
  WH[Webhook kb-admin] --> VAL[Validate Admin Request]
  VAL --> OP{add / replace / delete}
  OP -->|add| PY[Python Chunk Text]
  OP -->|replace| CLEAN[Deactivate old docs/chunks + delete Qdrant points]
  OP -->|delete| DEL[Delete active docs/chunks + Qdrant points]
  CLEAN --> PY
  PY --> DOC[Insert Document]
  DOC --> CHUNKS[Build Chunk Rows]
  CHUNKS --> QD[Qdrant Vector Store]
  CHUNKS --> PG[Insert Chunk Metadata]
  QD --> MERGE[Merge KB Writes]
  PG --> MERGE
  MERGE --> ACTIVE[Update Document Active]
  ACTIVE --> RESPONSE[Respond to Webhook]
  DEL --> RESPONSE2[Respond Delete to Webhook]
```

## Состав репозитория

```text
.
├── n8n/workflows/
│   ├── 01_knowledge_base_admin.json
│   └── 02_rag_agent_chat_RETRIEVAL_GATE_v1.json
├── python/app/
│   ├── main.py
│   ├── chunking.py
│   └── hashing.py
├── sql/
│   ├── 001_init.sql
│   ├── 002_qdrant_indexes.http
│   └── 003_dead_letters.sql
├── docs/
│   ├── architecture.md
│   ├── data_contracts.md
│   ├── demo_script.md
│   ├── limitations.md
│   ├── production_checklist.md
│   ├── test_plan.md
│   └── workflows.md
├── eval/questions_20.md
├── data/sample_docs/
├── scripts/
├── .env.example
└── README.md
```

## Быстрый запуск

1. Поднять n8n, Qdrant, Ollama.
2. Создать таблицы из `sql/001_init.sql`.
3. Создать индексы Qdrant из `sql/002_qdrant_indexes.http`.
4. Запустить Python chunking service:

```powershell
cd python
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8001
```

5. Импортировать workflows из `n8n/workflows`.
6. Переподключить credentials в n8n.
7. Загрузить `faq.md` и `price_list.md` через admin API.
8. Прогнать тесты из `docs/test_plan.md`.

## Проверенные сценарии

- `add` документа → новая версия active;
- `replace` документа → старая версия replaced, новая active;
- `delete` документа → active-версия deleted, chunks deleted, Qdrant points deleted;
- вопрос по FAQ → answer;
- вопрос без точного источника → escalate;
- prompt injection → refuse;
- сложный ремонт без осмотра → escalate.

## Ограничения текущей версии

- нет PDF/DOCX ingestion;
- нет CRM-интеграции;
- нет полноценной админ-панели;
- Qdrant threshold требует калибровки на реальных данных;
- replace сейчас не полностью atomic: при падении после cleanup может потребоваться восстановление из backup/версии;
- workflows экспортированы без реальных credentials.

## Что можно улучшить дальше

- PDF/DOCX ingestion через отдельный loader;
- error workflow с `Error Trigger`;
- rate limits;
- dashboard по tickets/gaps;
- CRM-интеграция;
- более атомарный replace;
- CI-проверка SQL и Python-тестов.

## Демо

Сценарий демо лежит в `docs/demo_script.md`.
