# Mô phỏng sự cố BÊN NGOÀI: Website / API bên ngoài bị sập (ExternalWebsiteDown)
Write-Host "=== MÔ PHỎNG SỰ CỐ BÊN NGOÀI: EXTERNAL WEBSITE DOWN ===" -ForegroundColor Yellow

$promPath = "c:\DoAn\prometheus\prometheus.yml"
$content = Get-Content -Path $promPath -Raw -Encoding UTF8

if ($content -notmatch "invalid-test-endpoint.uit.local") {
    $newContent = $content -replace '(- "https://www\.uit\.edu\.vn".*)', "`$1`n          - `"http://invalid-test-endpoint.uit.local`"  # GIẢ LẬP WEB NGOÀI SẬP"
    Set-Content -Path $promPath -Value $newContent -Encoding UTF8
    Invoke-RestMethod -Uri "http://localhost:9090/-/reload" -Method Post
    Write-Host "[OK] Đã thêm endpoint lỗi bên ngoài và reload Prometheus." -ForegroundColor Green
    Write-Host "Chờ ~30 giây -> Rule 'ExternalWebsiteDown' sẽ FIRING và bắn sang n8n!" -ForegroundColor Cyan
} else {
    Write-Host "[!] Mục tiêu giả lập đã tồn tại." -ForegroundColor Yellow
}
