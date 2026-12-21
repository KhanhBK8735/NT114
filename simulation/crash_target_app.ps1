# Script đánh sập container target-app để kích hoạt chuỗi AIOps Self-Healing
Write-Host "=== ĐÁNH SẬP DỊCH VỤ TARGET-APP ĐỂ TEST SELF-HEALING ===" -ForegroundColor Red

docker stop target-app

Write-Host "`n[OK] Đã tắt container 'target-app'!" -ForegroundColor Yellow
Write-Host "1. Blackbox probe thất bại." -ForegroundColor Cyan
Write-Host "2. Sau 10 giây, Prometheus kích hoạt alert 'TargetAppDown' (FIRING)." -ForegroundColor Cyan
Write-Host "3. Alertmanager đẩy webhook sang n8n." -ForegroundColor Cyan
Write-Host "4. n8n tự động gọi Docker Socket để RESTART container target-app!" -ForegroundColor Cyan
Write-Host "5. n8n gửi báo cáo MTTR lên Telegram!" -ForegroundColor Cyan
