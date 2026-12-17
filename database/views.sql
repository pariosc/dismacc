PRAGMA foreign_keys=ON;
-- Vistas de saldos actuales. El servicio agrega la fecha comercial local como parametro.
CREATE VIEW vw_saldos_cuotas AS
WITH a AS (SELECT ap.cuota_id, SUM(ap.capital_aplicado) capital_pagado, SUM(ap.penalizacion_aplicada) penalizacion_pagada
 FROM aplicaciones_pago ap JOIN pagos p ON p.id=ap.pago_id AND p.estado='confirmado' GROUP BY ap.cuota_id)
SELECT q.id cuota_id,q.credito_id,q.numero,q.fecha_vencimiento,q.capital,v.id venta_id,v.cliente_id,v.sucursal_id,
 c.dias_gracia,c.bloqueo_mora, COALESCE(a.capital_pagado,0) capital_pagado,
 q.capital-COALESCE(a.capital_pagado,0) capital_pendiente,
 COALESCE(m.importe,0) penalizacion,COALESCE(m.importe_exonerado,0) exonerado,
 COALESCE(a.penalizacion_pagada,0) penalizacion_pagada,
 COALESCE(m.importe,0)-COALESCE(m.importe_exonerado,0)-COALESCE(a.penalizacion_pagada,0) penalizacion_pendiente
FROM cuotas q JOIN creditos c ON c.id=q.credito_id JOIN ventas v ON v.id=c.venta_id AND v.estado='confirmada'
LEFT JOIN a ON a.cuota_id=q.id LEFT JOIN penalizaciones m ON m.cuota_id=q.id;
CREATE VIEW vw_saldos_creditos AS
SELECT credito_id,venta_id,cliente_id,sucursal_id,SUM(capital) capital_original,SUM(capital_pagado) capital_pagado,
 SUM(capital_pendiente) capital_pendiente,SUM(penalizacion_pendiente) penalizacion_pendiente
FROM vw_saldos_cuotas GROUP BY credito_id,venta_id,cliente_id,sucursal_id;
CREATE VIEW vw_lineas_credito AS
SELECT l.id linea_id,l.cliente_id,l.limite,l.estado,COALESCE(SUM(s.capital_pendiente),0) capital_utilizado,
 MAX(0,l.limite-COALESCE(SUM(s.capital_pendiente),0)) disponible,COALESCE(SUM(s.penalizacion_pendiente),0) penalizacion_pendiente
FROM lineas_credito l LEFT JOIN vw_saldos_creditos s ON s.cliente_id=l.cliente_id GROUP BY l.id;
CREATE VIEW vw_ingresos AS
SELECT 'venta' origen,id referencia_id,sucursal_id,usuario_id,fecha_comercial,metodo_pago,pago_inmediato importe FROM ventas WHERE estado='confirmada' AND pago_inmediato>0
UNION ALL SELECT 'cobranza',id,sucursal_id,usuario_id,fecha_comercial,metodo_pago,importe FROM pagos WHERE estado='confirmado';
CREATE VIEW vw_estado_cuenta_movimientos AS
SELECT v.cliente_id, v.fecha_comercial fecha,'credito' tipo,v.numero documento,c.capital_financiado cargo,0 abono,0 exoneracion,c.id referencia_id
FROM creditos c JOIN ventas v ON v.id=c.venta_id AND v.estado='confirmada'
UNION ALL SELECT v.cliente_id,m.fecha_aplicacion,'penalizacion',v.numero,m.importe,0,0,m.id FROM penalizaciones m JOIN cuotas q ON q.id=m.cuota_id JOIN creditos c ON c.id=q.credito_id JOIN ventas v ON v.id=c.venta_id AND v.estado='confirmada'
UNION ALL SELECT p.cliente_id,p.fecha_comercial,'cobranza',p.numero,0,p.importe,0,p.id FROM pagos p WHERE p.estado='confirmado'
UNION ALL SELECT v.cliente_id,substr(m.exonerado_en,1,10),'exoneracion',v.numero,0,0,m.importe_exonerado,m.id FROM penalizaciones m JOIN cuotas q ON q.id=m.cuota_id JOIN creditos c ON c.id=q.credito_id JOIN ventas v ON v.id=c.venta_id AND v.estado='confirmada' WHERE m.importe_exonerado>0;
