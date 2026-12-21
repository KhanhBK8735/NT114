# Script mô phỏng sự cố: Target mạng bị ngắt kết nối (Link Down / Host Unreachable)
Write-Host "=== BẮT ĐẦU MÔ PHỎNG SỰ CỐ MẠNG: TARGET UNREACHABLE ===" -ForegroundColor Yellow

$prometheusConfigPath = "c:\DoAn\prometheus\prometheus.yml"
$content = Get-Content -Path $prometheusConfigPath -Raw

# Thêm một IP không tồn tại vào danh sách ping blackbox
if ($content -notmatch "192.0.2.1") {
    $newContent = $content -replace '(- "1\.1\.1\.1".*)', "`$1`n          - `"192.0.2.1`"                # IP GIẢ LẬP SỰ CỐ (Sập mạng / Unreachable)"
    Set-Content -Path $prometheusConfigPath -Value $newContent -Encoding UTF8
    Write-Host "[OK] Đã thêm mục tiêu lỗi 192.0.2.1 vào prometheus.yml" -ForegroundColor Green
    
    # Reload lại cấu hình Prometheus tức thì không cần restart container
    Invoke-RestMethod -Uri "http://localhost:9090/-/reload" -Method Post
    Write-Host "[OK] Đã reload cấu hình Prometheus!" -ForegroundColor Green
    Write-Host "Đang chờ Prometheus đánh giá rule trong ~15 giây..." -ForegroundColor Cyan
} else {
    Write-Host "[!] IP giả lập đã tồn tại trong cấu hình." -ForegroundColor Yellow
}

Write-Host "`nBạn có thể mở trình duyệt xem cảnh báo:" -ForegroundColor Cyan
Write-Host "1. Prometheus Alerts: http://localhost:9090/alerts"
Write-Host "2. Alertmanager:      http://localhost:9093"
