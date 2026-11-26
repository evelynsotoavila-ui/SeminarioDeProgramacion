require('dotenv').config();
const http = require('http');
const fs = require('fs');
const path = require('path');
const { handleApi, ensureAppTables } = require('./api');

const root = path.join(__dirname, 'frontend');
const port = Number(process.env.PORT) || 3000;
const types = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.webp': 'image/webp'
};

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url || '/', 'http://127.0.0.1');
  if (url.pathname.startsWith('/api/') || url.pathname === '/descargar_archivo.php') {
    await handleApi(req, res, url);
    return;
  }
  const rel = url.pathname === '/' ? 'index.html' : decodeURIComponent(url.pathname).replace(/^\/+/, '');
  const file = path.normalize(path.join(root, rel));
  if (!file.startsWith(root)) {
    res.writeHead(403);
    res.end('No permitido');
    return;
  }
  fs.readFile(file, (err, data) => {
    if (err) {
      res.writeHead(404);
      res.end('No encontrado');
      return;
    }
    res.writeHead(200, { 'Content-Type': types[path.extname(file).toLowerCase()] || 'application/octet-stream' });
    res.end(data);
  });
});

ensureAppTables()
  .then(() => {
    server.listen(port, '127.0.0.1', () => {
      console.log('Registro de tesis en http://127.0.0.1:' + port + '/');
    });
  })
  .catch(err => {
    console.error('No se pudo iniciar MySQL:', err && err.code ? err.code : err.message);
    process.exit(1);
  });
