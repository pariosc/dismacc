const {test}=require('node:test');const assert=require('node:assert/strict');const {cents,categoryDepth,id,now}=require('../src/utils/validation');
test('centavos exactos',()=>{assert.equal(cents('333,34'),33334);assert.equal(cents('2.1'),210);for(const x of ['0','-1','1.001','1e3','a'])assert.throws(()=>cents(x));});
test('jerarquía de tres niveles y ciclos',()=>{let rows=[{id:1,parent_id:null},{id:2,parent_id:1},{id:3,parent_id:2}];assert.equal(categoryDepth(rows,2),3);assert.throws(()=>categoryDepth(rows,3));assert.throws(()=>categoryDepth(rows,2,1));});
test('identificadores y hora boliviana',()=>{assert.equal(id('3'),3);assert.throws(()=>id('0'));assert.throws(()=>id('1e2'));assert.match(now(),/-04:00$/);});
