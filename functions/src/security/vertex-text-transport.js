"use strict";
const {boundedTextRequest,LOCATION} = require("./vertex-text-route");

// Explicit multi-region origin: the installed Genkit plugin incorrectly builds eu-aiplatform.
// No global fetch patch, no dependency mutation, no retries or alternate provider.
async function generateBoundedVertexText({modelName,prompt,maxOutputTokens,onChunk=null,
  projectId,getAccessToken,fetchImpl=fetch}) {
  const bounded=boundedTextRequest({modelName,prompt,maxOutputTokens});
  if(typeof projectId!=="string" || !/^[a-z][a-z0-9-]{4,61}[a-z0-9]$/.test(projectId)) {
    throw new Error("vertex_text_project_unverified");
  }
  const token=await getAccessToken();
  if(typeof token?.access_token!=="string" || !token.access_token) throw new Error("vertex_text_credentials_missing");
  const method=onChunk?"streamGenerateContent?alt=sse":"generateContent";
  const url=`https://aiplatform.eu.rep.googleapis.com/v1/projects/${projectId}/locations/${LOCATION}/publishers/google/models/${bounded.modelName}:${method}`;
  const controller=new AbortController();
  const timer=setTimeout(()=>controller.abort(),45000);
  let reader;
  try {
    const response=await fetchImpl(url,{method:"POST",signal:controller.signal,
      headers:{Authorization:`Bearer ${token.access_token}`,"Content-Type":"application/json"},
      body:JSON.stringify({contents:[{role:"user",parts:[{text:bounded.prompt}]}],
        generationConfig:{maxOutputTokens:bounded.config.maxOutputTokens,candidateCount:1,
          thinkingConfig:bounded.config.thinkingConfig}})});
    if(!response.ok) {
      // Never return provider response bodies containing prompts/account identifiers.
      await response.body?.cancel();
      throw new Error(`vertex_text_http_${response.status}`);
    }
    let text="";
    const accept=async frame=>{
      if(frame.error)throw new Error("vertex_text_provider_error");
      for(const part of frame.candidates?.[0]?.content?.parts || []) {
        if(typeof part.text!=="string" || part.thought===true)continue;
        text+=part.text;
        if(onChunk)await onChunk({delta:part.text});
      }
    };
    if(!onChunk)await accept(await response.json());
    else {
      if(!response.body)throw new Error("vertex_text_stream_missing");
      reader=response.body.getReader();
      const decoder=new TextDecoder();
      let pending="";
      const line=async value=>{
        const trimmed=value.trim();
        if(!trimmed.startsWith("data:"))return;
        const data=trimmed.slice(5).trim();
        if(data && data!=="[DONE]")await accept(JSON.parse(data));
      };
      while(true) {
        const {done,value}=await reader.read();
        if(done)break;
        pending+=decoder.decode(value,{stream:true});
        if(pending.length>262144)throw new Error("vertex_text_frame_limit");
        let split;
        while((split=pending.indexOf("\n"))>=0) {
          await line(pending.slice(0,split));pending=pending.slice(split+1);
        }
      }
      pending+=decoder.decode();
      if(pending.trim())await line(pending);
    }
    if(!text.trim())throw new Error("vertex_text_empty_response");
    return text.trim();
  } finally {
    clearTimeout(timer);
    controller.abort();
    if(reader) { try {await reader.cancel();}catch{} reader.releaseLock(); }
  }
}
module.exports={generateBoundedVertexText};
