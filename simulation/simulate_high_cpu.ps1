# Mô phỏng sự cố NỘI BỘ: Quá tải CPU > 85% (HostHighCpuUsage - Warning)
Write-Host "=== MÔ PHỎNG SỰ CỐ NỘI BỘ: QUÁ TẢI CPU (STRESS TEST) ===" -ForegroundColor Yellow

docker rm -f cpu-stress-sim 2>$null | Out-Null
# Chạy container tạo tải CPU trong tối đa 120 giây rồi tự thoát để an toàn cho máy
docker run -d --name cpu-stress-sim --rm alpine sh -c "for i in 1 2 3 4 5 6 7 8; do yes > /dev/null & done; sleep 120"

Write-Host "[OK] Đã bật container tạo tải CPU trong 120 giây." -ForegroundColor Green
Write-Host "Chờ ~60 giây -> Rule 'HostHighCpuUsage' (Warning) sẽ kích hoạt!" -ForegroundColor Cyan
Write-Host "Để dừng sớm bất cứ lúc nào, chạy: .\simulation\restore_all_simulations.ps1" -ForegroundColor White
