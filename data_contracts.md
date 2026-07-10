# Data Contracts

## Admin API request

### add / replace

```json
{
  "operation": "add",
  "org_key": "demo_autoservice",
  "source_key": "faq",
  "title": "FAQ Motorika",
  "file_name": "faq.md",
  "category": "faq",
  "text": "# FAQ..."
}
```

### delete

```json
{
  "operation": "delete",
  "org_key": "demo_autoservice",
  "source_key": "faq"
}
```

## Admin API response

```json
{
  "ok": true,
  "operation": "replace",
  "org_key": "demo_autoservice",
  "source_key": "faq",
  "document_id": "uuid",
  "version": 2,
  "status": "active",
  "chunks_count": 3,
  "message": "Документ faq успешно обработан"
}
```

## Agent output

```json
{
  "decision": "answer",
  "status": "answered",
  "answer_text": "Диагностика подвески стоит 1500 рублей.",
  "confidence": 0.95,
  "used_sources": [
    {
      "title": "Прайс-лист Motorika",
      "source_key": "price_list",
      "chunk_index": 0
    }
  ],
  "reason": "source_match: найден точный источник с ценой",
  "need_human": false,
  "should_save_gap": false
}
```

## Qdrant payload

Текущий payload использует nested metadata:

```json
{
  "pageContent": "chunk text",
  "metadata": {
    "org_id": "uuid",
    "document_id": "uuid",
    "source_key": "faq",
    "title": "FAQ Motorika",
    "version": 1,
    "chunk_index": 0,
    "status": "active",
    "category": "faq"
  }
}
```

## Статусы документов

- `processing`
- `active`
- `replaced`
- `deleted`
- `failed`

## Статусы запросов

- `answered`
- `clarified`
- `escalated`
- `failed`
