# Production Checklist

## Перед показом в портфолио

- [ ] Импортированы оба workflow.
- [ ] Переподключены credentials.
- [ ] Созданы SQL-таблицы.
- [ ] Созданы Qdrant payload indexes.
- [ ] Python service отвечает `GET /health`.
- [ ] Add/replace/delete пройдены.
- [ ] 6 Telegram-тестов пройдены.
- [ ] README обновлён под фактические результаты.

## Перед реальным клиентом

- [ ] Admin Webhook защищён `x-admin-key`.
- [ ] Error workflow включён.
- [ ] Есть backups Supabase/Qdrant.
- [ ] Есть rate limits.
- [ ] Логи ошибок сохраняются.
- [ ] Replace стал двухфазным/атомарным.
- [ ] Есть договорённость, кто обрабатывает tickets.
- [ ] Есть SLA по обновлению базы знаний.
