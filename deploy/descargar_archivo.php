<?php
require __DIR__ . '/config.php';
require __DIR__ . '/auth.php';
auth_boot($conexion);

if (!auth_usuario()) {
  http_response_code(401);
  header('Content-Type: text/plain; charset=utf-8');
  echo 'Inicia sesión para continuar.';
  exit;
}

$id = (int)($_GET['id'] ?? 0);
if ($id < 1) {
  http_response_code(400);
  header('Content-Type: text/plain; charset=utf-8');
  echo 'Falta el archivo.';
  exit;
}

$stmt = $conexion->prepare('SELECT id, nombre_original, ruta, tipo_mime FROM trabajo_archivos WHERE id = ?');
$stmt->execute([$id]);
$row = $stmt->get_result()->fetch_assoc();
$stmt->close();
if (!$row) {
  http_response_code(404);
  header('Content-Type: text/plain; charset=utf-8');
  echo 'Archivo no encontrado.';
  exit;
}

$rel = str_replace('\\', '/', (string)$row['ruta']);
if (strpos($rel, 'uploads/trabajos/') !== 0 || strpos($rel, '..') !== false) {
  http_response_code(400);
  header('Content-Type: text/plain; charset=utf-8');
  echo 'Ruta no válida.';
  exit;
}

$abs = __DIR__ . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $rel);
if (!is_file($abs)) {
  http_response_code(404);
  header('Content-Type: text/plain; charset=utf-8');
  echo 'El archivo ya no está en el servidor.';
  exit;
}

$nombre = str_replace(['"', "\r", "\n"], '', (string)$row['nombre_original']);
$mime = $row['tipo_mime'] ?: 'application/octet-stream';
header('Content-Type: ' . $mime);
header('Content-Length: ' . filesize($abs));
header('Content-Disposition: attachment; filename="' . $nombre . '"; filename*=UTF-8\'\'' . rawurlencode($nombre));
header('X-Content-Type-Options: nosniff');
header('Cache-Control: private, max-age=0');
readfile($abs);
