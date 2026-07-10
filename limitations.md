# Limitations

## Текущие ограничения

1. Нет PDF/DOCX ingestion.
2. Нет полноценной CRM-интеграции.
3. Admin API работает с `text` в JSON.
4. Qdrant score threshold требует калибровки на реальных данных.
5. Replace не полностью atomic.
6. Часть веток ответа в чат-workflow дублируется для наглядности.
7. Credentials удалены из экспортов workflow.
8. Для production нужны мониторинг, backups, rate limits и error workflow.

## Что не считается ошибкой

- Отсутствие PDF/DOCX на этом этапе.
- Отсутствие красивой админ-панели.
- Отсутствие CRM в портфолио-пилоте.

## Production next steps

1. Error workflow.
2. Более атомарный replace.
3. Admin UI.
4. File ingestion adapter.
5. Dashboard по tickets/gaps.
6. CI checks.
