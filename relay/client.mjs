// Explicit opt-in client for a trusted Node.js companion. No account IDs or discovery.
export class RelayClient {
 constructor(url,{fetcher=fetch,onUpdate=()=>{},onStatus=()=>{}}={}){
  const base=new URL(url);
  if(base.protocol!=="https:"&&!(base.protocol==="http:"&&["localhost","127.0.0.1","[::1]"].includes(base.hostname)))throw Error("HTTPS required outside loopback");
  if(base.username||base.password)throw Error("Credentials in URL are not supported");
  this.url=base.origin;this.fetcher=fetcher;this.onUpdate=onUpdate;this.onStatus=onStatus;
  this.generation=0;this.peers=[];this.revision=undefined;this.cosmetics={};
 }
 async request(path,token,body={}){
  const res=await this.fetcher(this.url+path,{method:"POST",headers:{"Authorization":"Bearer "+token,"Content-Type":"application/json"},body:JSON.stringify(body),signal:AbortSignal.timeout(8000),redirect:"error"});
  const json=await res.json();
  if(!res.ok)throw Object.assign(Error(json.error||"relay_error"),{status:res.status});
  return json;
 }
 async join(invite){
  if(this.token)throw Error("Leave the current room first");
  const generation=++this.generation;
  const data=await this.request("/v1/join",invite);
  if(generation!==this.generation){await this.request("/v1/leave",data.peerToken).catch(()=>{});return;}
  this.token=data.peerToken;this.slot=data.slot;this.revision=undefined;this.peers=[];
  this.onStatus("connected");this.schedule(generation,0);return data.slot;
 }
 setCosmetics(data){this.cosmetics=structuredClone(data);}
 schedule(generation,delay){
  clearTimeout(this.timer);
  if(generation!==this.generation||!this.token)return;
  this.timer=setTimeout(()=>this.poll(generation),delay);
 }
 async poll(generation){
  if(generation!==this.generation||!this.token)return;
  let delay=1000;
  try{
   const result=await this.request("/v1/sync",this.token,{cosmetics:this.cosmetics,since:this.revision});
   if(generation!==this.generation)return;
   this.revision=result.revision;
   if(Array.isArray(result.peers)){this.peers=result.peers;this.onUpdate(structuredClone(this.peers));}
   this.onStatus("connected");
  }catch(err){
   if(generation!==this.generation)return;
   if(err.status===401){this.token=null;this.peers=[];this.onUpdate([]);this.onStatus("expired; rejoin with invite");return;}
   this.onStatus("retrying");delay=2500;
  }
  this.schedule(generation,delay);
 }
 async leave(){
  ++this.generation;clearTimeout(this.timer);const token=this.token;this.token=null;this.slot=null;this.revision=undefined;this.peers=[];this.onUpdate([]);this.onStatus("disconnected");
  if(token)await this.request("/v1/leave",token).catch(()=>{});
 }
}
