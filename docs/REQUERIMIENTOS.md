# Requerimientos — versión consolidada

**Alcance:** tienda de electrodomésticos, tecnología y hogar. Tres roles; catálogo común; sucursales múltiples; cuenta corriente global; línea reutilizable; ventas al contado y crédito; cuotas y cobranzas; mora y reportes. Portal cliente solo consulta. Sin inventario, compras, proveedores, almacenes, contabilidad, facturación SIAT, comercio electrónico, intereses ordinarios, refinanciamiento, evaluación crediticia automatizada ni pagos en línea.

Los códigos RF-01 a RF-70 conservan el sentido de la planificación anterior; RF-71 a RF-80 son ampliaciones. P1 = núcleo; P2 = ampliación prioritaria; P3 = opcional según avance. A = administrador, V = vendedor, C = cliente, S = sistema.

| RF | Función | Actor | Prioridad |
|---|---|---|---|
|01|Iniciar sesión|A,V,C|P1|
|02|Cerrar sesión|A,V,C|P1|
|03|Gestionar usuarios e inactivación|A|P1|
|04|Asignar y verificar roles|A,S|P1|
|05|Cambio de contraseña y restablecimiento administrativo|A,V,C|P2|
|06|Indicadores globales|A|P1|
|07|Gráficos estadísticos|A|P1|
|08|Filtros de periodo y sucursal cuando corresponda|A|P1|
|09|Dashboard de operaciones propias|V|P2|
|10|Gestionar categorías y subcategorías|A|P1|
|11|Gestionar productos|A|P1|
|12|Buscar por código, nombre, marca y categoría|A,V|P1|
|13|Actualizar precios|A|P1|
|14|Registrar clientes persona o empresa y segmento|A,V|P1|
|15|Editar y consultar clientes|A,V|P1|
|16|Buscar cliente por nombre, documento, teléfono|A,V|P1|
|17|Historial de compras del cliente|A,V|P1|
|18|Cuenta corriente consolidada|A,V|P1|
|19|Imprimir estado de cuenta|A,V|P2|
|20|Inactivar cliente conservando deuda e historial|A|P2|
|21|Registrar venta contado|A,V|P1|
|22|Registrar venta a crédito plazo único o cuotas|A,V|P1|
|23|Múltiples productos y cantidades|A,V|P1|
|24|Calcular totales y descuentos de detalle|S|P1|
|25|Registrar método de pago inmediato|A,V|P1|
|26|Pago inicial opcional|A,V|P1|
|27|Consultar historial y detalle autorizado|A,V|P1|
|28|Comprobante interno de venta|A,V|P1|
|29|Anular venta con motivo|A|P2|
|30|Habilitar y suspender líneas|A|P1|
|31|Modificar límite|A|P1|
|32|Configurar máximo de cuotas y frecuencia|A|P1|
|33|Calcular crédito utilizado y disponible|S|P1|
|34|Validar crédito al confirmar|S|P1|
|35|Elegir cuotas, frecuencia, primer vencimiento|A,V|P1|
|36|Generar cronograma|S|P1|
|37|Vista previa de cronograma|A,V|P1|
|38|Consultar créditos|A,V|P1|
|39|Consultar cuotas y estados|A,V|P1|
|40|Próximos vencimientos|S|P1|
|41|Bloqueo según política pactada|S|P1|
|42|Registrar cobranza parcial o total|A,V|P1|
|43|Aplicar pago por vencimiento|S|P1|
|44|Selección manual de cuotas|A,V|P2|
|45|Pago anticipado|A,V|P1|
|46|Calcular saldos de obligaciones|S|P1|
|47|Método, fecha y referencia de cobranza|A,V|P1|
|48|Comprobante interno de cobranza|A,V|P1|
|49|Consultar distribución de pagos|A,V|P1|
|50|Detectar vencimiento y mora|S|P1|
|51|Generar penalización única pactada|S|P2|
|52|Consultar penalizaciones|A,V|P2|
|53|Exonerar saldo de penalización|A|P2|
|54|Anular cobranza completa con motivo|A|P2|
|55|Reporte de ventas por periodo/modalidad|A|P1|
|56|Reporte por producto/categoría/marca|A|P1|
|57|Reporte por cliente/vendedor|A|P2|
|58|Reporte cartera vigente y vencida|A|P1|
|59|Antigüedad de cartera|A|P1|
|60|Cobranzas por periodo|A|P1|
|61|Proyección de cobranza|A|P1|
|62|Reporte penalizaciones|A|P2|
|63|Utilización líneas|A|P2|
|64|Exportar Excel|A|P2|
|65|Imprimir reportes|A|P2|
|66|Configurar datos de DISMACC|A|P2|
|67|Gestionar políticas|A|P1|
|68|Configurar gracia y penalización|A|P2|
|69|Consultar bitácora|A|P2|
|70|Respaldo consistente SQLite|A|P2|
|71|Gestionar sucursales y estados|A|P1|
|72|Asignar vendedor a una sucursal activa|A|P1|
|73|Identificar sucursal de cada venta y cobro; admin selecciona sucursal|A,V,S|P1|
|74|Reportes de ventas y cobranzas por sucursal|A|P1|
|75|Habilitar o suspender cuenta de acceso de cliente|A|P2|
|76|Portal: consultar línea, compras, cuotas, pagos, penalizaciones y estado de cuenta propios|C|P2|
|77|Imprimir estado de cuenta propio y consultar perfil|C|P2|
|78|Gestionar marcas y segmentos|A|P1|
|79|Gestionar y elegir plantillas de planes de pago|A,V|P2|
|80|Imagen opcional de catálogo, validada y local|A|P3|

## No funcionales
RNF-01 MVC; 02 bcrypt; 03 permisos por rol y recurso; 04 operaciones habituales <3 segundos en prueba local con 5 usuarios (objetivo, no medición); 05 navegación uniforme; 06 transacciones; 07 centavos enteros; 08 Chrome/Firefox; 09 Windows/Linux; 10 código modular documentado; 11 trazabilidad; 12 respaldo y restauración comprobables; 13 offline tras instalación; 14 validación cliente y servidor; 15 español/BOB/America-La_Paz; 16 portal responsive; 17 no acceso cruzado a datos de otro cliente; 18 separación de sucursal de origen y de cobranza.
