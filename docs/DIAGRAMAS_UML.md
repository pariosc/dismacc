# DISMACC — diagramas de diseño e implementación (v1.1)
Caso académico de comercio de electrodomésticos. Los diagramas expresan la arquitectura y el comportamiento de la versión entregada; no describen la infraestructura de una empresa real. Mermaid permite editarlos y renderizarlos en VS Code o GitHub. El modelo relacional de 19 tablas está en ARQUITECTURA.md y database/schema.sql.

## 1. Casos de uso (representación de actores y objetivos)
```mermaid
flowchart LR
  A([Administrador])
  V([Vendedor])
  C([Cliente])
  subgraph Sistema["DISMACC"]
    L([Iniciar y cerrar sesión])
    P([Consultar catálogo y clientes])
    G([Gestionar catálogos, sucursales y usuarios])
    S([Registrar venta contado o crédito])
    U([Consultar cuenta corriente y cuotas])
    M([Registrar cobranza])
    K([Configurar línea, política y plan])
    N([Anular operación / exonerar cargo])
    R([Consultar reportes y exportar Excel])
    B([Consultar bitácora y respaldo])
    Portal([Consultar cuenta propia])
    X([Validar saldo y disponibilidad])
    Y([Revisar y confirmar operación])
    S -. incluye .-> X
    S -. incluye .-> Y
    M -. incluye .-> X
    M -. incluye .-> Y
  end
  A --- L & P & G & S & U & M & K & N & R & B
  V --- L & P & S & U & M
  C --- L & Portal
```

El administrador tiene alcance global; el vendedor registra únicamente desde su sucursal asignada y ve sus propias operaciones en historiales. La consulta de cuenta corriente del personal es global para facilitar cobros entre sucursales. El cliente solo consulta su propia información.

## 2. Diagrama de clases del dominio
Clases conceptuales derivadas de las tablas, no clases JavaScript literal: la implementación emplea módulos funcionales y servicios. Los importes se guardan como centavos enteros.

```mermaid
classDiagram
  class Usuario {
    +id
    +nombre
    +rol
    +activo
  }
  class Sucursal {
    +id
    +codigo
    +nombre
  }
  class Cliente {
    +id
    +nombre
    +tipo
    +activo
  }
  class SegmentoCliente {
    +id
    +nombre
  }
  class Categoria {
    +id
    +nombre
    +parent_id
  }
  class Marca {
    +id
    +nombre
  }
  class Producto {
    +id
    +codigo
    +nombre
    +precio
  }
  class Venta {
    +id
    +numero
    +modalidad
    +total
    +pago_inmediato
    +estado
  }
  class DetalleVenta {
    +cantidad
    +precio_unitario
    +descuento
    +subtotal
  }
  class LineaCredito {
    +limite
    +max_cuotas
    +estado
  }
  class PoliticaCredito {
    +dias_gracia
    +tipo_penalizacion
    +valor_penalizacion
    +bloqueo_mora
  }
  class PlanPago {
    +numero_cuotas
    +frecuencia
  }
  class Credito {
    +capital_financiado
    +frecuencia
    +numero_cuotas
  }
  class Cuota {
    +numero
    +fecha_vencimiento
    +capital
  }
  class Penalizacion {
    +importe
    +importe_exonerado
  }
  class Pago {
    +numero
    +importe
    +metodo_pago
    +estado
  }
  class AplicacionPago {
    +capital_aplicado
    +penalizacion_aplicada
  }
  class Bitacora {
    +accion
    +entidad
    +motivo
  }
  class Configuracion {
    +clave
    +valor
  }
  SegmentoCliente "1" -- "0..*" Cliente
  Sucursal "0..1" -- "*" Usuario
  Cliente "0..1" -- "0..1" Usuario
  Categoria "0..1" -- "*" Categoria : subcategoría
  Categoria "1" -- "*" Producto
  Marca "1" -- "*" Producto
  Sucursal "1" -- "*" Venta
  Usuario "1" -- "*" Venta
  Cliente "0..1" -- "*" Venta
  Venta "1" *-- "1..*" DetalleVenta
  Producto "1" -- "*" DetalleVenta
  Cliente "1" -- "0..1" LineaCredito
  PoliticaCredito "1" -- "*" LineaCredito
  Venta "1" -- "0..1" Credito
  LineaCredito "1" -- "*" Credito
  PlanPago "0..1" -- "*" Credito
  Credito "1" *-- "1..*" Cuota
  Cuota "1" -- "0..1" Penalizacion
  Sucursal "1" -- "*" Pago
  Usuario "1" -- "*" Pago
  Cliente "1" -- "*" Pago
  Pago "1" *-- "1..*" AplicacionPago
  Cuota "1" -- "*" AplicacionPago
  Usuario "0..1" -- "*" Bitacora
```

## 3. Secuencia — registro de venta
```mermaid
sequenceDiagram
  actor V as Personal
  participant E as Express / middleware
  participant C as FinanceController
  participant S as FinanceService
  participant D as SQLite
  V->>E: GET /ventas/nueva
  E->>C: sesión y rol válidos
  C->>D: consultar catálogo, clientes y planes
  C-->>V: formulario y token
  V->>E: POST /ventas/preview
  E->>C: validar CSRF
  C->>S: saleDraft()
  S->>D: precio, límite, mora y sucursal
  S-->>C: total y cronograma
  C-->>V: vista previa (borrador en sesión)
  V->>E: POST /ventas/confirmar + token
  E->>C: sesión y CSRF
  C->>S: createSale()
  S->>D: BEGIN IMMEDIATE, recalcular
  alt datos y disponibilidad válidos
    S->>D: venta, detalles, crédito y cuotas si aplica, bitácora
    S->>D: COMMIT
    C-->>V: comprobante interno
  else condición cambió o error
    S->>D: ROLLBACK
    C-->>V: mensaje y solicitud de revisión
  end
```

## 4. Secuencia — cobranza de cuotas
```mermaid
sequenceDiagram
  actor V as Personal
  participant C as Controlador financiero
  participant S as Servicio financiero
  participant D as SQLite
  V->>C: seleccionar cliente e importe
  C->>S: sincronizar mora y allocation()
  S->>D: consultar cuotas y cargos pendientes
  S-->>C: distribución de capital y cargos
  C-->>V: vista previa y token
  V->>C: confirmar
  C->>S: createPayment() con borrador de sesión
  S->>D: BEGIN IMMEDIATE
  S->>D: recalcular y comprobar saldos
  alt distribución coincide
    S->>D: pago, aplicaciones y bitácora
    S->>D: COMMIT
    C-->>V: comprobante y saldos actualizados
  else distribución cambió
    S->>D: ROLLBACK
    C-->>V: nueva revisión requerida
  end
```

## 5. Actividad — evaluación de crédito
```mermaid
flowchart TD
  A([Inicio]) --> B[Seleccionar artículos y modalidad]
  B --> C{¿Contado?}
  C -- Sí --> D[Pago inmediato igual total]
  C -- No --> E[Identificar cliente y línea]
  E --> F{¿Activa y sin bloqueo?}
  F -- No --> Z[Rechazar crédito]
  F -- Sí --> G[Restar inicial al total]
  G --> H{¿Disponible suficiente?}
  H -- No --> Z
  H -- Sí --> I[Calcular cuotas y vencimientos]
  I --> J[Mostrar revisión]
  D --> J
  J --> K{¿Confirma y datos vigentes?}
  K -- No --> L[Revisar nuevamente]
  K -- Sí --> M[Registrar en transacción]
  M --> N([Fin])
  Z --> N
```

## 6. Estados lógicos del capital de una cuota
```mermaid
stateDiagram-v2
  [*] --> Vigente
  Vigente --> Vencida: Fecha mayor a vencimiento
  Vigente --> Pagada: Capital pendiente cero
  Vencida --> EnMora: Supera días de gracia
  Vencida --> Pagada: Abono de capital completo
  EnMora --> Pagada: Abono de capital completo
  Pagada --> Vigente: Anulación / antes de vencer
  Pagada --> Vencida: Anulación / dentro de gracia
  Pagada --> EnMora: Anulación / fuera de gracia
```
No son columnas persistidas: estados determinados a partir de fechas y saldo. Los cargos pueden seguir pendientes aunque el capital esté pagado.

## 7. Componentes y despliegue local
```mermaid
flowchart TB
  U[Navegador: administrador, vendedor o cliente]
  subgraph Host["Equipo local / Node.js"]
    R[Rutas y middleware Express]
    C[Controladores MVC]
    V[Vistas EJS + Bootstrap + Chart.js]
    M[Modelos de catálogo y usuarios]
    S[Servicio financiero transaccional]
    D[(SQLite 19 tablas y vistas)]
    R --> C
    C --> V
    C --> M
    C --> S
    M --> D
    S --> D
  end
  U -->|HTTP localhost| R
  V -->|HTML, gráficos y formularios| U
```
En esta entrega las sucursales son registros lógicos; no se ha instalado un servidor remoto. Para un uso real multisucursal se necesita un servidor central accesible con HTTPS y sesiones persistentes. SQLite no se comparte como archivo por red.

## Archivos renderizados
La carpeta `docs/diagramas/` incluye las ocho figuras en PNG (para insertar en el informe) y SVG (vector para ampliar sin pérdida). El código Mermaid anterior permite modificarlas. El octavo diagrama, entidad-relación, corresponde a ARQUITECTURA.md.
