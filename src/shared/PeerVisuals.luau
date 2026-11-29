-- Local rendering of cosmetics voluntarily shared through the current experience server.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local HTTP=game:GetService("HttpService")
local ROOM_URL="https://aether-cosmetics-relay.onrender.com"
local Schema=require(script.Parent.Schema)
local Avatar=require(script.Parent.Avatar)
local Motion=require(script.Parent.WalkMotion)
local Studio=require(script.Parent.MotionStudio)
local Props=require(script.Parent.PreviewProps)
local P={};P.__index=P
local function same(a,b)
 if type(a)~="table" or type(b)~="table" then return false end
 for k,v in a do if b[k]~=v then return false end end
 for k,v in b do if a[k]~=v then return false end end
 return true
end
local function validAngle(n)
 return type(n)=="number" and n==n and n>=-360 and n<=360
end
local quality={Low={radius=90,count=4,hz=15,pose=15},Balanced={radius=160,count=8,hz=30,pose=30},High={radius=240,count=12,hz=60,pose=60}}
function P.new(player,scope)
 local self=setmetatable({player=player,scope=scope,peers={},active={},status="Peer visuals OFF",sendAt=0,selectAt=0,linkAt=0,lastHeartbeat=0,received=0,renderErrors=0},P)
 scope:add(function() self:close() end)
 return self
end
function P:drop(player)
 local entry=self.peers[player]
 if not entry then return end
 if entry.fx then pcall(function() entry.fx:clear() end) end
 if entry.motion then pcall(function() entry.motion:destroy() end) end
 if entry.props then pcall(function() entry.props:clear() end) end
 entry.fx=nil;entry.motion=nil;entry.props=nil;entry.char=nil
 self.peers[player]=nil
 for i=#self.active,1,-1 do if self.active[i]==entry then table.remove(self.active,i) end end
end
function P:reset()
 for player in self.peers do self:drop(player) end
 table.clear(self.active)
end
function P:close()
 self:leaveRoom()
 if self.link and self.enabled then pcall(function() self.link:FireServer("leave") end) end
 if self.connection then self.connection:Disconnect();self.connection=nil end
 self.transportStatus=nil;self.link=nil;self.joined=false;self.enabled=false;self.sent=nil;self.pending=nil;self.lastSettings=nil;self.lastPublished=nil;self.lastPhysical=nil;self.ackMode=false;self.tiltMode=false;self.tiltAt=0;self.tiltX=0;self.tiltZ=0;self.lastAck=0;self.lastHeartbeat=0;self.sendAt=0;self.selectAt=0;self.linkAt=0;self:reset();self.received=0;self.renderErrors=0
end
function P:connect(remote)
 self:close()
 self.link=remote;self.enabled=true;self.connectAt=os.clock()
 self.connection=remote.OnClientEvent:Connect(function(op,who,packet,poseCharacter)
  if not self.enabled or self.link~=remote then return end
  if op=="ready" then self.joined=true;self.lastAck=os.clock();self.ackMode=who==2 or who==3;self.tiltMode=who==3;self.transportStatus=nil;return end
  if op=="status" then if type(who)=="string" then self.transportStatus=string.sub(who,1,120) end;return end
  if op=="remove" then if typeof(who)=="Instance" and who:IsA("Player") then self:drop(who) end;return end
  if typeof(who)~="Instance" or not who:IsA("Player") or who==self.player or who.Parent~=Players then return end
  if op=="tilt" then
   local entry=self.peers[who]
   if entry and poseCharacter and who.Character==poseCharacter and type(packet)=="table" and validAngle(packet.x) and validAngle(packet.z) then
    entry.tilt=Vector2.new(math.rad(packet.x),math.rad(packet.z));entry.tiltAt=os.clock();entry.tiltCharacter=poseCharacter
   end
   return
  end
  if op~="update" then return end
  self:receive(who,packet)
 end)
end
function P:receive(who,packet)
 if typeof(who)~="Instance" or not who:IsA("Player") or who==self.player or who.Parent~=Players then return false end
 local entry=self.peers[who]
 if entry and same(entry.packet,packet) then return true end
 local ok,settings,config=pcall(function()
  local clean=Schema.peerSettings(packet)
  return clean,Studio.runtimeSettings(clean)
 end)
 if not ok then self.lastPacketError=tostring(settings);return false end
 if not entry then entry={};self.peers[who]=entry end
 entry.settings=settings;entry.config=config;entry.packet=packet
 self.received+=1;self.selectAt=0
 return true
end
-- Optional request capability supplied by the current runtime. Never run
-- downloaded code or send account identities; only the fixed cosmetic API.
local function roomRequest(send,path,token,body)
 local ok,res=pcall(send,{Url=ROOM_URL..path,Method="POST",Headers={Authorization="Bearer "..token,["Content-Type"]="application/json"},Body=body or "{}"})
 if not ok or type(res)~="table" then return nil,0 end
 local code=tonumber(res.StatusCode or res.Status) or 0
 if code<200 or code>=300 then return nil,code end
 if type(res.Body)~="string" or #res.Body>524288 then return nil,0 end
 local good,data=pcall(HTTP.JSONDecode,HTTP,res.Body)
 if good and type(data)=="table" then return data,code end
 return nil,0
end
local function validSlot(v)
 return type(v)=="string" and #v==32 and v:match("^[%w_%-]+$")~=nil
end
function P:leaveRoom()
 local e=self.room
 self.room=nil
 if not e then return end
 e.invite=nil
 if e.token then task.spawn(function() roomRequest(e.send,"/v1/leave",e.token) end) end
 self:reset()
 self.joined=false;self.enabled=false;self.selectAt=0
end
function P:joinRoom(raw)
 local invite=type(raw)=="string" and raw:match("^%s*(.-)%s*$") or ""
 assert(validSlot(invite),"Enter the private room invite (32 characters)")
 local send=if type(request)=="function" then request elseif type(http_request)=="function" then http_request else nil
 if not send then self.status="Room unavailable: runtime has no HTTP request transport";return false end
 self:close()
 self.room={invite=invite,send=send,nextAt=0,bindings={},snapshots={},lastOK=0,busy=false}
 self.status="Room: connecting";self.enabled=true
 return true
end
function P:roomSlot()
 return if self.room and self.room.slot then self.room.slot else ""
end
function P:roomSlots()
 local e=self.room
 if not e then return "No active room" end
 local list={}
 for slot in e.snapshots do
  table.insert(list,slot..(if e.bindings[slot] then " → "..e.bindings[slot] else ""))
 end
 table.sort(list)
 return if #list>0 then table.concat(list,"\n") else "Waiting for participants"
end
function P:bindRoom(rawSlot,rawName)
 local e=self.room
 assert(e and e.token and not e.expired,"Join a room first")
 local slot=type(rawSlot)=="string" and rawSlot:match("^%s*(.-)%s*$") or ""
 local name=type(rawName)=="string" and rawName:match("^%s*(.-)%s*$") or ""
 assert(validSlot(slot) and e.snapshots[slot],"Enter a connected participant's slot")
 if name=="" then e.bindings[slot]=nil;self:applyRoom(e);return end
 local who=Players:FindFirstChild(name)
 assert(who and who:IsA("Player") and who~=self.player,"Enter the exact username of a player in this server")
 for other,bound in e.bindings do if bound==who.Name then e.bindings[other]=nil end end
 e.bindings[slot]=who.Name
 self:applyRoom(e)
end
function P:applyRoom(e)
 if self.room~=e then return end
 local seen={}
 for slot,packet in e.snapshots do
  local name=e.bindings[slot]
  local who=name and Players:FindFirstChild(name)
  if who and who:IsA("Player") and who~=self.player and self:receive(who,packet) then seen[who]=true end
 end
 for who in table.clone(self.peers) do if not seen[who] then self:drop(who) end end
end
function P:stepRoom(s,localMotion,now)
 local e=self.room
 if not e then self.status="Room: enter private invite and Join";return end
 if e.expired then self.status="Room expired · join again";return end
 if e.lastOK>0 and now-e.lastOK>12 then
  e.snapshots={};self:reset();self.joined=false
 end
 if not e.busy and now>=e.nextAt then
  local track=localMotion.replicatedTrack
  local published=track~=nil and track.IsPlaying and track.Length>0
  local ok,packet=pcall(Schema.capturePeer,s,published,localMotion.physicalLift~=nil)
  if not ok then self.status="Room: cosmetic encoding failed";e.nextAt=now+2;return end
  local body='{"cosmetics":'..(if next(packet) then HTTP:JSONEncode(packet) else "{}")..'}'
  e.busy=true
  task.spawn(function()
   local worked=pcall(function()
    if not e.token then
     local result,code=roomRequest(e.send,"/v1/join",e.invite)
     if not result or not validSlot(result.slot) or not validSlot(result.peerToken) then
      if self.room==e then
       e.error="Join failed ("..tostring(code)..")"
       if code==401 or code==409 then e.expired=true;e.invite=nil end
      end
      return
     end
     if self.room~=e then roomRequest(e.send,"/v1/leave",result.peerToken);return end
     e.slot=result.slot;e.token=result.peerToken;e.invite=nil
    end
    local result,code=roomRequest(e.send,"/v1/sync",e.token,body)
    if self.room~=e then return end
    if code==401 then e.expired=true;e.token=nil;e.snapshots={};self:reset();self.joined=false;return end
    if not result or type(result.peers)~="table" then e.error="Sync retry ("..tostring(code)..")";return end
    local snapshots={}
    for _,row in ipairs(result.peers) do
     if type(row)=="table" and validSlot(row.slot) and type(row.cosmetics)=="table" then snapshots[row.slot]=row.cosmetics end
    end
    e.snapshots=snapshots;e.lastOK=os.clock();e.error=nil;self.joined=true
    self:applyRoom(e)
   end)
   if self.room~=e then return end
   if not worked then e.error="Room request failed" end
   e.busy=false;e.nextAt=os.clock()+(if e.error then 2.5 else 1)
  end)
 end
 self:render(s,now)
 local total,mapped=0,0
 for _ in e.snapshots do total+=1 end
 for _ in self.peers do mapped+=1 end
 self.status=if e.expired then "Room expired · join again" elseif e.error then "Room: "..e.error elseif self.joined then string.format("ROOM · %d participants / %d mapped / %d rendered",total,mapped,#self.active) else "Room: connecting..."
end
function P:select(q)
 local camera=workspace.CurrentCamera
 local pos=camera and camera.CFrame.Position
 local candidates={}
 for player,entry in self.peers do
  if player.Parent~=Players then self:drop(player);continue end
  local char=player.Character
  local root=char and char:FindFirstChild("HumanoidRootPart")
  local hum=char and char:FindFirstChildOfClass("Humanoid")
  if pos and root and hum and hum.Health>0 then
   local distance=(root.Position-pos).Magnitude
   if distance<q.radius then candidates[#candidates+1]={entry=entry,char=char,hum=hum,distance=distance} end
  end
 end
 table.sort(candidates,function(a,b) return a.distance<b.distance end)
 table.clear(self.active)
 local chosen={}
 for i=1,math.min(q.count,#candidates) do
  local c=candidates[i];local entry=c.entry;chosen[entry]=true
  if not entry.fx then
   entry.fx=Avatar.new(workspace,false);entry.fx.peer=true
   entry.motion=Motion.new(true);entry.props=Props.new(workspace,true);entry.nextFX=0
  end
  if entry.char~=c.char then
   entry.fx:clear();entry.motion:bind(c.char);entry.props:clear();entry.char=c.char;entry.nextFX=0
   entry.tilt=nil;entry.tiltAt=nil;entry.tiltCharacter=nil
   entry.rigRetry=os.clock()+.65;entry.rigAttempts=0
  elseif entry.rigRetry and os.clock()>=entry.rigRetry and (entry.rigAttempts or 0)<3 then
   -- A streamed/respawning avatar may acquire its joints after the first bind.
   entry.motion:bind(nil);entry.motion:bind(c.char)
   entry.rigAttempts=(entry.rigAttempts or 0)+1
   entry.rigRetry=os.clock()+1.5
  end
  entry.motion.peerPoseHz=if c.distance>q.radius*.6 then math.min(15,q.pose) else q.pose
  entry.hum=c.hum;entry.hz=if c.distance>q.radius*.6 then math.min(15,q.hz) else q.hz
  self.active[#self.active+1]=entry
 end
 for _,entry in self.peers do
  if entry.fx and not chosen[entry] then
   pcall(function() entry.fx:clear() end);pcall(function() entry.motion:destroy() end);pcall(function() entry.props:clear() end)
   entry.fx=nil;entry.motion=nil;entry.props=nil;entry.char=nil;entry.tilt=nil;entry.tiltAt=nil;entry.tiltCharacter=nil
  end
 end
end
function P:step(s,gameMode,localMotion,dt)
 local now=os.clock()
 if not s.peerVisuals or not gameMode then
  if self.link or self.room then self:close() end
  self.linkAt=0;self.status="Peer visuals OFF";return
 end
 if s.peerTransport=="Room" then
  if self.link then self:close() end
  self:stepRoom(s,localMotion,now);return
 elseif self.room then self:close() end
 local remoteName=if s.peerTransport=="External" then "AetherExternalPeerVisualsV1" else "AetherPeerVisualsV1"
 if self.link and self.link.Name~=remoteName then self:close() end
 if self.link and (self.link.Parent~=RS or (not self.joined and now-self.connectAt>=8) or (self.joined and self.ackMode and now-self.lastAck>=20)) then
  self:close();self.linkAt=now+2;self.status="Relay connection lost · retrying";return
 end
 if not self.link then
  if now<self.linkAt then return end
  self.linkAt=now+2
  local remote=RS:FindFirstChild(remoteName)
  if not remote or not remote:IsA("RemoteEvent") then self.status=if s.peerTransport=="External" then "External bridge not installed in this place" else "Not connected · place relay not installed";return end
  local ok=pcall(self.connect,self,remote)
  if not ok then self:close();self.linkAt=now+2;self.status="Relay connection failed · retrying";return end
 end
 if now>=self.sendAt then
  self.sendAt=now+(if self.joined then .35 else 1)
  local track=localMotion.replicatedTrack
  local published=track~=nil and track.IsPlaying and track.Length>0
  local physical=localMotion.physicalLift~=nil
  if self.lastSettings~=s or self.lastPublished~=published or self.lastPhysical~=physical or now>=(self.captureAt or 0) then
   self.captureAt=now+1
   local ok,packet=pcall(Schema.capturePeer,s,published,physical)
   if ok then self.pending=packet;self.lastSettings=s;self.lastPublished=published;self.lastPhysical=physical
   else self.pending=nil;self.status="Cannot encode cosmetics · retrying";return end
  end
  if self.pending and (not self.joined or not same(self.sent,self.pending) or now-self.lastHeartbeat>=8) then
   local ok=pcall(function() self.link:FireServer("share",self.pending) end)
   if not ok then self:close();self.linkAt=now+2;self.status="Relay send failed · retrying";return end
   self.sent=self.pending;self.lastHeartbeat=now
  end
 end
 -- Share only quantized cosmetic joint angles, not movement inputs or physics.
 if self.joined and self.tiltMode and now>=(self.tiltAt or 0) then
  self.tiltAt=now+.1
  local angles=localMotion.airTiltAngles
  local x,z=0,0
  local char=self.player.Character
  local hum=char and char:FindFirstChildOfClass("Humanoid")
  if not s.reduce and s.airControl and char and hum and hum.Health>0 and not hum.Sit and localMotion.character==char and typeof(angles)=="Vector2" then
   x=math.clamp(math.round(math.deg(angles.X)),-360,360)
   z=math.clamp(math.round(math.deg(angles.Y)),-360,360)
  end
  if x~=0 or z~=0 or self.tiltX~=0 or self.tiltZ~=0 then
   local ok=pcall(function() self.link:FireServer("tilt",{x=x,z=z}) end)
   if not ok then self:close();self.linkAt=now+2;self.status="Relay send failed · retrying";return end
  end
  self.tiltX=x;self.tiltZ=z
 end
 self:render(s,now)
 local count=0;for _ in self.peers do count+=1 end
 self.status=if self.joined then string.format("PEERS · %d connected / %d rendered | RX %d | FX errors %d",count,#self.active,self.received,self.renderErrors) else (self.transportStatus or "Connecting to "..(s.peerTransport or "Place").." relay...")
end
function P:render(s,now)
 local q=quality[s.peerQuality] or quality.Balanced
 if now>=self.selectAt or self.lastQuality~=q then self.selectAt=now+.4;self.lastQuality=q;self:select(q) end
 local t=workspace:GetServerTimeNow()
 for _,entry in self.active do
  if now>=entry.nextFX and entry.fx and entry.char and entry.char.Parent then
   entry.nextFX=now+1/entry.hz
   local ok=pcall(function()
    entry.fx:step(entry.char,entry.settings,t)
    local cfg=entry.config
    if cfg and cfg.props and entry.settings.walkAnimation and not entry.settings.reduce then entry.props:update(entry.char,cfg.style,(if entry.settings.peerPublished then t else entry.motion.liveTime)*4,entry.hum:GetState()) else entry.props:clear() end
   end)
   if not ok then self.renderErrors+=1;pcall(function() entry.fx:clear() end);pcall(function() entry.props:clear() end);entry.nextFX=now+1 end
  end
 end
end
function P:restore()
 for _,entry in self.active do if entry.fx then entry.motion:restoreLive() end end
end
function P:animate(dt)
 for _,entry in self.active do
  if entry.fx and entry.char and entry.char.Parent then
   local ok=pcall(function()
    entry.motion:liveStep(entry.char,entry.settings,dt)
    local hum=entry.hum
    local fresh=entry.tiltCharacter==entry.char and entry.tiltAt and os.clock()-entry.tiltAt<=.6
    local target=if fresh and hum and hum.Health>0 and not hum.Sit and not entry.settings.reduce then entry.tilt else Vector2.zero
    entry.motion:applyPeerAirTilt(entry.char,target,dt)
   end)
   if not ok then self.renderErrors+=1;pcall(function() entry.motion:restoreLive() end) end
  end
 end
end
return P
