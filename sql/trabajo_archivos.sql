-- 1) Crear la tabla de archivos por registro (bd.id).
CREATE TABLE IF NOT EXISTS trabajo_archivos (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  trabajo_id INT UNSIGNED NOT NULL,
  nombre_original VARCHAR(255) NOT NULL,
  nombre_guardado VARCHAR(255) NOT NULL,
  ruta VARCHAR(500) NOT NULL,
  tipo_mime VARCHAR(120) NULL,
  tamano INT UNSIGNED NULL,
  fecha_subida DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_trabajo_archivos_trabajo (trabajo_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2) Migrar valores de bd.pdf que parecen nombre o ruta de archivo
--    (no copia SI/NO ni celdas vacías). No hay fichero físico que mover.
INSERT INTO trabajo_archivos (trabajo_id, nombre_original, nombre_guardado, ruta, tipo_mime, tamano)
SELECT
  b.id,
  b.pdf,
  CONCAT('migrado-', b.id, '-', b.pdf),
  CONCAT('migrado:', b.pdf),
  NULL,
  NULL
FROM bd b
LEFT JOIN trabajo_archivos t
  ON t.trabajo_id = b.id AND t.nombre_original = b.pdf
WHERE b.pdf IS NOT NULL
  AND TRIM(b.pdf) <> ''
  AND UPPER(TRIM(b.pdf)) NOT IN ('SI', 'NO', 'SÍ', 'N/A', 'NA', 'PDF')
  AND t.id IS NULL;
