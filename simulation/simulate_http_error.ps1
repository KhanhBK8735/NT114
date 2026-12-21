# Giả lập mã lỗi HTTP thực tế trên web nội bộ target-app (403, 404, 429, 500, 502, 503, 504 hoặc 200 để phục hồi)
param (
    [ValidateSet(200, 400, 401, 403, 404, 429, 500, 502, 503, 504)]
    [int]$Code = 502
)

if ($Code -eq 200) {
    Write-Host "=== PHỤC HỒI TARGET-APP VỀ TRẠNG THÁI 200 OK ===" -ForegroundColor Green
    docker exec target-app sh -c "cp /etc/nginx/default.conf.template /etc/nginx/conf.d/default.conf && nginx -s reload"
    Write-Host "[OK] target-app đã trở về HTTP 200 OK!" -ForegroundColor Green
    exit 0
}

$messages = @{
    400 = "400 Bad Request - Simulated Client Syntax Error"
    401 = "401 Unauthorized - Simulated Auth Error"
    403 = "403 Forbidden - Simulated Access Blocked"
    404 = "404 Not Found - Simulated Missing Web Route"
    429 = "429 Too Many Requests - Simulated Rate Limit"
    500 = "500 Internal Server Error - Simulated App Crash"
    502 = "502 Bad Gateway - Simulated Backend Upstream Down"
    503 = "503 Service Unavailable - Simulated Overload"
    504 = "504 Gateway Timeout - Simulated Backend Timeout"
}

$msg = $messages[$Code]
Write-Host "=== GIẢ LẬP LỖI HTTP $Code TRÊN TARGET-APP ===" -ForegroundColor Yellow

$nginxFaultConf = @"
server {
    listen 80;
    server_name localhost;
    location / {
        default_type text/plain;
        return $Code "$msg";
    }
}
"@

$nginxFaultConf | docker exec -i target-app sh -c "cat > /etc/nginx/conf.d/default.conf && nginx -s reload"

Write-Host "[OK] target-app đang trả về mã HTTP $Code ($msg)" -ForegroundColor Cyan
if ($Code -ge 500) {
    Write-Host "-> Sau ~10s, Rule 'HttpServerError5xx' (CRITICAL) sẽ kích hoạt và n8n tự động restart target-app về 200 OK!" -ForegroundColor Green
} else {
    Write-Host "-> Sau ~15s, Rule 'HttpClientError4xx' (WARNING) sẽ báo Telegram (KHÔNG restart container)." -ForegroundColor Yellow
    Write-Host "-> Để phục hồi về 200 OK, chạy: .\simulation\simulate_http_error.ps1 -Code 200" -ForegroundColor White
}
