-- Optional HTTPS cosmetics bridge for an experience you own.
-- No client HTTP, player identifiers sent externally, or remote code execution.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local HTTP=game:GetService("HttpService")
if script:GetAttribute("EnabledRelay")~=true then return end
local url=script:GetAttribute("RelayUrl")
local invite=script:GetAttribute("RelayInvite")
if type(url)~="string" or not url:match("^https://[%w%.%-]+/?$") or type(invite)~="string" or #invite<24 or not HTTP.HttpEnabled then
 warn("[AETHER External] Configure HTTPS RelayUrl, private RelayInvite and HTTP requests.")
 return
end
url=url:gsub("/$","")
local Schema=require(RS:WaitForChild("Aether"):WaitForChild("Schema"))
local remote=Instance.new("RemoteEvent")
remote.Name="AetherExternalPeerVisualsV1";remote.Parent=RS
local sessions,slots,last={}, {}, {}
local running=0
local MAX,INTERVAL=8,3
local function send(p,...)
 if p.Parent==Players then remote:FireClient(p,...) end
end
local function request(path,token,body)
 local ok,res=pcall(function()
  return HTTP:RequestAsync({Url=url..path,Method="POST",Headers={Authorization="Bearer "..token,["Content-Type"]="application/json"},Body=body or "{}"})
 end)
 if not ok then return nil,0 end
 if not res.Success then return nil,res.StatusCode end
 local good,data=pcall(HTTP.JSONDecode,HTTP,res.Body)
 if good and type(data)=="table" then return data,res.StatusCode end
 return nil,0
end
local function remove(player)
 local e=sessions[player]
 if not e then return end
 sessions[player]=nil
 if e.slot then slots[e.slot]=nil end
 for other,otherEntry in sessions do
  if otherEntry.seen[player] then otherEntry.seen[player]=nil;send(other,"remove",player) end
 end
 -- Worker owns token cleanup, including a join that completes after leave.
end
local function alive(player,e) return sessions[player]==e and player.Parent==Players end
local function worker(player,e)
 while alive(player,e) do
  if os.clock()-e.lastShare>25 then remove(player);break end
  if not e.token then
   local data,code=request("/v1/join",invite)
   if data and type(data.slot)=="string" and type(data.peerToken)=="string" then
    e.slot=data.slot;e.token=data.peerToken
    if not alive(player,e) then break end
    slots[e.slot]=player
   else
    send(player,"status","External join failed ("..tostring(code)..")")
    task.wait(5);continue
   end
  end
  local packet=e.packet
  local json=if next(packet) then HTTP:JSONEncode(packet) else "{}"
  local data,code=request("/v1/sync",e.token,'{"cosmetics":'..json..'}')
  if not alive(player,e) then break end
  if data and type(data.peers)=="table" then
   local seen={}
   for _,row in ipairs(data.peers) do
    local who=if type(row)=="table" then slots[row.slot] else nil
    if who and who~=player and sessions[who] and type(row.cosmetics)=="table" then
     local ok,clean=pcall(Schema.peerPacket,row.cosmetics)
     if ok then seen[who]=true;send(player,"update",who,clean) end
    end
   end
   for who in e.seen do if not seen[who] then send(player,"remove",who) end end
   e.seen=seen
   send(player,"ready",2)
  else
   send(player,"status","External sync retry ("..tostring(code)..")")
   if code==401 then
    if e.slot then slots[e.slot]=nil end
    e.slot=nil;e.token=nil
    for who in e.seen do send(player,"remove",who) end
    e.seen={}
   end
  end
  task.wait(INTERVAL)
 end
end
remote.OnServerEvent:Connect(function(player,op,raw)
 if op=="leave" then remove(player);return end
 if op~="share" or type(raw)~="table" then return end
 local now=os.clock()
 if last[player] and now-last[player]<.25 then return end
 last[player]=now
 local ok,packet=pcall(Schema.peerPacket,raw)
 if not ok then send(player,"status","Invalid cosmetic packet");return end
 local e=sessions[player]
 if e then e.packet=packet;e.lastShare=now;return end
 if running>=MAX then send(player,"status","External bridge full");return end
 e={packet=packet,lastShare=now,seen={}}
 sessions[player]=e;running+=1
 task.spawn(function()
  local good,err=pcall(worker,player,e)
  if sessions[player]==e then remove(player) end
  if e.slot and slots[e.slot]==player then slots[e.slot]=nil end
  if e.token then request("/v1/leave",e.token) end
  running-=1
  if not good then warn("[AETHER External] worker recovered");send(player,"status","External worker retry") end
 end)
end)
Players.PlayerRemoving:Connect(function(player) remove(player);last[player]=nil end)
