# Arquitectura MVC

Aplicación monolítica local. Navegador -> rutas Express -> middleware -> controlador -> servicio -> modelo SQL -> SQLite; controlador renderiza EJS. Modelo no depende de vistas. Controladores finos, servicios transaccionales, modelos con SQL parametrizado.

```text
app.js
src/config/             db.js, session.js
src/routes/             auth, dashboard, productos, clientes, ventas, creditos, cobranzas, reportes, admin, portal
src/middlewares/        auth, roles, scope, csrf, errores
src/controllers/       un controlador por módulo
src/models/            consultas SQL agrupadas por entidad
src/services/          venta, credito, cobranza, mora, reporte, auditoria
src/utils/             dinero, fechas, validacion
src/views/             layouts, partials, módulos, portal
public/                css, js, img, vendor (sin SQLite)
database/              schema.sql, views.sql, seed.sql, migraciones
scripts/               init-db, crear-usuarios-demo, respaldo
tests/                 unitarias e integración
docs/                  planificación y diagramas
```

Usar `better-sqlite3`, `PRAGMA foreign_keys=ON`, WAL en disco local, busy_timeout y transacciones IMMEDIATE. No compartir el archivo SQLite por red; todas las sucursales acceden al mismo servidor vía HTTP. Sesiones no contienen información financiera; cliente/sucursal/rol se revalidan con DB. Esquema 19 tablas de negocio; sesiones persistentes pueden usar almacenamiento independiente si se implementa. Respaldo mediante API backup de SQLite, no copia del archivo activo sin considerar WAL.

```mermaid
erDiagram
    SUCURSALES o|--o{ USUARIOS : asigna
    SUCURSALES ||--o{ VENTAS : origina
    SUCURSALES ||--o{ PAGOS : recibe
    CLIENTES o|--o| USUARIOS : accede
    SEGMENTOS_CLIENTES ||--o{ CLIENTES : agrupa
    CATEGORIAS o|--o{ CATEGORIAS : contiene
    CATEGORIAS ||--o{ PRODUCTOS : clasifica
    MARCAS ||--o{ PRODUCTOS : identifica
    CLIENTES ||--o| LINEAS_CREDITO : posee
    POLITICAS_CREDITO ||--o{ LINEAS_CREDITO : regula
    CLIENTES o|--o{ VENTAS : compra
    USUARIOS ||--o{ VENTAS : registra
    VENTAS ||--|{ DETALLE_VENTAS : contiene
    PRODUCTOS ||--o{ DETALLE_VENTAS : integra
    VENTAS ||--o| CREDITOS : origina
    LINEAS_CREDITO ||--o{ CREDITOS : financia
    PLANES_PAGO o|--o{ CREDITOS : configura
    CREDITOS ||--|{ CUOTAS : divide
    CUOTAS ||--o| PENALIZACIONES : genera
    CLIENTES ||--o{ PAGOS : realiza
    USUARIOS ||--o{ PAGOS : registra
    PAGOS ||--|{ APLICACIONES_PAGO : distribuye
    CUOTAS ||--o{ APLICACIONES_PAGO : recibe
    USUARIOS o|--o{ BITACORA : genera
    CONFIGURACION {
      text clave PK
      text valor
    }
```

Las vistas SQL son de saldos actuales y flujos; las consultas de antigüedad reciben fecha local explícita. El servicio debe garantizar invariantes entre filas (totales de detalles, cuotas y aplicaciones, límite de crédito, saldos máximos, jerarquía acíclica de categorías), no cubiertas completamente por CHECK de una fila. Limitar categorías a tres niveles en UI y servicio. Auditoría dentro de la misma transacción.
