function fail(message){throw Object.assign(new Error(message),{status:400});}
function cents(s){s=String(s??'').trim().replace(',','.'); if(!/^\d{1,8}(\.\d{1,2})?$/.test(s))fail('Precio inválido (máximo dos decimales).'); const [a,b='']=s.split('.');const n=Number(a)*100+Number(b.padEnd(2,'0'));if(n<=0)fail('El precio debe ser positivo.');return n;}
let clock=Date.now;
// Usado únicamente por el generador de datos ficticios, nunca por HTTP.
function setDemoClock(fn=Date.now){clock=fn;}
function now(){return new Date(clock()-4*3600000).toISOString().replace('Z','-04:00');}
function text(v,max=200,required=false){const s=String(v??'').trim();if(s.length>max||required&&!s)fail('Complete los campos requeridos y respete su longitud.');return s||null;}
function id(v){if(!/^\d+$/.test(String(v))||!Number.isSafeInteger(Number(v))||Number(v)<1)fail('Identificador inválido.');return Number(v);}
function categoryDepth(rows,selected,self){let seen=new Set(self?[self]:[]), depth=1;while(selected){if(seen.has(selected))fail('La jerarquía contiene un ciclo.');seen.add(selected);let r=rows.find(r=>r.id===selected);if(!r)fail('Categoría superior inexistente.');selected=r.parent_id;depth++;}if(depth>3)fail('Máximo tres niveles de categorías.');return depth;}
module.exports={fail,cents,now,setDemoClock,text,id,categoryDepth};
