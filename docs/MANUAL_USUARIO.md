# Manual de demostración — DISMACC v1.1

## Instalación
Siga README.md. Para la exposición se recomienda una base nueva y `npm run demo`: genera exclusivamente datos ficticios (14 ventas, dos créditos, tres cobranzas, ventas de seis meses, atraso y un cargo de ejemplo). El generador rechaza una base con ventas, pagos o líneas de crédito. No lo use en una base real.

## Roles
| Función | Administrador | Vendedor | Cliente |
|---|---|---|---|
| Panel | Global | Operaciones propias | No |
| Catálogo y clientes | Gestión | Consulta de productos y gestión de clientes sin inactivarlos | No |
| Venta/cobranza | Cualquier sucursal activa | Sucursal asignada | No |
| Cuenta corriente | Consolidada | Consolidada para atención | Propia |
| Configurar políticas, planes y línea | Sí | No | No |
| Anular/exonerar, reportes, usuarios, respaldo | Sí | No | No |

## Recorrido de exposición (8–12 minutos)
1. Iniciar sesión como admin. Mostrar indicadores y gráficos del panel. Cambiar sucursal y comparar reportes.
2. Productos: explicar categoría/subcategoría (hasta tres niveles), marcas y precios. El catálogo no implica control de inventario.
3. Clientes: abrir Cliente Demo A; revisar límite, saldo, cuotas, compras y movimientos. La deuda se consolida entre sucursales.
4. Ventas → Nueva venta: elegir refrigerador de Bs 3.000, contado o crédito; para crédito ingresar Bs 600 de inicial y cuatro cuotas mensuales. Seleccionar fecha futura y sucursal; revisar antes de confirmar.
5. Cobranzas → Nueva cobranza: elegir cliente y un importe que no exceda su deuda; seleccionar sucursal distinta, método y aplicación automática o manual. Revisar distribución y confirmar. La cuenta se actualiza.
6. Abrir Comercial Demo B: mostrar cuota vencida, bloqueo por mora y cargo ficticio de Bs 20. La mora no impide cobrar o vender al contado. El administrador puede exonerar saldo de cargo con motivo.
7. Reportes: filtrar ventas/cobranzas por fechas y sucursal, desplegar datos bajo gráficos, exportar Excel e imprimir. La cartera es actual, no histórica a la fecha final del filtro.
8. Cerrar sesión y entrar como cliente: solo estado de cuenta propia. Entrar como vendedor: operaciones propias, sucursal fija y sin configuración gerencial.
9. Como admin, abrir bitácora y explicar anulaciones con motivo. Mostrar descarga de respaldo.

## Ejemplo numérico limpio (sin ejecutar demo)
Línea Bs 10.000; venta Bs 3.000; inicial Bs 600; capital Bs 2.400 dividido en cuatro cuotas de Bs 600. Tras abono Bs 850, primera cuota pagada, segunda con Bs 350 pendientes, tercera y cuarta con Bs 600; saldo Bs 1.550. Disponible Bs 8.450. Anular el abono restaura Bs 2.400 de capital.

## Capturas
Las capturas incluidas fueron realizadas sobre datos ficticios con el servidor local, no son diseños de referencia.
