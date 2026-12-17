# AGENTS.md — DISMACC

## Objetivo
Construir un prototipo académico web operativo en cuatro días, centrado en ventas, créditos, cobranzas y reportes. DISMACC es un caso académico inspirado en tiendas de electrodomésticos; no afirmar que sus políticas sean las de una empresa real.

## Stack obligatorio
Node.js LTS, Express, EJS, Bootstrap 5, JavaScript nativo, SQLite (better-sqlite3), Chart.js, Lucide, express-session, bcrypt, Node Test Runner. ExcelJS para exportación si se alcanza P2. Mantener recursos visuales locales. No React, API separada, Docker, ORM, PostgreSQL, inventario, SIAT, pagos en línea ni microservicios. No añadir dependencias sin justificación.

## Fuentes de verdad
Leer `docs/REQUERIMIENTOS.md`, `docs/REGLAS_NEGOCIO.md`, `docs/ARQUITECTURA.md`, `docs/INTERFACES.md`, `docs/PLAN_DESARROLLO.md`, `database/schema.sql` y `database/views.sql` antes de modificar código. El esquema es una base inicial revisable por migraciones documentadas; no borrar datos. No inventar requisitos. Si hay conflicto, conservar seguridad e integridad, registrar la decisión en docs y probarla.

## Arquitectura y seguridad
Rutas -> middleware -> controladores -> servicios -> modelos -> SQLite. Vistas EJS sin consultas SQL. Servicios son responsables de transacciones y reglas monetarias. Consultas parametrizadas, validación servidor, escape EJS, CSRF para escrituras, sesiones con cookies HttpOnly/SameSite, regenerar sesión al autenticar; secreto por entorno. No exponer archivos SQLite, respaldos o hashes. No guardar contraseñas en repositorio. Crear cuentas demo por script con contraseña de entorno. En producción usar sesión persistente y HTTPS; el prototipo es local. Autorización por rol y por recurso: vendedor limitado a sus operaciones en historiales; puede consultar cuenta consolidada para cobrar. Cliente solo sus datos, obtenidos de sesión, nunca de un ID confiado del navegador. Admin selecciona sucursal activa al operar. Vendedor usa la de su perfil, verificada en servidor. Usuarios o clientes inactivos no acceden.

## Integridad comercial
Dinero en centavos enteros seguros, tasas en puntos básicos, no floats para cálculos monetarios. Validar importes máximos seguros y operaciones intermedias. Fechas comerciales America/La_Paz; timestamps ISO con offset -04:00, vencimientos YYYY-MM-DD. Habilitar FK y busy_timeout en cada conexión; usar WAL local y transacciones IMMEDIATE para mutaciones financieras. Recalcular límite y saldos dentro de la transacción, nunca confiar en la vista previa del navegador. No duplicar pagos ni penalizaciones; confirmar una sola vez por envío (token de idempotencia o número único persistido). No DELETE de operaciones confirmadas. No UPDATE de datos financieros confirmados salvo anulación/exoneración autorizada. No anular parcialmente un pago. Los saldos actuales salen de las vistas; estados temporales se calculan con fecha local explícita. No usar UTC de SQLite como fecha comercial. No inventar movimientos de caja ni facturas.

## Trabajo con IA
Implementar por etapas de PLAN_DESARROLLO.md. Ejecutar pruebas y documentar resultados antes de avanzar. No declarar implementado lo que no funciona. No alterar requisitos para hacer pasar pruebas. Mantener commits pequeños, README con instalación, .env.example sin secretos y datos demo ficticios. Priorizar el flujo integral sobre cantidad de pantallas. Al terminar informar archivos, pruebas ejecutadas, pendientes y limitaciones.
