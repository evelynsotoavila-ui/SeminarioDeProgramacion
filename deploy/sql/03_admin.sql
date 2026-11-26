-- PROGEST — 3) Primer administrador.
-- El invitado NO se guarda en esta tabla.
--
-- 1. En el servidor (SSH o “Terminal” de cPanel), o en tu PC con PHP:
--      php -r "echo password_hash('TU_CONTRASEÑA_SEGURA', PASSWORD_DEFAULT), PHP_EOL;"
-- 2. Copia el texto que empieza por $2y$...
-- 3. Sustituye HASH_AQUI (deja las comillas) y ejecuta este SQL en phpMyAdmin.
-- 4. Entra con usuario: admin  y la contraseña que usaste en password_hash.
-- 5. Cámbiala después desde Usuarios si quieres.

SET NAMES utf8mb4;

INSERT INTO usuarios (nombre, usuario, password_hash, rol, activo)
SELECT 'Administrador', 'admin', 'HASH_AQUI', 'admin', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE usuario = 'admin');
