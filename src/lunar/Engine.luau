-- Lunar Engine 0.1: original Luau implementation, inspired by browser pipelines.
-- Bounded local HTML/CSS subset. No scripts, network, or external resources.
local E={}
local function trim(s) return (s:match("^%s*(.-)%s*$") or "") end
local entities={amp="&",lt="<",gt=">",quot='"',apos="'",nbsp=" "}
local function decode(s)
 return (s:gsub("&([#%w]+);",function(k)
  if entities[k] then return entities[k] end
  local n=if k:sub(1,2):lower()=="#x" then tonumber(k:sub(3),16) elseif k:sub(1,1)=="#" then tonumber(k:sub(2)) else nil
  if n and n>0 and n<=0x10ffff and not (n>=0xd800 and n<=0xdfff) then return utf8.char(n) end
  return "&"..k..";"
 end))
end
local void={br=true,hr=true,img=true,input=true,meta=true,link=true,area=true,base=true,col=true,embed=true,param=true,source=true,track=true,wbr=true}
local hidden={script=true,iframe=true,object=true,embed=true,template=true}
local function attributes(s)
 local a={};local i=1
 while i<=#s do
  local first,last,k=s:find("^%s*([%w_:%-]+)",i)
  if not first then break end
  i=last+1;k=k:lower()
  local eq=s:find("^%s*=%s*",i)
  if eq then
   local _,finish=s:find("^%s*=%s*",i);i=finish+1
   local q=s:sub(i,i)
   if q=='"' or q=="'" then
    local j=s:find(q,i+1,true) or (#s+1);a[k]=decode(s:sub(i+1,j-1));i=j+1
   else
    local v=s:match("^([^%s>]+)",i) or "";a[k]=decode(v);i+=#v
   end
  else a[k]="" end
 end
 return a
end
function E.parse(html)
 assert(type(html)=="string","HTML must be text")
 assert(#html<=65536,"Document exceeds 64 KB")
 local root={tag="#document",attrs={},children={}}
 local stack={root};local i=1;local count=1;local styles={}
 local function add(node)
  count+=1;assert(count<=1000,"Document node limit")
  local p=stack[#stack];node.parent=p;table.insert(p.children,node)
 end
 while i<=#html do
  if html:sub(i,i+3)=="<!--" then
   local j=html:find("-->",i+4,true);i=j and j+3 or #html+1
  elseif html:sub(i,i)=="<" then
   local j=i+1;local quote=nil
   while j<=#html do
    local c=html:sub(j,j)
    if quote then if c==quote then quote=nil end
    elseif c=='"' or c=="'" then quote=c elseif c==">" then break end
    j+=1
   end
   if j>#html then add({tag="#text",text=decode(html:sub(i)),attrs={},children={}});break end
   local raw=trim(html:sub(i+1,j-1));i=j+1
   local closing,name=raw:match("^(/?)([%a][%w:%-]*)")
   if name then
    name=name:lower()
    if closing=="/" then
     for k=#stack,2,-1 do if stack[k].tag==name then while #stack>=k do table.remove(stack) end;break end end
    elseif name=="style" or hidden[name] then
     local _,endStart=html:lower():find("</"..name.."%s*>",i)
     local begin=html:lower():find("</"..name.."%s*>",i)
     if name=="style" then table.insert(styles,html:sub(i,(begin or #html+1)-1)) end
     i=endStart and endStart+1 or #html+1
    else
     local rest=raw:sub(#name+1)
     local selfClosing=rest:match("/%s*$")~=nil
     if selfClosing then rest=rest:gsub("/%s*$","") end
     -- Limited optional end tags for common lists and paragraphs.
     if (name=="li" or name=="p") and stack[#stack].tag==name then table.remove(stack) end
     local node={tag=name,attrs=attributes(rest),children={}};add(node)
     if not void[name] and not selfClosing then assert(#stack<40,"Document nesting limit");table.insert(stack,node) end
    end
   end
  else
   local j=html:find("<",i,true) or #html+1
   add({tag="#text",text=decode(html:sub(i,j-1)),attrs={},children={}});i=j
  end
 end
 return root,table.concat(styles,"\n"),count
end
local allowed={color=true,["background-color"]=true,background=true,["font-size"]=true,["font-weight"]=true,["font-family"]=true,["text-align"]=true,["border-radius"]=true,padding=true,margin=true,["margin-top"]=true,["margin-bottom"]=true,["border-color"]=true,["border-width"]=true,display=true,["white-space"]=true,gap=true}
local function decl(s)
 local d={}
 for k,v in s:gmatch("([%w%-]+)%s*:%s*([^;]+)") do
  k=k:lower();if allowed[k] then d[k]=trim(v) end
 end
 return d
end
local function compound(s)
 if s=="*" then return {score=0} end
 local tag=s:match("^[%a][%w%-]*")
 local p=tag and #tag+1 or 1
 local spec={tag=tag and tag:lower(),classes={},score=tag and 1 or 0}
 while p<=#s do
  local mark,k=s:match("^([.#])([%w_%-]+)",p)
  if not mark then return nil end
  if mark=="#" then spec.id=k;spec.score+=100 else table.insert(spec.classes,k);spec.score+=10 end
  p+=#k+1
 end
 return spec
end
function E.styles(css)
 local rules={}
 css=css:gsub("/%*.-%*/","")
 for selector,body in css:gmatch("([^{}]+){([^{}]*)}") do
  for sel in selector:gmatch("[^,]+") do
   local parts={};local score=0;local valid=true
   for token in trim(sel):gmatch("%S+") do
    local p=compound(token);if not p then valid=false;break end
    score+=p.score;table.insert(parts,p)
   end
   if valid and #parts>0 then table.insert(rules,{parts=parts,score=score,values=decl(body)}) end
   if #rules>=300 then return rules end
  end
 end
 return rules
end
local function matches(n,p)
 if not n or n.tag:sub(1,1)=="#" then return false end
 if p.tag and n.tag~=p.tag then return false end
 if p.id and n.attrs.id~=p.id then return false end
 local classes={};for k in (n.attrs.class or ""):gmatch("%S+") do classes[k]=true end
 for _,k in ipairs(p.classes or {}) do if not classes[k] then return false end end
 return true
end
local function selector(n,parts)
 if not matches(n,parts[#parts]) then return false end
 local p=n.parent
 for i=#parts-1,1,-1 do
  while p and not matches(p,parts[i]) do p=p.parent end
  if not p then return false end;p=p.parent
 end
 return true
end
local inherited={color=true,["font-size"]=true,["font-weight"]=true,["font-family"]=true,["text-align"]=true,["white-space"]=true}
local headings={h1=30,h2=25,h3=20,h4=18,h5=16,h6=14}
function E.compute(root,rules)
 local function walk(n,parent)
  local s={color="#eee8fa",["font-size"]="15px",["font-family"]="sans-serif"}
  if parent then for k in pairs(inherited) do if parent[k] then s[k]=parent[k] end end end
  if headings[n.tag] then s["font-size"]=tostring(headings[n.tag]).."px";s["font-weight"]="bold";s["margin-bottom"]="8px" end
  if n.tag=="p" or n.tag=="li" then s["margin-bottom"]="8px" end
  if n.tag=="strong" or n.tag=="b" then s["font-weight"]="bold" end
  if n.tag=="a" then s.color="#bea4ff" end
  if n.tag=="pre" or n.tag=="code" then s["font-family"]="monospace" end
  if n.tag=="pre" then s["white-space"]="pre-wrap" end
  local weight={}
  for i,r in ipairs(rules) do
   if selector(n,r.parts) then
    local rank=r.score*1000+i
    for k,v in pairs(r.values) do if not weight[k] or rank>=weight[k] then s[k]=v;weight[k]=rank end end
   end
  end
  for k,v in pairs(decl(n.attrs.style or "")) do s[k]=v end
  n.style=s
  for _,c in ipairs(n.children) do walk(c,s) end
 end
 walk(root,nil);return root
end
local colors={white="#ffffff",black="#000000",red="#ff0000",blue="#0000ff",green="#008000",purple="#800080",gray="#808080",grey="#808080",yellow="#ffff00"}
local function color(s,fallback)
 s=trim((s or ""):lower());s=colors[s] or s
 if s:match("^#%x%x%x$") then s="#"..s:sub(2,2):rep(2)..s:sub(3,3):rep(2)..s:sub(4,4):rep(2) end
 if s:match("^#%x%x%x%x%x%x$") then return Color3.fromRGB(tonumber(s:sub(2,3),16),tonumber(s:sub(4,5),16),tonumber(s:sub(6,7),16)) end
 local a,b,c=s:match("^rgb%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)$")
 if a then return Color3.fromRGB(math.clamp(tonumber(a),0,255),math.clamp(tonumber(b),0,255),math.clamp(tonumber(c),0,255)) end
 return fallback
end
local function px(s,default,max)
 local v=tonumber((s or ""):match("^%s*([%d.%-]+)px%s*$") or trim(s or ""))
 return math.clamp(v or default,0,max or 80)
end
local inline={["#text"]=true,span=true,b=true,strong=true,i=true,em=true,code=true,small=true,br=true,a=true}
local skip={head=true,title=true,meta=true,link=true,script=true,style=true}
local function textOf(n)
 if n.tag=="#text" then return n.text end
 if n.tag=="br" then return "\n" end
 local t={};for _,c in ipairs(n.children) do if not skip[c.tag] then table.insert(t,textOf(c)) end end;return table.concat(t)
end
function E.title(root)
 local function find(n) if n.tag=="title" then return trim(textOf(n)) end;for _,c in ipairs(n.children) do local t=find(c);if t then return t end end end
 return find(root)
end
-- Native block layout via AutomaticSize and vertical list flow.
-- Inline runs are coalesced; nested inline link/style fidelity is intentionally limited.
function E.render(root,host,onLink)
 local function new(class,parent,props)
  local o=Instance.new(class);for k,v in pairs(props) do o[k]=v end;o.Parent=parent;return o
 end
 local function flow(parent,gap)
  new("UIListLayout",parent,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,gap or 0)})
 end
 local function box(parent,s,order)
  local outer=new("Frame",parent,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=order,BorderSizePixel=0})
  local p=px(s.padding,0,48)
  local m=px(s.margin,0,40)
  local mt=px(s["margin-top"],m,40);local mb=px(s["margin-bottom"],m,40)
  new("UIPadding",outer,{PaddingTop=UDim.new(0,mt),PaddingBottom=UDim.new(0,mb),PaddingLeft=UDim.new(0,m),PaddingRight=UDim.new(0,m)})
  local bg=color(s["background-color"] or s.background,nil)
  local inner=new("Frame",outer,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=bg or Color3.new(),BackgroundTransparency=bg and 0 or 1,BorderSizePixel=0})
  if p>0 then new("UIPadding",inner,{PaddingTop=UDim.new(0,p),PaddingBottom=UDim.new(0,p),PaddingLeft=UDim.new(0,p),PaddingRight=UDim.new(0,p)}) end
  local r=px(s["border-radius"],0,32);if r>0 then new("UICorner",inner,{CornerRadius=UDim.new(0,r)}) end
  local bw=px(s["border-width"],0,6);if bw>0 then new("UIStroke",inner,{Thickness=bw,Color=color(s["border-color"],Color3.fromRGB(90,80,112))}) end
  flow(inner,px(s.gap,3,24));return inner
 end
 local function text(parent,value,s,order,href)
  if s["white-space"]~="pre-wrap" and s["white-space"]~="pre" then value=trim(value:gsub("%s+"," ")) end
  if value=="" then return end
  local font=if (s["font-family"] or ""):find("mono",1,true) then Enum.Font.Code elseif s["font-weight"]=="bold" or (tonumber(s["font-weight"]) or 0)>=600 then Enum.Font.GothamBold else Enum.Font.Gotham
  local alignment=if s["text-align"]=="center" then Enum.TextXAlignment.Center elseif s["text-align"]=="right" then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
  local o=new(href and "TextButton" or "TextLabel",parent,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=order,Text=value,RichText=false,TextWrapped=true,TextXAlignment=alignment,TextYAlignment=Enum.TextYAlignment.Top,Font=font,TextSize=px(s["font-size"],15,48),TextColor3=color(s.color,Color3.fromRGB(238,232,250))})
  if href then o.AutoButtonColor=false;o.Activated:Connect(function() onLink(href) end) end
 end
 local renderNode
 renderNode=function(n,parent,order)
  local s=n.style
  if skip[n.tag] or s.display=="none" then return end
  if n.tag=="#text" then text(parent,n.text,s,order);return end
  if n.tag=="a" then text(parent,textOf(n),s,order,n.attrs.href);return end
  if n.tag=="hr" then new("Frame",parent,{Size=UDim2.new(1,0,0,1),LayoutOrder=order,BackgroundColor3=Color3.fromRGB(100,88,128),BorderSizePixel=0});return end
  if n.tag=="img" then text(parent,"[Image: "..(n.attrs.alt or "unavailable").."]",s,order);return end
  if n.tag=="input" then text(parent,"[Form control — not implemented]",s,order);return end
  local container=box(parent,s,order);local sequence=0;local pending={}
  local function flush()
   if #pending>0 then
    sequence+=1;text(container,table.concat(pending),s,sequence);table.clear(pending)
   end
  end
  if n.tag=="li" then table.insert(pending,"• ") end
  for _,c in ipairs(n.children) do
   if not skip[c.tag] and c.style.display~="none" then
    if inline[c.tag] and c.tag~="a" then table.insert(pending,textOf(c))
    else flush();sequence+=1;renderNode(c,container,sequence) end
   end
  end
  flush()
 end
 local document=new("Frame",host,{Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=1})
 flow(document,3)
 for i,n in ipairs(root.children) do renderNode(n,document,i) end
 return document
end
function E.document(html)
 local root,css,count=E.parse(html);local rules=E.styles(css);E.compute(root,rules)
 return root,{nodes=count,rules=#rules,title=E.title(root)}
end
function E.selfTest()
 local root,info=E.document('<html><head><title>Lunar &amp; DOM</title><style>.card { color: #123456; } #x { color: red; }</style></head><body><div class="card" id="x" style="padding: 8px">Hello &lt;world&gt;</div><script>ignored()</script></body></html>')
 local node=root.children[1].children[2].children[1]
 assert(info.title=="Lunar & DOM")
 assert(node.style.color=="red" and node.style.padding=="8px")
 assert(textOf(node)=="Hello <world>")
 assert(#root.children[1].children[2].children==1)
 return true
end
return E
