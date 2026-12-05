// Minimal checkout demo server: static files + coupon validation API.
const http = require('http');
const fs = require('fs');
const path = require('path');

const COUPONS = { SAVE10: { type: 'percent', value: 10 }, WELCOME5: { type: 'fixed', value: 5 } };
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css' };

const server = http.createServer((req, res) => {
  if (req.method === 'POST' && req.url === '/api/coupons/validate') {
    let body = '';
    req.on('data', (c) => (body += c));
    req.on('end', () => {
      const { code } = JSON.parse(body || '{}');
      const coupon = COUPONS[String(code || '').trim().toUpperCase()];
      res.writeHead(coupon ? 200 : 404, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(coupon ? { ok: true, coupon } : { ok: false, error: 'Coupon not found' }));
    });
    return;
  }
  const urlPath = req.url.split('?')[0];
  const file = path.join(__dirname, 'public', urlPath.endsWith('/') ? urlPath + 'index.html' : urlPath);
  if (!file.startsWith(path.join(__dirname, 'public'))) { res.writeHead(403); return res.end('Forbidden'); }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); return res.end('Not found'); }
    res.writeHead(200, { 'Content-Type': TYPES[path.extname(file)] || 'application/octet-stream' });
    res.end(data);
  });
});

const port = process.env.PORT || 3000;
server.listen(port, () => console.log(`Checkout running on http://localhost:${port}`));
module.exports = server;
