-- DISMACC: esquema inicial de 19 tablas de negocio. SQLite >= 3.37.
PRAGMA foreign_keys = ON;
BEGIN;
CREATE TABLE sucursales (
 id INTEGER PRIMARY KEY, codigo TEXT NOT NULL UNIQUE COLLATE NOCASE,
 nombre TEXT NOT NULL, ciudad TEXT NOT NULL, direccion TEXT, telefono TEXT,
 activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1))
) STRICT;
CREATE TABLE segmentos_clientes (
 id INTEGER PRIMARY KEY, nombre TEXT NOT NULL UNIQUE COLLATE NOCASE, descripcion TEXT,
 activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1))
) STRICT;
CREATE TABLE clientes (
 id INTEGER PRIMARY KEY, segmento_id INTEGER NOT NULL REFERENCES segmentos_clientes(id),
 tipo TEXT NOT NULL CHECK(tipo IN ('persona','empresa')), nombre TEXT NOT NULL,
 documento TEXT, telefono TEXT, direccion TEXT, correo TEXT, referencia TEXT,
 activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1)), creado_en TEXT NOT NULL
) STRICT;
CREATE UNIQUE INDEX clientes_doc_uq ON clientes(tipo, documento) WHERE documento IS NOT NULL AND documento <> '';
CREATE TABLE usuarios (
 id INTEGER PRIMARY KEY, nombre TEXT NOT NULL, username TEXT NOT NULL UNIQUE COLLATE NOCASE,
 password_hash TEXT NOT NULL, rol TEXT NOT NULL CHECK(rol IN ('administrador','vendedor','cliente')),
 sucursal_id INTEGER REFERENCES sucursales(id), cliente_id INTEGER UNIQUE REFERENCES clientes(id),
 activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1)), creado_en TEXT NOT NULL,
 CHECK((rol='administrador' AND sucursal_id IS NULL AND cliente_id IS NULL) OR
 (rol='vendedor' AND sucursal_id IS NOT NULL AND cliente_id IS NULL) OR
 (rol='cliente' AND cliente_id IS NOT NULL AND sucursal_id IS NULL))
) STRICT;
CREATE TABLE configuracion (clave TEXT PRIMARY KEY, valor TEXT NOT NULL) STRICT;
CREATE TABLE bitacora (
 id INTEGER PRIMARY KEY, usuario_id INTEGER REFERENCES usuarios(id), accion TEXT NOT NULL,
 entidad TEXT NOT NULL, entidad_id INTEGER, datos_anteriores TEXT, datos_nuevos TEXT,
 motivo TEXT, creado_en TEXT NOT NULL
) STRICT;
CREATE TABLE categorias (
 id INTEGER PRIMARY KEY, parent_id INTEGER REFERENCES categorias(id), nombre TEXT NOT NULL COLLATE NOCASE,
 descripcion TEXT, activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1)), CHECK(parent_id IS NULL OR parent_id<>id)
) STRICT;
CREATE UNIQUE INDEX categorias_raiz_uq ON categorias(nombre) WHERE parent_id IS NULL;
CREATE UNIQUE INDEX categorias_hijas_uq ON categorias(parent_id,nombre) WHERE parent_id IS NOT NULL;
CREATE TABLE marcas (
 id INTEGER PRIMARY KEY, nombre TEXT NOT NULL UNIQUE COLLATE NOCASE, descripcion TEXT,
 activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1))
) STRICT;
CREATE TABLE productos (
 id INTEGER PRIMARY KEY, categoria_id INTEGER NOT NULL REFERENCES categorias(id), marca_id INTEGER NOT NULL REFERENCES marcas(id),
 codigo TEXT NOT NULL UNIQUE COLLATE NOCASE, nombre TEXT NOT NULL, modelo TEXT, descripcion TEXT, imagen TEXT,
 precio INTEGER NOT NULL CHECK(precio>0), activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1)), creado_en TEXT NOT NULL
) STRICT;
CREATE TABLE politicas_credito (
 id INTEGER PRIMARY KEY, nombre TEXT NOT NULL UNIQUE COLLATE NOCASE, dias_gracia INTEGER NOT NULL CHECK(dias_gracia BETWEEN 0 AND 365),
 tipo_penalizacion TEXT NOT NULL CHECK(tipo_penalizacion IN ('ninguna','fija','porcentual')),
 valor_penalizacion INTEGER NOT NULL CHECK(valor_penalizacion>=0), bloqueo_mora INTEGER NOT NULL CHECK(bloqueo_mora IN (0,1)),
 activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1)),
 CHECK((tipo_penalizacion='ninguna' AND valor_penalizacion=0) OR (tipo_penalizacion='fija' AND valor_penalizacion>0) OR (tipo_penalizacion='porcentual' AND valor_penalizacion BETWEEN 1 AND 10000))
) STRICT;
CREATE TABLE lineas_credito (
 id INTEGER PRIMARY KEY, cliente_id INTEGER NOT NULL UNIQUE REFERENCES clientes(id), politica_id INTEGER NOT NULL REFERENCES politicas_credito(id),
 limite INTEGER NOT NULL CHECK(limite>0), max_cuotas INTEGER NOT NULL CHECK(max_cuotas BETWEEN 1 AND 12),
 permite_semanal INTEGER NOT NULL CHECK(permite_semanal IN (0,1)), permite_quincenal INTEGER NOT NULL CHECK(permite_quincenal IN (0,1)),
 permite_mensual INTEGER NOT NULL CHECK(permite_mensual IN (0,1)), estado TEXT NOT NULL CHECK(estado IN ('activa','suspendida')),
 autorizado_por INTEGER NOT NULL REFERENCES usuarios(id), creado_en TEXT NOT NULL
) STRICT;
CREATE TABLE planes_pago (
 id INTEGER PRIMARY KEY, nombre TEXT NOT NULL UNIQUE COLLATE NOCASE, numero_cuotas INTEGER NOT NULL CHECK(numero_cuotas BETWEEN 1 AND 12),
 frecuencia TEXT NOT NULL CHECK(frecuencia IN ('unica','semanal','quincenal','mensual')),
 dias_primer_vencimiento INTEGER NOT NULL CHECK(dias_primer_vencimiento>0), activo INTEGER NOT NULL DEFAULT 1 CHECK(activo IN (0,1)),
 CHECK((numero_cuotas=1 AND frecuencia='unica') OR (numero_cuotas>1 AND frecuencia<>'unica'))
) STRICT;
CREATE TABLE ventas (
 id INTEGER PRIMARY KEY, numero TEXT NOT NULL UNIQUE, cliente_id INTEGER REFERENCES clientes(id), usuario_id INTEGER NOT NULL REFERENCES usuarios(id),
 sucursal_id INTEGER NOT NULL REFERENCES sucursales(id), fecha TEXT NOT NULL, fecha_comercial TEXT NOT NULL,
 modalidad TEXT NOT NULL CHECK(modalidad IN ('contado','credito')), subtotal INTEGER NOT NULL CHECK(subtotal>0),
 descuento INTEGER NOT NULL DEFAULT 0 CHECK(descuento>=0), total INTEGER NOT NULL CHECK(total>0 AND total=subtotal-descuento),
 pago_inmediato INTEGER NOT NULL CHECK(pago_inmediato>=0 AND pago_inmediato<=total), metodo_pago TEXT CHECK(metodo_pago IN ('efectivo','qr','transferencia')),
 referencia_pago TEXT, estado TEXT NOT NULL DEFAULT 'confirmada' CHECK(estado IN ('confirmada','anulada')),
 anulado_por INTEGER REFERENCES usuarios(id), anulado_en TEXT, motivo_anulacion TEXT,
 CHECK((modalidad='contado' AND pago_inmediato=total) OR (modalidad='credito' AND cliente_id IS NOT NULL AND pago_inmediato<total)),
 CHECK((pago_inmediato=0 AND metodo_pago IS NULL) OR (pago_inmediato>0 AND metodo_pago IS NOT NULL)),
 CHECK((estado='confirmada' AND anulado_por IS NULL AND anulado_en IS NULL AND motivo_anulacion IS NULL) OR
 (estado='anulada' AND anulado_por IS NOT NULL AND anulado_en IS NOT NULL AND length(trim(coalesce(motivo_anulacion,'')))>0))
) STRICT;
CREATE TABLE detalle_ventas (
 id INTEGER PRIMARY KEY, venta_id INTEGER NOT NULL REFERENCES ventas(id), producto_id INTEGER NOT NULL REFERENCES productos(id),
 cantidad INTEGER NOT NULL CHECK(cantidad>0), precio_unitario INTEGER NOT NULL CHECK(precio_unitario>0),
 descuento INTEGER NOT NULL DEFAULT 0 CHECK(descuento>=0), subtotal INTEGER NOT NULL CHECK(subtotal=cantidad*precio_unitario-descuento AND subtotal>=0)
) STRICT;
CREATE TABLE creditos (
 id INTEGER PRIMARY KEY, venta_id INTEGER NOT NULL UNIQUE REFERENCES ventas(id), linea_credito_id INTEGER NOT NULL REFERENCES lineas_credito(id),
 plan_id INTEGER REFERENCES planes_pago(id), capital_financiado INTEGER NOT NULL CHECK(capital_financiado>0),
 numero_cuotas INTEGER NOT NULL CHECK(numero_cuotas BETWEEN 1 AND 12), frecuencia TEXT NOT NULL CHECK(frecuencia IN ('unica','semanal','quincenal','mensual')),
 primer_vencimiento TEXT NOT NULL, dias_gracia INTEGER NOT NULL CHECK(dias_gracia>=0),
 tipo_penalizacion TEXT NOT NULL CHECK(tipo_penalizacion IN ('ninguna','fija','porcentual')),
 valor_penalizacion INTEGER NOT NULL CHECK(valor_penalizacion>=0), bloqueo_mora INTEGER NOT NULL CHECK(bloqueo_mora IN (0,1)), creado_en TEXT NOT NULL,
 CHECK((numero_cuotas=1 AND frecuencia='unica') OR (numero_cuotas>1 AND frecuencia<>'unica')),
 CHECK((tipo_penalizacion='ninguna' AND valor_penalizacion=0) OR (tipo_penalizacion='fija' AND valor_penalizacion>0) OR (tipo_penalizacion='porcentual' AND valor_penalizacion BETWEEN 1 AND 10000))
) STRICT;
CREATE TABLE cuotas (
 id INTEGER PRIMARY KEY, credito_id INTEGER NOT NULL REFERENCES creditos(id), numero INTEGER NOT NULL CHECK(numero>0),
 fecha_vencimiento TEXT NOT NULL, capital INTEGER NOT NULL CHECK(capital>0), UNIQUE(credito_id,numero)
) STRICT;
CREATE TABLE pagos (
 id INTEGER PRIMARY KEY, numero TEXT NOT NULL UNIQUE, cliente_id INTEGER NOT NULL REFERENCES clientes(id), usuario_id INTEGER NOT NULL REFERENCES usuarios(id),
 sucursal_id INTEGER NOT NULL REFERENCES sucursales(id), fecha TEXT NOT NULL, fecha_comercial TEXT NOT NULL,
 importe INTEGER NOT NULL CHECK(importe>0), metodo_pago TEXT NOT NULL CHECK(metodo_pago IN ('efectivo','qr','transferencia')),
 referencia TEXT, observacion TEXT, estado TEXT NOT NULL DEFAULT 'confirmado' CHECK(estado IN ('confirmado','anulado')),
 anulado_por INTEGER REFERENCES usuarios(id), anulado_en TEXT, motivo_anulacion TEXT,
 CHECK((estado='confirmado' AND anulado_por IS NULL AND anulado_en IS NULL AND motivo_anulacion IS NULL) OR
 (estado='anulado' AND anulado_por IS NOT NULL AND anulado_en IS NOT NULL AND length(trim(coalesce(motivo_anulacion,'')))>0))
) STRICT;
CREATE TABLE penalizaciones (
 id INTEGER PRIMARY KEY, cuota_id INTEGER NOT NULL UNIQUE REFERENCES cuotas(id), fecha_aplicacion TEXT NOT NULL,
 base_calculo INTEGER NOT NULL CHECK(base_calculo>0), importe INTEGER NOT NULL CHECK(importe>0),
 importe_exonerado INTEGER NOT NULL DEFAULT 0 CHECK(importe_exonerado BETWEEN 0 AND importe),
 exonerado_por INTEGER REFERENCES usuarios(id), exonerado_en TEXT, motivo_exoneracion TEXT, creado_en TEXT NOT NULL,
 CHECK((importe_exonerado=0 AND exonerado_por IS NULL AND exonerado_en IS NULL AND motivo_exoneracion IS NULL) OR
 (importe_exonerado>0 AND exonerado_por IS NOT NULL AND exonerado_en IS NOT NULL AND length(trim(coalesce(motivo_exoneracion,'')))>0))
) STRICT;
CREATE TABLE aplicaciones_pago (
 id INTEGER PRIMARY KEY, pago_id INTEGER NOT NULL REFERENCES pagos(id), cuota_id INTEGER NOT NULL REFERENCES cuotas(id),
 capital_aplicado INTEGER NOT NULL DEFAULT 0 CHECK(capital_aplicado>=0), penalizacion_aplicada INTEGER NOT NULL DEFAULT 0 CHECK(penalizacion_aplicada>=0),
 UNIQUE(pago_id,cuota_id), CHECK(capital_aplicado+penalizacion_aplicada>0)
) STRICT;
CREATE INDEX ventas_sucursal_fecha ON ventas(sucursal_id,fecha_comercial);
CREATE INDEX ventas_cliente ON ventas(cliente_id);
CREATE INDEX detalle_producto ON detalle_ventas(producto_id);
CREATE INDEX pagos_cliente ON pagos(cliente_id,fecha_comercial);
CREATE INDEX pagos_sucursal_fecha ON pagos(sucursal_id,fecha_comercial);
CREATE INDEX cuotas_vencimiento ON cuotas(fecha_vencimiento);
CREATE INDEX aplicaciones_cuota ON aplicaciones_pago(cuota_id);
CREATE INDEX creditos_linea ON creditos(linea_credito_id);
CREATE INDEX productos_categoria ON productos(categoria_id);
CREATE INDEX productos_marca ON productos(marca_id);
-- Defensa adicional: impide aplicar un pago a una cuota de otro cliente o a una venta anulada.
CREATE TRIGGER aplicaciones_cliente_guard BEFORE INSERT ON aplicaciones_pago BEGIN
 SELECT CASE WHEN NOT EXISTS (
 SELECT 1 FROM pagos p JOIN cuotas q ON q.id=NEW.cuota_id JOIN creditos c ON c.id=q.credito_id JOIN ventas v ON v.id=c.venta_id
 WHERE p.id=NEW.pago_id AND p.cliente_id=v.cliente_id AND p.estado='confirmado' AND v.estado='confirmada'
 ) THEN RAISE(ABORT,'Pago y cuota incompatibles') END;
 SELECT CASE WHEN NEW.penalizacion_aplicada>0 AND NOT EXISTS (SELECT 1 FROM penalizaciones WHERE cuota_id=NEW.cuota_id)
 THEN RAISE(ABORT,'No existe penalizacion') END;
END;
CREATE TRIGGER creditos_venta_guard BEFORE INSERT ON creditos BEGIN
 SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM ventas v JOIN lineas_credito l ON l.id=NEW.linea_credito_id WHERE v.id=NEW.venta_id AND v.cliente_id=l.cliente_id AND v.modalidad='credito' AND v.estado='confirmada' AND NEW.capital_financiado=v.total-v.pago_inmediato)
 THEN RAISE(ABORT,'Credito incompatible con venta') END;
END;
COMMIT;
