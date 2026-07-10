$QdrantUrl = "http://localhost:6333"
$Collection = "motorika_kb_nomic_v2"
$ApiKey = "CHANGE_ME"

$fields = @(
  "metadata.org_id",
  "metadata.status",
  "metadata.source_key",
  "metadata.category"
)

foreach ($field in $fields) {
  $body = @{
    field_name = $field
    field_schema = "keyword"
  } | ConvertTo-Json

  Invoke-RestMethod `
    -Method Put `
    -Uri "$QdrantUrl/collections/$Collection/index" `
    -Headers @{ "api-key" = $ApiKey } `
    -ContentType "application/json" `
    -Body $body
}
