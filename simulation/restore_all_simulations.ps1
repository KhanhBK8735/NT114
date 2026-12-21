# Dọn dẹp toàn bộ các kịch bản giả lập lỗi và đưa hệ thống về trạng thái bình thường
Write-Host "=== KHÔI PHỤC TOÀN BỘ HỆ THỐNG VỀ TRẠNG THÁI BÌNH THƯỜNG ===" -ForegroundColor Green

$promPath = "c:\DoAn\prometheus\prometheus.yml"
$lines = Get-Content -Path $promPath -Encoding UTF8
$cleanLines = $lines | Where-Object {
    $_ -notmatch '192\.0\.2\.1' -and
    $_ -notmatch '192\.0\.2\.53:53' -and
    $_ -notmatch 'invalid-test-endpoint\.uit\.local'
}
Set-Content -Path $promPath -Value $cleanLines -Encoding UTF8

docker rm -f cpu-stress-sim 2>$null | Out-Null
docker start target-app 2>$null | Out-Null
docker exec target-app sh -c "if [ -f /etc/nginx/default.conf.template ]; then cp /etc/nginx/default.conf.template /etc/nginx/conf.d/default.conf && nginx -s reload; fi" 2>$null | Out-Null

try {
    Invoke-RestMethod -Uri "http://localhost:9090/-/reload" -Method Post
    Write-Host "[OK] Đã dọn cấu hình giả lập, khôi phục HTTP 200 OK và reload Prometheus!" -ForegroundColor Green
} catch {
    Write-Host "[!] Không gọi được Prometheus reload (kiểm tra Docker đã bật chưa)." -ForegroundColor Yellow
}
