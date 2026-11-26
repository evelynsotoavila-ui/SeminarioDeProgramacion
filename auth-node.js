const crypto = require('crypto');
const { spawnSync } = require('child_process');
const { query } = require('./db');

const sessions = new Map();
const COOKIE = 'progest_sid';
const TTL_MS = 12 * 60 * 60 * 1000;

function phpBin() {
  const cands = [process.env.PHP_BIN, 'C:\\xampp\\php\\php.exe', 'php'].filter(Boolean);
  for (const bin of cands) {
    const r = spawnSync(bin, ['-r', 'echo 1;'], { encoding: 'utf8' });
    if (r.status === 0 && String(r.stdout || '').trim() === '1') return bin;
  }
  return null;
}

function phpPasswordVerify(password, hash) {
  const bin = phpBin();
  if (!bin) return false;
  const r = spawnSync(bin, ['-r', 'echo password_verify(stream_get_contents(STDIN), $argv[1]) ? "1" : "0";', String(hash)], {
    input: String(password),
    encoding: 'utf8'
  });
  return String(r.stdout || '').trim() === '1';
}

function phpPasswordHash(password) {
  const bin = phpBin();
  if (!bin) throw new Error('No se encontró PHP para cifrar contraseñas (XAMPP).');
  const r = spawnSync(bin, ['-r', 'echo password_hash(stream_get_contents(STDIN), PASSWORD_DEFAULT);'], {
    input: String(password),
    encoding: 'utf8'
  });
  const h = String(r.stdout || '').trim();
  if (!h.startsWith('$2')) throw new Error('No se pudo generar el hash de contraseña.');
  return h;
}

function parseCookies(req) {
  const raw = String(req.headers.cookie || '');
  const out = {};
  raw.split(';').forEach(p => {
    const i = p.indexOf('=');
    if (i < 1) return;
    out[p.slice(0, i).trim()] = decodeURIComponent(p.slice(i + 1).trim());
  });
  return out;
}

function cookieHeader(sid, clear) {
  const parts = [`${COOKIE}=${clear ? '' : sid}`, 'Path=/', 'HttpOnly', 'SameSite=Lax'];
  if (clear) parts.push('Max-Age=0');
  else parts.push(`Max-Age=${Math.floor(TTL_MS / 1000)}`);
  return parts.join('; ');
}

function attachCookie(res, header) {
  res._setCookie = header;
}

async function authUser(req) {
  const sid = parseCookies(req)[COOKIE];
  if (!sid) return null;
  const s = sessions.get(sid);
  if (!s || s.expires < Date.now()) {
    sessions.delete(sid);
    return null;
  }
  const rows = await query('SELECT id, nombre, usuario, rol, activo FROM usuarios WHERE id = ?', [s.userId]);
  if (!rows.length || !Number(rows[0].activo)) {
    sessions.delete(sid);
    return null;
  }
  s.expires = Date.now() + TTL_MS;
  return {
    id: Number(rows[0].id),
    nombre: rows[0].nombre,
    usuario: rows[0].usuario,
    rol: rows[0].rol
  };
}

function publicPath(p, m) {
  if (p === '/api/salud' && m === 'GET') return true;
  if (p === '/api/auth/login' && m === 'POST') return true;
  if (p === '/api/auth/logout' && m === 'POST') return true;
  if (p === '/api/auth/yo' && m === 'GET') return true;
  return false;
}

function isWrite(p, m) {
  if (m === 'GET' || m === 'HEAD' || m === 'OPTIONS') return false;
  if (p === '/api/auth/login' || p === '/api/auth/logout') return false;
  if (p === '/api/historial' && m === 'POST') return false;
  return true;
}

async function gate(req, res, p, m) {
  if (publicPath(p, m)) return { user: await authUser(req), ok: true };
  const user = await authUser(req);
  if (!user) {
    sendJson(res, 401, { error: 'Inicia sesión para continuar.' });
    return { user: null, ok: false };
  }
  if (p.startsWith('/api/usuarios') && user.rol !== 'admin') {
    sendJson(res, 403, { error: 'No tienes permiso' });
    return { user, ok: false };
  }
  if (isWrite(p, m) && user.rol !== 'admin') {
    sendJson(res, 403, { error: 'No tienes permiso' });
    return { user, ok: false };
  }
  if (p === '/descargar_archivo.php' && m === 'GET' && !user) {
    sendJson(res, 401, { error: 'Inicia sesión para continuar.' });
    return { user: null, ok: false };
  }
  return { user, ok: true };
}

function sendJson(res, status, body) {
  const headers = { 'Content-Type': 'application/json; charset=utf-8' };
  if (res._setCookie) headers['Set-Cookie'] = res._setCookie;
  res.writeHead(status, headers);
  res.end(JSON.stringify(body));
}

function newSid() {
  return crypto.randomBytes(24).toString('hex');
}

async function login(req, res, body) {
  const usuario = String(body.usuario || '').trim();
  const password = String(body.password || '');
  if (!usuario || !password) return sendJson(res, 400, { error: 'Escribe usuario y contraseña.' });
  const rows = await query(
    'SELECT id, nombre, usuario, password_hash, rol, activo FROM usuarios WHERE usuario = ? LIMIT 1',
    [usuario]
  );
  if (!rows.length || !phpPasswordVerify(password, rows[0].password_hash)) {
    return sendJson(res, 401, { error: 'Usuario o contraseña incorrectos.' });
  }
  if (!Number(rows[0].activo)) return sendJson(res, 403, { error: 'Esta cuenta está desactivada.' });
  const sid = newSid();
  sessions.set(sid, { userId: Number(rows[0].id), expires: Date.now() + TTL_MS });
  attachCookie(res, cookieHeader(sid, false));
  await query('UPDATE usuarios SET ultimo_acceso = NOW() WHERE id = ?', [rows[0].id]);
  const user = { id: Number(rows[0].id), nombre: rows[0].nombre, usuario: rows[0].usuario, rol: rows[0].rol };
  return sendJson(res, 200, { ok: true, usuario: user });
}

function logout(req, res) {
  const sid = parseCookies(req)[COOKIE];
  if (sid) sessions.delete(sid);
  attachCookie(res, cookieHeader('', true));
  return sendJson(res, 200, { ok: true });
}

function yo(req, res, user) {
  if (!user) return sendJson(res, 200, { ok: true, invitado: true, usuario: null });
  return sendJson(res, 200, { ok: true, invitado: false, usuario: user });
}

module.exports = {
  authUser,
  gate,
  login,
  logout,
  yo,
  phpPasswordHash,
  cookieHeader,
  attachCookie,
  sendJson
};
