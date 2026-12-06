-- NOVA 2.2 RU | Local Luau menu. No server/admin privileges.
local Players = game:GetService('Players')
local Run = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local Tween = game:GetService('TweenService')
local Tags = game:GetService('CollectionService')
local LP = Players.LocalPlayer
local parent = LP:WaitForChild('PlayerGui')
local old = parent:FindFirstChild('NovaMenu')
if old then old:Destroy() end
local gui = Instance.new('ScreenGui')
gui.Name = 'NovaMenu'
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent
local bg = Color3.fromRGB(17,19,29)
local panel = Color3.fromRGB(29,32,46)
local accent = Color3.fromRGB(157,122,255)
local white = Color3.fromRGB(239,240,250)
local muted = Color3.fromRGB(151,157,183)
local green = Color3.fromRGB(88,230,167)
local state = {ESP=false, Aim=false, FloatAim=true, Team=false, Circle=true, Wall=true, IgnoreGrass=true, AutoADS=true, ManualADS=false, HoldADS=false, HipRange=60, ADSRange=180, FOV=150, Smooth=0.22}
local connections, marks = {}, {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections,c)
    return c
end
local function make(class, p, props)
    local o = Instance.new(class)
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=p
    return o
end
local function round(p, r)
    return make('UICorner',p,{CornerRadius=UDim.new(0,r)})
end
local function stroke(p,c,t,alpha)
    return make('UIStroke',p,{Color=c,Thickness=t,Transparency=alpha or 0})
end
local function label(p,txt,size,pos,sz,col,bold)
    return make('TextLabel',p,{BackgroundTransparency=1,Text=txt,TextSize=size,
        Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
        TextColor3=col or white,Position=pos,Size=sz,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(p,txt,pos,sz)
    local b=make('TextButton',p,{Text=txt,Position=pos,Size=sz,BackgroundColor3=panel,
        TextColor3=white,Font=Enum.Font.GothamBold,TextSize=14,AutoButtonColor=false})
    round(b,9)
    return b
end
local function tw(o, props, seconds)
    Tween:Create(o,TweenInfo.new(seconds or .2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
-- FOV ring; one screen pixel coordinate system for ring and camera projection.
local ring=make('Frame',gui,{Name='FOVCircle',AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    Size=UDim2.fromOffset(state.FOV*2,state.FOV*2),BackgroundTransparency=1,ZIndex=1})
make('UICorner',ring,{CornerRadius=UDim.new(1,0)})
local ringStroke=stroke(ring,accent,1.6,.15)
-- Main menu
local main=make('Frame',gui,{Position=UDim2.new(0,18,.5,-160),Size=UDim2.fromOffset(300,320),
    BackgroundColor3=bg,BorderSizePixel=0,ZIndex=5,Visible=false})
round(main,15); stroke(main,accent,1,.55)
local header=make('Frame',main,{Size=UDim2.new(1,0,0,53),BackgroundTransparency=1,Active=true})
label(header,'N O V A  2.2',20,UDim2.fromOffset(13,5),UDim2.fromOffset(170,25),white,true)
label(header,'ВИЗУАЛ / НАВЕДЕНИЕ',10,UDim2.fromOffset(14,29),UDim2.fromOffset(175,16),muted,false)
local mini=button(header,'–',UDim2.new(1,-68,0,12),UDim2.fromOffset(26,26))
local close=button(header,'×',UDim2.new(1,-36,0,12),UDim2.fromOffset(26,26))
local restore=button(gui,'NOVA',UDim2.new(0,18,.5,-18),UDim2.fromOffset(72,36))
restore.BackgroundColor3=bg; restore.ZIndex=6; restore.Visible=false; stroke(restore,accent,1,.2)
local content=make('ScrollingFrame',main,{Position=UDim2.fromOffset(10,55),Size=UDim2.new(1,-20,1,-80),
    BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=accent,
    CanvasSize=UDim2.fromOffset(0,690),ClipsDescendants=true})
local status=label(main,'ГОТОВО • локальный режим',10,UDim2.new(0,14,1,-23),UDim2.new(1,-28,0,18),muted,false)
local refreshToggle={}
local refreshAimButton
local function setOption(key,value)
    state[key]=value
    if refreshToggle[key] then refreshToggle[key]() end
    if (key=='Aim' or key=='FloatAim') and refreshAimButton then refreshAimButton() end
end
local function toggle(text,key,y)
    local b=button(content,'',UDim2.fromOffset(0,y),UDim2.new(1,-5,0,34))
    label(b,text,13,UDim2.fromOffset(10,0),UDim2.new(1,-65,1,0),white,false)
    local track=make('Frame',b,{Position=UDim2.new(1,-45,.5,-9),Size=UDim2.fromOffset(34,18),BackgroundColor3=muted})
    round(track,12)
    local dot=make('Frame',track,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(12,12),BackgroundColor3=white})
    round(dot,10)
    local function draw()
        tw(track,{BackgroundColor3=state[key] and accent or Color3.fromRGB(66,70,90)})
        tw(dot,{Position=UDim2.fromOffset(state[key] and 19 or 3,3)})
    end
    refreshToggle[key]=draw
    connect(b.Activated,function() setOption(key,not state[key]) end)
    draw()
end
local function slider(text,key,y,lo,hi,step,format)
    local holder=make('Frame',content,{Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,-5,0,52),BackgroundColor3=panel})
    round(holder,9)
    label(holder,text,12,UDim2.fromOffset(10,2),UDim2.new(1,-65,0,22),white,false)
    local val=label(holder,'',12,UDim2.new(1,-65,0,2),UDim2.fromOffset(55,22),accent,true)
    val.TextXAlignment=Enum.TextXAlignment.Right
    local bar=make('Frame',holder,{Position=UDim2.new(0,12,0,34),Size=UDim2.new(1,-24,0,5),BackgroundColor3=Color3.fromRGB(60,64,84),Active=true})
    round(bar,6)
    local fill=make('Frame',bar,{BackgroundColor3=accent,Size=UDim2.fromScale(0,1)}); round(fill,6)
    local knob=make('Frame',bar,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(13,13),BackgroundColor3=white,Active=true}); round(knob,10)
    local hit=make('TextButton',holder,{Position=UDim2.new(0,6,0,23),Size=UDim2.new(1,-12,0,27),Text='',BackgroundTransparency=1,ZIndex=3})
    local active
    local function draw()
        local f=(state[key]-lo)/(hi-lo)
        fill.Size=UDim2.fromScale(f,1); knob.Position=UDim2.fromScale(f,.5)
        val.Text=format(state[key])
    end
    local function change(x)
        if bar.AbsoluteSize.X <= 0 then return end
        local f=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        state[key]=math.clamp(lo+math.floor(f*(hi-lo)/step+.5)*step,lo,hi)
        draw()
    end
    connect(hit.InputBegan,function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            active=i; content.ScrollingEnabled=false; change(i.Position.X)
        end
    end)
    connect(UIS.InputChanged,function(i)
        if active and (i==active or (active.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then change(i.Position.X) end
    end)
    connect(UIS.InputEnded,function(i)
        if i==active then active=nil; content.ScrollingEnabled=true end
    end)
    draw()
end
toggle('ESP: имена и расстояние','ESP',0)
toggle('Аимбот','Aim',40)
toggle('Проверка команды','Team',80)
toggle('Круг наведения','Circle',120)
toggle('Проверка препятствий','Wall',160)
toggle('Игнорировать траву','IgnoreGrass',200)
toggle('Прицел: кнопка игры','AutoADS',240)
toggle('Прицел: удержание','HoldADS',280)
toggle('Прицел (ручной режим)','ManualADS',320)
slider('Радиус круга','FOV',362,40,400,5,function(v) return tostring(v)..' px' end)
slider('Сила наведения','Smooth',420,.05,1,.05,function(v) return string.format('%d%%',math.floor(v*100+.5)) end)
slider('Дальность от бедра','HipRange',478,5,500,5,function(v) return tostring(v)..' м' end)
slider('Дальность в прицеле','ADSRange',536,5,500,5,function(v) return tostring(v)..' м' end)
toggle('Плавающая кнопка АИМ','FloatAim',634)
-- Separate movable touch button. A drag never toggles the setting.
local aimButton=button(gui,'АИМ\nВЫКЛ',UDim2.fromScale(.72,.72),UDim2.fromOffset(64,64))
aimButton.Name='FloatingAim'
aimButton.ZIndex=12
aimButton.TextSize=12
aimButton.TextWrapped=true
aimButton.Visible=false
aimButton.Active=true
aimButton:FindFirstChildOfClass('UICorner').CornerRadius=UDim.new(0,32)
local aimBorder=stroke(aimButton,accent,2,.1)
local ready=false
refreshAimButton=function()
    aimButton.Visible=ready and state.FloatAim
    aimButton.Text=state.Aim and 'АИМ\nВКЛ' or 'АИМ\nВЫКЛ'
    aimButton.BackgroundColor3=state.Aim and Color3.fromRGB(28,114,81) or bg
    aimBorder.Color=state.Aim and green or accent
end
local floatInput,floatStart,floatBase,floatMoved
local function clampFloat(x,y)
    local cam=workspace.CurrentCamera
    local size=cam and cam.ViewportSize or Vector2.new(800,450)
    local w,h=aimButton.AbsoluteSize.X,aimButton.AbsoluteSize.Y
    return math.clamp(x,0,math.max(0,size.X-w)),math.clamp(y,0,math.max(0,size.Y-h))
end
connect(aimButton.InputBegan,function(i)
    if floatInput or (i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1) then return end
    floatInput=i; floatStart=Vector2.new(i.Position.X,i.Position.Y)
    floatBase=aimButton.AbsolutePosition; floatMoved=false
end)
connect(UIS.InputChanged,function(i)
    if not floatInput then return end
    if i~=floatInput and not (floatInput.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement) then return end
    local d=Vector2.new(i.Position.X,i.Position.Y)-floatStart
    if d.Magnitude>=8 then floatMoved=true end
    if floatMoved then
        local x,y=clampFloat(floatBase.X+d.X,floatBase.Y+d.Y)
        aimButton.Position=UDim2.fromOffset(x,y)
    end
end)
connect(UIS.InputEnded,function(i)
    if i~=floatInput then return end
    local tap=not floatMoved and (Vector2.new(i.Position.X,i.Position.Y)-floatStart).Magnitude<8
    floatInput=nil
    if tap and aimButton.Visible then setOption('Aim',not state.Aim) end
end)
-- Drag from title bar, not from sliders.
local drag,start,base
connect(header.InputBegan,function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        drag=i; start=i.Position; base=main.Position
    end
end)
connect(UIS.InputChanged,function(i)
    if drag and (i==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
        local d=i.Position-start
        main.Position=UDim2.new(base.X.Scale,base.X.Offset+d.X,base.Y.Scale,base.Y.Offset+d.Y)
    end
end)
connect(UIS.InputEnded,function(i) if i==drag then drag=nil end end)
connect(mini.Activated,function() main.Visible=false; restore.Visible=true end)
connect(restore.Activated,function() restore.Visible=false; main.Visible=true end)
local function removeMark(p)
    local m=marks[p]
    if m then m.h:Destroy(); m.b:Destroy(); marks[p]=nil end
end
local function valid(p)
    if p==LP or (state.Team and LP.Team and not p.Neutral and p.Team==LP.Team) then return nil end
    local c=p.Character
    local hum=c and c:FindFirstChildOfClass('Humanoid')
    local head=c and c:FindFirstChild('Head')
    if not hum or hum.Health<=0 or not head or not head:IsA('BasePart') then return nil end
    return c,head
end
local function mark(p,c,head)
    local m=marks[p]
    if m and m.character==c and m.head==head and m.h.Parent and m.b.Parent then return m end
    removeMark(p)
    local h=make('Highlight',c,{Name='NovaLocalHighlight',Adornee=c,FillColor=accent,FillTransparency=.72,
        OutlineColor=white,OutlineTransparency=.12,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop})
    local b=make('BillboardGui',gui,{Name='NovaLabel',Adornee=head,Size=UDim2.fromOffset(180,35),
        StudsOffsetWorldSpace=Vector3.new(0,2.4,0),AlwaysOnTop=true,LightInfluence=0})
    local t=label(b,'',12,UDim2.fromScale(0,0),UDim2.fromScale(1,1),white,true)
    t.TextXAlignment=Enum.TextXAlignment.Center; t.TextStrokeColor3=Color3.new(0,0,0); t.TextStrokeTransparency=.1
    m={h=h,b=b,t=t,character=c,head=head}; marks[p]=m
    return m
end
-- Decorative grass/foliage may be grouped in models or folders.
-- Never exclude Terrain itself or an entire generic map folder.
local function grassObject(part)
    if part==workspace.Terrain or not part:IsA('BasePart') then return nil end
    local obj=part
    while obj and obj~=workspace do
        if obj:IsA('BasePart') or obj:IsA('Model') or obj:IsA('Folder') then
            local name=string.lower(obj.Name):gsub('[%s_%-%.]','')
            if Tags:HasTag(obj,'DecorativeGrass') or Tags:HasTag(obj,'Grass')
                or name:find('grass',1,true) or name:find('foliage',1,true)
                or name:find('трава',1,true) or name:find('weed',1,true) then
                -- Exclude the individual hit part, not the whole model.
                return part
            end
        end
        obj=obj.Parent
    end
    -- Some games use unnamed, noncollidable decorative meshes.
    if not part.CanCollide and (part:IsA('MeshPart') or part:FindFirstChildOfClass('SpecialMesh')) then
        local size=part.Size
        if math.max(size.X,size.Y,size.Z)<=18 then return part end
    end
    return nil
end
local function clearShot(cam,point,c)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    local ignored={cam}
    if LP.Character then table.insert(ignored,LP.Character) end
    local origin=cam.CFrame.Position
    local direction=point-origin
    for _=1,48 do
        params.FilterDescendantsInstances=ignored
        local hit=workspace:Raycast(origin,direction,params)
        if not hit or hit.Instance:IsDescendantOf(c) then return true end
        local grass=state.IgnoreGrass and grassObject(hit.Instance)
        if not grass then return false end
        table.insert(ignored,grass)
    end
    return false
end
local METERS_PER_STUD=.28
-- The mobile aim button in the supplied screenshots is at 88.4% / 54%.
-- Calibrate the button if a different screen layout or HUD scale is used.
local aimX,aimY=.884,.54
local aimTouch,aimLatched=nil,false
local calibrating=false
local calibration=button(content,'Настроить кнопку прицела',UDim2.fromOffset(0,594),UDim2.new(1,-5,0,34))
local hint=label(gui,'Нажми игровую кнопку прицела',14,UDim2.new(.5,-150,0,12),UDim2.fromOffset(300,32),white,true)
hint.BackgroundTransparency=.15; hint.BackgroundColor3=bg; hint.TextXAlignment=Enum.TextXAlignment.Center; hint.Visible=false; hint.ZIndex=10
round(hint,8)
local function within(o,x,y)
    local p,s=o.AbsolutePosition,o.AbsoluteSize
    return o.Visible and x>=p.X and x<=p.X+s.X and y>=p.Y and y<=p.Y+s.Y
end
connect(calibration.Activated,function()
    calibrating=true; hint.Visible=true; main.Visible=false; restore.Visible=false
end)
connect(UIS.InputBegan,function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton2 then
        aimTouch=i; aimLatched=true; return
    end
    if i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1 then return end
    local cam=workspace.CurrentCamera
    if not cam then return end
    local size=cam.ViewportSize
    if size.X<=0 or size.Y<=0 then return end
    local x,y=i.Position.X,i.Position.Y
    if within(aimButton,x,y) then return end
    if calibrating then
        aimX,aimY=x/size.X,y/size.Y
        calibrating=false; hint.Visible=false; restore.Visible=true
        aimTouch=i; aimLatched=not aimLatched
        return
    end
    if within(main,x,y) or within(restore,x,y) or within(aimButton,x,y) then return end
    local dx,dy=x-aimX*size.X,y-aimY*size.Y
    if dx*dx+dy*dy<=(size.Y*.075)^2 then
        aimTouch=i; aimLatched=not aimLatched
    end
end)
connect(UIS.InputEnded,function(i)
    if i==aimTouch then
        aimTouch=nil
        if state.HoldADS or i.UserInputType==Enum.UserInputType.MouseButton2 then aimLatched=false end
    end
end)
connect(LP.CharacterAdded,function() aimTouch=nil; aimLatched=false end)
local function inADS()
    if not state.AutoADS then return state.ManualADS end
    if state.HoldADS then return aimTouch~=nil end
    return aimLatched
end
local renderName='NovaMenu_Local_'..LP.UserId
Run:UnbindFromRenderStep(renderName)
local stopped=false
local function cleanup()
    if stopped then return end
    stopped=true
    Run:UnbindFromRenderStep(renderName)
    for p in pairs(marks) do removeMark(p) end
    for _,c in ipairs(connections) do c:Disconnect() end
end
connect(gui.Destroying,cleanup)
connect(close.Activated,function() cleanup(); gui:Destroy() end)
connect(Players.PlayerRemoving,removeMark)
local elapsed=0
local lastViewport
Run:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,function(dt)
    local cam=workspace.CurrentCamera
    if not cam then return end
    if lastViewport~=cam.ViewportSize then
        lastViewport=cam.ViewportSize
        local x,y=clampFloat(aimButton.AbsolutePosition.X,aimButton.AbsolutePosition.Y)
        aimButton.Position=UDim2.fromOffset(x,y)
    end
    ring.Visible=state.Circle
    ring.Size=UDim2.fromOffset(state.FOV*2,state.FOV*2)
    local center=cam.ViewportSize*.5
    ring.Position=UDim2.fromOffset(center.X,center.Y)
    local target,nearest,count=nil,state.FOV,0
    local ads=inADS()
    local maxRange=ads and state.ADSRange or state.HipRange
    local root=LP.Character and LP.Character:FindFirstChild('HumanoidRootPart')
    local origin=root and root.Position or cam.CFrame.Position
    elapsed=elapsed+dt
    for _,p in ipairs(Players:GetPlayers()) do
        local c,head=valid(p)
        if c then
            count=count+1
            if state.ESP then
                local m=mark(p,c,head)
                if elapsed>=.12 or m.t.Text=='' then
                    m.t.Text=string.format('%s  •  %d м',p.DisplayName,math.floor((head.Position-origin).Magnitude*METERS_PER_STUD+.5))
                end
            else removeMark(p) end
            if state.Aim and (head.Position-origin).Magnitude*METERS_PER_STUD<=maxRange then
                local candidates={head}
                local torso=c:FindFirstChild('UpperTorso') or c:FindFirstChild('Torso') or c:FindFirstChild('HumanoidRootPart')
                if torso and torso:IsA('BasePart') then table.insert(candidates,torso) end
                for _,part in ipairs(candidates) do
                    local point,onScreen=cam:WorldToViewportPoint(part.Position)
                    local dist=(Vector2.new(point.X,point.Y)-center).Magnitude
                    if onScreen and point.Z>0 and dist<=nearest and (not state.Wall or clearShot(cam,part.Position,c)) then
                        target=part; nearest=dist
                        break
                    end
                end
            end
        else removeMark(p) end
    end
    if elapsed>=.12 then
        status.Text=string.format('%s • %d м • целей: %d',ads and 'Прицел' or 'Бедро',maxRange,count)
        restore.Text=ads and ('ПРИЦЕЛ '..maxRange..' м') or ('БЕДРО '..maxRange..' м')
        restore.Size=UDim2.fromOffset(112,36); restore.TextSize=11
        elapsed=0
    end
    ringStroke.Color=target and green or (ads and Color3.fromRGB(255,104,104) or accent)
    if state.Aim and target then
        local alpha=1-(1-state.Smooth)^math.clamp(dt*60,0,6)
        cam.CFrame=cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position,target.Position),alpha)
    end
end)
-- Animated startup log.
local splash=make('Frame',gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(290,160),
    BackgroundColor3=bg,ZIndex=20}); round(splash,16); stroke(splash,accent,1,.2)
local logo=label(splash,'N O V A',28,UDim2.fromOffset(0,12),UDim2.new(1,0,0,36),accent,true)
logo.TextXAlignment=Enum.TextXAlignment.Center
local log=label(splash,'Инициализация...',12,UDim2.fromOffset(18,65),UDim2.new(1,-36,0,25),white,false)
local progress=make('Frame',splash,{Position=UDim2.fromOffset(18,105),Size=UDim2.new(1,-36,0,6),BackgroundColor3=panel}); round(progress,6)
local progressFill=make('Frame',progress,{Size=UDim2.fromScale(0,1),BackgroundColor3=accent}); round(progressFill,6)
local pct=label(splash,'0%',11,UDim2.fromOffset(18,120),UDim2.new(1,-36,0,20),muted,false)
pct.TextXAlignment=Enum.TextXAlignment.Right
ring.Visible=false
for i,msg in ipairs({'Интерфейс готов','Круг наведения готов','Модули ESP и наведения готовы','NOVA загружена'}) do
    if stopped then break end
    log.Text=msg; pct.Text=tostring(i*25)..'%'; tw(progressFill,{Size=UDim2.fromScale(i/4,1)},.3)
    task.wait(.38)
end
if not stopped then splash:Destroy(); main.Visible=true; ready=true; refreshAimButton() end
