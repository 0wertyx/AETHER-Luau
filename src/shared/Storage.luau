local RS=game:GetService("ReplicatedStorage");local Http=game:GetService("HttpService");local S=require(script.Parent.Schema)
local Store={};Store.__index=Store
-- Optional host-provided file adapter. Standard Roblox LocalScripts have no
-- device filesystem; keep the supported session/server/JSON fallback.
local function deviceAdapter()
 if type(readfile)~="function" or type(writefile)~="function" then return nil end
 return {read=readfile,write=writefile}
end
-- V2 records: independent alternating slots, read-back validation, and a manifest.
local function recordId(prefix,name)
 return prefix..(name:gsub(".",function(c) return string.format("%02x",string.byte(c)) end))
end
local function decodeRecord(raw,id)
 assert(type(raw)=="string" and #raw<=2097152,"Invalid record size")
 local obj=Http:JSONDecode(raw)
 assert(type(obj)=="table" and obj.format=="aether.record/2" and obj.id==id and type(obj.seq)=="number" and obj.seq>=1 and obj.seq<=1e12 and obj.seq%1==0 and type(obj.data)=="table","Invalid record")
 return obj
end
function Store:recordPath(id,suffix)
 return self.devicePrefix.."_v2_"..id.."_"..suffix..".json"
end
function Store:readRecord(id)
 local best=nil
 for _,suffix in {"a","b"} do
  local ok,r=pcall(function() return decodeRecord(self.device.read(self:recordPath(id,suffix)),id) end)
  if ok and (not best or r.seq>best.seq) then best=r end
 end
 if best then self.records[id]=best end
 return best and best.data or nil
end
local function equal(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~="table" then return a==b end
 for k,v in a do if not equal(v,b[k]) then return false end end
 for k in b do if a[k]==nil then return false end end
 return true
end
function Store:writeRecord(id,data)
 local old=self.records[id]
 if not old then self:readRecord(id);old=self.records[id] end
 if old and equal(old.data,data) then return end
 local seq=if old then old.seq+1 else 1
 local raw=Http:JSONEncode({format="aether.record/2",id=id,seq=seq,data=data})
 assert(#raw<=2097152,"Record exceeds size limit: "..id)
 local path=self:recordPath(id,if seq%2==1 then "a" else "b")
 self.device.write(path,raw)
 local check=self.device.read(path)
 assert(check==raw,"Read-back failed: "..id)
 local verified=decodeRecord(check,id)
 self.records[id]=verified
end
function Store:readDevice()
 self.records={}
 local manifest=self:readRecord("manifest")
 local settings=self:readRecord("settings")
 if not manifest and not settings then return nil end
 local b=S.blank()
 if settings then b.settings=settings.settings or {};b.keybinds=settings.keybinds or {} end
 local assets=self:readRecord("assets")
 if assets then b.assets=assets end
 if manifest then
  b.configMeta=manifest.meta
  if type(manifest.names)=="table" then
   for i,n in manifest.names do
    if type(i)=="number" and i<=40 and type(n)=="string" and #n<=48 then
     local p=self:readRecord(recordId("p_",n))
     if p and type(p.settings)=="table" then b.profiles[n]=p.settings;b.profileBinds[n]=p.keybinds end
    end
   end
  end
 end
 return S.bank(b)
end
function Store:saveDevice()
 if self.saving then return false end
 self.saving=true;self.lastWrite=os.clock()
 local serial=self.serial
 local ok,err=pcall(function()
  local b=S.bank(self.app.bank)
  self:writeRecord("settings",{settings=b.settings,keybinds=b.keybinds})
  self:writeRecord("assets",b.assets)
  local names={}
  for n,p in b.profiles do
   self:writeRecord(recordId("p_",n),{settings=p,keybinds=b.profileBinds[n] or b.keybinds})
   table.insert(names,n)
  end
  table.sort(names)
  self:writeRecord("manifest",{names=names,meta=b.configMeta})
 end)
 self.saving=false
 if not ok then self.status="Config V2 save failed · "..tostring(err);self.dirty=true;self.retryAt=os.clock()+math.min(30,2^(self.failures or 0));self.failures=(self.failures or 0)+1;return false end
 self.failures=0;self.retryAt=nil
 if self.serial==serial then self.dirty=false;self.dirtySince=nil end
 self.status="Config V2 · saved and verified"
 return true
end
function Store:syncVisualProfile()
 local b=self.app.bank;local n=self.activeVisualProfile
 if not n or n~=b.configMeta.autoLoad or not b.profiles[n] then return end
 S.copyVisualSettings(self.app.s,b.profiles[n])
 b.profileBinds[n]=b.profileBinds[n] or {}
 S.copyVisualBinds(b.keybinds,b.profileBinds[n])
 b.configMeta.visualAutoload=true
end
function Store:applyBank(bank)
 local selected=bank.configMeta and bank.configMeta.autoLoad
 self.activeVisualProfile=nil
 if selected and selected~="" and bank.profiles[selected] then
  -- Upgrade older banks once: keep the latest live cosmetics, not stale snapshots.
  if not bank.configMeta.visualAutoload then
   S.copyVisualSettings(bank.settings,bank.profiles[selected])
   bank.profileBinds[selected]=bank.profileBinds[selected] or S.copy(bank.keybinds)
   S.copyVisualBinds(bank.keybinds,bank.profileBinds[selected])
   bank.configMeta.visualAutoload=true
  end
  bank.settings=S.copy(bank.profiles[selected])
  if bank.profileBinds[selected] then bank.keybinds=S.copy(bank.profileBinds[selected]) end
  self.activeVisualProfile=selected
  self.app.configSelection=selected;self.app.configName=selected
 end
 self.app:restore(bank)
end
function Store:selectAutoLoad(name)
 local b=S.copy(self.app.bank)
 assert(name=="" or b.profiles[name],"Select a saved profile")
 b.configMeta.autoLoad=name
 b.configMeta.visualAutoload=true
 self.app:library(b)
 return self:save()
end
function Store:profile(op,n,newName)
 local a=self.app;local b=S.copy(a.bank)
 if op=="create" or op=="rename" or op=="duplicate" then
  if type(newName)~="string" or #newName==0 or #newName>48 or not utf8.len(newName) or newName:find("%c") or newName:match("^@") or not newName:match("%S") then
   error("Enter a valid profile name (1–48 bytes).",0)
  end
  if b.profiles[newName] then
   if op=="create" and newName==n then
    -- Saving the selected profile again is an update, not a duplicate.
    op="update"
   elseif op=="rename" and newName==n then
    self.status="Profile name unchanged";return true
   else
    error("Name already used. Select that profile to update it, or choose another name.",0)
   end
  end
 end
 if op~="create" then assert(n and b.profiles[n],"Select a saved profile") end
 if op=="load" then
  if b.profileBinds[n] then b.keybinds=S.copy(b.profileBinds[n]) end
  b.settings=S.copy(b.profiles[n]);self.activeVisualProfile=n;a:restore(b);a:dirty()
 elseif op=="update" or op=="create" then
  local target=if op=="create" then newName else n
  if op=="create" then local count=0;for _ in b.profiles do count+=1 end;assert(count<40,"Profile limit reached") end
  b.profiles[target]=S.copy(a.s);b.profileBinds[target]=S.copy(b.keybinds);self.activeVisualProfile=target;a:library(b);n=target
 elseif op=="rename" or op=="duplicate" then
  if op=="duplicate" then local count=0;for _ in b.profiles do count+=1 end;assert(count<40,"Profile limit reached") end
  b.profiles[newName]=S.copy(b.profiles[n]);b.profileBinds[newName]=S.copy(b.profileBinds[n] or b.keybinds)
  if op=="rename" then
   b.profiles[n]=nil;b.profileBinds[n]=nil
   if b.configMeta.autoLoad==n then b.configMeta.autoLoad=newName end
   if self.activeVisualProfile==n then self.activeVisualProfile=newName end
  end
  a:library(b);n=newName
 elseif op=="delete" then
  b.profiles[n]=nil;b.profileBinds[n]=nil
  if b.configMeta.autoLoad==n then b.configMeta.autoLoad="" end
  if self.activeVisualProfile==n then self.activeVisualProfile=nil end
  a:library(b);n=nil
 else error("Unknown profile operation") end
 a.configSelection=n;a.configName=n or ""
 return self:save()
end
function Store.new(app,scope)
 local self=setmetatable({app=app,revision=0,serial=0,dirty=false,id=0,lastEdit=0,lastWrite=-100,status="Local session · JSON available",ready=false},Store)
 local player=game:GetService("Players").LocalPlayer
 self.device=deviceAdapter();self.records={};self.devicePrefix="AETHER_config_"..tostring(player.UserId)
 local pg=player:WaitForChild("PlayerGui")
 local cache=pg:FindFirstChild("AETHER_SessionBank")
 if not cache then cache=Instance.new("StringValue");cache.Name="AETHER_SessionBank";cache.Parent=pg end
 self.cache=cache
 if self.device then
  local bank=self:readDevice()
  if bank then
   self:applyBank(bank);self.status="Config V2 · restored"
  else self.status="Config V2 · new local settings" end
  self.ready=true
  return self
 end
 if cache:IsA("StringValue") and cache.Value~="" then
  local ok,bank=pcall(function() return S.bank(Http:JSONDecode(cache.Value)) end)
  if ok then self:applyBank(bank);self.status="Local session restored" end
 end
 local function attach(r)
  if self.remote or r.Name~="AetherFullStoreV1" or not r:IsA("RemoteEvent") then return end;self.remote=r
  scope:on(r.OnClientEvent,function(id,ok,msg,rev,body)
   local p=self.pending;if not p or id~=p.id then return end;self.pending=nil;self.status=msg
   if not ok then if msg=="Revision conflict · reload or export" or p.op=="read" then self.ready=false end;app:log("Store",msg);return end
   self.revision=rev;if p.op=="read" then local good,bank=pcall(function() return S.bank(Http:JSONDecode(body)) end);if not good then self.status="Unreadable bank · local edits retained";return end
    if p.serial==self.serial and (p.force or not self.dirty) then self:applyBank(bank);self.dirty=false;self:cacheBank() end;self.ready=true
   elseif self.serial==p.serial then self.dirty=false end;app:log("Store",msg)
  end);self:read(false)
 end
 scope:on(RS.ChildAdded,attach);local r=RS:FindFirstChild("AetherFullStoreV1");if r then attach(r) end;return self
end
function Store:cacheBank()
 local ok,data=pcall(function() return Http:JSONEncode(S.bank(self.app.bank)) end)
 if not ok or #data>110000 then self.status="Bank invalid or too large";return false end
 if self.cache and self.cache:IsA("StringValue") then self.cache.Value=data;return true end
 return false
end
function Store:edit()
 self:syncVisualProfile()
 self.serial+=1;self.dirty=true;self.lastEdit=os.clock();self.dirtySince=self.dirtySince or self.lastEdit
 if not self.device then self:cacheBank() end
end
function Store:request(op,body,force)
 if not self.remote or not self.remote.Parent then self.status="Local session only · export a JSON bank";return false end
 if self.pending then return false end;self.id+=1;self.pending={id=self.id,op=op,serial=self.serial,force=force,start=os.clock()};self.status=if op=="read" then "Reading bank…" else "Saving bank…";self.remote:FireServer(self.id,op,self.revision,body);return true
end
function Store:read(force)
 if self.device then
  local bank=self:readDevice()
  if not bank then self.status="No valid device bank · current settings retained";return false end
  self:applyBank(bank);self.dirty=false;self.dirtySince=nil
  self.status="Config V2 · restored";return true
 end
 if self.remote then return self:request("read",nil,force) end
 if force and self.cache and self.cache:IsA("StringValue") and self.cache.Value~="" then
  local ok,bank=pcall(function() return S.bank(Http:JSONDecode(self.cache.Value)) end)
  if ok then self:applyBank(bank);self.status="Session bank restored";return true end
 end
 self.status="No saved session bank";return false
end
function Store:save()
 self:syncVisualProfile()
 if self.device then return self:saveDevice() end
 if not self.ready then if self:cacheBank() then self.dirty=false;self.dirtySince=nil;self.status="Saved for this game session";return true end;return false end
 local data=Http:JSONEncode(self.app.bank);if #data>110000 then self.status="Bank exceeds 110 KB · remove or export assets";return false end;self.lastWrite=os.clock();return self:request("write",data,false)
end
function Store:tick(now)
 if self.device then
  if self.dirty and not self.saving and now>=(self.retryAt or 0) and now-self.lastWrite>=.25 and (now-self.lastEdit>=.2 or (self.dirtySince and now-self.dirtySince>=1)) then self:saveDevice() end
  return
 end
 if self.pending and now-self.pending.start>18 then self.pending=nil;self.ready=false;self.status="Store timeout · reload or export" end
 if self.dirty and self.ready and not self.pending and now-self.lastEdit>2 and now-self.lastWrite>12 then self:save() end
end
return Store