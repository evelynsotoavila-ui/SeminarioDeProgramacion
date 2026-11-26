window.DEMO_DATA = {
  aviso: 'Datos de demostración. No corresponden a registros reales de la FCA.',
  alumnos: [
    { id: 901, nombre: 'PÉREZ GÓMEZ, ANA MARÍA', matricula: 'A0001', sexo: 'F', programa_habitual: 'Maestría', fecha_registro: '2024-02-12', tesis: 1 },
    { id: 902, nombre: 'LÓPEZ RUIZ, JUAN CARLOS', matricula: 'A0002', sexo: 'M', programa_habitual: 'Licenciatura', fecha_registro: '2023-08-03', tesis: 1 },
    { id: 903, nombre: 'SÁNCHEZ ORTIZ, LAURA', matricula: 'A0003', sexo: 'F', programa_habitual: 'Doctorado', fecha_registro: '2022-11-20', tesis: 1 }
  ],
  docentes: [
    { id: 801, no_num: 1, nombre: 'MARTÍNEZ SOLÍS, DR. PABLO', num_empleado: 'E100', telefono: '614-000-100', correo: 'pablo.demo@ejemplo.mx', sexo: 'M', tc: 'SI', no_tesis: 2, grado: 'Doctorado' },
    { id: 802, no_num: 2, nombre: 'HERNÁNDEZ VIDA, MTRA. ELENA', num_empleado: 'E101', telefono: '614-000-101', correo: 'elena.demo@ejemplo.mx', sexo: 'F', tc: 'SI', no_tesis: 1, grado: 'Maestría' },
    { id: 803, no_num: 3, nombre: 'GARCÍA NOLASCO, LIC. DIEGO', num_empleado: 'E102', telefono: '614-000-102', correo: 'diego.demo@ejemplo.mx', sexo: 'M', tc: 'NO', no_tesis: 1, grado: 'Licenciatura' }
  ],
  bd: [
    { id: 701, no: 1, folio: 'DEMO-01', alumno: 'PÉREZ GÓMEZ, ANA MARÍA', grado: 'Maestría', titulo_tesis: 'Gestión de calidad en pymes del norte', fecha_elaboracion: '2024-06-15', docente: 'MARTÍNEZ SOLÍS, DR. PABLO', docente_id: 801, fungio: 'DIRECTOR(A)', punto: '3.3.1', ciudad: 'Chihuahua', no_tesis: 1, no_caja: 'D-1', capturo: 'Demo', fecha_captura: '2024-06-20', archivo: 'SI', digital: 'SI', programa: 'Maestría en Administración', cd: 'NO', observaciones: 'Registro de demostración', anio: 2024, archivos: [] },
    { id: 702, no: 2, folio: 'DEMO-02', alumno: 'LÓPEZ RUIZ, JUAN CARLOS', grado: 'Licenciatura', titulo_tesis: 'Análisis de costos en servicios', fecha_elaboracion: '2023-11-08', docente: 'HERNÁNDEZ VIDA, MTRA. ELENA', docente_id: 802, fungio: 'ASESOR(A)/REVISOR(A)', punto: '3.3.2', ciudad: 'Chihuahua', no_tesis: 1, no_caja: 'D-2', capturo: 'Demo', fecha_captura: '2023-11-10', archivo: 'SI', digital: 'NO', programa: 'Individual', cd: 'NO', observaciones: 'Registro de demostración', anio: 2023, archivos: [] },
    { id: 703, no: 3, folio: 'DEMO-03', alumno: 'SÁNCHEZ ORTIZ, LAURA', grado: 'Doctorado', titulo_tesis: 'Modelos de innovación educativa', fecha_elaboracion: '2025-03-22', docente: 'MARTÍNEZ SOLÍS, DR. PABLO', docente_id: 801, fungio: 'DIRECTOR(A)', punto: '3.3.3', ciudad: 'Juárez', no_tesis: 2, no_caja: 'D-3', capturo: 'Demo', fecha_captura: '2025-03-25', archivo: 'SI', digital: 'SI', programa: 'Doctorado en Administración', cd: 'SI', observaciones: 'Registro de demostración', anio: 2025, archivos: [] }
  ],
  actividad: [
    { anio: 2025, no_num: 1, docente: 'MARTÍNEZ SOLÍS, DR. PABLO', ciudad: 'GENERAL', l_a: 0, l_r: 0, m_a: 1, m_d: 1, m_r: 0, d_a: 1, d_d: 1, d_r: 0, total: 2 },
    { anio: 2025, no_num: 2, docente: 'HERNÁNDEZ VIDA, MTRA. ELENA', ciudad: 'GENERAL', l_a: 0, l_r: 1, m_a: 0, m_d: 0, m_r: 0, d_a: 0, d_d: 0, d_r: 0, total: 1 }
  ],
  asignacion: [
    { id: 601, anio: 2024, no: 1, folio_a: 'DA-01', folio_m: 'DM-01', sexo: 'F', nombre_alumno: 'PÉREZ GÓMEZ, ANA MARÍA', matricula: 'A0001', programa: 'Maestría en Administración', telefono_a: '614-111-111', correo_a: 'ana.demo@ejemplo.mx', nombre_docente: 'MARTÍNEZ SOLÍS, DR. PABLO', telefono_docente: '614-000-100', correo_docente: 'pablo.demo@ejemplo.mx', fecha_solicitud: '2024-01-15', estatus: 'Activo', ea: 'SI', ed: 'SI', tesis_entregada: 'SI', observaciones: 'Demostración' }
  ],
  historial: [
    { id: 1, tipo: 'Constancia 3.3.1', valor_anterior: null, valor_nuevo: '2024-06-20', usuario: 'Invitado', detalle: 'PÉREZ GÓMEZ, ANA MARÍA — folio DEMO-01', creado_en: '2024-06-20 10:00:00' }
  ]
};
