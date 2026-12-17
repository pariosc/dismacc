# Plan de cuatro días

Metodología cascada académica: planificación y diseño previos; programación por dependencias, luego validación y entrega. Las pruebas unitarias se ejecutan durante programación para detectar errores. No prometer completar todas las mejoras si el núcleo falla.

| Día | Entregable | Criterio |
|---|---|---|
| 1 | Esqueleto MVC, DB, seeds, auth, roles, sucursales, catálogo, clientes | Acceso correcto, CRUD, vendedor asignado, FK activas |
| 2 | Líneas, venta contado/crédito, cronogramas y comprobante | Total exacto, límite, 1/3/6 cuotas, políticas copiadas |
| 3 | Cobranzas, cuenta corriente, mora, reportes esenciales | Pago multisucursal, múltiples cuotas, abonos, vencimientos, saldos e ingresos correctos |
| 4 | Penalizaciones y anulaciones P2, portal cliente, pruebas, documentación y entrega | Aislamiento entre clientes, reporte por sucursal, pruebas de flujos; dejar explícitas las funciones no terminadas |

P1 antes de P2; P2 priorizar penalizaciones pactadas, anulaciones y portal antes de exportaciones y gráficos secundarios. P3 imágenes/estética opcionales. Si P2 no está terminada, no mostrar botones falsamente funcionales ni habilitar cargos sin pruebas. Datos ficticios y dos sucursales. Sin despliegue público.

## Pruebas de aceptación
1. Venta contado 1000 sin crédito; ingreso 1000.
2. Venta crédito 3000, inicial 600, cuatro cuotas 600; deuda 2400, ingreso 600.
3. 1000/3 = 333.33,333.33,333.34; mensual 31 enero -> fin febrero -> 31 marzo.
4. Superar límite o línea suspendida/bloqueada: rechazo sin filas parciales.
5. Compra A y pago B: deuda global se reduce, venta en A y cobranza en B.
6. Pago 850 a dos cuotas 600: 600 y 250; resta 1550.
7. Pago anticipado y pago entre dos créditos del mismo cliente.
8. Rechazar pago excedente, cuota ajena, duplicado, datos falsificados.
9. Gracia: sin cargo hasta día posterior; cargo único, no duplicado; porcentaje sobre saldo histórico; reinicio tras días apagado.
10. Pago de penalización no libera crédito; exoneración no es ingreso.
11. Anular pago y restaurar saldo; anular venta con pago activo debe fallar.
12. Dos ventas concurrentes que excedan límite juntas: solo una se confirma.
13. Vendedor no puede cambiar límite, precios, sucursal operativa ni reportes; cliente A no puede ver B aun cambiando URL, ni realizar POST financiero.
14. Reportes concilian con ventas, iniciales, pagos, capital y penalizaciones sin duplicados; división cero N/A.
15. Cambiar política/plan no altera crédito anterior. Respaldo restaurable, FK check sin errores.

## Entrega
Código, instrucciones de instalación, `.env.example`, script inicialización, datos ficticios, credenciales demo generadas, resultados de pruebas, capturas y manual breve. Documentar pendientes y decisiones. Actualizar posteriormente el documento académico (antes seis semanas, dos roles, inventario y tecnologías distintas), sin afirmar pruebas o validación empresarial inexistentes.
