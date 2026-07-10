$Uri = "http://localhost:5678/webhook-test/kb-admin"
$AdminKey = "CHANGE_ME"

function Send-KbAdmin($bodyObject) {
  $json = $bodyObject | ConvertTo-Json -Depth 10
  $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)

  Invoke-RestMethod `
    -Method Post `
    -Uri $Uri `
    -Headers @{ "x-admin-key" = $AdminKey } `
    -ContentType "application/json; charset=utf-8" `
    -Body $bytes
}

Send-KbAdmin @{
  operation = "add"
  org_key = "demo_autoservice"
  source_key = "temp_response_test"
  title = "Temp Response Test"
  file_name = "temp_response_test.md"
  category = "test"
  text = "# Temp Response Test`n`nЭто тестовый документ."
}

Send-KbAdmin @{
  operation = "replace"
  org_key = "demo_autoservice"
  source_key = "temp_response_test"
  title = "Temp Response Test"
  file_name = "temp_response_test.md"
  category = "test"
  text = "# Temp Response Test`n`nЭто обновлённый тестовый документ."
}

Send-KbAdmin @{
  operation = "delete"
  org_key = "demo_autoservice"
  source_key = "temp_response_test"
}
