-- PROGEST — usuarios (admin y consulta). El invitado no se guarda aquí.
-- Ejecutar en phpMyAdmin sobre la base progest (o josefr41_progest en cPanel).

CREATE TABLE IF NOT EXISTS usuarios (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(120) NOT NULL,
  usuario VARCHAR(120) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  rol ENUM('admin','consulta') NOT NULL DEFAULT 'consulta',
  activo TINYINT(1) NOT NULL DEFAULT 1,
  fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ultimo_acceso DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_usuarios_usuario (usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Primer administrador. Contraseña temporal: ProgestAdmin2026!
-- Cámbiala después de entrar. Para generar otro hash en el servidor:
--   php -r "echo password_hash('TU_CONTRASEÑA', PASSWORD_DEFAULT), PHP_EOL;"
INSERT INTO usuarios (nombre, usuario, password_hash, rol, activo)
SELECT 'Administrador', 'admin', '$2y$10$JFyek3CHDcOtegDE9cIbPOe9nMQx/dp/h0e9wBhXyg.1GNSp1HKuK', 'admin', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE usuario = 'admin');
