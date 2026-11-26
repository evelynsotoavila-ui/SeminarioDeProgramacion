-- PROGEST — 1) Estructura completa (MySQL 5.7, utf8mb4_unicode_ci)
-- phpMyAdmin → base josefr41_progest → pestaña SQL.
-- CREATE TABLE IF NOT EXISTS no borra datos si la tabla ya existe.
-- Las vistas se recrean (DROP VIEW IF EXISTS) porque no almacenan filas.

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS `alumnos` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(200) NOT NULL,
  `matricula` VARCHAR(30) DEFAULT NULL,
  `sexo` CHAR(1) DEFAULT NULL,
  `programa_habitual` VARCHAR(80) DEFAULT NULL,
  `carrera` VARCHAR(150) DEFAULT NULL,
  `telefono` VARCHAR(40) DEFAULT NULL,
  `correo` VARCHAR(150) DEFAULT NULL,
  `fecha_registro` DATE DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_alumno_nombre` (`nombre`),
  KEY `idx_alumno_matricula` (`matricula`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `docentes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(200) NOT NULL,
  `num_empleado` VARCHAR(30) DEFAULT NULL,
  `telefono` VARCHAR(40) DEFAULT NULL,
  `correo` VARCHAR(150) DEFAULT NULL,
  `sexo` CHAR(1) DEFAULT NULL,
  `tc` VARCHAR(10) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_docente_nombre` (`nombre`),
  KEY `idx_docente_empleado` (`num_empleado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bd` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `anio` SMALLINT DEFAULT NULL,
  `no` VARCHAR(10) DEFAULT NULL,
  `folio` VARCHAR(20) DEFAULT NULL,
  `alumno` TEXT DEFAULT NULL,
  `grado` VARCHAR(40) DEFAULT NULL,
  `titulo_tesis` TEXT DEFAULT NULL,
  `fecha_elaboracion` DATE DEFAULT NULL,
  `docente` VARCHAR(200) DEFAULT NULL,
  `fungio` VARCHAR(60) DEFAULT NULL,
  `punto` VARCHAR(120) DEFAULT NULL,
  `ciudad` VARCHAR(60) DEFAULT NULL,
  `no_tesis` VARCHAR(20) DEFAULT NULL,
  `no_caja` VARCHAR(20) DEFAULT NULL,
  `capturo` VARCHAR(100) DEFAULT NULL,
  `fecha_captura` DATE DEFAULT NULL,
  `archivo` VARCHAR(20) DEFAULT NULL,
  `digital` VARCHAR(20) DEFAULT NULL,
  `programa` VARCHAR(80) DEFAULT NULL,
  `no_empleado` VARCHAR(30) DEFAULT NULL,
  `observaciones` TEXT DEFAULT NULL,
  `pdf` VARCHAR(30) DEFAULT NULL,
  `cd` VARCHAR(30) DEFAULT NULL,
  `archivo_excel` VARCHAR(120) DEFAULT NULL,
  `docente_id` INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_anio` (`anio`),
  KEY `idx_grado` (`grado`),
  KEY `idx_ciudad` (`ciudad`),
  KEY `idx_docente` (`docente_id`),
  KEY `idx_no_tesis` (`no_tesis`),
  KEY `idx_folio` (`folio`),
  CONSTRAINT `fk_bd_docente` FOREIGN KEY (`docente_id`) REFERENCES `docentes` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bd_alumnos` (
  `bd_id` INT UNSIGNED NOT NULL,
  `alumno_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`bd_id`, `alumno_id`),
  KEY `idx_bda_alumno` (`alumno_id`),
  CONSTRAINT `fk_bda_alumno` FOREIGN KEY (`alumno_id`) REFERENCES `alumnos` (`id`),
  CONSTRAINT `fk_bda_bd` FOREIGN KEY (`bd_id`) REFERENCES `bd` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bd_asignacion` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `anio` SMALLINT DEFAULT NULL,
  `no` VARCHAR(10) DEFAULT NULL,
  `folio_a` VARCHAR(20) DEFAULT NULL,
  `sexo` CHAR(1) DEFAULT NULL,
  `nombre_alumno` VARCHAR(200) DEFAULT NULL,
  `matricula` VARCHAR(30) DEFAULT NULL,
  `programa` VARCHAR(150) DEFAULT NULL,
  `telefono_a` VARCHAR(40) DEFAULT NULL,
  `correo_a` VARCHAR(150) DEFAULT NULL,
  `folio_m` VARCHAR(20) DEFAULT NULL,
  `nombre_docente` VARCHAR(200) DEFAULT NULL,
  `telefono_docente` VARCHAR(40) DEFAULT NULL,
  `correo_docente` VARCHAR(150) DEFAULT NULL,
  `fecha_solicitud` DATE DEFAULT NULL,
  `estatus` VARCHAR(30) DEFAULT NULL,
  `ea` VARCHAR(10) DEFAULT NULL,
  `ed` VARCHAR(10) DEFAULT NULL,
  `tesis_entregada` VARCHAR(30) DEFAULT NULL,
  `observaciones` TEXT DEFAULT NULL,
  `archivo_excel` VARCHAR(120) DEFAULT NULL,
  `alumno_id` INT UNSIGNED DEFAULT NULL,
  `docente_id` INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_asig_anio` (`anio`),
  KEY `idx_asig_folio_a` (`folio_a`),
  KEY `idx_asig_folio_m` (`folio_m`),
  KEY `idx_asig_matricula` (`matricula`),
  KEY `idx_asig_alumno` (`alumno_id`),
  KEY `idx_asig_docente` (`docente_id`),
  CONSTRAINT `fk_asig_alumno` FOREIGN KEY (`alumno_id`) REFERENCES `alumnos` (`id`),
  CONSTRAINT `fk_asig_docente` FOREIGN KEY (`docente_id`) REFERENCES `docentes` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `app_historial` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tipo` VARCHAR(60) NOT NULL,
  `valor_anterior` TEXT DEFAULT NULL,
  `valor_nuevo` TEXT DEFAULT NULL,
  `usuario` VARCHAR(120) DEFAULT NULL,
  `detalle` TEXT DEFAULT NULL,
  `creado_en` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_app_hist_fecha` (`creado_en`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `trabajo_archivos` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `trabajo_id` INT UNSIGNED NOT NULL,
  `nombre_original` VARCHAR(255) NOT NULL,
  `nombre_guardado` VARCHAR(255) NOT NULL,
  `ruta` VARCHAR(500) NOT NULL,
  `tipo_mime` VARCHAR(120) DEFAULT NULL,
  `tamano` INT UNSIGNED DEFAULT NULL,
  `fecha_subida` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_trabajo_archivos_trabajo` (`trabajo_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `usuarios` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(120) NOT NULL,
  `usuario` VARCHAR(120) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `rol` ENUM('admin','consulta') NOT NULL DEFAULT 'consulta',
  `activo` TINYINT(1) NOT NULL DEFAULT 1,
  `fecha_creacion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ultimo_acceso` DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_usuarios_usuario` (`usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP VIEW IF EXISTS `v_alumnos`;
CREATE VIEW `v_alumnos` AS
SELECT
  a.id AS id,
  a.nombre AS `Alumno`,
  a.matricula AS `Matrícula`,
  a.sexo AS `Sexo`,
  a.programa_habitual AS `Programa habitual`,
  a.fecha_registro AS `Fecha de registro`,
  COUNT(DISTINCT CONCAT(b.anio, '|', b.titulo_tesis)) AS `Tesis registradas`
FROM alumnos a
LEFT JOIN bd_alumnos ba ON ba.alumno_id = a.id
LEFT JOIN bd b ON b.id = ba.bd_id
GROUP BY a.id, a.nombre, a.matricula, a.sexo, a.programa_habitual, a.fecha_registro;

DROP VIEW IF EXISTS `v_docentes`;
CREATE VIEW `v_docentes` AS
SELECT
  d.id AS `No.`,
  d.nombre AS `Docente`,
  d.num_empleado AS `No. Empleado`,
  d.telefono AS `Teléfono`,
  d.correo AS `Correo`,
  d.sexo AS `Sexo`,
  d.tc AS `TC`,
  COUNT(b.id) AS `No. Tesis`
FROM docentes d
LEFT JOIN bd b ON b.docente_id = d.id
GROUP BY d.id, d.nombre, d.num_empleado, d.telefono, d.correo, d.sexo, d.tc;

DROP VIEW IF EXISTS `v_actividad_docente`;
CREATE VIEW `v_actividad_docente` AS
SELECT
  x.anio AS `Año`,
  d.id AS `No`,
  d.nombre AS `Docente`,
  x.ciudad AS `Ciudad`,
  SUM(CASE WHEN x.grado = 'Licenciatura' AND x.rol = 'A' THEN 1 ELSE 0 END) AS `L A`,
  SUM(CASE WHEN x.grado = 'Licenciatura' AND x.rol = 'R' THEN 1 ELSE 0 END) AS `L R`,
  SUM(CASE WHEN x.grado = 'Maestría' AND x.rol = 'A' THEN 1 ELSE 0 END) AS `M A`,
  SUM(CASE WHEN x.grado = 'Maestría' AND x.rol = 'D' THEN 1 ELSE 0 END) AS `M D`,
  SUM(CASE WHEN x.grado = 'Maestría' AND x.rol = 'R' THEN 1 ELSE 0 END) AS `M R`,
  SUM(CASE WHEN x.grado = 'Doctorado' AND x.rol = 'A' THEN 1 ELSE 0 END) AS `D A`,
  SUM(CASE WHEN x.grado = 'Doctorado' AND x.rol = 'D' THEN 1 ELSE 0 END) AS `D D`,
  SUM(CASE WHEN x.grado = 'Doctorado' AND x.rol = 'R' THEN 1 ELSE 0 END) AS `D R`,
  COUNT(*) AS `TOTAL`
FROM (
  SELECT
    b.anio AS anio,
    b.docente_id AS docente_id,
    b.ciudad AS ciudad,
    b.grado AS grado,
    CASE
      WHEN UCASE(b.fungio) LIKE '%REVISOR%' THEN 'R'
      WHEN UCASE(b.fungio) LIKE '%DIRECTOR%' THEN 'D'
      WHEN UCASE(b.fungio) LIKE '%ASESOR%' THEN 'A'
    END AS rol
  FROM bd b
) x
INNER JOIN docentes d ON d.id = x.docente_id
GROUP BY x.anio, d.id, d.nombre, x.ciudad;

SET FOREIGN_KEY_CHECKS = 1;
