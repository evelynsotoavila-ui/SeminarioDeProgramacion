<?php
/**
 * Única configuración de producción (cPanel).
 * URL: https://proyectos2026.aldretelabs.net/progest/
 */

ini_set('display_errors', '0');
ini_set('log_errors', '1');
error_reporting(E_ALL);
$progest_log_dir = __DIR__ . DIRECTORY_SEPARATOR . 'logs';
if (is_dir($progest_log_dir) && is_writable($progest_log_dir)) {
  ini_set('error_log', $progest_log_dir . DIRECTORY_SEPARATOR . 'php-error.log');
}

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

define('BASE_URL', '/progest/');
define('BASE_PATH', '/progest/');

$db_host = 'localhost';
$db_name = 'josefr41_progest';
$db_user = 'josefr41_progest';
$db_pass = 'E5trella230704';

$conexion = new mysqli($db_host, $db_user, $db_pass, $db_name);
$conexion->set_charset('utf8mb4');
