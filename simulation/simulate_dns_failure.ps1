# Mô phỏng sự cố BÊN NGOÀI: Lỗi máy chủ phân giải tên miền DNS (DnsResolutionFailure)
Write-Host "=== MÔ PHỎNG SỰ CỐ MẠNG: DNS RESOLUTION FAILURE ===" -ForegroundColor Yellow

$promPath = "c:\DoAn\prometheus\prometheus.yml"
$content = Get-Content -Path $promPath -Raw -Encoding UTF8

if ($content -notmatch "192\.0\.2\.53:53") {
    $newContent = $content -replace '(- "8\.8\.8\.8:53".*)', "`$1`n          - `"192.0.2.53:53`"            # GIẢ LẬP DNS SERVER LỖI"
    Set-Content -Path $promPath -Value $newContent -Encoding UTF8
    Invoke-RestMethod -Uri "http://localhost:9090/-/reload" -Method Post
    Write-Host "[OK] Đã thêm DNS lỗi 192.0.2.53:53 và reload Prometheus." -ForegroundColor Green
    Write-Host "Chờ ~30 giây -> Rule 'DnsResolutionFailure' sẽ FIRING!" -ForegroundColor Cyan
} else {
    Write-Host "[!] DNS giả lập đã tồn tại." -ForegroundColor Yellow
}
