# n8n Workflows

## 01_knowledge_base_admin

Главные ноды:

- `KB Admin Intake`
- `Validate Admin Request`
- `Initial Operation Switch`
- `Python Chunk Text`
- `Prepare Document From Python`
- `Get Organization`
- `Switch operation`
- `Deactivate Old Document`
- `Deactivate Old Chunks`
- `Delete Old Qdrant Points`
- `Build Document Row`
- `Insert Document`
- `Build Chunk Rows From Document`
- `Qdrant Vector Store`
- `Insert Chunk Metadata`
- `Merge KB Writes`
- `Update Document Active`
- `Build Admin Response`
- `Respond Admin to Webhook`
- `Build Delete Response`
- `Respond Delete to Webhook`

## 02_rag_agent_chat_RETRIEVAL_GATE_v1

Главные ноды:

- `Telegram Trigger`
- `Set Question`
- `Get Organization`
- `Embed Question`
- `Qdrant Search Active KB`
- `Retrieval Gate`
- `If`
- `Build No Context Response`
- `AI Agent`
- `Parse Agent Output`
- `Validate Agent Output`
- `Switch`
- `Build Save RAG Payload`
- `Save RAG Query`
- `Create Ticket`
- `Save Knowledge Gap`
- `Final Response`
- `Send a text message`

## Важная заметка

В текущей версии workflow есть дублированные ветки после `Switch` для answer/clarify/escalate/refuse. Это допустимо для demo-workflow, но в production-итерации лучше объединить save/response path в одну общую цепочку.
