const express = require('express');
const client = require('prom-client');

const app = express();
const PORT = process.env.PORT || 8080;
const startTime = new Date();

// Thu thập các metrics mặc định của Node.js (CPU, Memory, Event Loop, GC)
const collectDefaultMetrics = client.collectDefaultMetrics;
collectDefaultMetrics({ register: client.register });

// Metric tùy chỉnh: Đếm số lượng request
const httpRequestsTotal = new client.Counter({
  name: 'http_requests_total',
  help: 'Tong so luong HTTP requests den he thong',
  labelNames: ['method', 'route', 'status']
});

// Middleware ghi nhận request count
app.use((req, res, next) => {
  res.on('finish', () => {
    httpRequestsTotal.inc({
      method: req.method,
      route: req.path,
      status: res.statusCode
    });
  });
  next();
});

// 1. Giao diện Web trực quan để demo trước hội đồng
app.get('/', (req, res) => {
  const uptimeSeconds = Math.floor((new Date() - startTime) / 1000);
  res.send(`
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Bảng Điều Khiển - Target App (Demo)</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
      background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
      color: #f8fafc;
      margin: 0;
      padding: 40px 20px;
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: 100vh;
      box-sizing: border-box;
    }
    .card {
      background: #1e293b;
      border: 1px solid #334155;
      border-radius: 16px;
      padding: 32px;
      max-width: 600px;
      width: 100%;
      box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.5), 0 8px 10px -6px rgba(0, 0, 0, 0.5);
    }
    .status-badge {
      display: inline-flex;
      align-items: center;
      background: rgba(34, 197, 94, 0.2);
      color: #4ade80;
      border: 1px solid #22c55e;
      padding: 6px 14px;
      border-radius: 9999px;
      font-weight: 600;
      font-size: 14px;
      margin-bottom: 20px;
    }
    .status-dot {
      width: 10px;
      height: 10px;
      background: #22c55e;
      border-radius: 50%;
      margin-right: 8px;
      animation: pulse 2s infinite;
    }
    @keyframes pulse {
      0%, 100% { opacity: 1; transform: scale(1); }
      50% { opacity: 0.4; transform: scale(0.9); }
    }
    h1 {
      font-size: 24px;
      margin: 0 0 10px 0;
      color: #f1f5f9;
    }
    p.desc {
      color: #94a3b8;
      font-size: 14px;
      line-height: 1.6;
      margin-bottom: 24px;
    }
    .info-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 12px;
      background: #0f172a;
      padding: 16px;
      border-radius: 8px;
      border: 1px solid #334155;
      margin-bottom: 28px;
    }
    .info-item span:first-child {
      color: #64748b;
      font-size: 12px;
      display: block;
      text-transform: uppercase;
      font-weight: bold;
    }
    .info-item span:last-child {
      color: #38bdf8;
      font-family: monospace;
      font-size: 15px;
      font-weight: 600;
    }
    .btn-group {
      display: flex;
      flex-direction: column;
      gap: 12px;
    }
    .btn {
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 10px;
      padding: 14px 20px;
      border-radius: 8px;
      font-size: 15px;
      font-weight: 600;
      cursor: pointer;
      text-decoration: none;
      transition: all 0.2s ease;
      border: none;
    }
    .btn-crash {
      background: #ef4444;
      color: white;
    }
    .btn-crash:hover {
      background: #dc2626;
      transform: translateY(-2px);
    }
    .btn-cpu {
      background: #f59e0b;
      color: white;
    }
    .btn-cpu:hover {
      background: #d97706;
      transform: translateY(-2px);
    }
    .btn-refresh {
      background: #334155;
      color: #cbd5e1;
    }
    .btn-refresh:hover {
      background: #475569;
    }
  </style>
</head>
<body>
  <div class="card">
    <div class="status-badge">
      <div class="status-dot"></div> ĐANG HOẠT ĐỘNG (HEALTHY)
    </div>
    <h1>Target Service: E-Commerce API Mock</h1>
    <p class="desc">Ứng dụng mục tiêu mô phỏng tải thực tế phục vụ đồ án n8n Incident Orchestration. Sử dụng các nút bấm bên dưới để giả lập sự cố hệ thống.</p>
    
    <div class="info-grid">
      <div class="info-item">
        <span>Uptime</span>
        <span>${uptimeSeconds}s</span>
      </div>
      <div class="info-item">
        <span>PID</span>
        <span>${process.pid}</span>
      </div>
      <div class="info-item">
        <span>Khởi động lúc</span>
        <span>${startTime.toLocaleTimeString()}</span>
      </div>
      <div class="info-item">
        <span>Cổng dịch vụ</span>
        <span>${PORT}</span>
      </div>
    </div>

    <div class="btn-group">
      <button class="btn btn-crash" onclick="simulateCrash()">💥 Gây sập ứng dụng (Crash Container)</button>
      <button class="btn btn-cpu" onclick="simulateCPU()">🔥 Giả lập CPU 100% (High Load)</button>
      <a href="/" class="btn btn-refresh">🔄 Làm mới trang</a>
    </div>
  </div>

  <script>
    function simulateCrash() {
      if (confirm('Bạn có chắc chắn muốn làm sập tiến trình container này? n8n sẽ phát hiện và tự động khôi phục!')) {
        fetch('/simulate/crash')
          .then(res => res.json())
          .then(data => alert(data.message))
          .catch(() => alert('Container đã bị ngắt kết nối (sập thành công). Chờ n8n tự phục hồi!'));
      }
    }
    function simulateCPU() {
      alert('Bắt đầu đẩy tải CPU lên cao trong 8 giây...');
      fetch('/simulate/cpu')
        .then(res => res.json())
        .then(data => alert(data.message));
    }
  </script>
</body>
</html>
  `);
});

// 2. Health check endpoint (cho Prometheus/Grafana)
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'UP',
    uptime: process.uptime(),
    timestamp: new Date().toISOString()
  });
});

// 3. Endpoint tự hủy (Gây Crash container)
app.get('/simulate/crash', (req, res) => {
  console.log('⚠️ [CHAOS DEMO] Nhận tín hiệu Crash ứng dụng từ người dùng!');
  res.status(500).json({ message: 'Ứng dụng đang tự sập tiến trình (exit 1)...' });
  setTimeout(() => {
    process.exit(1); // Thoát tiến trình ngay lập tức
  }, 500);
});

// 4. Endpoint gây quá tải CPU trong 8 giây
app.get('/simulate/cpu', (req, res) => {
  console.log('⚠️ [CHAOS DEMO] Nhận tín hiệu ép tải CPU 100%...');
  const start = Date.now();
  // Vòng lặp tính toán nặng đốt CPU
  while (Date.now() - start < 8000) {
    Math.sqrt(Math.random() * 10000000);
  }
  res.json({ message: 'Đã hoàn tất ép tải CPU 100% trong 8 giây!' });
});

// 5. Expose metrics chuẩn Prometheus
app.get('/metrics', async (req, res) => {
  res.set('Content-Type', client.register.contentType);
  res.end(await client.register.metrics());
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Target Service đang chạy tại cổng http://localhost:${PORT}`);
});
