# 🗺️ NomadVoyage DB Core (PostgreSQL Infrastructure)

Este repositorio contiene la arquitectura de datos central y el motor transaccional de **NomadVoyage**, una plataforma empresarial para la gestión de viajes grupales y auditoría financiera.

Este proyecto demuestra mis competencias profesionales como **DBA Junior** en el diseño, optimización, seguridad y mantenimiento de bases de datos relacionales en entornos de producción.

## 🛠️ Tecnologías y Competencias de Administración (DBA)

*   **Motor de Base de Datos:** PostgreSQL 14+ / pgAdmin 4.
*   **Optimización de Rendimiento (Tuning):** Análisis de planes de ejecución (`EXPLAIN`) y transición de `Seq Scan` a `Index Scan`.
*   **Estrategias de Indexación:** Índices compuestos e índices parciales condicionales para el ahorro de almacenamiento en disco.
*   **Integridad y Seguridad de Datos:** Aplicación de restricciones (`CHECK`, `UNIQUE`), control estricto de integridad referencial (`RESTRICT` vs `CASCADE`) y mitigación de errores operacionales con valores `NULL` mediante `COALESCE`.
*   **Gestión Transaccional:** Control de concurrencia y atomicidad mediante bloques `BEGIN` y `COMMIT`.

## 📂 Estructura del Proyecto

El script SQL está unificado y estructurado siguiendo el orden lógico de un despliegue real en producción:

1.  **SECCIÓN 1: Arquitectura de Datos e Integridad Referencial (DDL/DML)**
    *   Creación del esquema relacional y carga de datos iniciales.
    *   Configuración de borrado automático con `ON DELETE CASCADE` en tablas operativas secundarias (`bitacora_viajes`).
2.  **SECCIÓN 2: Lógica Transaccional y Operaciones de Control Financiero**
    *   Scripts para inserciones simultáneas seguras utilizando subconsultas dinámicas en memoria (`MAX`).
    *   Procesos de actualización masiva y lógica de negocio.
3.  **SECCIÓN 3: Inteligencia de Negocio (BI) y Tuning de Rendimiento**
    *   Consultas y reportes gerenciales con uniones complejas (`LEFT JOIN`) para el cálculo de saldos pendientes y balances contables.
    *   Casos reales de diagnóstico y aceleración de consultas mediante índices.

## 📈 Casos de Éxito de Optimización Incluidos

*   **Reducción de Coste en Reportes Web:** Creación de un índice compuesto en la tabla `reservas` para búsquedas frecuentes de usuarios.
*   **Eficiencia de Almacenamiento:** Implementación de un **índice parcial** enfocado exclusivamente en clientes deudores, evitando indexar registros innecesarios y ahorrando espacio en el servidor.
*   **Prevención de Errores de Negocio:** Uso estricto de control de nulos para evitar fallos matemáticos en los balances financieros de la agencia.
