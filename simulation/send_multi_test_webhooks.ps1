# Gửi hàng loạt payload giả lập nhiều loại lỗi (HTTP 4xx/5xx + Mạng ngoài + Nội bộ) tới n8n để test phân loại
param (
    [string]$TargetUrl = "http://192.168.170.192:5678/webhook/alert-receiver"
)

$now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

$scenarios = @(
    @{
        name = "1. [EXTERNAL - CRITICAL] Lỗi phân giải DNS bên ngoài (Giao Khánh)"
        payload = @{
            receiver = "n8n-webhook"
            status = "firing"
            alerts = @(@{
                status = "firing"
                labels = @{
                    alertname = "DnsResolutionFailure"
                    category = "network"
                    scope = "external"
                    severity = "critical"
                    instance = "8.8.8.8:53"
                }
                annotations = @{
                    summary = "Lỗi phân giải DNS qua 8.8.8.8:53!"
                    description = "Máy chủ DNS 8.8.8.8:53 không phản hồi truy vấn tên miền trong 30 giây."
                }
                startsAt = $now
                fingerprint = "simdns001"
            })
        }
    },
    @{
        name = "2. [INTERNAL - WARNING] Lỗi HTTP 404 Not Found (Chỉ cảnh báo Telegram, không restart)"
        payload = @{
            receiver = "n8n-webhook"
            status = "firing"
            alerts = @(@{
                status = "firing"
                labels = @{
                    alertname = "HttpClientError4xx"
                    category = "web"
                    scope = "internal"
                    severity = "warning"
                    instance = "http://target-app:80"
                }
                annotations = @{
                    summary = "Web nội bộ trả mã lỗi HTTP 404 trên http://target-app:80"
                    description = "Dịch vụ http://target-app:80 trả về HTTP 404 (thiếu trang hoặc sai đường dẫn)."
                }
                startsAt = $now
                fingerprint = "sim404002"
            })
        }
    },
    @{
        name = "3. [EXTERNAL - WARNING] Độ trễ mạng cao (Chỉ cảnh báo Telegram, không mở Ticket)"
        payload = @{
            receiver = "n8n-webhook"
            status = "firing"
            alerts = @(@{
                status = "firing"
                labels = @{
                    alertname = "HighNetworkLatency"
                    category = "network"
                    scope = "external"
                    severity = "warning"
                    instance = "1.1.1.1"
                }
                annotations = @{
                    summary = "Độ trễ mạng cao tới 1.1.1.1"
                    description = "Thời gian RTT ping tới 1.1.1.1 vượt ngưỡng 300ms (hiện tại: 420ms)."
                }
                startsAt = $now
                fingerprint = "simlat003"
            })
        }
    },
    @{
        name = "4. [EXTERNAL - WARNING] Rớt gói tin từng phần Packet Loss (Chỉ cảnh báo Telegram)"
        payload = @{
            receiver = "n8n-webhook"
            status = "firing"
            alerts = @(@{
                status = "firing"
                labels = @{
                    alertname = "HighPacketLoss"
                    category = "network"
                    scope = "external"
                    severity = "warning"
                    instance = "8.8.8.8"
                }
                annotations = @{
                    summary = "Phát hiện rớt gói (Packet Loss) tới 8.8.8.8"
                    description = "Tỉ lệ ping thành công tới 8.8.8.8 trong 2 phút chỉ đạt 65% (mất 35% gói tin)."
                }
                startsAt = $now
                fingerprint = "simloss005"
            })
        }
    },
    @{
        name = "5. [INTERNAL - WARNING] Truyền lại gói TCP Retransmissions cao (Chỉ cảnh báo Telegram)"
        payload = @{
            receiver = "n8n-webhook"
            status = "firing"
            alerts = @(@{
                status = "firing"
                labels = @{
                    alertname = "HighTcpRetransmissions"
                    category = "network"
                    scope = "internal"
                    severity = "warning"
                    instance = "node-exporter:9100"
                }
                annotations = @{
                    summary = "Tỉ lệ truyền lại gói TCP cao trên node-exporter:9100"
                    description = "Hệ thống phải truyền lại hơn 10 segment TCP/giây (hiện tại: 24.5/s)."
                }
                startsAt = $now
                fingerprint = "simtcp006"
            })
        }
    },
    @{
        name = "6. [INTERNAL - CRITICAL + SELF-HEALING] Lỗi HTTP 502 Bad Gateway (Mở Ticket + Tự Restart)"
        payload = @{
            receiver = "n8n-webhook"
            status = "firing"
            alerts = @(@{
                status = "firing"
                labels = @{
                    alertname = "HttpServerError5xx"
                    category = "web"
                    scope = "internal"
                    severity = "critical"
                    action = "self_healing"
                    target_container = "target-app"
                    instance = "http://target-app:80"
                }
                annotations = @{
                    summary = "Web nội bộ gặp lỗi Server HTTP 502 trên http://target-app:80!"
                    description = "Dịch vụ http://target-app:80 trả về mã lỗi HTTP 502. Hệ thống tự động khởi động lại container."
                }
                startsAt = $now
                fingerprint = "sim502004"
            })
        }
    }
)

foreach ($s in $scenarios) {
    Write-Host "`nĐang gửi: $($s.name)" -ForegroundColor Cyan
    $json = $s.payload | ConvertTo-Json -Depth 10
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
        $res = Invoke-RestMethod -Uri $TargetUrl -Method Post -Body $bytes -ContentType "application/json; charset=utf-8" -TimeoutSec 5
        Write-Host "[OK] n8n phản hồi: $($res | ConvertTo-Json -Compress)" -ForegroundColor Green
    } catch {
        Write-Host "[LỖI] $($_.Exception.Message)" -ForegroundColor Red
    }
    Start-Sleep -Seconds 2
}
