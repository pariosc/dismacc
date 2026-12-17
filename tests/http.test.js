const {test,before,after}=require('node:test');
const assert=require('node:assert/strict');
const crypto=require('node:crypto');
const {once}=require('node:events');
process.env.DB_PATH=':memory:';
process.env.SESSION_SECRET=crypto.randomBytes(32).toString('hex');
const app=require('../app');
const {db}=require('../src/config/db');
const F=require('../src/services/finance.service');
const bcrypt=require('bcrypt');
const ExcelJS=require('exceljs');
const {now}=require('../src/utils/validation');
let server,base;
const pwd='TestingOnly!2026';
function field(h,n){const m=h.match(new RegExp('name="'+n+'" value="([^"]+)"'));assert.ok(m,'Campo '+n);return m[1];}
function client(){let cookie='',csrf='';return {async req(path,{method='GET',data,follow=false}={}){const headers={};if(cookie)headers.Cookie=cookie;if(data){headers['Content-Type']='application/x-www-form-urlencoded';if(!Object.hasOwn(data,'_csrf'))data._csrf=csrf;}const params=new URLSearchParams();if(data)for(const [k,v] of Object.entries(data))for(const x of Array.isArray(v)?v:[v])params.append(k,String(x));const r=await fetch(base+path,{method,headers,body:data?params:undefined,redirect:follow?'follow':'manual'});let sc=r.headers.get('set-cookie');if(sc)cookie=sc.split(';')[0];const bytes=Buffer.from(await r.arrayBuffer());const html=bytes.toString('utf8');if(r.headers.get('content-type')?.includes('text/html')){let m=html.match(/name="_csrf" value="([^"]+)"/);if(m)csrf=m[1];}return {status:r.status,location:r.headers.get('location'),html,bytes,headers:r.headers};},async login(username){assert.equal((await this.req('/login')).status,200);const r=await this.req('/login',{method:'POST',data:{username,password:pwd}});assert.equal(r.status,302);await this.req(r.location);return r.location;}};}
before(async()=>{const h=bcrypt.hashSync(pwd,4);const insert=db.prepare('INSERT INTO usuarios(nombre,username,password_hash,rol,sucursal_id,cliente_id,creado_en) VALUES(?,?,?,?,?,?,?)');for(const x of [['Admin','admin','administrador',null,null],['Vendedor','vendedor','vendedor',1,null],['C1','cliente','cliente',null,1],['C2','cliente2','cliente',null,2]])insert.run(x[0],x[1],h,x[2],x[3],x[4],now());server=app.listen(0,'127.0.0.1');await once(server,'listening');base='http://127.0.0.1:'+server.address().port;});
after(async()=>{if(server)await new Promise(r=>server.close(r));db.close();});
test('HTTP: sesión, páginas EJS, venta, cobranza, exportación y autorización',async()=>{
 const a=client();assert.equal(await a.login('admin'),'/dashboard');
 for(const path of ['/dashboard','/productos','/clientes','/clientes/1','/ventas','/ventas/nueva','/creditos','/cobranzas','/cobranzas/nueva?cliente=1','/reportes','/administracion','/administracion/credito','/administracion/usuarios','/administracion/bitacora']){const r=await a.req(path);assert.equal(r.status,200,path);}
 assert.equal((await a.req('/clientes/1/linea',{method:'POST',data:{limite:'10000',politica_id:1,max_cuotas:12,estado:'activa',mensual:'1'}})).status,302);
 const v=client();await v.login('vendedor');const t=field((await v.req('/ventas/nueva')).html,'token');
 const sale={token:t,producto:1,cantidad:1,descuento:0,cliente_id:1,modalidad:'credito',inicial:'600',numero_cuotas:4,frecuencia:'mensual',primer_vencimiento:F.addDays(F.today(),30),metodo_pago:'efectivo',sucursal_id:2};
 assert.equal((await v.req('/ventas/confirmar',{method:'POST',data:sale})).status,400,'confirmación sin revisión');
 assert.equal((await v.req('/ventas/preview',{method:'POST',data:sale})).status,200);
 const sr=await v.req('/ventas/confirmar',{method:'POST',data:{token:t,cantidad:99}});assert.equal(sr.status,302);
 const saleId=Number(sr.location.split('/').pop());assert.equal(db.prepare('SELECT total,sucursal_id FROM ventas WHERE id=?').get(saleId).total,300000);assert.equal(db.prepare('SELECT sucursal_id FROM ventas WHERE id=?').get(saleId).sucursal_id,1);
 assert.equal((await v.req('/ventas/confirmar',{method:'POST',data:{token:t}})).location,sr.location);assert.equal(F.line(1).capital_utilizado,240000);assert.equal((await v.req(sr.location)).status,200);
 const pt=field((await a.req('/cobranzas/nueva?cliente=1')).html,'token');
 assert.equal((await a.req('/cobranzas/preview',{method:'POST',data:{token:pt,cliente_id:1,importe:'850',sucursal_id:2,metodo_pago:'qr',modo:'auto'}})).status,200);
 const pr=await a.req('/cobranzas/confirmar',{method:'POST',data:{token:pt}});assert.equal(pr.status,302);assert.equal(F.line(1).capital_utilizado,155000);assert.equal((await a.req(pr.location)).status,200);
 const excel=await a.req('/reportes/excel');assert.equal(excel.status,200);const wb=new ExcelJS.Workbook();await wb.xlsx.load(excel.bytes);assert.ok(wb.getWorksheet('Indicadores'));
 const backup=await a.req('/administracion/respaldo');assert.equal(backup.status,200);assert.equal(backup.bytes.subarray(0,15).toString(),'SQLite format 3');
 assert.equal((await v.req('/reportes')).status,403);assert.equal((await v.req('/administracion')).status,403);assert.equal((await v.req('/clientes/1/linea',{method:'POST',data:{limite:'1'}})).status,403);
 const c=client();assert.equal(await c.login('cliente'),'/mi-cuenta');const portal=await c.req('/mi-cuenta?cliente_id=2');assert.equal(portal.status,200);assert.match(portal.html,/Cliente Demo A/);assert.doesNotMatch(portal.html,/Comercial Demo B/);assert.equal((await c.req('/clientes/2')).status,403);assert.equal((await c.req('/ventas')).status,403);assert.equal((await c.req('/cobranzas/confirmar',{method:'POST',data:{token:pt}})).status,403);
 assert.equal((await a.req(pr.location+'/anular',{method:'POST',data:{motivo:'Prueba QA'}})).status,302);assert.equal(F.line(1).capital_utilizado,240000);
 assert.equal((await a.req('/logout',{method:'POST',data:{_csrf:'incorrecto'}})).status,403);
});
