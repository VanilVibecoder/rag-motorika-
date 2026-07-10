# Security Notes

## Что уже сделано

- n8n credentials не публикуются в репозитории.
- Workflow exports очищены от credential IDs и webhook IDs.
- Admin workflow поддерживает Header Auth на Webhook.
- Бот отказывается от prompt injection.

## Что нужно для production

- использовать отдельный `x-admin-key`;
- не хранить токены в workflow JSON;
- хранить секреты в n8n credentials или `.env`;
- ограничить доступ к n8n editor;
- включить backups;
- добавить error workflow;
- регулярно обновлять n8n, Qdrant и зависимости Python.

## Не публиковать

- Telegram Bot Token;
- Qdrant API key;
- Supabase connection string;
- n8n encryption key;
- реальные клиентские данные.
