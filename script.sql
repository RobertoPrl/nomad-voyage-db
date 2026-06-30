-- =============================================================================
-- SUBSISTEMA: NOMAD-VOYAGE-DB CORE (PROCESAMIENTO TRANSACCIONAL Y ANALÍTICO)

-- SECCIÓN 1: ARQUITECTURA DE DATOS E INTEGRIDAD REFERENCIAL (DDL/DML)
-- =============================================================================

-- Limpieza preventiva para poder ejecutar el script las veces que quieras de forma limpia
DROP TABLE IF EXISTS bitacora_viajes CASCADE;
DROP TABLE IF EXISTS pagos CASCADE;
DROP TABLE IF EXISTS reservas CASCADE;
DROP TABLE IF EXISTS viajes CASCADE;
DROP TABLE IF EXISTS destinos CASCADE;
DROP TABLE IF EXISTS clientes CASCADE;

-- 1. Tabla Clientes
CREATE TABLE clientes (
    id_cliente INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    fecha_alta DATE NOT NULL DEFAULT CURRENT_DATE,
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

-- 2. Tabla Destinos
CREATE TABLE destinos (
    id_destino INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ciudad VARCHAR(80) NOT NULL,
    pais VARCHAR(80) NOT NULL,
    continente VARCHAR(20) NOT NULL,
    descripcion VARCHAR(300),
    UNIQUE (ciudad, pais)
);

-- 3. Tabla Viajes (Protegida con restricción RESTRICT para evitar inconsistencias)
CREATE TABLE viajes (
    id_viaje INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_destino INTEGER NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    fecha_salida DATE NOT NULL,
    fecha_regreso DATE NOT NULL,
    plazas INTEGER NOT NULL,
    precio_base NUMERIC(10,2) NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'planificado',
    CONSTRAINT fk_viaje_destino
        FOREIGN KEY (id_destino) REFERENCES destinos(id_destino)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_fechas_viaje
        CHECK (fecha_regreso > fecha_salida),
    CONSTRAINT chk_plazas_viaje CHECK (plazas > 0),
    CONSTRAINT chk_precio_viaje CHECK (precio_base >= 0),
    CONSTRAINT chk_estado_viaje
        CHECK (estado IN ('planificado', 'confirmado', 'cancelado'))
);

-- 4. Tabla Reservas (Protegida con restricción RESTRICT)
CREATE TABLE reservas (
    id_reserva INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente INTEGER NOT NULL,
    id_viaje INTEGER NOT NULL,
    fecha_reserva DATE NOT NULL DEFAULT CURRENT_DATE,
    num_viajeros INTEGER NOT NULL DEFAULT 1,
    importe_total NUMERIC(10,2) NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'pendiente',
    CONSTRAINT fk_reserva_cliente
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_reserva_viaje
        FOREIGN KEY (id_viaje) REFERENCES viajes(id_viaje)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_cliente_viaje UNIQUE (id_cliente, id_viaje),
    CONSTRAINT chk_num_viajeros CHECK (num_viajeros > 0),
    CONSTRAINT chk_importe_reserva CHECK (importe_total >= 0),
    CONSTRAINT chk_estado_reserva
        CHECK (estado IN ('pendiente', 'confirmada', 'cancelada'))
);

-- 5. Tabla Pagos
CREATE TABLE pagos (
    id_pago INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_reserva INTEGER NOT NULL,
    fecha_pago DATE NOT NULL DEFAULT CURRENT_DATE,
    importe NUMERIC(10,2) NOT NULL,
    metodo VARCHAR(20) NOT NULL,
    confirmado BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_pago_reserva
        FOREIGN KEY (id_reserva) REFERENCES reservas(id_reserva)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_importe_pago CHECK (importe > 0),
    CONSTRAINT chk_metodo_pago
        CHECK (metodo IN ('tarjeta', 'transferencia', 'efectivo', 'bizum'))
);

-- 6. Tabla Nueva de Itinerarios (Demostración Práctica de la regla ON DELETE CASCADE)
CREATE TABLE bitacora_viajes (
    id_nota INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_viaje INTEGER NOT NULL,
    dia_numero INTEGER NOT NULL,
    actividad_planificada VARCHAR(250) NOT NULL,
    CONSTRAINT fk_bitacora_viaje
        FOREIGN KEY (id_viaje) REFERENCES viajes(id_viaje)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_dia_positivo CHECK (dia_numero > 0)
);

-- INSERCIÓN DE DATOS DE PRUEBA EN EL SISTEMA
INSERT INTO clientes (nombre, apellidos, email, telefono, fecha_alta) VALUES
('Ana', 'Serrano López', 'ana.serrano@example.com', '600111222', '2026-10-03'),
('Bruno', 'Martín Valle', 'bruno.martin@example.com', '600111223', '2026-10-05'),
('Celia', 'Ruiz Mena', 'celia.ruiz@example.com', '600111224', '2026-10-08'),
('Diego', 'Pardo Gil', 'diego.pardo@example.com', '600111225', '2026-10-10'),
('Elena', 'Mora Sáez', 'elena.mora@example.com', '600111226', '2026-10-12'),
('Farid', 'Benali', 'farid.benali@example.com', '600111227', '2026-10-15'),
('Gloria', 'Campos Vico', 'gloria.campos@example.com', '600111228', '2026-10-16'),
('Hugo', 'Vidal Costa', 'hugo.vidal@example.com', '600111229', '2026-10-18');

INSERT INTO destinos (ciudad, pais, continente, descripcion) VALUES
('Lisboa', 'Portugal', 'Europa', 'Ruta urbana, gastronomía y costa atlántica.'),
('Kioto', 'Japón', 'Asia', 'Templos, barrios tradicionales y cultura local.'),
('Marrakech', 'Marruecos', 'África', 'Mercados, medina y excursión al desierto.'),
('Reikiavik', 'Islandia', 'Europa', 'Paisajes volcánicos y auroras boreales.'),
('San José', 'Costa Rica', 'América', 'Naturaleza, volcanes y turismo activo.'),
('Roma', 'Italia', 'Europa', 'Patrimonio histórico y gastronomía italiana.');

INSERT INTO viajes (id_destino, nombre, fecha_salida, fecha_regreso, plazas, precio_base, estado) VALUES
(1, 'Escapada Lisboa y Sintra', '2027-03-12', '2027-03-16', 20, 690.00, 'confirmado'),
(2, 'Japón tradicional: Kioto', '2027-04-05', '2027-04-14', 16, 1890.00, 'planificado'),
(3, 'Marrakech y desierto', '2027-02-18', '2027-02-23', 18, 840.00, 'confirmado'),
(4, 'Islandia: fuego y hielo', '2027-01-20', '2027-01-27', 14, 1550.00, 'confirmado'),
(5, 'Costa Rica natural', '2027-05-07', '2027-05-16', 18, 1725.00, 'planificado'),
(6, 'Roma esencial', '2027-03-21', '2027-03-25', 22, 735.00, 'confirmado'),
(1, 'Costa de Lisboa y Cascais', '2027-06-02', '2027-06-06', 15, 790.00, 'planificado');

INSERT INTO reservas (id_cliente, id_viaje, fecha_reserva, num_viajeros, importe_total, estado) VALUES
(1, 1, '2026-11-01', 2, 1380.00, 'confirmada'),
(2, 1, '2026-11-04', 1, 690.00, 'pendiente'),
(3, 2, '2026-11-08', 2, 3780.00, 'confirmada'),
(4, 3, '2026-11-09', 1, 840.00, 'confirmada'),
(5, 4, '2026-11-12', 2, 3100.00, 'confirmada'),
(6, 5, '2026-11-15', 3, 5175.00, 'pendiente'),
(7, 6, '2026-11-18', 1, 735.00, 'confirmada'),
(8, 7, '2026-11-20', 2, 1580.00, 'cancelada'),
(2, 6, '2026-11-22', 2, 1470.00, 'confirmada'),
(1, 3, '2026-11-25', 1, 840.00, 'pendiente');

INSERT INTO pagos (id_reserva, fecha_pago, importe, metodo, confirmado) VALUES
(1, '2026-11-01', 500.00, 'tarjeta', TRUE),
(1, '2026-12-01', 880.00, 'transferencia', TRUE),
(3, '2026-11-08', 1000.00, 'tarjeta', TRUE),
(3, '2026-12-10', 2780.00, 'transferencia', TRUE),
(4, '2026-11-09', 840.00, 'bizum', TRUE),
(5, '2026-11-12', 1550.00, 'tarjeta', TRUE),
(7, '2026-11-18', 735.00, 'efectivo', TRUE),
(9, '2026-11-22', 700.00, 'tarjeta', TRUE),
(9, '2026-12-15', 770.00, 'transferencia', TRUE),
(10, '2026-11-25', 200.00, 'tarjeta', FALSE);

INSERT INTO bitacora_viajes (id_viaje, dia_numero, actividad_planificada) VALUES
(1, 1, 'Llegada al aeropuerto de Lisboa y check-in en el hotel.'),
(1, 2, 'Tour guiado por el barrio de Alfama y castillo de San Jorge.'),
(3, 1, 'Llegada a Marrakech y cena tradicional en la Plaza Jemaa el Fna.');

-- =============================================================================
-- SECCIÓN 2: LÓGICA TRANSACCIONAL Y OPERACIONES DE CONTROL FINANCIERO
-- =============================================================================

--- Reto 1. Transacción completa de nueva reserva y sus dos pagos parciales
BEGIN;
INSERT INTO reservas (id_cliente, id_viaje, fecha_reserva, num_viajeros, importe_total, estado)
VALUES (1, 3, CURRENT_DATE, 1, 840.00, 'pendiente');

INSERT INTO pagos (id_reserva, fecha_pago, importe, metodo, confirmado)
VALUES ((SELECT MAX(id_reserva) FROM reservas), CURRENT_DATE, 400.00, 'tarjeta', TRUE);

INSERT INTO pagos (id_reserva, fecha_pago, importe, metodo, confirmado)
VALUES ((SELECT MAX(id_reserva) FROM reservas), CURRENT_DATE, 440.00, 'transferencia', TRUE);
COMMIT;


--- Reto 2. Insertar un nuevo destino y programar su correspondiente viaje operativo
BEGIN;
INSERT INTO destinos (ciudad, pais, continente, descripcion)
VALUES ('Atenas', 'Grecia', 'Europa', 'Historia antigua, mitología clásica y puertos costeros del mar Egeo.');

INSERT INTO viajes (id_destino, nombre, fecha_salida, fecha_regreso, plazas, precio_base, estado)
VALUES (
    (SELECT id_destino FROM destinos WHERE ciudad = 'Atenas' AND pais = 'Grecia'),
    'Grecia Clásica', '2027-07-15', '2027-07-25', 20, 1200.00, 'planificado'
);
COMMIT;


--- Reto 3. Cambiar a cancelado un viaje planificado y todas sus reservas ligadas
BEGIN;
UPDATE viajes SET estado = 'cancelado' WHERE id_viaje = 2 AND estado = 'planificado';
UPDATE reservas SET estado = 'cancelada' WHERE id_viaje = 2;
COMMIT;


--- Reto 4. Eliminar un cliente de prueba controlando que no tenga reservas históricas
DELETE FROM clientes WHERE id_cliente = 8 AND id_cliente NOT IN (SELECT id_cliente FROM reservas);


--- Reto 5. Incrementar un 3 % el precio de los viajes con pocas plazas disponibles (< 10)
UPDATE viajes SET precio_base = ROUND(precio_base * 1.03, 2) WHERE plazas < 10;


--- Reto 6. Registrar un abono económico directo y marcado como confirmado para la reserva 2
INSERT INTO pagos (id_reserva, fecha_pago, importe, metodo, confirmado)
VALUES (2, CURRENT_DATE, 300.00, 'tarjeta', TRUE);

-- =============================================================================
-- SECCIÓN 3: INTELIGENCIA DE NEGOCIO (BI), TUNING DE RENDIMIENTO Y PURGADO EN CASCADA
-- =============================================================================

-- -----------------------------------------------------------------------------
-- SUB-BLOQUE A: REPORTES DE SELECCIÓN COMERCIALES
-- -----------------------------------------------------------------------------

--- Reto 7. Mostrar cada reserva con la suma de pagos confirmados y el saldo pendiente.
SELECT 
    r.id_reserva,
    c.nombre || ' ' || c.apellidos AS cliente,
    r.importe_total AS total_reserva,
    COALESCE(SUM(p.importe), 0) AS total_pagado,
    (r.importe_total - COALESCE(SUM(p.importe), 0)) AS importe_pendiente
FROM reservas r
JOIN clientes c ON c.id_cliente = r.id_cliente
LEFT JOIN pagos p ON r.id_reserva = p.id_reserva AND p.confirmado = TRUE
GROUP BY r.id_reserva, c.nombre, c.apellidos, r.importe_total
ORDER BY r.id_reserva;


--- Reto 8. Mostrar el destino que ha generado la mayor cantidad de ingresos reales.
SELECT 
    d.ciudad, 
    d.pais, 
    SUM(p.importe) AS ingresos_totales
FROM destinos d
JOIN viajes v ON d.id_destino = v.id_destino
JOIN reservas r ON v.id_viaje = r.id_viaje
JOIN pagos p ON r.id_reserva = p.id_reserva
WHERE p.confirmado = TRUE
GROUP BY d.id_destino, d.ciudad, d.pais
ORDER BY ingresos_totales DESC
LIMIT 1;


--- Reto 9. Obtener el dinero total acumulado por la agencia agrupado por estado de reserva.
SELECT 
    estado, 
    COUNT(id_reserva) AS total_reservas,
    SUM(importe_total) AS dinero_total
FROM reservas
GROUP BY estado;


--- Reto 10. Listar los viajes del catálogo que aún no registran ninguna reserva activa.
SELECT id_viaje, nombre, precio_base
FROM viajes
WHERE id_viaje NOT IN (
    SELECT id_viaje 
    FROM reservas 
    WHERE estado <> 'cancelada'
);


--- Reto 11. Mostrar las reservas confirmadas del sistema creadas en noviembre de 2026.
SELECT id_reserva, fecha_reserva, importe_total, estado
FROM reservas
WHERE estado = 'confirmada'
  AND fecha_reserva BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY fecha_reserva;


--- Reto 12. Listar los clientes de la agencia cuyo apellido empiece por la letra M.
SELECT nombre, apellidos, email
FROM clientes
WHERE apellidos ILIKE 'M%'
ORDER BY apellidos;


--- Reto 13. Mostrar el viaje más costoso y el más económico del catálogo unificados.
(SELECT nombre, precio_base, 'MÁS CARO' AS clasificacion 
 FROM viajes 
 ORDER BY precio_base DESC 
 LIMIT 1)
UNION ALL
(SELECT nombre, precio_base, 'MÁS BARATO' AS clasificacion 
 FROM viajes 
 ORDER BY precio_base ASC 
 LIMIT 1);


-- -----------------------------------------------------------------------------
-- SUB-BLOQUE B: DIAGNÓSTICO Y OPTIMIZACIÓN DE CONSULTAS (ÍNDICES)
-- -----------------------------------------------------------------------------

--- Caso 1. El reto original de la guía práctica (Índice Compuesto Estándar)
EXPLAIN SELECT * FROM reservas WHERE id_viaje = 1 AND estado = 'confirmada';
CREATE INDEX idx_reservas_viaje_estado ON reservas (id_viaje, estado);
EXPLAIN SELECT * FROM reservas WHERE id_viaje = 1 AND estado = 'confirmada';

--- Caso 2. Auditoría de Morosidad (Uso de un "Índice Parcial" para ahorrar almacenamiento)
EXPLAIN SELECT id_pago, id_reserva, importe FROM pagos WHERE confirmado = FALSE;
CREATE INDEX idx_pagos_no_confirmados ON pagos (id_reserva) WHERE confirmado = FALSE;
EXPLAIN SELECT id_pago, id_reserva, importe FROM pagos WHERE confirmado = FALSE;

--- Caso 3. Rangos de tiempo (Optimización de búsquedas por fechas de salida)
EXPLAIN SELECT id_viaje, nombre, precio_base FROM viajes WHERE fecha_salida BETWEEN '2027-03-01' AND '2027-06-30';
CREATE INDEX idx_viajes_fecha_salida ON viajes (fecha_salida);
EXPLAIN SELECT id_viaje, nombre, precio_base FROM viajes WHERE fecha_salida BETWEEN '2027-03-01' AND '2027-06-30';


-- -----------------------------------------------------------------------------
-- SUB-BLOQUE C: PRUEBA EMPÍRICA DE ELIMINACIÓN EN CASCADA (ON DELETE CASCADE)
-- -----------------------------------------------------------------------------
-- Comprobamos las notas existentes asociadas al viaje ID 1 en nuestra bitácora
SELECT * FROM bitacora_viajes WHERE id_viaje = 1;

-- Quitamos temporalmente reservas y pagos vinculados al viaje 1 (exigido por sus reglas RESTRICT)
DELETE FROM pagos WHERE id_reserva IN (SELECT id_reserva FROM reservas WHERE id_viaje = 1);
DELETE FROM reservas WHERE id_viaje = 1;

-- Borramos el viaje padre número 1
DELETE FROM viajes WHERE id_viaje = 1;

-- VERIFICACIÓN FIN DE SCRIPT: Las notas en 'bitacora_viajes' se purgaron solas de forma automática
SELECT * FROM bitacora_viajes WHERE id_viaje = 1;




