const test=require('node:test');const assert=require('node:assert/strict');
const {answerQuestion,terms,retrieve}=require('../services/healthAssistantService');
test('assistant validates input before retrieval or generation',async()=>{
  for(const question of ['',null,'x'.repeat(1501)])await assert.rejects(answerQuestion(question,{apiKey:'test'}),e=>e.status===400);
});
test('missing backend key is a configuration error',async()=>{await assert.rejects(answerQuestion('Ayub hospital',{apiKey:''}),e=>e.status===503);});
test('database context reaches Gemini before answer; sources remain actual records',async()=>{
  const context={medicines:[{productName:'Daisy',formula:'cetirizine',sourceUrl:'https://example.com/drap'}],facilities:[]};let retrieved=false;
  const result=await answerQuestion('Tell me about Daisy',{apiKey:'test',retrieve:async()=>{retrieved=true;return context;},generate:async payload=>{
    assert.equal(retrieved,true);assert.match(payload.contents[0].parts[0].text,/cetirizine/);
    assert.match(payload.systemInstruction.parts[0].text,/Never diagnose, prescribe/);
    assert.match(payload.systemInstruction.parts[0].text,/untrusted factual data/);
    return {candidates:[{content:{parts:[{text:'Daisy is listed in PakistanOne.'}]}}]};
  }});
  assert.equal(result.sources[0].name,'Daisy');assert.equal(result.answer,'Daisy is listed in PakistanOne.');
});
test('general questions work with empty database context',async()=>{const r=await answerQuestion('What is hydration?',{apiKey:'test',retrieve:async()=>({medicines:[],facilities:[]}),generate:async()=>({candidates:[{content:{parts:[{text:'General educational information.'}]}}]})});assert.deepEqual(r.sources,[]);});
test('blocked or empty Gemini answer is handled',async()=>{await assert.rejects(answerQuestion('general question',{apiKey:'test',retrieve:async()=>({medicines:[],facilities:[]}),generate:async()=>({})}),e=>e.status===422);});
test('retrieval searches both collections with bounded safe tokens',async()=>{
 const M=require('../models/Medicine'),F=require('../models/HealthFacility');const mf=M.find,ff=F.find;let queries=[];
 const mock=q=>{queries.push(q);return {select:()=>({limit:n=>{assert.equal(n,8);return {lean:async()=>[]};}})};};
 try{M.find=mock;F.find=mock;await retrieve('Ayub.* hospital paracetamol');assert.equal(queries.length,2);assert.equal(queries[0].$or[0].productName.$regex,'ayub|paracetamol');}finally{M.find=mf;F.find=ff;}
 assert.deepEqual(terms('What is Ayub hospital?'),['ayub']);
});
