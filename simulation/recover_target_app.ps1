# Script khôi phục target-app thủ công (nếu cần)
Write-Host "=== BẬT LẠI CONTAINER TARGET-APP ===" -ForegroundColor Green
docker start target-app
Write-Host "[OK] Đã khởi động lại target-app!" -ForegroundColor Green
Write-Host "Trang web đang chạy tại: http://localhost:8080" -ForegroundColor White
