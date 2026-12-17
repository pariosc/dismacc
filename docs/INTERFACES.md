# Interfaces y rutas

Estilo claro, azul oscuro/turquesa, Bootstrap, tipografía local o sistema, Lucide. Sidebar plegable interno, portal responsive independiente en apariencia, misma aplicación y sesión. Mensajes de error claros, formularios con confirmación, tablas filtrables y comprobantes de impresión. No copiar identidad real de DISMAC.

| Ruta GET | Vista | Roles |
|---|---|---|
| /login | Inicio de sesión | Público |
| /dashboard | KPIs comerciales o propios | A,V |
| /productos | Productos, categorías, marcas | A,V (V solo lectura) |
| /clientes | Directorio | A,V |
| /clientes/:id | Ficha, línea, compras, cuotas, pagos, cargos, estado de cuenta | A,V |
| /ventas | Historial | A,V (V propio) |
| /ventas/nueva | POS, selección sucursal A, cliente, contado/crédito, preview cuotas | A,V |
| /ventas/:id | Detalle y comprobante | A,V (propio o acceso desde cuenta de cliente para atención) |
| /creditos | Cartera, cuotas y vencimientos, penalizaciones | A,V |
| /cobranzas | Historial | A,V (V propio) |
| /cobranzas/nueva | Cliente, deuda global, preview de aplicaciones, método | A,V |
| /cobranzas/:id | Comprobante y distribución | A,V (propio o acceso desde cuenta de cliente para atención) |
| /reportes | Ventas, cartera y cobros; filtros y exportación | A |
| /administracion | Usuarios, sucursales, políticas, planes, segmentos, configuración, bitácora, respaldo | A |
| /mi-cuenta | Resumen propio, crédito disponible, próximo vencimiento | C |
| /mi-cuenta/compras | Compras propias | C |
| /mi-cuenta/creditos | Créditos, cuotas, penalizaciones propias | C |
| /mi-cuenta/pagos | Pagos propios | C |
| /mi-cuenta/estado-cuenta | Estado de cuenta imprimible | C |
| /mi-cuenta/perfil | Perfil de consulta | C |

Usar POST para crear, editar, inactivar, anular, exonerar y confirmar; CSRF y autorización de servidor. No duplicar lógica financiera en portal. En historiales generales aplicar scope vendedor; detalles de otros vendedores solo como parte de atención de cliente identificado, no navegación general. No mostrar hashes, bitácora ni datos de terceros al cliente.

## Dashboard/reportes
Tarjetas: ventas, cobros, capital pendiente, vencido; diferenciar ingresos reales. Gráficos P1: ventas por fecha/modalidad/sucursal, cartera vigente/vencida, antigüedad, proyección, cobros por fecha/sucursal. P2: marcas, categorías y subcategorías, vendedor, segmento, Pareto deuda, uso de líneas, cumplimiento puntual, penalizaciones, métodos de pago. Los filtros de sucursal para cartera corresponden a origen; para cobros, recepción. Mostrar fecha de corte actual de cartera.
