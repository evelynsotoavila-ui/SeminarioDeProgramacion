<?php
/**
 * Sesión y permisos. Incluir con $conexion disponible (config.php).
 */

function auth_cookie_path(): string {
  if (defined('BASE_PATH')) return BASE_PATH;
  $uri = (string)($_SERVER['REQUEST_URI'] ?? '/');
  if (preg_match('#/progest(?:/|$)#', $uri)) return '/progest/';
  return '/';
}

function auth_cookie_secure(): bool {
  if (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') return true;
  if ((int)($_SERVER['SERVER_PORT'] ?? 0) === 443) return true;
  $fwd = strtolower((string)($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? ''));
  return $fwd === 'https';
}

function auth_json_send(int $status, $body): void {
  if (function_exists('send')) {
    send($status, $body);
  }
  http_response_code($status);
  header('Content-Type: application/json; charset=utf-8');
  echo is_string($body) ? $body : json_encode($body, JSON_UNESCAPED_UNICODE);
  exit;
}

function auth_row(mysqli $db, string $sql, array $params = []): ?array {
  $stmt = $db->prepare($sql);
  $params ? $stmt->execute($params) : $stmt->execute();
  $res = $stmt->get_result();
  $row = $res ? $res->fetch_assoc() : null;
  if ($res) $res->free();
  $stmt->close();
  return $row ?: null;
}

function auth_exec(mysqli $db, string $sql, array $params = []): void {
  $stmt = $db->prepare($sql);
  $params ? $stmt->execute($params) : $stmt->execute();
  $stmt->close();
}

function auth_boot(?mysqli $db = null): void {
  if (session_status() !== PHP_SESSION_ACTIVE) {
    session_name('PROGESTSESS');
    session_set_cookie_params([
      'lifetime' => 0,
      'path' => auth_cookie_path(),
      'secure' => auth_cookie_secure(),
      'httponly' => true,
      'samesite' => 'Lax',
    ]);
    session_start();
  }
  if ($db && !empty($_SESSION['uid'])) {
    $row = auth_row($db, 'SELECT id, nombre, usuario, rol, activo FROM usuarios WHERE id = ?', [(int)$_SESSION['uid']]);
    if (!$row || !(int)$row['activo']) {
      auth_logout();
      return;
    }
    $_SESSION['nombre'] = $row['nombre'];
    $_SESSION['usuario'] = $row['usuario'];
    $_SESSION['rol'] = $row['rol'];
  }
}

function auth_usuario(): ?array {
  if (empty($_SESSION['uid'])) return null;
  return [
    'id' => (int)$_SESSION['uid'],
    'nombre' => (string)($_SESSION['nombre'] ?? ''),
    'usuario' => (string)($_SESSION['usuario'] ?? ''),
    'rol' => (string)($_SESSION['rol'] ?? 'consulta')
  ];
}

function auth_es_admin(): bool {
  $u = auth_usuario();
  return $u && $u['rol'] === 'admin';
}

function auth_publico(string $p, string $method): bool {
  if ($p === '/api/salud' && $method === 'GET') return true;
  if ($p === '/api/auth/login' && $method === 'POST') return true;
  if ($p === '/api/auth/logout' && $method === 'POST') return true;
  if ($p === '/api/auth/yo' && $method === 'GET') return true;
  return false;
}

function auth_escritura(string $p, string $method): bool {
  if ($method === 'GET' || $method === 'HEAD' || $method === 'OPTIONS') return false;
  if ($p === '/api/auth/login' || $p === '/api/auth/logout') return false;
  if ($p === '/api/historial' && $method === 'POST') return false;
  return true;
}

function puede(string $accion): bool {
  $u = auth_usuario();
  if ($accion === 'ver' || $accion === 'generar' || $accion === 'historial_emitir' || $accion === 'descargar') {
    return (bool)$u;
  }
  if ($accion === 'escribir' || $accion === 'usuarios') return auth_es_admin();
  return false;
}

function requerirLogin(): array {
  $u = auth_usuario();
  if (!$u) auth_json_send(401, ['error' => 'Inicia sesión para continuar.']);
  return $u;
}

function requerirAdmin(): array {
  $u = requerirLogin();
  if ($u['rol'] !== 'admin') auth_json_send(403, ['error' => 'No tienes permiso']);
  return $u;
}

function auth_login(mysqli $db, string $usuario, string $password): array {
  $usuario = trim($usuario);
  if ($usuario === '' || $password === '') {
    auth_json_send(400, ['error' => 'Escribe usuario y contraseña.']);
  }
  $row = auth_row($db, 'SELECT id, nombre, usuario, password_hash, rol, activo FROM usuarios WHERE usuario = ? LIMIT 1', [$usuario]);
  if (!$row || !password_verify($password, $row['password_hash'])) {
    auth_json_send(401, ['error' => 'Usuario o contraseña incorrectos.']);
  }
  if (!(int)$row['activo']) {
    auth_json_send(403, ['error' => 'Esta cuenta está desactivada.']);
  }
  session_regenerate_id(true);
  $_SESSION['uid'] = (int)$row['id'];
  $_SESSION['nombre'] = $row['nombre'];
  $_SESSION['usuario'] = $row['usuario'];
  $_SESSION['rol'] = $row['rol'];
  auth_exec($db, 'UPDATE usuarios SET ultimo_acceso = NOW() WHERE id = ?', [(int)$row['id']]);
  return auth_usuario();
}

function auth_logout(): void {
  $_SESSION = [];
  if (ini_get('session.use_cookies')) {
    $params = session_get_cookie_params();
    setcookie(session_name(), '', [
      'expires' => time() - 3600,
      'path' => $params['path'] ?: auth_cookie_path(),
      'secure' => !empty($params['secure']) || auth_cookie_secure(),
      'httponly' => true,
      'samesite' => 'Lax',
    ]);
  }
  if (session_status() === PHP_SESSION_ACTIVE) session_destroy();
}

function auth_publico_usuario(): array {
  $u = auth_usuario();
  return $u ? ['ok' => true, 'invitado' => false, 'usuario' => $u] : ['ok' => true, 'invitado' => true, 'usuario' => null];
}

function auth_exigir_api(string $p, string $method): void {
  if (auth_publico($p, $method)) return;
  requerirLogin();
  if (strpos($p, '/api/usuarios') === 0) {
    requerirAdmin();
    return;
  }
  if (auth_escritura($p, $method) && !auth_es_admin()) {
    auth_json_send(403, ['error' => 'No tienes permiso']);
  }
}
