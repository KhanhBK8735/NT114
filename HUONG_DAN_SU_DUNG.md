# HƯỚNG DẪN VẬN HÀNH HỆ THỐNG GIÁM SÁT MẠNG VÀ CẢNH BÁO
**Đồ án chuyên ngành NT114.R11 - UIT**  
**Phụ trách DevOps:** Bùi Nhật Khánh (23520714)

---

## 1. Trạng thái các dịch vụ đang chạy

Hệ thống được khởi chạy bằng Docker Compose gồm 4 container:
*   **Prometheus** (`localhost:9090`): Hệ thống giám sát và đánh giá rule cảnh báo.
*   **Alertmanager** (`localhost:9093`): Quản lý, gom nhóm và bắn Webhook sang n8n.
*   **Node Exporter** (`localhost:9100`): Thu thập metrics hệ điều hành, CPU, RAM, card mạng.
*   **Blackbox Exporter** (`localhost:9115`): Thực hiện ping ICMP đo độ trễ mạng (latency) và kiểm tra sống/chết (packet loss / reachability).

---

## 2. Các liên kết kiểm tra nhanh trên trình duyệt

*   Giao diện Prometheus: [http://localhost:9090](http://localhost:9090)
*   Danh sách Targets đang giám sát: [http://localhost:9090/targets](http://localhost:9090/targets)
*   Trạng thái các cảnh báo (Alerts): [http://localhost:9090/alerts](http://localhost:9090/alerts)
*   Giao diện Alertmanager: [http://localhost:9093](http://localhost:9093)

---

## 3. Cách kết nối sang máy của Minh Dũng (n8n)

Mở file `c:\DoAn\alertmanager\alertmanager.yml`:
Tìm đến dòng `url:` và đổi địa chỉ IP thành IP máy tính của Dũng:
```yaml
receivers:
  - name: "n8n-webhook"
    webhook_configs:
      - url: "http://<IP_MÁY_MINH_DŨNG>:5678/webhook/alertmanager"
        send_resolved: true
```
Sau khi đổi IP, chạy lệnh sau trên PowerShell để áp dụng cấu hình mới:
```powershell
docker compose restart alertmanager
```

---

## 4. Cách chạy kịch bản giả lập sự cố (Test & Demo)

Nhóm đã có sẵn 2 script PowerShell trong thư mục `simulation`:

### Kịch bản 1: Kích hoạt sự cố đứt đường truyền / thiết bị Down
Chạy lệnh trong PowerShell:
```powershell
.\simulation\trigger_target_down.ps1
```
*   **Hiện tượng:** IP lỗi `192.0.2.1` được nạp vào Prometheus.
*   Sau 15 giây, rule `NetworkTargetDown` sẽ chuyển từ `Inactive` $\rightarrow$ `Pending` $\rightarrow$ `Firing`.
*   Alertmanager sẽ tự động đóng gói JSON và bắn Webhook `POST` sang n8n của Dũng.

### Kịch bản 2: Phục hồi sự cố (Resolved)
Chạy lệnh trong PowerShell:
```powershell
.\simulation\restore_normal.ps1
```
*   **Hiện tượng:** IP lỗi được gỡ bỏ, kết nối mạng bình thường trở lại.
*   Alertmanager sẽ gửi một payload chứa `status: "resolved"` sang n8n để Dũng tự động đóng ticket hoặc thông báo "Sự cố đã được khắc phục".

---

## 5. Lệnh quản lý Docker thường dùng

*   Xem trạng thái container: `docker compose ps`
*   Xem log Prometheus: `docker compose logs -f prometheus`
*   Xem log Alertmanager: `docker compose logs -f alertmanager`
*   Khởi động lại toàn bộ: `docker compose restart`
*   Dừng toàn bộ: `docker compose down`
