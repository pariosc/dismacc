// Solo una base recién preparada. Los movimientos son ficticios, fechados de forma relativa.
const {db,init}=require('../src/config/db');init();
const F=require('../src/services/finance.service');
const {setDemoClock}=require('../src/utils/validation');
const admin=F.get("SELECT id,rol FROM usuarios WHERE username='admin' AND activo=1 AND rol='administrador'");
if(!admin)throw Error('Ejecute npm run setup primero.');
if(['ventas','pagos','lineas_credito'].some(t=>F.get('SELECT count(*) n FROM '+t).n))throw Error('La base ya contiene operaciones o líneas; no se agregarán datos demo.');
if(!F.get('SELECT id FROM clientes WHERE id=1 AND nombre=?','Cliente Demo A')||!F.get('SELECT id FROM clientes WHERE id=2 AND nombre=?','Comercial Demo B')||!F.get('SELECT id FROM productos WHERE id=1 AND codigo=?','REF-001')||!F.get('SELECT id FROM productos WHERE id=2 AND codigo=?','LAV-001')||!F.get('SELECT id FROM productos WHERE id=3 AND codigo=?','TV-001'))throw Error('No se reconocen los catálogos de demostración.');
const today=F.today();
const at=day=>setDemoClock(()=>Date.parse(day+'T12:00:00-04:00'));
const base={producto:'1',cantidad:'1',descuento:'0',modalidad:'contado',metodo_pago:'qr',sucursal_id:'1'};
let n=0, p=0;
function sale(data){return F.createSale.immediate({...base,...data},admin,'V-DEMO-'+String(++n).padStart(4,'0'));}
function pay(data){return F.createPayment.immediate({metodo_pago:'transferencia',sucursal_id:'2',...data},admin,'P-DEMO-'+String(++p).padStart(4,'0'));}
try{
 db.transaction(()=>{
   const start=new Date(today+'T00:00:00Z');
   for(let k=5;k>=0;k--){
      const d=new Date(Date.UTC(start.getUTCFullYear(),start.getUTCMonth()-k,k===0?Math.min(5,start.getUTCDate()):5)).toISOString().slice(0,10);
      at(d);sale({producto:String((k%3)+1),cantidad:String((k%2)+1),sucursal_id:String(k%2+1)});
      sale({producto:String((k+1)%3+1),cantidad:'1',sucursal_id:String((k+1)%2+1),metodo_pago:'efectivo'});
   }
   at(F.addDays(today,-65));
   const policy=Number(F.run("INSERT INTO politicas_credito(nombre,dias_gracia,tipo_penalizacion,valor_penalizacion,bloqueo_mora) VALUES(?,?,?,?,?)",'Demo: cargo único fijo',5,'fija',2000,1).lastInsertRowid);
   for(const c of [1,2])F.saveLine.immediate({cliente_id:c,politica_id:c===1?1:policy,limite:'15000',max_cuotas:12,estado:'activa',semanal:'1',quincenal:'1',mensual:'1'},admin);
   at(F.addDays(today,-62));sale({cliente_id:'1',modalidad:'credito',inicial:'600',numero_cuotas:'4',frecuencia:'mensual',primer_vencimiento:F.addDays(today,-32)});
   at(F.addDays(today,-55));sale({producto:'2',cliente_id:'2',modalidad:'credito',inicial:'0',numero_cuotas:'3',frecuencia:'mensual',primer_vencimiento:F.addDays(today,-25),sucursal_id:'2'});
   at(F.addDays(today,-40));pay({cliente_id:'1',importe:'350'});
   at(F.addDays(today,-8));pay({cliente_id:'1',importe:'250'});
   at(today);pay({cliente_id:'1',importe:'850'});F.reconcile();
 }) .immediate();
 console.log('Datos ficticios: '+n+' ventas, dos créditos, '+p+' cobranzas, mora y cargo único de ejemplo.');
}finally{setDemoClock();db.close();}
