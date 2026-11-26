-- PROGEST — 4) Opcional. Copia nombres de bd.pdf que parecen archivo
-- hacia trabajo_archivos. NO mueve ficheros físicos (en el Excel solían ser SI/NO).
-- No borra bd.pdf. Puedes omitir este script si no te hace falta el histórico.

SET NAMES utf8mb4;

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
