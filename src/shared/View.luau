local Input=game:GetService("UserInputService");local Gui=game:GetService("GuiService");local U=require(script.Parent.Util);local VectorCursor=require(script.Parent.VectorCursor)
local CursorTrail=require(script.Parent.CursorTrail)
local V={};V.__index=V
-- A legacy Shift Lock preference only indicates availability, not active capture.
-- Respect an actually centered mouse that AETHER does not own.
function V:nativeLockAvailable()
 if self.mouse~=nil or self.lockHum~=nil then return false end
 return Input.MouseBehavior==Enum.MouseBehavior.LockCenter
end
function V.new(player,layer)
 local self=setmetatable({player=player,angle=0,clock=0},V)
 -- DevEnableMouseLock is server-controlled. Never swallow keyboard input to disable native lock.
 -- This anchor marks the exact click pixel. Animated skin always rotates AROUND it.
 self.pointer=U.frame(layer,"MouseHotspot",nil,UDim2.fromOffset(1,1),nil,1)
 self.pointer.Active=false;self.pointer.Interactable=false;self.pointer.Visible=false;self.pointer.ZIndex=10
 self.skin=U.frame(self.pointer,"CursorSkin",nil,UDim2.fromOffset(32,32),nil,1)
 self.skin.Active=false;self.skin.Interactable=false;self.skin.ZIndex=10
 self.glyph=VectorCursor.new(self.skin)
 self.image=U.new("ImageLabel",{
  Name="Asset",BackgroundTransparency=1,Active=false,Selectable=false,
  Size=UDim2.fromScale(1,1),ScaleType=Enum.ScaleType.Fit,ZIndex=12
 },self.skin)
 self.motionTrail=CursorTrail.new(layer)
 self.hotspotDebug=U.frame(self.pointer,"HotspotDebug",UDim2.fromOffset(-3,-3),UDim2.fromOffset(7,7),Color3.fromRGB(255,80,85),0)
 self.hotspotDebug.ZIndex=20;self.hotspotDebug.Active=false;self.hotspotDebug.Visible=false
 U.corner(self.hotspotDebug,99)
 return self
end
local function draggingCamera()
 return Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)
end
local function anyMouseHeld()
 return Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or draggingCamera()
end
function V:releaseLock(yieldNative)
 local owned=self.mouse~=nil or self.lockHum~=nil
 self.mouse=nil
 if self.lockHum then
  if self.lockHum.Parent and not self.lockHum.AutoRotate then self.lockHum.AutoRotate=self.auto end
  self.lockHum=nil
 end
 if not owned then return end
 self.shiftReticleActive=false
 self.motionTrail:hide()
 if yieldNative then self.releaseFrames=nil;self.releaseWaitForButtons=nil;return end
 -- Never restore a stale LockCurrentPosition captured during a mouse drag.
 -- Respect a real held camera button; release our own centered capture only.
 local behavior=Input.MouseBehavior
 if behavior==Enum.MouseBehavior.LockCenter then
  Input.MouseBehavior=if draggingCamera() then Enum.MouseBehavior.LockCurrentPosition else Enum.MouseBehavior.Default
 elseif behavior==Enum.MouseBehavior.LockCurrentPosition and not draggingCamera() then
  Input.MouseBehavior=Enum.MouseBehavior.Default
 end
 -- A bounded post-camera handoff prevents the old capture from surviving
 -- the frame in which our lock was released. No synthetic button events.
 self.releaseFrames=2
 self.releaseWaitForButtons=anyMouseHeld()
 -- Hide both cursor layers immediately, including the frame before RenderStepped.
 self:hideCapturedCursor()
end
function V:finishLockRelease()
 if not self.releaseFrames then return end
 if self.mouse or self:nativeLockAvailable() then self.releaseFrames=nil;self.releaseWaitForButtons=nil;return end
 local camera=workspace.CurrentCamera
 if not camera or camera.CameraType~=Enum.CameraType.Custom or self.player.CameraMode==Enum.CameraMode.LockFirstPerson or (camera.CFrame.Position-camera.Focus.Position).Magnitude<=1.1 then
  self.releaseFrames=nil;self.releaseWaitForButtons=nil;return
 end
 -- A held camera button is not a completed handoff. Keep the pending release
 -- until the actual button state is up; do not simulate mouse-up or fight a drag.
 if draggingCamera() or (self.releaseWaitForButtons and anyMouseHeld()) then
  self.releaseWaitForButtons=true
  self.releaseFrames=2
  return
 end
 self.releaseWaitForButtons=nil
 -- Only release a leftover centered capture. A current-position lock may
 -- belong to the game's own input controller.
 if Input.MouseBehavior==Enum.MouseBehavior.LockCenter then Input.MouseBehavior=Enum.MouseBehavior.Default end
 self.releaseFrames-=1
 if self.releaseFrames<=0 then self.releaseFrames=nil end
end
function V:releaseCamera(yieldNative)
 self:releaseLock(yieldNative);if self.cam then local c=self.cam;local b=self.before;if c.Parent then c.FieldOfView=b.fov;c.CameraType=b.kind;if b.subject and b.subject.Parent then c.CameraSubject=b.subject end;if b.kind==Enum.CameraType.Scriptable then c.CFrame=b.cf;c.Focus=b.focus end end;self.player.CameraMode=b.mode;self.cam=nil end
 if self.hum then if self.hum.Parent then self.hum.CameraOffset=self.offset end;self.hum=nil end;self.orbitPos=nil
end
function V:preview(host,s)
 if self.previewHost~=host then
  self.glyph:preview(host)
  if self.previewImage then self.previewImage:Destroy();self.previewImage=nil end
  self.previewHost=host
  if host then
   self.previewImage=U.new("ImageLabel",{Name="ImportedCursorPreview",BackgroundTransparency=1,Active=false,Selectable=false,Size=UDim2.fromScale(1,1),ScaleType=Enum.ScaleType.Fit},host)
  end
 end
 if self.previewImage then
  local image=s.cursorShape=="Image" and s.image~=""
  self.previewImage.Visible=image
  if image then self.previewImage.Image="rbxassetid://"..s.image end
 end
 if host then
  local animation=if s.reduce then "Off" else (s.cursorAnimation or "Off")
  local t=os.clock()*(s.cursorMotionSpeed or 100)/100
  local rotation=if animation=="Spin" then (t*85)%360
   elseif animation=="Sway" then math.sin(t*2.8)*7 else 0
  local size=if animation=="Pulse" then 60*(1+math.abs(math.sin(t*5))*.11)
   elseif animation=="Breathe" or animation=="Sway" then 60*(1+math.sin(t*3.1)*.045)
   else 60
  host.Rotation=rotation
  host.Size=UDim2.fromOffset(size,size)
 end
end
function V:hideCapturedCursor()
 self.pointer.Visible=false
 self.hotspotDebug.Visible=false
 self.motionTrail:hide()
 if self.icon==nil then self.icon=Input.MouseIconEnabled end
 Input.MouseIconEnabled=false
end
function V:restoreCursor()
 if self.pointer and self.pointer.Parent then self.pointer.Visible=false end
 self.motionTrail:hide()
 if self.icon~=nil then Input.MouseIconEnabled=self.icon;self.icon=nil end
end
-- Local camera-proximity fade: never changes server transparency or collision.
local function cameraFadeCharacter(part)
 local p=part.Parent
 while p and p~=workspace do
  if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return true end
  p=p.Parent
 end
 return false
end
function V:clearCameraFade()
 if not self.cameraFadeParts then return end
 for p,entry in pairs(self.cameraFadeParts) do
  if p.Parent and math.abs(p.LocalTransparencyModifier-entry.last)<.001 then
   p.LocalTransparencyModifier=entry.base
  end
 end
 table.clear(self.cameraFadeParts)
 self.cameraFadeAt=nil
end
function V:cameraFadeStep(s,dt,active)
 local camera=workspace.CurrentCamera
 local char=self.player.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not s.cameraNearFade or not active or not camera or not hum or hum.Health<=0 or camera.CameraSubject~=hum then
  self:clearCameraFade();return
 end
 self.cameraFadeParts=self.cameraFadeParts or {}
 local entries=self.cameraFadeParts
 local radius=math.clamp(s.cameraFadeDistance or 3,1,6)
 local strength=math.clamp((s.cameraFadeAmount or 80)/100,0,.95)
 local now=os.clock()
 if not self.cameraFadeAt or now>=self.cameraFadeAt then
  self.cameraFadeAt=now+.05
  for _,entry in pairs(entries) do entry.target=0 end
  if not self.cameraFadeParams then
   local params=OverlapParams.new()
   params.FilterType=Enum.RaycastFilterType.Exclude
   params.MaxParts=48
   params.RespectCanCollide=true
   self.cameraFadeParams=params
  end
  local params=self.cameraFadeParams
  params.FilterDescendantsInstances={char}
  local pos=camera.CFrame.Position
  for _,p in ipairs(workspace:GetPartBoundsInRadius(pos,radius,params)) do
   if not p.CanCollide or p.Transparency>=.98 or cameraFadeCharacter(p) then continue end
   local localPos=p.CFrame:PointToObjectSpace(pos)
   local h=p.Size*.5
   local closest=Vector3.new(math.clamp(localPos.X,-h.X,h.X),math.clamp(localPos.Y,-h.Y,h.Y),math.clamp(localPos.Z,-h.Z,h.Z))
   local delta=p.CFrame:PointToWorldSpace(closest)-pos
   local distance=delta.Magnitude
   if distance>=radius then continue end
   local q=math.clamp(1-distance/radius,0,1)
   q=q*q*(3-2*q)
   local entry=entries[p]
   if not entry then
    local base=p.LocalTransparencyModifier
    entry={base=base,last=base,amount=0,target=0}
    entries[p]=entry
   end
   entry.target=q*strength
   -- Reach the camera's normal occlusion threshold before touching a nearby surface.
   if distance<=radius*.65 and strength>=.35 then entry.target=math.max(entry.target,.35) end
   if distance<=.55 and strength>=.35 then entry.amount=math.max(entry.amount,.35) end
  end
  -- Retain the fade only for previously nearby obstacles still between the
  -- camera and its subject, avoiding a fade/zoom oscillation after crossing.
  if next(entries) and (camera.Focus.Position-pos).Magnitude>1.1 then
   for _,p in ipairs(camera:GetPartsObscuringTarget({camera.Focus.Position},{char})) do
    local entry=entries[p]
    if entry and entry.amount>=.25 then entry.target=math.max(entry.target,strength) end
   end
  end
 end
 local k=if s.reduce then 1 else 1-math.exp(-math.clamp(dt or 0,0,.1)*22)
 for p,entry in pairs(entries) do
  if not p.Parent then entries[p]=nil;continue end
  local current=p.LocalTransparencyModifier
  if math.abs(current-entry.last)>.001 then entry.base=current end
  entry.amount+=(entry.target-entry.amount)*k
  if entry.target==0 and entry.amount<.005 then
   p.LocalTransparencyModifier=entry.base
   entries[p]=nil
  else
   local value=entry.base+(1-entry.base)*entry.amount
   p.LocalTransparencyModifier=value
   entry.last=value
  end
 end
end
function V:destroy()
 self:clearCameraFade()
 self:releaseCamera()
 self:restoreCursor()
 if self.previewImage then self.previewImage:Destroy();self.previewImage=nil end
 self.glyph:destroy()
 self.motionTrail:destroy()
 self.pointer:Destroy()
end
-- Keep the real click hotspot and the visual pointer aligned.
-- This function runs in a separate, cheap render callback so complex SVG work
-- and HUD updates cannot defer the position assignment.
function V:cursorStep(s)
 self:finishLockRelease()
 local image=s.cursorShape=="Image"
 local camera=workspace.CurrentCamera
 local thirdPerson=camera and (camera.CFrame.Position-camera.Focus.Position).Magnitude>1.1
 local ownsLock=self.mouse~=nil and self.lockHum~=nil
 local locked=thirdPerson and ownsLock and Input.MouseBehavior==Enum.MouseBehavior.LockCenter and Input.MouseEnabled and not Gui.MenuIsOpen and not self.menuOpen and not Input:GetFocusedTextBox() and Input:GetLastInputType()~=Enum.UserInputType.Touch
 self.shiftReticleActive=locked==true
 local desktopMouse=Input.MouseEnabled and Input:GetLastInputType()~=Enum.UserInputType.Touch
 local handoff=self.releaseFrames~=nil
 local cameraDrag=draggingCamera() and Input.MouseBehavior~=Enum.MouseBehavior.Default
 local show=s.cursor and not locked and desktopMouse and not Gui.MenuIsOpen
  and (not image or s.image~="")
 -- A locked mouse has no free pointer position. Never draw our skin or trail
 -- during the release handoff or a held camera drag.
 if desktopMouse and not Gui.MenuIsOpen and not Input:GetFocusedTextBox() and (locked or handoff or cameraDrag) then
  self:hideCapturedCursor()
  return
 end
 if not show then self:restoreCursor();return end
 -- Prepare the visible artwork first. If an imported asset has not loaded,
 -- keep the original cursor instead of leaving the player with no pointer.
 self.image.Visible=image
 if image then
  local asset="rbxassetid://"..s.image
  if self.image.Image~=asset then self.image.Image=asset end
  if not self.image.IsLoaded then self:restoreCursor();return end
 end
 self.glyph:step(s,os.clock())

 -- GetMouseLocation is screen-relative; AbsolutePosition is CoreUISafeInsets-
 -- relative even when ScreenInsets=None. Convert both to the same space once.
 local mouse=Input:GetMouseLocation()
 local inset=Gui:GetGuiInset()
 local origin=self.pointer.Parent.AbsolutePosition
 local hit=mouse-inset-origin+Vector2.new(s.cursorOffsetX or 0,s.cursorOffsetY or 0)
 self.pointer.Position=UDim2.fromOffset(hit.X,hit.Y)

 local hx,hy=self.glyph:hotspot(s)

 local anim=if s.reduce then "Off" else (s.cursorAnimation or "Off")
 local t=os.clock()*(s.cursorMotionSpeed or 100)/100
 local angle=0;local zoom=1
 if anim=="Sway" then
  angle=math.sin(t*2.8)*7
  zoom=1+math.sin(t*3.1)*.035
 elseif anim=="Breathe" then
  zoom=1+math.sin(t*3.3)*.06
 elseif anim=="Spin" then
  angle=(t*85)%360
 elseif anim=="Pulse" then
  zoom=1+math.abs(math.sin(t*5))*.11
 end
 local size=s.cursorSize*zoom
 self.skin.Size=UDim2.fromOffset(size,size)
 self.skin.Rotation=angle
 -- The Roblox Frame rotates about its CENTER, not AnchorPoint. Counter-rotate
 -- the center offset so the image's click hotspot remains fixed on the real pixel.
 local dx=(hx-.5)*size
 local dy=(hy-.5)*size
 local rad=math.rad(angle)
 local cx=dx*math.cos(rad)-dy*math.sin(rad)
 local cy=dx*math.sin(rad)+dy*math.cos(rad)
 self.skin.Position=UDim2.fromOffset(-cx-size*.5,-cy-size*.5)
 self.pointer.Visible=true
 self.hotspotDebug.Visible=s.cursorDebug==true
 -- Only suppress the native cursor after the custom cursor is ready and placed.
 if self.icon==nil then self.icon=Input.MouseIconEnabled end
 Input.MouseIconEnabled=false
 if s.cursorTrail and not s.reduce then
  self.motionTrail:step(hit,s,os.clock())
 else self.motionTrail:hide() end
end
function V:step(s,hum,menu,dt,t,aimStep)
 self.menuOpen=menu
 local camera=workspace.CurrentCamera
 local hrp=hum and hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
 local native=self:nativeLockAvailable()
 local nativeOwnsFollow=native and s.lock and s.cameraMode=="Follow"
 local requested=s.lock and s.cameraMode=="Follow" and not native
 local enabled=(s.camera or requested) and hrp and hum.Health>0 and camera and not nativeOwnsFollow
 self.lockOwner=if s.lock and nativeOwnsFollow then "Waiting for Roblox Shift Lock off" elseif nativeOwnsFollow then "Roblox" elseif requested then "AETHER" else "None"
 if self.cam and (not enabled or self.cam~=camera or self.hum~=hum) then self:releaseCamera(native) end
 -- M2 belongs to the game. While it is held, do not force camera type,
 -- camera subject, mouse behavior or character orientation. Keep an existing
 -- lock's bookkeeping so the normal AETHER controller can resume on release.
 if not menu and Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
  self.settings=s
  return
 end
 if enabled then
  if not self.cam then self.cam=camera;self.before={fov=camera.FieldOfView,mode=self.player.CameraMode,kind=camera.CameraType,subject=camera.CameraSubject,cf=camera.CFrame,focus=camera.Focus};self.hum=hum;self.offset=hum.CameraOffset end
  local thirdPerson=(camera.CFrame.Position-camera.Focus.Position).Magnitude>1.1
  local lock=requested and thirdPerson and not hum.Sit and not menu and not Gui.MenuIsOpen and Input:GetFocusedTextBox()==nil and Input.MouseEnabled and Input:GetLastInputType()~=Enum.UserInputType.Touch
  -- Yield to a game-owned centered mouse rather than acquiring another lock.
  if lock and not self.mouse and (Input.MouseBehavior~=Enum.MouseBehavior.Default or draggingCamera() or self.releaseFrames~=nil) then lock=false end
  if self.player.CameraMode~=Enum.CameraMode.Classic then self.player.CameraMode=Enum.CameraMode.Classic end
  local k=if s.reduce or s.follow==0 then 1 else 1-math.exp(-dt*1000/s.follow)
  if s.camera then camera.FieldOfView+=(s.fov-camera.FieldOfView)*k end
  local dest=self.offset+Vector3.new(if lock then s.shoulder/10 else 0,if s.camera then s.cameraHeight/10 else 0,0)
  if s.cameraMode=="Orbit" then
   hum.CameraOffset=hum.CameraOffset:Lerp(dest,k)
   self:releaseLock();camera.CameraType=Enum.CameraType.Scriptable;local center=hrp.Position+Vector3.new(0,1+s.cameraHeight/10,0);self.angle+=if s.reduce then 0 else math.rad(s.orbitSpeed)*dt
   local desired=Vector3.new(math.sin(self.angle)*s.radius,s.radius*.25,math.cos(self.angle)*s.radius);local params=self.ray or RaycastParams.new();self.ray=params;params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={hum.Parent}
   local hit=workspace:Raycast(center,desired,params);local pos=center+desired.Unit*(if hit then math.max(.4,hit.Distance-.28) else desired.Magnitude);self.orbitPos=if hit then pos else (self.orbitPos or pos):Lerp(pos,k);camera.CFrame=CFrame.lookAt(self.orbitPos,center);camera.Focus=CFrame.new(center)
  else
   if camera.CameraType~=Enum.CameraType.Custom then camera.CameraType=Enum.CameraType.Custom end;camera.CameraSubject=hum;self.orbitPos=nil
   local heading=if aimStep and not menu then aimStep(lock) else nil
   local bodyAim=typeof(heading)=="Vector3" and heading.Magnitude>.01 and not hum.Sit
   local cameraLook=camera.CFrame.LookVector*Vector3.new(1,0,1)
   if lock then
    if not self.mouse then self.mouse=Enum.MouseBehavior.Default;self.lockHum=hum;self.auto=hum.AutoRotate;self.releaseFrames=nil;self.releaseWaitForButtons=nil end
    Input.MouseBehavior=Enum.MouseBehavior.LockCenter;hum.AutoRotate=false
   else self:releaseLock(native) end
   local look=if bodyAim then heading else cameraLook
   if (lock or bodyAim) and look.Magnitude>.01 and not hum.Sit then
    local oldWorld=hrp.CFrame:VectorToWorldSpace(hum.CameraOffset)
    local rotation=CFrame.lookAt(Vector3.zero,look)
    -- Shoulder offset is normally root-relative. Convert via camera yaw so
    -- turning only the avatar cannot swing the native camera around its focus.
    local offsetBasis=if lock and cameraLook.Magnitude>.01 then CFrame.lookAt(Vector3.zero,cameraLook) else rotation
    local worldOffset=oldWorld:Lerp(offsetBasis:VectorToWorldSpace(dest),k)
    hrp.CFrame=CFrame.new(hrp.Position)*rotation
    hum.CameraOffset=rotation:VectorToObjectSpace(worldOffset)
   else
    hum.CameraOffset=hum.CameraOffset:Lerp(dest,k)
   end
  end
 elseif aimStep and not nativeOwnsFollow and not menu then
  local heading=aimStep(false)
  if hrp and hum and not hum.Sit and typeof(heading)=="Vector3" and heading.Magnitude>.01 then
   hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position+heading)
  end
 end
 -- Rasterization and gradient work is independent of pointer position.
 if self.previewHost and not self.pointer.Visible then self.glyph:step(s,os.clock()) end
 self.settings=s
end
return V