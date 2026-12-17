# Validación de DISMACC v1.1
Entorno: Node.js, dependencias instaladas mediante npm, SQLite real con better-sqlite3, Express y EJS. Pruebas ejecutadas el 17/12/2026 con base de prueba independiente.

| Grupo | Validación |
|---|---|
| Cuotas | División exacta de centavos y fin de mes. |
| Venta / límite | Financiamiento, límite insuficiente, venta contado, anulaciones y su integridad. |
| Cobranza | Pago cruzado, sobrepago rechazado, aplicación manual y aislamiento entre clientes. |
| Mora | Cargo único, condiciones congeladas al confirmar, bloqueo, exoneración, anulación. |
| Validaciones | Importes, identificadores y jerarquía de categorías. |
| HTTP real | 14 rutas de administrador, sesiones, CSRF, roles, vendedor limitado por sucursal, cliente limitado a su cuenta. |
| Confirmación | Rechazo sin vista previa, datos manipulados no alteran el borrador y duplicados devuelven comprobante original. |
| Exportaciones | Excel abierto programáticamente con ExcelJS; respaldo con cabecera SQLite válida. |
| Navegador | Chromium: panel, gráficos, venta, estado de cuenta y vista móvil. |

El informe no certifica todos los requisitos académicos ni seguridad de producción. Se requiere prueba de la instalación en el equipo del estudiante y validación manual del flujo planteado para defensa.

Comando de regresión: `npm test` (8 pruebas). La suite crea bases temporales/en memoria, no usa registros del usuario.
