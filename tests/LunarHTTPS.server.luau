-- Lunar HTTPS proof of concept. Install as a Script in ServerScriptService.
-- Fixed destination only; no arbitrary URL proxy, cookies, credentials or JS.
local HTTP=game:GetService("HttpService")
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local old=RS:FindFirstChild("LunarHTTPS")
if old then old:Destroy() end
local remote=Instance.new("RemoteFunction")
remote.Name="LunarHTTPS"
local URL="https://example.com/"
local last={}
local cache=nil
local cachedAt=0
local busy=false
Players.PlayerRemoving:Connect(function(p) last[p]=nil end)
remote.OnServerInvoke=function(player,url)
 if type(url)~="string" or url~=URL then return {ok=false,error="Address not permitted"} end
 local now=os.clock()
 if now-(last[player] or -100)<3 then return {ok=false,error="Wait before refreshing"} end
 last[player]=now
 if cache and now-cachedAt<45 then return cache end
 if busy then return {ok=false,error="Request in progress; try again shortly"} end
 if not HTTP.HttpEnabled then return {ok=false,error="Enable HTTP Requests in Studio settings"} end
 busy=true
 local ok,res=pcall(function()
  return HTTP:RequestAsync({Url=URL,Method="GET",Headers={Accept="text/html"}})
 end)
 busy=false
 if not ok then return {ok=false,error="HTTPS transport failed"} end
 if not res.Success then return {ok=false,error="HTTP status "..tostring(res.StatusCode)} end
 local content=""
 for k,v in pairs(res.Headers or {}) do if tostring(k):lower()=="content-type" then content=tostring(v):lower() end end
 if not content:find("text/html",1,true) then return {ok=false,error="Response is not HTML"} end
 if type(res.Body)~="string" or #res.Body>65536 then return {ok=false,error="Document exceeds limit"} end
 cache={ok=true,status=res.StatusCode,body=res.Body};cachedAt=os.clock()
 return cache
end
remote.Parent=RS
