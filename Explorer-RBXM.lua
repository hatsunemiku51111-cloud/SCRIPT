--[[ RBX Explorer — scanner do workspace do executor | by JXz
 Toque: abrir/expandir | Segurar (ou botão direito): pop-up | RightShift: esconder ]]
local Players, UIS = game:GetService("Players"), game:GetService("UserInputService")
local getasset = getcustomasset or getsynasset
assert(listfiles and isfolder and readfile and writefile and makefolder, "Executor sem funções de arquivo")

local C = {bg=Color3.fromRGB(35,35,38), top=Color3.fromRGB(52,52,57), row=Color3.fromRGB(43,43,47),
 sel=Color3.fromRGB(71,114,179), acc=Color3.fromRGB(235,140,50), txt=Color3.fromRGB(228,228,232), dim=Color3.fromRGB(145,145,152)}
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local function new(class, props, parent)
 local o = Instance.new(class)
 for k,v in pairs(props) do o[k]=v end
 o.Parent = parent
 return o
end
local function frame(p,x,y,w,h,color,r)
 local f = new("Frame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color,BorderSizePixel=0},p)
 if r then new("UICorner",{CornerRadius=UDim.new(0,r)},f) end
 return f
end
local TS = game:GetService("TweenService")
local function tw(o,t,props,style)
 local x=TS:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props); x:Play(); return x
end
local function pop(o) local u=new("UIScale",{Scale=.6},o); tw(u,.35,{Scale=1},Enum.EasingStyle.Back); return u end
local windows = {}
local sizers = setmetatable({},{__mode="k"})
local function label(p,text,props)
 local l = new("TextLabel",{BackgroundTransparency=1,Text=text,TextColor3=C.txt,Font=Enum.Font.GothamMedium,TextSize=14,
  TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},p)
 for k,v in pairs(props or {}) do l[k]=v end
 return l
end
local function glyph(p,kind,x,y,color)
 local g=new("Frame",{Position=UDim2.new(0,x,y,-9),Size=UDim2.fromOffset(18,18),BackgroundTransparency=1},p)
 local function bar(cx,cy,bw,bh,rot,col)
  local f=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(cx,cy),Size=UDim2.fromOffset(bw,bh),Rotation=rot or 0,
   BackgroundColor3=col or color or Color3.new(1,1,1),BorderSizePixel=0},g)
  new("UICorner",{CornerRadius=UDim.new(0,2)},f)
  return f
 end
 local hole=Color3.fromRGB(45,45,50)
 if kind=="close" then bar(9,9,16,3,45); bar(9,9,16,3,-45)
 elseif kind=="pen" then bar(10,8,14,5,-45); bar(4,14,4,4,45); bar(10,17,14,2)
 elseif kind=="move" then bar(7,9,12,3); bar(12,6,8,3,45); bar(12,12,8,3,-45); bar(17,9,2,14)
 elseif kind=="copy" then bar(7,7,11,13); bar(11,11,11,13,0,Color3.fromRGB(150,190,255))
 elseif kind=="folderplus" then bar(5,4,7,3); bar(9,11,17,11); bar(9,11,8,2,0,hole); bar(9,11,2,8,0,hole)
 elseif kind=="fileplus" then bar(9,9,13,17); bar(9,9,8,2,0,hole); bar(9,9,2,8,0,hole)
 elseif kind=="min" then bar(9,13,14,3)
 elseif kind=="down" then bar(9,6,4,10); bar(6,9,8,3,45); bar(12,9,8,3,-45); bar(9,16,16,3); bar(2,13,3,6); bar(16,13,3,6)
 elseif kind=="right" then bar(9,6,9,3,45); bar(9,12,9,3,-45)
 elseif kind=="open_" then bar(6,9,9,3,45); bar(12,9,9,3,-45)
 elseif kind=="check" then bar(5,11,7,3,45); bar(11,9,12,3,-50)
 elseif kind=="multi" then bar(7,7,11,11); bar(11,11,11,11,0,Color3.fromRGB(150,190,255)); bar(9,13,4,2,45,hole); bar(13,11,7,2,-50,hole)
 elseif kind=="eye" then bar(9,9,18,11); bar(9,9,9,9,0,hole); bar(9,9,5,5)
 elseif kind=="props" then for i=0,2 do bar(9,3+i*6,16,2); bar(i==1 and 12 or 5,3+i*6,4,6) end
 elseif kind=="trash" then bar(9,4,15,2); bar(9,2,6,2); bar(9,11,11,12); bar(7,11,2,8,0,hole); bar(11,11,2,8,0,hole)
 elseif kind=="game" then bar(9,10,18,11); bar(5,10,6,2,0,hole); bar(5,10,2,6,0,hole); bar(13,8,3,3,0,hole); bar(14,12,3,3,0,hole)
 elseif kind=="globe" then bar(9,9,16,16); bar(9,9,2,16,0,hole); bar(9,9,16,2,0,hole); bar(9,5,12,1,0,hole); bar(9,13,12,1,0,hole)
 end
 return g
end
local function button3D(p,text,w,h,color,cb)
 local base = new("Frame",{Size=UDim2.fromOffset(w,h),BackgroundColor3=color:Lerp(Color3.new(),.5),BorderSizePixel=0},p)
 new("UICorner",{CornerRadius=UDim.new(0,6)},base)
 local b = new("TextButton",{Size=UDim2.new(1,0,1,-3),BackgroundColor3=color,Text=text,TextColor3=C.txt,Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=false},base)
 new("UICorner",{CornerRadius=UDim.new(0,6)},b)
 new("UIGradient",{Rotation=90,Color=ColorSequence.new(Color3.new(1,1,1),rgb(190,190,190))},b)
 b.MouseButton1Down:Connect(function() tw(b,.08,{Position=UDim2.fromOffset(0,3)}) end)
 b.MouseButton1Up:Connect(function() tw(b,.3,{Position=UDim2.new()},Enum.EasingStyle.Back) end)
 b.MouseEnter:Connect(function() tw(b,.15,{BackgroundColor3=color:Lerp(Color3.new(1,1,1),.15)}) end)
 b.MouseLeave:Connect(function() tw(b,.2,{BackgroundColor3=color,Position=UDim2.new()}) end)
 b.Activated:Connect(cb)
 return base,b
end

-- ÍCONES (só frames)
local function icon(p,kind,x)
 local i = frame(p,x,4,20,20,C.bg); i.BackgroundTransparency=1
 if kind=="world" then
  frame(i,2,2,16,16,rgb(70,150,230),8); frame(i,5,5,6,5,rgb(90,200,110),2); frame(i,10,11,5,4,rgb(90,200,110),2)
 elseif kind=="light" then
  frame(i,5,2,10,11,rgb(255,210,80),5); frame(i,7,13,6,3,C.dim,1); frame(i,8,17,4,2,C.dim,1)
 elseif kind=="players" then
  frame(i,6,2,8,8,rgb(255,190,140),4); frame(i,3,11,14,8,rgb(80,150,230),4)
 elseif kind=="storage" then
  for n=0,2 do frame(i,3,2+n*6,14,5,rgb(200,90,90),2); frame(i,13,4+n*6,2,1,Color3.new(1,1,1)) end
 elseif kind=="folder" then
  frame(i,2,4,8,4,rgb(190,140,60),2); frame(i,2,6,16,11,rgb(190,140,60),2); frame(i,2,9,16,9,rgb(240,190,90),2)
 elseif kind=="model" then
  for _,d in ipairs({{6,1,rgb(120,190,255)},{1,10,rgb(70,140,225)},{11,10,rgb(45,100,180)}}) do frame(i,d[1],d[2],8,8,d[3],2) end
 elseif kind=="part" then
  frame(i,6,2,12,12,rgb(120,125,135),2); frame(i,2,6,12,12,rgb(185,190,200),2)
 elseif kind=="script" or kind=="file" then
  frame(i,4,1,13,18,kind=="script" and rgb(235,235,240) or rgb(160,160,168),2)
  for n=0,3 do frame(i,6,5+n*3,n%2==0 and 9 or 6,1,kind=="script" and rgb(60,110,200) or C.row) end
 elseif kind=="gui" then
  frame(i,1,3,18,14,rgb(170,110,230),2); frame(i,3,7,14,8,C.bg); frame(i,5,9,7,2,rgb(170,110,230))
 elseif kind=="sound" then
  frame(i,3,12,6,6,C.acc,3); frame(i,7,3,2,12,C.acc); frame(i,9,3,7,3,C.acc,1)
 elseif kind=="image" then
  frame(i,2,3,16,14,rgb(80,180,120),2); frame(i,5,6,4,4,rgb(255,230,120),2); frame(i,8,11,7,4,rgb(35,110,70),2)
 else
  local d=frame(i,4,4,12,12,C.dim,3); d.Rotation=45
 end
 for _,c in ipairs(i:GetChildren()) do
  if c:IsA("Frame") then new("UIGradient",{Rotation=90,Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(175,175,185))},c) end
 end
 new("UIScale",{Scale=1.1},i)
 return i
end

local old = (gethui and gethui() or game:GetService("CoreGui")):FindFirstChild("RBXExplorer")
if old then old:Destroy() end
local gui = new("ScreenGui",{Name="RBXExplorer",ResetOnSpawn=false,DisplayOrder=999,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},
 gethui and gethui() or game:GetService("CoreGui"))

gui.IgnoreGuiInset = true
pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
pcall(function() gui.ClipToDeviceSafeArea = false end)

-- IDIOMAS: PT-BR | EN | ES
local LANGS,lang={"PT-BR","EN","ES"},2
local DICT={
 ["Baixar selecionados"]={"Download selected","Descargar selección"},["Limpar"]={"Clear","Limpiar"},["Baixar"]={"Download","Descargar"},
 ["Multiselect"]={"Multiselect","Multiselección"},["Abrir"]={"Open","Abrir"},["Propriedades"]={"Properties","Propiedades"},
 ["Excluir"]={"Delete","Eliminar"},["Tocar de novo p/ excluir"]={"Tap again to delete","Toca otra vez"},["Cancelar"]={"Cancel","Cancelar"},
 ["Renomear"]={"Rename","Renombrar"},["Mover"]={"Move","Mover"},["Nova pasta"]={"New folder","Nueva carpeta"},
 ["Novo arquivo"]={"New file","Nuevo archivo"},["Mover para"]={"Move to","Mover a"},["Copiar para"]={"Copy to","Copiar a"},
 ["Salvar"]={"Save","Guardar"},["Salvo"]={"Saved","Guardado"},["Feito"]={"Done","Listo"},["Nome inválido"]={"Invalid name","Nombre no válido"},
 ["Confirmar?"]={"Confirm?","¿Confirmar?"},
 ["Caminho"]={"Path","Ruta"},["Tipo"]={"Type","Tipo"},["Tamanho"]={"Size","Tamaño"},["Pasta"]={"Folder","Carpeta"},
 ["Buscar..."]={"Search...","Buscar..."},["Outros serviços"]={"Other services","Otros servicios"},["Atualizar"]={"Refresh","Actualizar"},
 ["Centralizar"]={"Center","Centrar"},["Girar"]={"Spin","Girar"},["< Anterior"]={"< Previous","< Anterior"},["Próxima >"]={"Next >","Siguiente >"},
 ["Mostrar mais"]={"Show more","Ver más"},["Copiar"]={"Copy","Copiar"},["Copiado"]={"Copied","Copiado"},["Play/Pausa"]={"Play/Pause","Play/Pausa"},["Parar"]={"Stop","Detener"},
 ["Carregando..."]={"Loading...","Cargando..."},["Não foi possível carregar o áudio"]={"Could not load audio","No se pudo cargar el audio"},
 ["Loop ligado"]={"Loop on","Bucle activado"},["Loop desligado"]={"Loop off","Bucle desactivado"},
 ["Segure um item para selecionar"]={"Hold an item to select","Mantén un elemento para seleccionar"},
 ["Erro ao ler arquivo"]={"Error reading file","Error al leer el archivo"},
 ["Execute o script de novo para reabrir"]={"Run the script again to reopen","Ejecuta el script otra vez"},
}
local PARTS={
 {"^(%d+) itens$","%1 items","%1 elementos"},{"^(%d+) marc%.$","%1 sel.","%1 marc."},
 {"^Não renderizou:","Could not render:","No se pudo renderizar:"},
 {"^Falhou:","Failed:","Falló:"},{"^Salvo, mas com erro:","Saved with error:","Guardado con error:"},
 {"^Baixados:","Downloaded:","Descargados:"},{"| Falhas:","| Failed:","| Fallos:"},{"pasta Downloads","Downloads folder","carpeta Downloads"},
 {"download do jogo só em jogos seus","game download only in your games","descarga solo en tus juegos"},
 {"^Excluído:","Deleted:","Eliminado:"},{"^Falha ao excluir:","Delete failed:","Error al eliminar:"},
 {"^Propriedades -","Properties -","Propiedades -"},
}
local function tr(t)
 if lang==1 then return t end
 if DICT[t] then return DICT[t][lang-1] end
 for _,p in ipairs(PARTS) do t=t:gsub(p[1],p[lang]) end
 return t
end
local hooked={}
gui.DescendantAdded:Connect(function(o)
 if not (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) or o.Font==Enum.Font.Code then return end
 local prop=o:IsA("TextBox") and "PlaceholderText" or "Text"
 local src=o[prop]
 local function apply() local v=tr(src); if o[prop]~=v then o[prop]=v end end
 o:GetPropertyChangedSignal(prop):Connect(function() if o[prop]~=tr(src) then src=o[prop]; apply() end end)
 hooked[o]=apply
 o.Destroying:Connect(function() hooked[o]=nil end)
 apply()
end)

local function toast(msg)
 local t = frame(gui,0,0,300,38,C.top,8); t.AnchorPoint=Vector2.new(.5,1); t.Position=UDim2.new(.5,0,1,60); t.ZIndex=60
 tw(t,.45,{Position=UDim2.new(.5,0,1,-20)},Enum.EasingStyle.Back)
 new("UIStroke",{Color=C.acc},t)
 label(t,msg,{Size=UDim2.new(1,-16,1,0),Position=UDim2.fromOffset(8,0),TextWrapped=true})
 task.delay(3.5,function() tw(t,.3,{Position=UDim2.new(.5,0,1,60)}); task.wait(.3); t:Destroy() end)
end

local z = 1
local function window(title,x,y,w,h)
 local cam = workspace.CurrentCamera.ViewportSize
 local k = math.clamp(math.min(cam.X,cam.Y)/360,1.2,1.8)
 local vx,vy = cam.X/k, cam.Y/k
 w,h = math.floor(math.min(w*1.1,vx*.96)), math.floor(math.min(h*1.05,vy*.9))
 x,y = math.clamp(x,0,math.max(0,cam.X-w*k)), math.clamp(y,0,math.max(0,cam.Y-h*k))
 z+=1
 local root = frame(gui,x,y,w,h,C.bg,10); root.BackgroundTransparency=1; root.ZIndex=z
 local shadow = frame(root,6,8,w,h,Color3.new(),10); shadow.BackgroundTransparency=.55
 local deep=frame(root,0,4,w,h,rgb(18,18,20),10) -- espessura 3D
 local body = frame(root,0,0,w,h,C.bg,10); body.Active=true
 new("UIStroke",{Color=rgb(75,75,82)},body)
 local top = frame(body,0,0,w,34,C.top,10); top.Active=true
 frame(top,0,32,w,2,C.acc)
 label(top,title,{Size=UDim2.new(1,-92,1,0),Position=UDim2.fromOffset(12,0),Font=Enum.Font.GothamBold})
 local scale = new("UIScale",{Scale=k*.6},root)
 root:SetAttribute("S",k); tw(scale,.35,{Scale=k},Enum.EasingStyle.Back)
 local view = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
  local c=workspace.CurrentCamera.ViewportSize
  local n=math.min(math.clamp(math.min(c.X,c.Y)/360,1.2,1.8),c.X*.96/w,c.Y*.94/h)
  root:SetAttribute("S",n); if root.Visible then scale.Scale=n end
  root.Position=UDim2.fromOffset(math.max(0,(c.X-w*n)/2),math.max(0,(c.Y-h*n)/2))
 end)
 root.Destroying:Connect(function() view:Disconnect() end)
 local function shut() tw(scale,.18,{Scale=0}); task.delay(.18,function() root:Destroy() end) end
 windows[root] = shut
 local close = button3D(top,"",34,30,rgb(200,70,70),shut)
 close.Position=UDim2.fromOffset(w-38,2)
 glyph(close:FindFirstChildOfClass("TextButton"),"close",8,.5)
 local drag,start,origin
 top.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
   drag,start,origin=i,i.Position,root.Position; z+=1; root.ZIndex=z
   i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then drag=nil end end)
  end
 end)
 local conn = UIS.InputChanged:Connect(function(i)
  if drag and (i==drag or i.UserInputType==Enum.UserInputType.MouseMovement) then
   local d=i.Position-start
   root.Position=UDim2.fromOffset(origin.X.Offset+d.X, origin.Y.Offset+d.Y)
  end
 end)
 root.Destroying:Connect(function() conn:Disconnect(); windows[root]=nil end)
 sizers[body]=function(nh) h=nh; root.Size=UDim2.fromOffset(w,nh); shadow.Size=root.Size; deep.Size=root.Size; body.Size=root.Size end
 return root,body,w,h,scale,top
end

-- ARQUIVOS
local function base(p) return (p:gsub("\\","/"):match("([^/]+)/*$")) or p end
local function ext(p) return (base(p):match("%.([^%.]+)$") or ""):lower() end
local ROBLOX = {rbxm=true,rbxmx=true,rbxl=true,rbxlx=true}
local TEXT = {lua=true,luau=true,txt=true,json=true,xml=true,csv=true,md=true,cfg=true,ini=true,log=true}
local function list(path)
 local ok,r = pcall(listfiles,path)
 if not ok and path=="" then ok,r = pcall(listfiles,".") end
 r = ok and r or {}
 table.sort(r,function(a,b)
  local fa,fb=isfolder(a),isfolder(b)
  if fa~=fb then return fa end
  return base(a):lower()<base(b):lower()
 end)
 return r
end
local function classKind(o)
 if o:IsA("LuaSourceContainer") then return "script" elseif o:IsA("BasePart") then return "part"
 elseif o:IsA("Model") then return "model" elseif o:IsA("Folder") then return "folder"
 elseif o:IsA("Decal") or o:IsA("ImageLabel") or o:IsA("ImageButton") or o:IsA("Sky") or o:IsA("SurfaceAppearance")
  or o:IsA("ParticleEmitter") or o:IsA("Beam") or o:IsA("Trail") then return "image"
 elseif o:IsA("GuiBase") or o:IsA("LayerCollector") then return "gui" elseif o:IsA("Sound") then return "sound" end
 return "other"
end

-- EXPORTADOR .rbxmx (abre no Studio)
local function esc(s) return (tostring(s):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"):gsub('"',"&quot;")) end
local PROPS = {"size","CFrame","Color","Material","Transparency","Reflectance","Anchored","CanCollide","shape",
 "MeshId","TextureID","TextureId","Scale","Offset","MeshType","Texture","SoundId","Volume","Looped","PlaybackSpeed",
 "Value","Source","Disabled","Part0","Part1","C0","C1","Position","Size","AnchorPoint","BackgroundColor3",
 "BackgroundTransparency","Text","TextColor3","TextSize","Font","Image","Visible","ZIndex","CornerRadius"}
local function toXML(rootInst)
 local refs,n,out = {},0,{'<roblox version="4">'}
 local all = rootInst:GetDescendants(); table.insert(all,rootInst)
 for _,o in ipairs(all) do n+=1; refs[o]="RBX"..n end
 local function xyz(v) return "<X>"..v.X.."</X><Y>"..v.Y.."</Y><Z>"..v.Z.."</Z>" end
 local function prop(o,name)
  local key = name
  if name=="size" or name=="shape" then if not o:IsA("BasePart") then return end; key=name=="size" and "Size" or "Shape" end
  if name=="Size" and o:IsA("BasePart") then return end
  if name=="Position" and not o:IsA("GuiObject") then return end
  if name=="Color" and not o:IsA("BasePart") then return end
  local ok,v = pcall(function() return o[key] end)
  if not ok or v==nil then return end
  local t,tag,val = typeof(v)
  if name=="Source" then tag,val="ProtectedString","<![CDATA["..v:gsub("]]>","]]]]><![CDATA[>").."]]>"
  elseif name=="Color" then name,tag,val="Color3uint8","Color3uint8",0xFF000000+math.floor(v.R*255+.5)*65536+math.floor(v.G*255+.5)*256+math.floor(v.B*255+.5)
  elseif t=="string" then
   if name:match("Id$") or name=="TextureID" or name=="Texture" or name=="Image" then tag,val="Content","<url>"..esc(v).."</url>"
   else tag,val="string",esc(v) end
  elseif t=="boolean" then tag,val="bool",tostring(v)
  elseif t=="number" then tag,val=(name=="ZIndex" or name=="TextSize") and "int" or (o:IsA("IntValue") and "int64") or "float",v
  elseif t=="EnumItem" then tag,val="token",v.Value
  elseif t=="Vector3" then tag,val="Vector3",xyz(v)
  elseif t=="Vector2" then tag,val="Vector2","<X>"..v.X.."</X><Y>"..v.Y.."</Y>"
  elseif t=="Color3" then tag,val="Color3","<R>"..v.R.."</R><G>"..v.G.."</G><B>"..v.B.."</B>"
  elseif t=="UDim" then tag,val="UDim","<S>"..v.Scale.."</S><O>"..v.Offset.."</O>"
  elseif t=="UDim2" then tag,val="UDim2","<XS>"..v.X.Scale.."</XS><XO>"..v.X.Offset.."</XO><YS>"..v.Y.Scale.."</YS><YO>"..v.Y.Offset.."</YO>"
  elseif t=="CFrame" then
   local c={v:GetComponents()}; tag,val="CoordinateFrame",xyz(v.Position)
   local k={"R00","R01","R02","R10","R11","R12","R20","R21","R22"}
   for i,nm in ipairs(k) do val..="<"..nm..">"..c[i+3].."</"..nm..">" end
  elseif t=="Instance" then tag,val="Ref",refs[v] or "null"
  else return end
  table.insert(out,"<"..tag..' name="'..name..'">'..val.."</"..tag..">")
 end
 local function item(o)
  table.insert(out,'<Item class="'..o.ClassName..'" referent="'..refs[o]..'"><Properties><string name="Name">'..esc(o.Name).."</string>")
  for _,p in ipairs(PROPS) do prop(o,p) end
  table.insert(out,"</Properties>")
  for _,c in ipairs(o:GetChildren()) do item(c) end
  table.insert(out,"</Item>")
 end
 item(rootInst)
 table.insert(out,"</roblox>")
 return table.concat(out)
end

-- DOWNLOAD
local function clean(s) s=s:gsub('[\\/:*?"<>|%c]',"_"):sub(1,60); return s=="" and "item" or s end
local function mk(p)
 local cur=""
 for part in p:gmatch("[^/]+") do cur=cur..(cur=="" and "" or "/")..part; if not isfolder(cur) then makefolder(cur) end end
end
local function save(dir,name,e,data)
 mk(dir)
 local p,n=dir.."/"..clean(name)..e,1
 while isfile and isfile(p) do n+=1; p=dir.."/"..clean(name).." ("..n..")"..e end
 writefile(p,data)
end
local function copy(path,dir)
 if isfolder(path) then
  assert(base(path)~="Downloads","a pasta Downloads não pode copiar a si mesma")
  local items=listfiles(path); local d=dir.."/"..clean(base(path)); mk(d)
  for _,c in ipairs(items) do copy(c,d) end
 else
  mk(dir); writefile(dir.."/"..base(path),readfile(path))
 end
end
local function imageOf(o)
 for _,p in ipairs({"Texture","Image","TextureID","TextureId","ColorMap","SkyboxFt"}) do
  local ok,v=pcall(function() return o[p] end)
  if ok and type(v)=="string" and v~="" then return v end
 end
end
local function fetchPNG(url)
 local req=request or http_request or (syn and syn.request)
 local id=url:match("rbxassetid://(%d+)") or url:match("[?&]id=(%d+)")
 if not (req and id) then return end
 local ok,data=pcall(function()
  local r=req({Url="https://thumbnails.roblox.com/v1/assets?assetIds="..id.."&size=420x420&format=Png",Method="GET"})
  local info=game:GetService("HttpService"):JSONDecode(r.Body).data[1]
  assert(info.state=="Completed")
  local img=req({Url=info.imageUrl,Method="GET"})
  assert(img.StatusCode==200)
  return img.Body
 end)
 return ok and data or nil
end
local function newFolder(dir,name)
 local p,n=dir.."/"..clean(name),1
 while isfolder(p) do n+=1; p=dir.."/"..clean(name).." ("..n..")" end
 mk(p); return p
end
local function saveScript(o,dir)
 local ok,src=pcall(function() return o.Source end)
 assert(ok,"executor não deixa ler Source")
 local suf=o:IsA("ModuleScript") and ".module" or o:IsA("LocalScript") and ".client" or ".server"
 save(dir,o.Name,suf..".lua",src)
end
local function export(o,dir)
 local script=o:IsA("LuaSourceContainer")
 if script then saveScript(o,dir) end
 if o:IsA("Folder") or (script and #o:GetChildren()>0) then
  local d=newFolder(dir,o.Name)
  for _,c in ipairs(o:GetChildren()) do export(c,d) end
 elseif not script then
  local url=classKind(o)=="image" and imageOf(o)
  local png=url and fetchPNG(url)
  if png then save(dir,o.Name,".png",png) else save(dir,o.Name,".rbxmx",toXML(o)) end
 end
end
local lp = Players.LocalPlayer
local function ownsGame()
 local ok,r=pcall(function()
  if game.CreatorType==Enum.CreatorType.User then return game.CreatorId==lp.UserId end
  return lp:GetRankInGroup(game.CreatorId)==255
 end)
 return ok and r
end
local function download(node)
 assert(not node.live or ownsGame(),"download do jogo só em jogos seus")
 if not node.path then return export(node.inst,"Downloads/"..clean(node.origin)) end
 if isfolder(node.path) then copy(node.path,"Downloads") else
  mk("Downloads"); writefile("Downloads/"..base(node.path),readfile(node.path))
 end
end
local function downloadAll(nodes)
 local ok,fail,err=0,0,""
 for _,n in ipairs(nodes) do
  local s,e=pcall(download,n)
  if s then ok+=1 else fail+=1; err=tostring(e) end
  task.wait()
 end
 toast("Baixados: "..ok..(fail>0 and " | Falhas: "..fail.." ("..err:sub(-60)..")" or " -> pasta Downloads"))
end

-- GERENCIAR ARQUIVOS
local function parent(p) return p:gsub("\\","/"):match("^(.*)/[^/]*$") or "" end
local function join(d,n) return (d=="" or d==".") and n or d.."/"..n end
local function norm(p) return (p:gsub("\\","/"):gsub("^%./","")) end
local function exists(p) return isfolder(p) or (isfile and isfile(p)) end
local function xcopy(src,dst)
 if isfolder(src) then
  local items=listfiles(src); makefolder(dst)
  for _,c in ipairs(items) do xcopy(c,join(dst,base(c))) end
 else writefile(dst,readfile(src)) end
end
local function remove(p)
 if isfolder(p) then assert(delfolder,"executor sem delfolder"); delfolder(p)
 else assert(delfile,"executor sem delfile"); delfile(p) end
end
local function transfer(src,dst,keep)
 assert(not exists(dst),"já existe um item com esse nome")
 assert((norm(dst).."/"):sub(1,#norm(src)+1)~=norm(src).."/","destino dentro da própria pasta")
 if not keep then assert(isfolder(src) and delfolder or delfile,"executor não permite apagar o original") end
 xcopy(src,dst)
 if not keep then remove(src) end
end
local function run(fn,done)
 local ok,err=pcall(fn)
 toast(ok and "Feito" or "Falhou: "..tostring(err):sub(-70))
 if ok and done then done() end
end
local function ask(title,default,cb)
 local root,body,w=window(title,60,80,300,120)
 local box=new("TextBox",{Position=UDim2.fromOffset(10,42),Size=UDim2.fromOffset(w-20,30),BackgroundColor3=rgb(24,24,27),BorderSizePixel=0,
  Text=default,TextColor3=C.txt,Font=Enum.Font.Code,TextSize=14,ClearTextOnFocus=false},body)
 local ok=button3D(body,"OK",w-20,34,C.sel,function()
  local name=box.Text:match("^%s*(.-)%s*$")
  if name=="" or name=="." or name==".." then return toast("Nome inválido") end
  root:Destroy(); cb(clean(name))
 end)
 ok.Position=UDim2.fromOffset(10,80)
 sizers[body](124)
end
local function pickFolder(title,cb)
 local root,body,w,h=window(title,70,70,300,360)
 local sc=new("ScrollingFrame",{Position=UDim2.fromOffset(8,40),Size=UDim2.fromOffset(w-16,h-48),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=8},body)
 local y=0
 local function add(path,text)
  local b=button3D(sc,text,w-26,34,C.row,function() root:Destroy(); cb(path) end)
  b.Position=UDim2.fromOffset(0,y); y+=38; sc.CanvasSize=UDim2.fromOffset(0,y)
 end
 add("","/ (workspace)")
 local function walk(p)
  for _,c in ipairs(list(p)) do
   if isfolder(c) then add(c,norm(c)); walk(c) end
  end
 end
 walk("")
end
local function fileAction(node,kind,done)
 local p=node.path
 local dir=isfolder(p) and p or parent(p)
 if kind=="rename" then
  ask("Renomear",base(p),function(n) if n~=base(p) then run(function() transfer(p,join(parent(p),n)) end,done) end end)
 elseif kind=="move" or kind=="copy" then
  pickFolder(kind=="move" and "Mover para" or "Copiar para",function(d)
   run(function()
    local dst=join(d,base(p))
    if kind=="copy" then
     local stem,e=base(p):match("^(.+)(%.[^%.]+)$"); if isfolder(p) or not stem then stem,e=base(p),"" end
     local n=1; while exists(dst) do n+=1; dst=join(d,stem.." ("..n..")"..e) end
    end
    transfer(p,dst,kind=="copy")
   end,done)
  end)
 elseif kind=="folder" then
  ask("Nova pasta","Nova pasta",function(n) run(function() assert(not exists(join(dir,n)),"já existe"); makefolder(join(dir,n)) end,done) end)
 else
  ask("Novo arquivo","novo.lua",function(n) run(function() assert(not exists(join(dir,n)),"já existe"); writefile(join(dir,n),"") end,done) end)
 end
end

-- ÁRVORE (usada por todas as janelas)
local popup
local function closePopup() if popup then popup:Destroy(); popup=nil end end
local function tree(body,w,h,getRoots,onOpen,studio)
 local open,selected,multi,redraw={},{},false,nil
 local sc=new("ScrollingFrame",{Position=UDim2.fromOffset(6,72),Size=UDim2.fromOffset(w-12,h-114),BackgroundTransparency=1,BorderSizePixel=0,
  ScrollBarThickness=8,ScrollBarImageColor3=C.acc,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y,
  ElasticBehavior=Enum.ElasticBehavior.Always},body)
 new("UIListLayout",{Padding=UDim.new(0,2)},sc)
 local bar=frame(body,6,h-38,w-12,32,C.bg)
 local search=new("TextBox",{Position=UDim2.fromOffset(8,40),Size=UDim2.fromOffset(w-16,26),BackgroundColor3=rgb(24,24,27),BorderSizePixel=0,
  Text="",PlaceholderText="Buscar...",TextColor3=C.txt,Font=Enum.Font.Gotham,TextSize=12,ClearTextOnFocus=false},body)
 new("UICorner",{CornerRadius=UDim.new(0,6)},search)
 search.FocusLost:Connect(function() redraw() end)
 new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},bar)
 local function count() local t={}; for _,n in pairs(selected) do table.insert(t,n) end; return t end
 local info
 button3D(bar,"Baixar selecionados",150,30,C.sel,function()
  local t=count()
  if #t==0 then return toast("Segure um item para selecionar") end
  downloadAll(t); multi,selected=false,{}; redraw()
 end)
 button3D(bar,"Limpar",64,30,C.top,function() multi,selected=false,{}; redraw() end)
 info=label(bar,"",{Size=UDim2.fromOffset(70,30),TextColor3=C.dim})

 local function menu(node,pos)
  closePopup()
  popup=new("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BackgroundColor3=Color3.new(),Text="",ZIndex=50,AutoButtonColor=false},gui)
  popup.Activated:Connect(closePopup)
  tw(popup,.2,{BackgroundTransparency=.55})
  local cam=workspace.CurrentCamera.ViewportSize
  local mh=(node.path and 6 or 3)*44+8
  local m=frame(popup,math.clamp(pos.X,4,math.max(4,cam.X-284)),math.clamp(pos.Y,4,math.max(4,cam.Y-mh-4)),280,mh,C.top,10)
  new("UIStroke",{Color=C.acc},m)
  pop(m)
  new("UIGridLayout",{CellSize=UDim2.fromOffset(132,40),CellPadding=UDim2.fromOffset(4,4),SortOrder=Enum.SortOrder.LayoutOrder,
   HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center},m)
  button3D(m,"Baixar",186,38,C.sel,function() closePopup(); downloadAll({node}) end)
  button3D(m,"Multiselect",186,38,C.row,function() closePopup(); multi=true; selected[node.key]=node; redraw() end)
  button3D(m,"Abrir",186,38,C.row,function() closePopup(); onOpen(node) end)
  button3D(m,"Propriedades",186,38,C.row,function()
   closePopup()
   if node.inst then onOpen({inst=node.inst,name=node.name,props=true})
   elseif node.path then onOpen({path=node.path,name=node.name,props=true}) end
  end)
  if node.path then
   for _,a in ipairs({{"Renomear","rename"},{"Mover","move"},{"Copiar","copy"},{"Nova pasta","folder"},{"Novo arquivo","file"}}) do
    button3D(m,a[1],132,40,C.row,function() closePopup(); fileAction(node,a[2],function() selected={}; redraw() end) end)
   end
   local sure=false
   local _,del
   _,del=button3D(m,"Excluir",186,38,rgb(200,70,70),function()
    if not sure then sure=true; del.Text="Confirmar?"; return end
    closePopup()
    local ok,err=pcall(function()
     if isfolder(node.path) then assert(delfolder,"executor sem delfolder"); delfolder(node.path)
     else assert(delfile,"executor sem delfile"); delfile(node.path) end
    end)
    if ok then selected[node.key]=nil; redraw() end
    toast(ok and "Excluído: "..node.name or "Falha ao excluir: "..tostring(err):sub(-60))
   end)
  end
  button3D(m,"Cancelar",186,38,rgb(150,60,60),closePopup)
  local kinds=node.path and {"down","multi","eye","props","pen","move","copy","folderplus","fileplus","trash","close"} or {"down","multi","eye","props","close"}
  local n=0
  for _,o in ipairs(m:GetChildren()) do
   if o:IsA("Frame") then n+=1; local t=o:FindFirstChildOfClass("TextButton"); t.TextSize=12; t.TextXAlignment=Enum.TextXAlignment.Right; new("UIPadding",{PaddingRight=UDim.new(0,8)},t); glyph(t,kinds[n],14,.5) end
  end
 end

 local seen,order={},0
 local function row(node,depth)
  local b=new("TextButton",{Size=UDim2.new(1,-10,0,studio and 32 or 38),BackgroundColor3=selected[node.key] and C.sel or C.row,Text="",AutoButtonColor=false,BorderSizePixel=0},sc)
  new("UICorner",{CornerRadius=UDim.new(0,5)},b)
  local x=4+math.min(depth,8)*12
  if node.children then
   if studio then
    local a=new("TextButton",{Position=UDim2.fromOffset(x-2,0),Size=UDim2.fromOffset(24,26),BackgroundTransparency=1,
     Text=""},b)
    a.Size=UDim2.fromOffset(28,32); glyph(a,open[node.key] and "open_" or "right",4,.5,C.txt)
    a.Activated:Connect(function() open[node.key]=not open[node.key] or nil; redraw() end)
   else
    local _,a=button3D(b,"",26,28,C.top,function() open[node.key]=not open[node.key] or nil; redraw() end)
    glyph(a,open[node.key] and "open_" or "right",4,.5)
    a.Parent.Position=UDim2.fromOffset(x-2,4)
   end
  end
  icon(b,node.kind,x+24).Position=UDim2.fromOffset(x+24,studio and 6 or 9)
  if studio then for n=1,math.min(depth,8) do frame(b,n*12+3,0,1,32,rgb(72,72,80)) end end
  local text=label(b,node.name,{Position=UDim2.fromOffset(x+48,0),Size=UDim2.new(1,-x-52,1,0)})
  if not seen[node.key] then
   seen[node.key]=true; order+=1
   b.BackgroundTransparency=1; text.TextTransparency=1
   local d=math.min(order,15)*.025
   task.delay(d,function()
    tw(b,.25,{BackgroundTransparency=0}); tw(text,.3,{TextTransparency=0})
    text.Position=UDim2.fromOffset(x+70,0); tw(text,.3,{Position=UDim2.fromOffset(x+48,0)})
   end)
  end
  b.MouseEnter:Connect(function() if not selected[node.key] then tw(b,.15,{BackgroundColor3=C.top}) end end)
  b.MouseLeave:Connect(function() if not selected[node.key] then tw(b,.2,{BackgroundColor3=C.row}) end end)
  b.InputBegan:Connect(function(i)
   if i.UserInputType==Enum.UserInputType.MouseButton2 then return menu(node,i.Position) end
   if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
   local start,at,held,done=i.Position,b.AbsolutePosition,false,false
   local function still() return b.Parent and (i.Position-start).Magnitude<10 and (b.AbsolutePosition-at).Magnitude<6 end
   i.Changed:Connect(function()
    if i.UserInputState~=Enum.UserInputState.End or done then return end
    done=true
    if held or not still() then return end
    if multi then selected[node.key]=not selected[node.key] and node or nil; redraw()
    else onOpen(node,function() open[node.key]=not open[node.key] or nil; redraw() end) end
   end)
   task.delay(.5,function() if not done and still() then held=true; menu(node,start) end end)
  end)
 end

 local PAGE=120
 local limit,gen,lastQ=PAGE,0,""
 redraw=function()
  if not sc.Parent then return end
  gen+=1; local my=gen
  local q=search.Text:lower()
  if q~=lastQ then lastQ,limit=q,PAGE end
  for _,c in ipairs(sc:GetChildren()) do if c:IsA("GuiButton") then c:Destroy() end end
  local total,more=0,false
  order=0
  local function add(n,d)
   if total>=limit then more=true; return false end
   total+=1; row(n,d); return true
  end
  if q=="" then
   local function walk(nodes,d)
    for _,n in ipairs(nodes) do
     if not add(n,d) then return end
     if open[n.key] and n.children then walk(n.children(),d+1) end
     if more then return end
    end
   end
   walk(getRoots(),0)
  else
   local visited=0
   local function find(nodes)
    for _,n in ipairs(nodes) do
     visited+=1
     if visited%300==0 then task.wait() end -- respira um frame
     if my~=gen or not sc.Parent or more then return end
     if n.name:lower():find(q,1,true) and not add(n,0) then return end
     if n.children then find(n.children()) end
    end
   end
   find(getRoots())
   if my~=gen or not sc.Parent then return end
  end
  if more then
   local m=new("TextButton",{Size=UDim2.new(1,-10,0,studio and 32 or 38),BackgroundColor3=C.sel,Text="Mostrar mais",
    TextColor3=C.txt,Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},sc)
   new("UICorner",{CornerRadius=UDim.new(0,5)},m)
   m.Activated:Connect(function() limit+=PAGE; redraw() end)
  end
  local shown=total
  if more then total+=1 end
  sc.CanvasSize=UDim2.fromOffset(0,total*(studio and 34 or 40))
  local want=math.clamp(118+total*(studio and 34 or 40),math.min(220,h),h)
  sizers[body](want); sc.Size=UDim2.fromOffset(w-12,want-114); bar.Position=UDim2.fromOffset(6,want-38)
  info.Text=multi and (#count().." marc.") or (shown..(more and "+" or "").." itens")
 end
 redraw()
 return redraw,open
end

-- CONTEÚDO DE ARQUIVO
local function instNode(o,origin,key)
 local kids=o:GetChildren()
 return {name=o.Name.."  ["..o.ClassName.."]",inst=o,origin=origin,key=key,kind=classKind(o),
  children=#kids>0 and function()
   local t={}; for i,c in ipairs(kids) do t[i]=instNode(c,origin,key.."."..i) end; return t
  end or nil}
end
local offset=0
local function textWindow(title,text)
 offset=(offset+1)%5
 local _,body,w,h=window(title,60+offset*20,60+offset*20,460,400)
 local lines=string.split((text:gsub("\r",""):gsub("\t","    ")),"\n")
 local sc=new("ScrollingFrame",{Position=UDim2.fromOffset(8,40),Size=UDim2.fromOffset(w-16,h-86),BackgroundColor3=rgb(28,28,30),BorderSizePixel=0,
  ScrollBarThickness=8,ScrollBarImageColor3=C.acc,ScrollingDirection=Enum.ScrollingDirection.XY,CanvasSize=UDim2.new()},body)
 local bar=frame(body,8,h-38,w-16,32,C.bg)
 new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},bar)
 -- linhas longas continuam na linha de baixo (nada é cortado)
 local rows={}
 for num,line in ipairs(lines) do
  local i,prefix=1,string.format("%5d  ",num)
  repeat
   local j=math.min(i+199,#line)
   while j<#line and j>i do
    local b=line:byte(j+1)
    if b<128 or b>191 then break end
    j-=1 -- não divide acentos
   end
   table.insert(rows,prefix..line:sub(i,j))
   i,prefix=j+1,"       "
  until i>#line
 end
 local page,pages,info=1,math.max(1,math.ceil(#rows/300)),nil
 local function show()
  sc:ClearAllChildren()
  local first,longest=(page-1)*300,0
  for n=1,math.min(300,#rows-first) do
   local line=rows[first+n]
   longest=math.max(longest,#line)
   label(sc,line,{Position=UDim2.fromOffset(4,(n-1)*17),Size=UDim2.fromOffset(4000,17),
    Font=Enum.Font.Code,TextTruncate=Enum.TextTruncate.None})
  end
  sc.CanvasSize=UDim2.fromOffset(longest*9+16,math.min(300,#rows-first)*17+8)
  sc.CanvasPosition=Vector2.zero
  local want=math.clamp(sc.CanvasSize.Y.Offset+86,150,h)
  sizers[body](want); sc.Size=UDim2.fromOffset(w-16,want-86); bar.Position=UDim2.fromOffset(8,want-38)
  info.Text=page.."/"..pages
 end
 button3D(bar,"< Anterior",90,30,C.row,function() page=math.max(1,page-1); show() end)
 button3D(bar,"Próxima >",90,30,C.row,function() page=math.min(pages,page+1); show() end)
 if setclipboard then button3D(bar,"Copiar",70,30,C.sel,function() setclipboard(text); toast("Copiado") end) end
 info=label(bar,"",{Size=UDim2.fromOffset(60,30),TextColor3=C.dim})
 show()
end
local function isDrag(i) return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch end
local function dragOn(area,cb)
 area.Active=true
 area.InputBegan:Connect(function(i)
  if not isDrag(i) then return end
  local last,c=i.Position,nil
  c=UIS.InputChanged:Connect(function(m)
   if m==i or (i.UserInputType==Enum.UserInputType.MouseButton1 and m.UserInputType==Enum.UserInputType.MouseMovement) then
    cb(m.Position-last); last=m.Position
   end
  end)
  i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then c:Disconnect() end end)
 end)
end
local function viewArea(title,ww,hh)
 offset=(offset+1)%5
 local root,body,w,h=window(title,50+offset*20,50+offset*20,ww,hh)
 local area=new("Frame",{Position=UDim2.fromOffset(8,42),Size=UDim2.fromOffset(w-16,h-86),BackgroundColor3=rgb(24,24,27),BorderSizePixel=0,ClipsDescendants=true},body)
 local bar=frame(body,8,h-38,w-16,32,C.bg)
 new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},bar)
 return area,bar,root,w-16,h-86,body
end
local function imageWindow(title,img)
 local area,bar=viewArea(title,320,360)
 local view=new("ImageLabel",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1,1),
  BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Image=img},area)
 local zoom=1
 local function set(z) zoom=math.clamp(z,.5,8); tw(view,.25,{Size=UDim2.fromScale(zoom,zoom)}) end
 dragOn(area,function(d) view.Position+=UDim2.fromOffset(d.X,d.Y) end)
 button3D(bar,"Zoom +",70,30,C.sel,function() set(zoom*1.5) end)
 button3D(bar,"Zoom -",70,30,C.row,function() set(zoom/1.5) end)
 button3D(bar,"Centralizar",90,30,C.row,function() set(1); tw(view,.25,{Position=UDim2.fromScale(.5,.5)}) end)
 local id=img:match("^rbxassetid://(%d+)") or img:match("^https?://.-[?&]id=(%d+)")
 task.delay(3,function() if id and view.Parent and not view.IsLoaded then view.Image="rbxthumb://type=Asset&id="..id.."&w=420&h=420" end end)
end
local function safeClone(o)
 local ok,c=pcall(function()
  local was=o.Archivable; o.Archivable=true
  local copy_=o:Clone(); o.Archivable=was
  return copy_
 end)
 c=ok and c or nil
 if c then for _,d in ipairs(c:GetDescendants()) do if d:IsA("LuaSourceContainer") then d:Destroy() end end end
 return c
end
local function show(v)
 local t=typeof(v)
 if t=="Color3" then return string.format("%d, %d, %d",v.R*255+.5,v.G*255+.5,v.B*255+.5) end
 if t=="EnumItem" then return v.Name end
 if t=="Instance" then return v.Name end
 if t=="number" then return tostring(math.floor(v*1000+.5)/1000) end
 return tostring(v)
end
local function parse(txt,v)
 local t,n=typeof(v),{}
 for x in txt:gmatch("-?[%d%.]+") do table.insert(n,tonumber(x)) end
 if t=="number" then return n[1] elseif t=="string" then return txt
 elseif t=="Vector3" and #n>=3 then return Vector3.new(n[1],n[2],n[3])
 elseif t=="Vector2" and #n>=2 then return Vector2.new(n[1],n[2])
 elseif t=="Color3" and #n>=3 then return Color3.fromRGB(n[1],n[2],n[3])
 elseif t=="UDim2" and #n>=4 then return UDim2.new(n[1],n[2],n[3],n[4])
 elseif t=="EnumItem" then return v.EnumType[txt] end
end
local function showProps(title,groups)
 local _,body,w,h=window("Propriedades - "..title,90,60,340,430)
 local sc=new("ScrollingFrame",{Position=UDim2.fromOffset(6,40),Size=UDim2.fromOffset(w-12,h-48),BackgroundColor3=rgb(30,30,33),BorderSizePixel=0,
  ScrollBarThickness=8,ScrollBarImageColor3=C.acc},body)
 local closed={}
 local function draw()
  sc:ClearAllChildren()
  local y,half=0,math.floor((w-24)*.45)
  for _,g in ipairs(groups) do
   local head=new("TextButton",{Position=UDim2.fromOffset(0,y),Size=UDim2.fromOffset(w-22,26),BackgroundColor3=C.top,BorderSizePixel=0,
    Text="        "..g[1],TextColor3=C.txt,Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},sc)
   glyph(head,closed[g[1]] and "right" or "open_",8,.5)
   head.Activated:Connect(function() closed[g[1]]=not closed[g[1]]; draw() end)
   y+=27
   for _,r in ipairs(closed[g[1]] and {} or g[2]) do
    local name,v,set=r[1],r[2],r[3]
    local line=frame(sc,0,y,w-22,28,C.row)
    label(line,name,{Position=UDim2.fromOffset(8,0),Size=UDim2.fromOffset(half-10,28),TextSize=12})
    frame(line,half,0,1,28,C.bg)
    local x,vw=half+8,w-22-half-12
    if type(v)=="boolean" then
     local box=new("TextButton",{Position=UDim2.fromOffset(x,5),Size=UDim2.fromOffset(18,18),BackgroundColor3=v and C.sel or C.bg,Text="",
      TextColor3=C.txt,Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0},line)
     new("UICorner",{CornerRadius=UDim.new(0,4)},box)
     if v then glyph(box,"check",0,.5) end
     if set then box.Activated:Connect(function() if pcall(set,not v) then r[2]=not v; draw() end end) end
    else
     if typeof(v)=="Color3" then frame(line,x,6,16,16,v,3); x+=22; vw-=22 end
     local box=new("TextBox",{Position=UDim2.fromOffset(x,0),Size=UDim2.fromOffset(vw,28),BackgroundTransparency=1,Text=show(v),
      TextColor3=set and C.txt or C.dim,Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,
      ClearTextOnFocus=false,TextEditable=set~=nil,ClipsDescendants=true},line)
     if set then box.FocusLost:Connect(function()
      if box.Text==show(v) then return end
      local ok,nv=pcall(parse,box.Text,v)
      if ok and nv~=nil and pcall(set,nv) then r[2]=nv end
      draw()
     end) end
    end
    y+=29
   end
  end
  sc.CanvasSize=UDim2.fromOffset(0,y)
  local want=math.clamp(y+50,120,h)
  sizers[body](want); sc.Size=UDim2.fromOffset(w-12,want-48)
 end
 draw()
end
local GROUPS={
 {"Appearance",{"Color","Material","Reflectance","Transparency","CastShadow","BackgroundColor3","BackgroundTransparency","TextColor3","Image","Texture","TextureID","TextureId","MeshId","Brightness","ClockTime","Ambient","FogColor","FogEnd"}},
 {"Data",{"Name","ClassName","Parent","Position","Orientation","Size","PrimaryPart","Value","Text","SoundId","Scale","Offset","Health","MaxHealth"}},
 {"Behavior",{"Anchored","CanCollide","CanTouch","CanQuery","Massless","CollisionGroup","Disabled","Enabled","Visible","Looped","Volume","PlaybackSpeed","ZIndex","TextSize","Font","WalkSpeed","JumpPower","Gravity","MaxPlayers","RespawnTime","shape"}},
}
local function propsWindow(o)
 local edit=not o:IsDescendantOf(game) or ownsGame()
 local groups={}
 for _,g in ipairs(GROUPS) do
  local rows={}
  for _,p in ipairs(g[2]) do
   local key=p=="shape" and "Shape" or p
   local ok,v=pcall(function() return o[key] end)
   if ok and v~=nil then
    local locked=key=="ClassName" or key=="Parent" or typeof(v)=="Instance"
    table.insert(rows,{key,v,edit and not locked and function(nv) o[key]=nv end or nil})
   end
  end
  if #rows>0 then table.insert(groups,{g[1],rows}) end
 end
 local att={}
 for k,v in pairs(o:GetAttributes()) do table.insert(att,{k,v,edit and function(nv) o:SetAttribute(k,nv) end or nil}) end
 if #att>0 then table.insert(groups,{"Attributes",att}) end
 showProps(o.Name,groups)
end
local function modelWindow(o)
 local area,bar,root=viewArea(o.Name,340,380)
 local vp=new("ViewportFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Ambient=rgb(170,170,170),LightDirection=Vector3.new(-1,-2,-1)},area)
 local model=Instance.new("Model")
 local c=safeClone(o); if c then c.Parent=model end
 model.Parent=vp
 local heavy=#model:GetDescendants()>2500
 local cf,size=model:GetBoundingBox()
 local cam=new("Camera",{FieldOfView=50},vp); vp.CurrentCamera=cam
 local yaw,pitch,dist,spin=.6,-.35,math.max(size.Magnitude*1.2,4),not heavy
 local conn=game:GetService("RunService").RenderStepped:Connect(function(dt)
  if spin then yaw+=dt*.6 end
  cam.CFrame=CFrame.new(cf.Position)*CFrame.fromEulerAnglesYXZ(pitch,yaw,0)*CFrame.new(0,0,dist)
 end)
 root.Destroying:Connect(function() conn:Disconnect() end)
 dragOn(vp,function(d) spin=false; yaw-=d.X*.01; pitch=math.clamp(pitch-d.Y*.01,-1.5,1.5) end)
 button3D(bar,"Zoom +",64,30,C.sel,function() dist*=.75 end)
 button3D(bar,"Zoom -",64,30,C.row,function() dist/=.75 end)
 button3D(bar,"Girar",56,30,C.row,function() spin=not spin end)
 button3D(bar,"Props",56,30,C.row,function() propsWindow(o) end)
end
local function guiWindow(o)
 local area,bar,_,w,h=viewArea(o.Name,360,360)
 local screen=workspace.CurrentCamera.ViewportSize
 local canvas=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(screen.X,screen.Y),BackgroundTransparency=1},area)
 local scale=new("UIScale",{Scale=math.min(w/screen.X,h/screen.Y)},canvas)
 local c=safeClone(o)
 if c then
  if c:IsA("GuiObject") then
   c.AnchorPoint=Vector2.new(.5,.5); c.Position=UDim2.fromScale(.5,.5); c.Visible=true; c.Parent=canvas
  else for _,k in ipairs(c:GetChildren()) do k.Parent=canvas end; c:Destroy() end
 end
 dragOn(area,function(d) canvas.Position+=UDim2.fromOffset(d.X,d.Y) end)
 button3D(bar,"Zoom +",70,30,C.sel,function() scale.Scale*=1.3 end)
 button3D(bar,"Zoom -",70,30,C.row,function() scale.Scale/=1.3 end)
 button3D(bar,"Props",70,30,C.row,function() propsWindow(o) end)
end
local function soundWindow(title,id)
 local area,bar,root,w=viewArea(title,340,200)
 local snd=new("Sound",{SoundId=id,Volume=1},game:GetService("SoundService"))
 root.Destroying:Connect(function() snd:Destroy() end)
 local time=label(area,"Carregando...",{Size=UDim2.new(1,-16,0,28),Position=UDim2.fromOffset(8,8)})
 local back=new("TextButton",{Position=UDim2.fromOffset(8,44),Size=UDim2.fromOffset(w-16,18),BackgroundColor3=C.top,Text="",AutoButtonColor=false,BorderSizePixel=0},area)
 local fill=frame(back,0,0,0,18,C.acc,4)
 back.InputBegan:Connect(function(i)
  if isDrag(i) then snd.TimePosition=snd.TimeLength*math.clamp((i.Position.X-back.AbsolutePosition.X)/back.AbsoluteSize.X,0,1) end
 end)
 button3D(bar,"Play/Pausa",84,30,C.sel,function()
  if snd.IsPlaying then snd:Pause() elseif snd.IsPaused then snd:Resume() else snd:Play() end
 end)
 button3D(bar,"Parar",52,30,C.row,function() snd:Stop() end)
 button3D(bar,"Loop",48,30,C.row,function() snd.Looped=not snd.Looped; toast("Loop "..(snd.Looped and "ligado" or "desligado")) end)
 button3D(bar,"Vol -",40,30,C.row,function() snd.Volume=math.max(0,snd.Volume-.25) end)
 button3D(bar,"Vol +",40,30,C.row,function() snd.Volume=math.min(3,snd.Volume+.25) end)
 task.spawn(function()
  local waited=0
  while root.Parent do
   local len=snd.TimeLength
   fill.Size=UDim2.new(len>0 and snd.TimePosition/len or 0,0,1,0)
   waited+=.1
   time.Text=len>0 and string.format("%.1fs / %.1fs  -  volume %d%%",snd.TimePosition,len,snd.Volume*100)
    or (waited>8 and "Não foi possível carregar o áudio" or "Carregando...")
   task.wait(.1)
  end
 end)
 snd:Play()
end
local function openInst(node,toggle)
 local o=node.inst
 if node.props then return propsWindow(o) end
 if not o then if toggle then toggle() end return end
 if (o:IsA("Folder") or o.Parent==game) and toggle then return toggle() end
 if o:IsA("LuaSourceContainer") then
  local ok,src=pcall(function() return o.Source end)
  return textWindow(node.name, ok and src or "Executor não deixa ler este Source")
 end
 if o:IsA("Sound") then return soundWindow(node.name,o.SoundId) end
 if classKind(o)=="image" and imageOf(o) then return imageWindow(node.name,imageOf(o)) end
 if o:IsA("GuiObject") or o:IsA("LayerCollector") then return guiWindow(o) end
 if o:IsA("BasePart") or o:FindFirstChildWhichIsA("BasePart",true) then return modelWindow(o) end
 if imageOf(o) then return imageWindow(node.name,imageOf(o)) end
 propsWindow(o)
end
-- LEITORES 3D: cada um devolve lista de triângulos
local V3=Vector3.new
local function readOBJ(d)
 local v,t={},{}
 for line in d:gmatch("[^\r\n]+") do
  local x,y,z=line:match("^v%s+(%S+)%s+(%S+)%s+(%S+)")
  if x then table.insert(v,V3(tonumber(x),tonumber(y),tonumber(z)))
  elseif line:match("^f%s") then
   local ids={}
   for tok in line:sub(2):gmatch("%S+") do
    local i=tonumber(tok:match("^-?%d+")); if i then table.insert(ids,v[i<0 and #v+i+1 or i]) end
   end
   for i=3,#ids do table.insert(t,{ids[1],ids[i-1],ids[i]}) end
  end
 end
 return t
end
local function readSTL(d)
 local t,v={},{}
 local n=#d>=84 and string.unpack("<I4",d,81) or 0
 if #d==84+n*50 then
  for i=0,n-1 do
   local a,b,c,e,f,g,h,j,k=string.unpack("<fffffffff",d,97+i*50)
   table.insert(t,{V3(a,b,c),V3(e,f,g),V3(h,j,k)})
  end
 else
  for x,y,z in d:gmatch("vertex%s+(%S+)%s+(%S+)%s+(%S+)") do
   table.insert(v,V3(tonumber(x),tonumber(y),tonumber(z)))
   if #v==3 then table.insert(t,v); v={} end
  end
 end
 return t
end
local function inflate(s) -- zlib
 local pos,buf,cnt,out=3,0,0,{}
 local function bits(n)
  while cnt<n do buf=bit32.bor(buf,bit32.lshift(s:byte(pos),cnt)); pos+=1; cnt+=8 end
  local v=bit32.band(buf,bit32.lshift(1,n)-1); buf=bit32.rshift(buf,n); cnt-=n; return v
 end
 local function build(lens)
  local count,sym,off={},{},{[1]=0}
  for l=0,15 do count[l]=0 end
  for _,l in ipairs(lens) do count[l]+=1 end
  for l=1,14 do off[l+1]=off[l]+count[l] end
  for i,l in ipairs(lens) do if l>0 then sym[off[l]]=i-1; off[l]+=1 end end
  return {count,sym}
 end
 local function decode(h)
  local code,first,index=0,0,0
  for l=1,15 do
   code+=bits(1)
   local c=h[1][l]
   if code-first<c then return h[2][index+code-first] end
   index+=c; first=(first+c)*2; code*=2
  end
  error("zlib inválido")
 end
 local LB={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}
 local LE={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}
 local DB={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}
 local DE={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}
 local final,steps=0,0
 repeat
  final=bits(1)
  local kind=bits(2)
  if kind==0 then
   buf,cnt=0,0
   local n=s:byte(pos)+s:byte(pos+1)*256; pos+=4
   for i=0,n-1 do table.insert(out,s:byte(pos+i)) end
   pos+=n
  else
   local lit,dist={},{}
   if kind==1 then
    for i=0,287 do lit[i+1]=i<144 and 8 or i<256 and 9 or i<280 and 7 or 8 end
    for i=1,30 do dist[i]=5 end
   else
    local nl,nd,nc=bits(5)+257,bits(5)+1,bits(4)+4
    local cl,all={},{}
    for i=1,19 do cl[i]=0 end
    for i,o in ipairs({16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}) do if i<=nc then cl[o+1]=bits(3) end end
    local ch=build(cl)
    while #all<nl+nd do
     local c=decode(ch)
     if c<16 then table.insert(all,c)
     else
      local v,n=0,0
      if c==16 then v,n=all[#all],bits(2)+3 elseif c==17 then n=bits(3)+3 else n=bits(7)+11 end
      for _=1,n do table.insert(all,v) end
     end
    end
    for i=1,nl do lit[i]=all[i] end
    for i=1,nd do dist[i]=all[nl+i] end
   end
   local lh,dh=build(lit),build(dist)
   while true do
    local c=decode(lh)
    if c==256 then break end
    if c<256 then table.insert(out,c)
    else
     local len=LB[c-256]+bits(LE[c-256])
     local d=decode(dh)+1
     local back=DB[d]+bits(DE[d])
     for _=1,len do table.insert(out,out[#out-back+1]) end
    end
    steps+=1
    if steps%20000==0 then task.wait() end
   end
  end
 until final==1
 local parts={}
 for i=1,#out,4096 do table.insert(parts,string.char(table.unpack(out,i,math.min(i+4095,#out)))) end
 return table.concat(parts)
end
local function addPolys(t,n,idx)
 local v,poly={},{}
 for i=1,#n-2,3 do table.insert(v,V3(n[i],n[i+1],n[i+2])) end
 for _,i in ipairs(idx) do
  local last=i<0; if last then i=-i-1 end
  table.insert(poly,v[i+1])
  if last then for k=3,#poly do table.insert(t,{poly[1],poly[k-1],poly[k]}) end; poly={} end
 end
end
local function binArrays(d,name)
 local out,at={},1
 while true do
  local a,b=d:find(string.char(#name)..name,at,true)
  if not a then return out end
  local kind=d:sub(b+1,b+1)
  if kind=="d" or kind=="f" or kind=="i" then
   local n,enc,len=string.unpack("<I4I4I4",d,b+2)
   local raw=d:sub(b+14,b+13+len)
   if enc==1 then raw=inflate(raw) end
   local size,arr=kind=="d" and 8 or 4,{}
   local fmt=kind=="d" and "<d" or kind=="f" and "<f" or "<i4"
   for i=1,n do arr[i]=string.unpack(fmt,raw,(i-1)*size+1) end
   table.insert(out,arr)
  end
  at=b+1
 end
end
local function readFBX(d)
 local t={}
 if d:sub(1,7)=="Kaydara" then
  local verts,idx=binArrays(d,"Vertices"),binArrays(d,"PolygonVertexIndex")
  for i=1,math.min(#verts,#idx) do addPolys(t,verts[i],idx[i]) end
 else
  for a,b in d:gmatch("Vertices:.-a:%s*([^}]+)}.-PolygonVertexIndex:.-a:%s*([^}]+)}") do
   local n,idx={},{}
   for x in a:gmatch("[^,%s]+") do table.insert(n,tonumber(x)) end
   for x in b:gmatch("-?%d+") do table.insert(idx,tonumber(x)) end
   addPolys(t,n,idx)
  end
 end
 return t
end
local function readMESH(d)
 local ver=tonumber(d:match("^version (%d+)"))
 local p=d:find("\n")+1
 local t,v={},{}
 if ver==1 then
  local list={}
  for x,y,z in d:sub(p):gmatch("%[([^,%]]+),([^,%]]+),([^%]]+)%]") do table.insert(list,V3(tonumber(x),tonumber(y),tonumber(z))) end
  for i=1,#list-8,9 do table.insert(t,{list[i],list[i+3],list[i+6]}) end
  return t
 end
 assert(ver and ver<=5,"versão de mesh não suportada")
 local head=string.unpack("<I2",d,p)
 local vs,fs,nv,nf,lods,skip=40,12,0,0,0,0
 if ver==2 then vs,fs,nv,nf=string.unpack("<BBI4I4",d,p+2)
 elseif ver==3 then local _; vs,fs,_,lods,nv,nf=string.unpack("<BBI2I2I4I4",d,p+2)
 else
  local _,a,b,c,bones,names,subs=string.unpack("<I2I4I4I2I2I4I2",d,p+2)
  nv,nf,lods=a,b,c
  if bones>0 then skip=nv*8 end
  lods={count=c,at=bones*60+names+subs*72}
 end
 local q=p+head
 for i=0,nv-1 do local x,y,z=string.unpack("<fff",d,q+i*vs); v[i]=V3(x,y,z) end
 q+=nv*vs+skip
 local first,last=0,nf
 local at,count=q+nf*fs,lods
 if type(lods)=="table" then at+=lods.at; count=lods.count end
 if count>1 then
  local a,b=string.unpack("<I4I4",d,at)
  if b>a and b<=nf then first,last=a,b end
 end
 for i=first,last-1 do
  local a,b,c=string.unpack("<I4I4I4",d,q+i*fs)
  table.insert(t,{v[a],v[b],v[c]})
 end
 return t
end
local READERS={obj=readOBJ,stl=readSTL,fbx=readFBX,mesh=readMESH}

local function wedge(m,size,cf)
 new("WedgePart",{Anchored=true,Size=size,CFrame=cf,Color=rgb(175,180,190),Material=Enum.Material.SmoothPlastic},m)
end
local function triangle(m,a,b,c)
 if (b-a):Cross(c-a).Magnitude<1e-6 then return end
 local ab,ac,bc=b-a,c-a,c-b
 local x,y,z=ab:Dot(ab),ac:Dot(ac),bc:Dot(bc)
 if x>y and x>z then c,a=a,c elseif y>z and y>x then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 local right=ac:Cross(ab).Unit
 local up,back=bc:Cross(right).Unit,bc.Unit
 local hh=math.abs(ab:Dot(up))
 wedge(m,V3(.05,hh,math.abs(ab:Dot(back))),CFrame.fromMatrix((a+b)/2,right,up,back))
 wedge(m,V3(.05,hh,math.abs(ac:Dot(back))),CFrame.fromMatrix((a+c)/2,-right,up,-back))
end
local function meshWindow(name,tris)
 assert(#tris>0,"nenhum triângulo encontrado")
 local lo,hi=tris[1][1],tris[1][1]
 for _,t in ipairs(tris) do for _,p in ipairs(t) do lo=lo:Min(p); hi=hi:Max(p) end end
 local ext_=hi-lo
 local mid,k=(lo+hi)/2,20/math.max(ext_.X,ext_.Y,ext_.Z,1e-6)
 local m=Instance.new("Model"); m.Name=name
 local step=1
 toast("Carregando...")
 for i=1,#tris,step do
  local t=tris[i]
  triangle(m,(t[1]-mid)*k,(t[2]-mid)*k,(t[3]-mid)*k)
  if i%(step*400)==1 then task.wait() end
 end
 modelWindow(m)
 m:Destroy()
end

local function hexDump(data)
 local out={"Arquivo binário - "..#data.." bytes"..""}
 for i=1,#data,16 do
  if i%65536==1 then task.wait() end
  local part=data:sub(i,i+15)
  local hex=part:gsub(".",function(c) return string.format("%02X ",c:byte()) end)
  table.insert(out,string.format("%08X  %-48s %s",i-1,hex,(part:gsub("[^ -~]","."))))
 end
 return table.concat(out,"\n")
end
local KEYWORDS={}
for w in ("and break continue do else elseif end false for function if in local nil not or repeat return then true until while null"):gmatch("%a+") do KEYWORDS[w]=true end
local function color(c,t) return '<font color="#'..c..'">'..esc(t)..'</font>' end
local function highlight(src,e)
 if e=="txt" then return esc(src) end
 local lua,out,i,n=e~="json",{},1,#src
 while i<=n do
  local c=src:sub(i,i)
  local j,col=i,nil
  if lua and src:sub(i,i+3)=="--[[" then j=select(2,src:find("]]",i+4,true)) or n; col="6a9955"
  elseif lua and src:sub(i,i+1)=="--" then j=(src:find("\n",i,true) or n+1)-1; col="6a9955"
  elseif lua and src:sub(i,i+1)=="[[" then j=select(2,src:find("]]",i+2,true)) or n; col="ce9178"
  elseif c=='"' or (lua and c=="'") then
   j=i+1
   while j<=n do
    local d=src:sub(j,j)
    if d==c or d=="\n" then break end
    j+=d=="\\" and 2 or 1
   end
   j=math.min(j,n)
   col=(not lua and src:find("^%s*:",j+1)) and "9cdcfe" or "ce9178"
  elseif c:match("%d") then j=select(2,src:find("^[%w%.]+",i)); col="b5cea8"
  elseif c:match("[%a_]") then
   j=select(2,src:find("^[%w_]+",i))
   col=KEYWORDS[src:sub(i,j)] and "c586c0" or (src:find("^%s*%(",j+1) and "dcdcaa") or nil
  else j=select(2,src:find("^[^%w_\"'%-%[]+",i)) or i end
  local tok=src:sub(i,j)
  table.insert(out,col and color(col,tok) or esc(tok))
  i=j+1
 end
 return table.concat(out)
end
local function editorWindow(path,e,data)
 local _,body,w,h=window(base(path),40,40,520,440)
 local crlf=data:find("\r\n",1,true)~=nil
 local lines=string.split((data:gsub("\r\n","\n")),"\n")
 local page,first,count=1,1,0
 local sc=new("ScrollingFrame",{Position=UDim2.fromOffset(8,40),Size=UDim2.fromOffset(w-16,h-86),BackgroundColor3=rgb(30,30,30),BorderSizePixel=0,
  ScrollBarThickness=8,ScrollBarImageColor3=C.acc,ScrollingDirection=Enum.ScrollingDirection.XY},body)
 local props={Position=UDim2.fromOffset(6,4),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=14,TextColor3=C.txt,
  TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top}
 local box=new("TextBox",props,sc); box.MultiLine=true; box.ClearTextOnFocus=false; box.TextTransparency=.8
 local paint=new("TextLabel",props,sc); paint.RichText=true; paint.ZIndex=2
 local bar=frame(body,8,h-38,w-16,32,C.bg)
 new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},bar)
 local info
 local function fit()
  local tw_,th=0,0
  for _,l in ipairs(string.split(box.Text,"\n")) do tw_=math.max(tw_,#l*9); th+=16 end
  local size=UDim2.fromOffset(math.max(w-30,tw_+40),math.max(h-96,th+40))
  box.Size=size; paint.Size=size; sc.CanvasSize=size
 end
 local function refresh()
  local t=box.Text
  paint.Text=#t<20000 and highlight(t,e) or esc(t)
  fit()
 end
 local function commit()
  local new_=string.split((box.Text:gsub("\r","")),"\n")
  local t=table.move(lines,1,first-1,1,{})
  table.move(new_,1,#new_,#t+1,t)
  table.move(lines,first+count,#lines,#t+1,t)
  lines=t
  count=#new_
 end
 local function load()
  first=(page-1)*200+1
  local last=math.min(#lines,first+199)
  count=last-first+1
  box.Text=table.concat(lines,"\n",first,last)
  sc.CanvasPosition=Vector2.zero
  info.Text=page.."/"..math.max(1,math.ceil(#lines/200))
  refresh()
 end
 local function go(d) commit(); page=math.clamp(page+d,1,math.max(1,math.ceil(#lines/200))); load() end
 button3D(bar,"Salvar",66,32,C.sel,function()
  commit()
  local text=table.concat(lines,crlf and "\r\n" or "\n")
  local ok,err=pcall(writefile,path,text)
  if not ok then return toast("Falhou: "..tostring(err):sub(-60)) end
  if (e=="lua" or e=="luau") and loadstring then
   local fn,bad=loadstring(text)
   if not fn then return toast("Salvo, mas com erro: "..tostring(bad):sub(-70)) end
  end
  toast("Salvo")
 end)
 button3D(bar,"<",36,32,C.row,function() go(-1) end)
 button3D(bar,">",36,32,C.row,function() go(1) end)
 if setclipboard then button3D(bar,"Copiar",60,32,C.row,function() commit(); setclipboard(table.concat(lines,"\n")) toast("Copiado") end) end
 info=label(bar,"",{Size=UDim2.fromOffset(44,32),TextColor3=C.dim})
 local edit=0
 box:GetPropertyChangedSignal("Text"):Connect(function()
  edit+=1; local my=edit
  paint.Visible=false; box.TextTransparency=0 -- mostra o texto cru enquanto digita
  task.delay(.35,function()
   if my~=edit or not box.Parent then return end
   refresh(); paint.Visible=true; box.TextTransparency=.8
  end)
 end)
 load()
end

local function openOther(path,e,data)
 if e=="lua" or e=="luau" or e=="txt" or e=="json" then return editorWindow(path,e,data) end
 local name=base(path)
 if READERS[e] then
  local ok,err=pcall(function() meshWindow(name,READERS[e](data)) end)
  if ok then return end
  if e=="mesh" and getasset then -- o próprio Roblox decodifica (v6/v7)
   local m=Instance.new("Model"); m.Name=name
   local part=new("Part",{Anchored=true,Size=V3(8,8,8)},m)
   new("SpecialMesh",{MeshType=Enum.MeshType.FileMesh,MeshId=getasset(path)},part)
   modelWindow(m); m:Destroy()
   return
  end
  toast("Não renderizou: "..tostring(err):sub(-60))
 end
 if getasset and (e=="webm" or e=="mp4") then
  local area,bar=viewArea(name,420,340)
  local video=new("VideoFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Video=getasset(path),Looped=true},area)
  button3D(bar,"Play/Pausa",100,30,C.sel,function() if video.Playing then video:Pause() else video:Play() end end)
  video:Play()
  return
 end
 if data:sub(1,2)=="PK" then -- zip, mcaddon, mcpack...
  local out={"Conteúdo do pacote:"}
  local at=data:find("PK\1\2",1,true)
  while at do
   local len=string.unpack("<I2",data,at+28)
   table.insert(out,data:sub(at+46,at+45+len))
   at=data:find("PK\1\2",at+46+len,true)
  end
  return textWindow(name,table.concat(out,"\n"))
 end
 local isText=TEXT[e] or not data:sub(1,2000):find("\0",1,true)
 textWindow(name,isText and data or hexDump(data))
end

local function openFile(node,toggle)
 if node.props then
  local p=node.path
  local dir=isfolder(p)
  return showProps(node.name,{{"Data",{{"Name",node.name},{"Caminho",p},{"Tipo",dir and "Pasta" or ext(p)},
   {"Tamanho",dir and (#listfiles(p).." itens") or (#readfile(p).." bytes")}}}})
 end
 local path=node.path
 if isfolder(path) then if toggle then toggle() end return end
 local e=ext(path)
 if ROBLOX[e] then
  local ok,res=pcall(function() assert(getasset,"sem getcustomasset"); return game:GetObjects(getasset(path)) end)
  if not ok or #res==0 then
   return textWindow(base(path),"Não consegui abrir o conteúdo neste executor.\n"..(ok and "Arquivo sem objetos." or tostring(res)).."\n\nSegure o arquivo para baixar uma cópia.")
  end
  local roots={}
  for i,o in ipairs(res) do roots[i]=instNode(o,base(path),tostring(i)) end
  offset=(offset+1)%5
  local _,body,w,h=window(base(path),50+offset*22,50+offset*22,360,340)
  tree(body,w,h,function() return roots end,openInst)
 elseif getasset and (e=="png" or e=="jpg" or e=="jpeg" or e=="webp") then
  imageWindow(base(path),getasset(path))
 elseif getasset and (e=="mp3" or e=="ogg" or e=="wav" or e=="flac") then
  soundWindow(base(path),getasset(path))
 else
  local ok,data=pcall(readfile,path)
  if not ok then return toast("Erro ao ler arquivo") end
  openOther(path,e,data)
 end
end

-- JANELA PRINCIPAL + TEMPO REAL
local function fileNode(p)
 local dir=isfolder(p)
 local e=ext(p)
 return {name=base(p),path=p,key=p,
  kind=dir and "folder" or (e=="obj" or e=="stl" or e=="fbx" or e=="mesh") and "part" or ROBLOX[e] and "model" or (e=="lua" or e=="luau") and "script"
   or (e=="png" or e=="jpg" or e=="jpeg") and "image" or (e=="mp3" or e=="ogg" or e=="wav") and "sound" or "file",
  children=dir and function() local t={}; for i,c in ipairs(list(p)) do t[i]=fileNode(c) end; return t end or nil}
end
local function roots() local t={}; for i,p in ipairs(list("")) do t[i]=fileNode(p) end; return t end
local root,body,w,h,scale,top=window("RBX Explorer",20,20,500,430)
local redraw,open=tree(body,w,h,roots,openFile)

local function signature()
 local s={}
 local function walk(path)
  for _,p in ipairs(list(path)) do
   table.insert(s,p); if open[p] and isfolder(p) then walk(p) end
  end
 end
 walk("")
 return table.concat(s,"|")
end
task.spawn(function()
 local last=signature()
 while root.Parent do
  task.wait(4)
  if root.Visible then -- não varre o disco com o menu minimizado
   local now=signature()
   if now~=last then last=now; redraw() end
  end
 end
end)
local ids,nextId=setmetatable({},{__mode="k"}),0
local function liveNode(o)
 if not ids[o] then nextId+=1; ids[o]="live"..nextId end
 local ok,has=pcall(function() return #o:GetChildren()>0 end)
 local SERVICE_ICON={Workspace="world",Lighting="light",Players="players",ReplicatedStorage="storage",ReplicatedFirst="storage",
  ServerStorage="storage",ServerScriptService="script",StarterGui="gui",StarterPlayer="players",SoundService="sound",MaterialService="part",Teams="players"}
 return {name=o.Name,inst=o,live=true,origin="Jogo_"..game.PlaceId,key=ids[o],
  kind=o.Parent==game and (SERVICE_ICON[o.ClassName] or "folder") or classKind(o),
  children=ok and has and function()
   local t={}; for _,c in ipairs(o:GetChildren()) do local ok2,n=pcall(liveNode,c); if ok2 then table.insert(t,n) end end; return t
  end or nil}
end
local ORDER={"Workspace","Players","Lighting","MaterialService","ReplicatedFirst","ReplicatedStorage","ServerScriptService",
 "ServerStorage","StarterGui","StarterPack","StarterPlayer","Teams","SoundService","TextChatService"}
local function gameRoots()
 local main,others={},{}
 for _,sv in ipairs(game:GetChildren()) do
  local ok,node=pcall(liveNode,sv)
  if ok then
   local pos=table.find(ORDER,sv.ClassName)
   if pos then node.pos=pos; table.insert(main,node) else table.insert(others,node) end
  end
 end
 table.sort(main,function(x,y) return x.pos<y.pos end)
 table.sort(others,function(x,y) return x.name:lower()<y.name:lower() end)
 table.insert(main,{name="Outros serviços",kind="folder",key="others",live=true,origin="Jogo_"..game.PlaceId,children=function() return others end})
 if getnilinstances then
  table.insert(main,{name="Nil Instances",kind="folder",key="nilroot",live=true,origin="Jogo_"..game.PlaceId,children=function()
   local r={}
   for _,o in ipairs(getnilinstances()) do local ok,n=pcall(liveNode,o); if ok then table.insert(r,n) end end
   return r
  end})
 end
 return main
end
local gameWin
local function openGame()
 if gameWin and gameWin.Parent then return end
 local r,gbody,gw,gh,_,gtop=window("Explorer Game Test",60,50,500,430)
 gameWin=r
 local refresh=tree(gbody,gw,gh,gameRoots,openInst,true)
 local reload=button3D(gtop,"Atualizar",74,26,C.row,function() refresh() end)
 reload.Position=UDim2.fromOffset(gw-114,4)
end
local gameBtn=button3D(body,"Explorer Game Test",122,30,C.sel,openGame)
do
 local t=gameBtn:FindFirstChildOfClass("TextButton")
 t.TextSize=10; t.TextXAlignment=Enum.TextXAlignment.Right; new("UIPadding",{PaddingRight=UDim.new(0,4)},t)
end
local search=body:FindFirstChildOfClass("TextBox")
search.Size=UDim2.fromOffset(w-196,28)
gameBtn.Position=UDim2.fromOffset(w-182,39)
glyph(gameBtn:FindFirstChildOfClass("TextButton"),"game",4,.5)
local langBtn
local _,lb=button3D(body,LANGS[lang],48,30,C.row,function()
 lang=lang%3+1
 langBtn.Text=LANGS[lang]
 for o,apply in pairs(hooked) do if o~=langBtn then apply() end end -- o botão de idioma não é retraduzido
end)
langBtn=lb
lb.Parent.Position=UDim2.fromOffset(w-56,39)
local mini,toggle,toggleScale=false,nil,nil
local function setMini(v)
 if not root.Parent then return toast("Execute o script de novo para reabrir") end
 mini=v
 if v then
  closePopup()
  for r,shut in pairs(windows) do if r~=root then shut() end end
  tw(scale,.25,{Scale=0})
  task.delay(.25,function() if mini then root.Visible=false end end)
  toggle.Visible=true; toggleScale.Scale=0; tw(toggleScale,.35,{Scale=1},Enum.EasingStyle.Back)
 else
  root.Visible=true; toggle.Visible=false
  tw(scale,.4,{Scale=root:GetAttribute("S")},Enum.EasingStyle.Back)
 end
end
local minBtn,minB=button3D(top,"",34,30,C.row,function() setMini(true) end)
glyph(minB,"min",8,.5)
minBtn.Position=UDim2.fromOffset(w-76,2)
toggle=button3D(gui,"RBX",66,52,C.acc,function() setMini(false) end)
toggle.Position=UDim2.new(0,8,.5,0); toggle.Visible=false
toggleScale=new("UIScale",{},toggle)
local key=UIS.InputBegan:Connect(function(i,typing)
 if not typing and i.KeyCode==Enum.KeyCode.RightShift then setMini(not mini) end
end)
root.Destroying:Connect(function() toggle:Destroy() end)
gui.Destroying:Connect(function() key:Disconnect() end)
