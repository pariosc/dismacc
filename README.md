# DISMACC v1.1 — prototipo académico
Sistema web MVC para ventas, créditos, cuotas, cobranzas y reportes multisucursal. Catálogo sin inventario. Portal de clientes de consulta. Moneda BOB.

## Instalación y actualización (Node.js >=22)
Si usa la versión anterior, detenga el servidor, respalde `database/dismacc.sqlite` (con el servidor cerrado) y conserve `.env`. Descomprima esta versión en otra carpeta y copie su `.env` y su base al nuevo `database/` si desea continuar con los registros anteriores. No copie `node_modules`. No se han cambiado las 19 tablas del esquema anterior.

```
npm ci
cp .env.example .env # solo para una instalación nueva; no sobreescriba su .env existente
```
Configure `SESSION_SECRET` (mínimo 32 caracteres aleatorios) y `DEMO_PASSWORD` (mínimo 8 caracteres, máximo 72 bytes). Genere secreto con `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`.
```
npm run setup
npm test
npm start
```
Abra http://localhost:3000. Usuarios iniciales: admin, vendedor, cliente; contraseña DEMO_PASSWORD. El setup no restablece cuentas existentes. El servidor escucha solo en localhost.

Opcional: `npm run demo` con el servidor detenido para crear 14 ventas, dos créditos, tres cobranzas, mora y un cargo ficticio sobre una base de demostración sin ventas, pagos ni líneas. No use este comando con datos reales. Alternativa: ingrese como admin, abra Clientes → Cuenta → Configurar línea de crédito; registre una venta y luego una cobranza. La cuenta demo cliente está asociada al Cliente Demo A.

## Recorrido de demostración (base limpia, sin ejecutar demo)
1. Admin: habilite línea de crédito de Bs 10.000 y máximo 12 cuotas para el cliente demo A.
2. Ventas → Nueva venta. Seleccione refrigerador de Bs 3.000, crédito, inicial Bs 600, cuatro cuotas mensuales (personalizado) y sucursal La Paz. Revise y confirme.
3. Cuenta del cliente: cuatro cuotas de Bs 600, capital pendiente Bs 2.400 y disponible Bs 7.600.
4. Cobranza en El Alto de Bs 850: la primera cuota queda pagada y la segunda con Bs 350 pendientes. Deuda Bs 1.550 y crédito disponible Bs 8.450.
5. Reportes: compare ventas y cobranzas por sucursal, vea cartera e ingresos efectivos; exporte Excel.
6. Cliente: entre como cliente y consulte únicamente su cuenta. Vendedor: historiales generales limitados a sus operaciones.
7. Admin: anule una cobranza con motivo, observe la restauración de saldos. Imprima comprobantes internos.

## Decisiones y límites
- La cuenta corriente se calcula mediante vistas SQLite; penalizaciones deshabilitadas en política inicial. Las tasas configurables son académicas y requieren validación legal y contractual en uso real.
- Cargos únicos por cuota, sin interés ordinario, sin capitalización, sin cron externo. Anulación completa, sin devolución automatizada de dinero. Exoneración única del saldo pendiente.
- Reportes actuales; el filtro temporal controla flujos, no reconstruye cartera histórica. Catálogo actual utilizado para agrupar ventas por marca/categoría. No hay inventario ni facturación fiscal ni pagos web.
- Incluye respaldo descargable por administrador; restauración manual con servidor detenido. Sesiones en memoria, HTTP local, sin despliegue productivo. Los datos de prueba son ficticios.
- Se incluyen vistas de operación, tablas, gráficos Chart.js y exportación Excel. Algunos detalles complementarios del documento de requisitos (imágenes de catálogo, recuperación de contraseña de autoservicio, ajustes de perfil y reportes secundarios especializados) no están desarrollados. No se ha reescrito el documento académico Word. Se incluyen diagramas editables Mermaid en docs/DIAGRAMAS_UML.md, el modelo relacional en docs/ARQUITECTURA.md y el manual de usuario en docs/MANUAL_USUARIO.md.

## Validación
Se instalaron las dependencias reales y se ejecutaron ocho pruebas de Node, incluyendo la integración HTTP con Express, EJS, roles, confirmaciones, Excel y respaldo SQLite. Se verificó en Chromium el panel con Chart.js, venta y estado de cuenta. Véase docs/ACTA_PRUEBAS.md y docs/capturas/. El proyecto no requiere adaptadores temporales. Los ocho diagramas fueron renderizados en PNG y SVG.
