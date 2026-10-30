"use strict";
const test=require('node:test');
const assert=require('node:assert/strict');
const {generateBoundedVertexText}=require('../src/security/vertex-text-transport');
const {MODEL}=require('../src/security/vertex-text-route');
const base={modelName:MODEL,prompt:'Local fixture',maxOutputTokens:1400,projectId:'demo-skydown',
  getAccessToken:async()=>({access_token:'fake-local-token'})};
const frame=text=>({candidates:[{content:{parts:[{text}]}}]});
test('nonstream uses official EU multi-region origin, ADC, one candidate and bounded output',async()=>{
  let requests=0;
  const text=await generateBoundedVertexText({...base,fetchImpl:async(url,options)=>{
    requests++;
    const parsed=new URL(url);
    assert.equal(parsed.origin,'https://aiplatform.eu.rep.googleapis.com');
    assert.equal(parsed.pathname,`/v1/projects/demo-skydown/locations/eu/publishers/google/models/${MODEL}:generateContent`);
    assert.equal(options.headers.Authorization,'Bearer fake-local-token');
    const body=JSON.parse(options.body);
    assert.equal(body.generationConfig.maxOutputTokens,1024);
    assert.equal(body.generationConfig.candidateCount,1);
    assert.equal(body.generationConfig.thinkingConfig.thinkingLevel,'MINIMAL');
    assert.equal(body.contents[0].parts[0].text,base.prompt);
    assert.equal(body.tools,undefined);
    return Response.json(frame('OK'));
  }});
  assert.equal(text,'OK');assert.equal(requests,1);
});
test('SSE parser handles split UTF-8, CRLF and final non-newline frame; ignores thinking',async()=>{
  const thoughts={candidates:[{content:{parts:[{text:'private thought',thought:true}]}}]};
  const data=`data: ${JSON.stringify(thoughts)}\r\n\r\ndata: ${JSON.stringify(frame('Grüße '))}\n\ndata: ${JSON.stringify(frame('Welt'))}`;
  const bytes=new TextEncoder().encode(data);let received='';let count=0;
  const response=new Response(new ReadableStream({start(controller){
    for(let i=0;i<bytes.length;i+=3)controller.enqueue(bytes.slice(i,i+3));controller.close();
  }}));
  const text=await generateBoundedVertexText({...base,onChunk:async({delta})=>{received+=delta;},
    fetchImpl:async(url)=>{count++;assert.ok(url.endsWith(':streamGenerateContent?alt=sse'));return response;}});
  assert.equal(text,'Grüße Welt');assert.equal(received,text);assert.equal(count,1);
});
test('HTTP failures never retry or expose provider response body',async()=>{
  let count=0;
  await assert.rejects(generateBoundedVertexText({...base,fetchImpl:async()=>{
    count++;return new Response('secret provider body',{status:400});
  }}),error=>error.message==='vertex_text_http_400');
  assert.equal(count,1);
});
test('client callback failure cancels the active provider stream',async()=>{
  let cancelled=false;
  const response=new Response(new ReadableStream({start(controller){
    controller.enqueue(new TextEncoder().encode(`data: ${JSON.stringify(frame('partial'))}\n`));
  },cancel(){cancelled=true;}}));
  await assert.rejects(generateBoundedVertexText({...base,onChunk:async()=>{throw Error('local disconnect');},
    fetchImpl:async()=>response}),/local disconnect/);
  assert.equal(cancelled,true);
});
test('invalid context/project/credentials and empty response fail without unsafe fallback',async()=>{
  let calls=0;const fetchImpl=async()=>{calls++;return Response.json({});};
  await assert.rejects(generateBoundedVertexText({...base,prompt:'x'.repeat(32001),fetchImpl}));
  await assert.rejects(generateBoundedVertexText({...base,projectId:'../../bad',fetchImpl}));
  await assert.rejects(generateBoundedVertexText({...base,getAccessToken:async()=>null,fetchImpl}));
  assert.equal(calls,0);
  await assert.rejects(generateBoundedVertexText({...base,fetchImpl}),/vertex_text_empty_response/);
  assert.equal(calls,1);
});
