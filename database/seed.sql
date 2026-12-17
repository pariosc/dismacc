PRAGMA foreign_keys=ON;
BEGIN;
INSERT INTO sucursales(id,codigo,nombre,ciudad) VALUES (1,'LP','Sucursal La Paz','La Paz'),(2,'EA','Sucursal El Alto','El Alto');
INSERT INTO segmentos_clientes(id,nombre) VALUES (1,'Consumidor final'),(2,'Minorista'),(3,'Mayorista'),(4,'Institucional');
INSERT INTO categorias(id,parent_id,nombre) VALUES (1,NULL,'Electrodomésticos'),(2,1,'Refrigeración'),(3,2,'Refrigeradores'),(4,1,'Lavado'),(5,NULL,'Tecnología'),(6,5,'Televisores');
INSERT INTO marcas(id,nombre) VALUES (1,'Samsung'),(2,'LG'),(3,'Genérica');
INSERT INTO productos(id,categoria_id,marca_id,codigo,nombre,precio,creado_en) VALUES (1,3,1,'REF-001','Refrigerador demo',300000,'2026-12-16T10:00:00-04:00'),(2,4,2,'LAV-001','Lavadora demo',240000,'2026-12-16T10:00:00-04:00'),(3,6,2,'TV-001','Televisor demo',180000,'2026-12-16T10:00:00-04:00');
INSERT INTO clientes(id,segmento_id,tipo,nombre,creado_en) VALUES (1,1,'persona','Cliente Demo A','2026-12-16T10:00:00-04:00'),(2,2,'empresa','Comercial Demo B','2026-12-16T10:00:00-04:00');
INSERT INTO politicas_credito(id,nombre,dias_gracia,tipo_penalizacion,valor_penalizacion,bloqueo_mora) VALUES (1,'Estándar sin cargos',5,'ninguna',0,1);
INSERT INTO planes_pago(id,nombre,numero_cuotas,frecuencia,dias_primer_vencimiento) VALUES (1,'15 días',1,'unica',15),(2,'30 días',1,'unica',30),(3,'Trimestral',3,'mensual',30),(4,'Semestral',6,'mensual',30),(5,'Anual',12,'mensual',30),(6,'Semanal',8,'semanal',7),(7,'Quincenal',6,'quincenal',15);
INSERT INTO configuracion VALUES ('nombre_comercial','DISMACC'),('moneda','BOB'),('zona_horaria','America/La_Paz');
COMMIT;
-- Usuarios y líneas demo: crear por script Node con bcrypt y contraseña de entorno.
