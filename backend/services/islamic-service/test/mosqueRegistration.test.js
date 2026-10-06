const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
function fixture(existingManager = false) {
  const mosques = [], managers = [];
  const Mosque = {findOne: async () => null, create: async rows => { mosques.push(...rows); return rows.map(row => ({...row, _id:'new'})); }};
  const Manager = {exists: async () => existingManager, create: async rows => { managers.push(...rows); return rows.map(row => ({...row, _id:'manager'})); }};
  const deps = {mongoose:{Types:{ObjectId:{isValid:()=>true}}, connection:{transaction: async fn => { const m=mosques.length; const n=managers.length; try { await fn({}); } catch(e) {mosques.splice(m); managers.splice(n);throw e;} }}}, '../models/Mosque':Mosque, '../models/MosqueManager':Manager,
    '../services/jamaatTimingService': {PRAYERS:['fajr','dhuhr','asr','maghrib','isha'],validateTime: require('../src/services/jamaatTimingService').validateTime,validateSubmissionDate: d=>new Date(d)}};
  const module = {exports:{}};
  vm.runInNewContext(fs.readFileSync(path.join(__dirname,'../src/controllers/mosqueController.js'),'utf8'),{module,require:id=>deps[id],console});
  async function call(extra={}) {
    const res={status(c){this.code=c;return this;},json(b){this.body=b;return this;}};
    await module.exports.registerMosque({user:{id:'user'},body:{name:'New Mosque',latitude:34,longitude:73,date:'2026-10-06',timings:{fajr:'05:00',dhuhr:'13:00',asr:'16:00',maghrib:'18:00',isha:'20:00'},...extra}},res);
    return res;
  }
  return {call,mosques,managers,Manager};
}
test('non-manager can register with a complete public schedule without membership',async()=>{
  const f=fixture();const res=await f.call();assert.equal(res.code,201);assert.equal(f.managers.length,0);assert.equal(f.mosques[0].initialJamaatTimings.fajr,'05:00');assert.deepEqual(Array.from(f.mosques[0].location.coordinates),[73,34]);
});
test('existing manager automatically gets membership of new mosque',async()=>{
  const f=fixture(true);const res=await f.call();assert.equal(res.code,201);assert.equal(f.managers[0].mosque,'new');assert.equal(res.body.managerRegistration.isRegistered,true);
});
test('new user can explicitly choose manager enrollment',async()=>{
  const f=fixture();await f.call({registerAsManager:true});assert.equal(f.managers.length,1);
});
test('invalid or incomplete timings create nothing',async()=>{
  const f=fixture();assert.equal((await f.call({timings:{fajr:'25:00'}})).code,400);assert.equal(f.mosques.length,0);
});
test('failed manager creation rolls back mosque registration',async()=>{
  const f=fixture(true);f.Manager.create=async()=>{throw Error('database failure');};assert.equal((await f.call()).code,500);assert.equal(f.mosques.length,0);
});
test('legacy registration requests without timings remain supported',async()=>{
  const f=fixture();assert.equal((await f.call({timings:undefined})).code,201);
});

test('registration rejects Fajr PM and Dhuhr AM rather than saving an invalid period', async()=>{
  const f=fixture();
  const correct={fajr:'05:00',dhuhr:'13:00',asr:'16:00',maghrib:'18:00',isha:'20:00'};
  assert.equal((await f.call({timings:{...correct,fajr:'17:08'}})).code,400);
  assert.equal((await f.call({timings:{...correct,dhuhr:'09:15'}})).code,400);
  assert.equal(f.mosques.length,0);
});
