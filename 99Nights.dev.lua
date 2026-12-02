-- GENERATED DEV BUILD; edit src modules, not this artifact.
local VERSION="1.0.0-dev.1"
local MODULES={}
MODULES["World"]=(function()
return function(ctx)
local player=ctx.Player
local function say(s) ctx.Say(s) end
local function character()
    local c=player.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    local r=c and c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health>0 then return c,h,r end
end
local function resolve(parts)
    local x=workspace
    for _,name in ipairs(parts) do x=x and x:FindFirstChild(name) end
    return x
end
local function position(x)
    if not x or not x:IsDescendantOf(workspace) then return end
    if x:IsA("BasePart") then return x.Position end
    if x:IsA("Model") and x:FindFirstChildWhichIsA("BasePart",true) then
        return x:GetPivot().Position
    end
end
local function chest(x)
    -- Only the two exact names seen in the supplied log.
    return x.Name=="Item Chest" or x.Name=="Item Chest2"
end
local function teleport(x)
    local c,h,r=character()
    local p=position(x)
    if not c or not p then say("Target/character unavailable or not streamed in"); return false end
    -- Experimental landing offset, NOT a coordinate or range obtained from the log.
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={c,x}
    params.RespectCanCollide=true
    for _,offset in ipairs({Vector3.new(8,0,0),Vector3.new(-8,0,0),Vector3.new(0,0,8),Vector3.new(0,0,-8)}) do
        local hit=workspace:Raycast(p+offset+Vector3.new(0,12,0),Vector3.new(0,-40,0),params)
        if hit and hit.Normal.Y>0.65 then
            local landing=hit.Position+Vector3.new(0,h.HipHeight+r.Size.Y/2+0.5,0)
            local overlap=OverlapParams.new()
            overlap.FilterType=Enum.RaycastFilterType.Exclude
            overlap.FilterDescendantsInstances={c}
            overlap.RespectCanCollide=true
            local _,size=c:GetBoundingBox()
            if #workspace:GetPartBoundsInBox(CFrame.new(landing),size,overlap)==0 then
                c:PivotTo(CFrame.new(landing)*r.CFrame.Rotation*(r.CFrame:Inverse()*c:GetPivot()))
                r.AssemblyLinearVelocity=Vector3.zero
                r.AssemblyAngularVelocity=Vector3.zero
                say("Moved locally to "..x.Name.."; server acceptance unverified")
                return true
            end
        end
    end
    say("No clear landing point found; move closer and retry")
    return false
end
local function candidates(wantChest)
    local items=workspace:FindFirstChild("Items")
    local _,_,r=character()
    local rows={}
    if not items or not r then return rows end
    for _,x in ipairs(items:GetChildren()) do
        local p=position(x)
        if p and ((wantChest and chest(x) and not ctx.Confirmed[x]) or
            (not wantChest and not chest(x) and (not ctx.ImportantOnly or ctx.Priority[x.Name]))) then
            table.insert(rows,{item=x,distance=(p-r.Position).Magnitude})
        end
    end
    table.sort(rows,function(a,b) return a.distance<b.distance end)
    return rows
end
local function camp() teleport(resolve({"Map","Campground","MainFire"})) end
local function nextChest()
    local row=candidates(true)[1]
    if not row then say("No loaded, unconfirmed chest found"); return end
    if teleport(row.item) then
        ctx.Selected=row.item
        say("Selected "..ctx.Selected.Name..". Open in game, then confirm manually below.")
    end
end

ctx.Character=character
ctx.Position=position
ctx.IsChest=chest
ctx.Teleport=teleport
ctx.Candidates=candidates
ctx.Camp=camp
ctx.NextChest=nextChest
end

end)()
MODULES["Speed"]=(function()
return function(ctx)
local speedState,speedConnection
local function say(s) ctx.Say(s) end
local character=ctx.Character
local function stopSpeed()
    if speedConnection then speedConnection:Disconnect(); speedConnection=nil end
    local s=speedState
    speedState=nil
    if s and s.h.Parent and s.h.WalkSpeed==s.applied then s.h.WalkSpeed=s.before end
end
local function toggleSpeed()
    if speedState then stopSpeed(); say("Speed OFF"); return end
    local _,h=character()
    local v=tonumber(ctx.SpeedText())
    if not h or not v or v~=v or v==math.huge or v<=h.WalkSpeed then
        say("Enter a finite speed greater than current WalkSpeed; no verified preset") return
    end
    speedState={h=h,before=h.WalkSpeed,applied=v}
    h.WalkSpeed=v
    speedConnection=h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if speedState and h.WalkSpeed~=speedState.applied then
            stopSpeed(); say("Game changed speed; toggle cancelled")
        end
    end)
    say("Speed ON: "..v.." (local test)")
end

ctx.StopSpeed=stopSpeed
ctx.ToggleSpeed=toggleSpeed
end

end)()
MODULES["Interface"]=(function()
return function(ctx)
local gui=ctx.Gui
local chestTab=false
local candidates,teleport,chest=ctx.Candidates,ctx.Teleport,ctx.IsChest
local camp,nextChest,toggleSpeed=ctx.Camp,ctx.NextChest,ctx.ToggleSpeed
local function make(class, parent, props)
    local x = Instance.new(class)
    for k,v in pairs(props) do x[k] = v end
    x.Parent = parent
    return x
end
local panel = make("Frame", gui, {Size=UDim2.fromOffset(370,460),
    Position=UDim2.new(0,12,0.5,-230), BackgroundColor3=Color3.fromRGB(30,34,40)})
local function button(parent, text, x,y,w, fn)
    local b = make("TextButton",parent,{Text=text,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,28), TextSize=13})
    b.Activated:Connect(fn)
    return b
end
local status = make("TextLabel",panel,{Position=UDim2.fromOffset(8,365),
    Size=UDim2.fromOffset(354,88),TextWrapped=true,TextSize=14,
    BackgroundTransparency=1,TextColor3=Color3.new(1,1,1),Text="Ready: B camp | C chest | R speed"})
local function say(s) status.Text=s end
local speedBox=make("TextBox",panel,{Position=UDim2.fromOffset(8,72),Size=UDim2.fromOffset(170,28),PlaceholderText="Speed: enter a test value",Text="",ClearTextOnFocus=false,TextSize=13})
ctx.SpeedText=function() return speedBox.Text end
ctx.Say=say
local list=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(8,144),Size=UDim2.fromOffset(354,214),
    CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=6})
local function refresh()
    for _,x in ipairs(list:GetChildren()) do x:Destroy() end
    local rows=candidates(chestTab)
    for i,row in ipairs(rows) do
        local x=row.item
        button(list,string.format("%s | %.0f studs%s",x.Name,row.distance,chestTab and " | ?" or ""),
            0,(i-1)*30,338,function()
                if teleport(x) and chest(x) then ctx.Selected=x end
            end)
    end
    list.CanvasSize=UDim2.fromOffset(0,#rows*30)
end
local function snapshot()
    local x=ctx.Selected
    if not x then say("Select a chest first"); return end
    local lines={"CHEST SNAPSHOT "..x.Name.." @ "..os.clock(),"Parent="..tostring(x.Parent)}
    local function add(obj)
        for k,v in pairs(obj:GetAttributes()) do
            table.insert(lines,obj:GetFullName().." @"..k.."="..tostring(v))
        end
        if obj:IsA("ValueBase") then table.insert(lines,obj:GetFullName().."="..tostring(obj.Value)) end
        if obj:IsA("ProximityPrompt") then table.insert(lines,obj:GetFullName().." Enabled="..tostring(obj.Enabled)) end
    end
    add(x)
    for _,d in ipairs(x:GetDescendants()) do add(d) end
    print(table.concat(lines,"\n"))
    say("Snapshot printed. Compare BEFORE/AFTER; changes alone do not prove opened state.")
end
button(panel,"B Camp",8,8,100,camp)
button(panel,"C Chest",116,8,100,nextChest)
button(panel,"R Speed",224,8,100,toggleSpeed)
button(panel,"Items",8,40,100,function() chestTab=false; refresh() end)
button(panel,"Chests (?)",116,40,100,function() chestTab=true; refresh() end)
local filter
filter=button(panel,"Priority: ON",224,40,138,function()
    ctx.ImportantOnly=not ctx.ImportantOnly
    filter.Text="Priority: "..(ctx.ImportantOnly and "ON" or "OFF")
    refresh()
end)
button(panel,"Snapshot chest",186,72,176,snapshot)
button(panel,"I opened selected chest",8,108,200,function()
    if ctx.Selected then ctx.Confirmed[ctx.Selected]=true; say("Manual confirmation saved for this instance"); ctx.Selected=nil; refresh()
    else say("Select a chest first") end
end)
button(panel,"Reset list",216,108,100,function() table.clear(ctx.Confirmed); refresh(); say("Manual marks cleared") end)
button(panel,"X",332,8,30,function() ctx.Stop() end)

ctx.Refresh=refresh
refresh()
end

end)()
MODULES["Controls"]=(function()
return function(ctx)
local UIS=game:GetService("UserInputService")
ctx.Connect(UIS.InputBegan,function(input,processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode==Enum.KeyCode.B then ctx.Camp()
    elseif input.KeyCode==Enum.KeyCode.C then ctx.NextChest()
    elseif input.KeyCode==Enum.KeyCode.R then ctx.ToggleSpeed() end
end)
ctx.Connect(ctx.Player.CharacterAdded,function()
    ctx.StopSpeed(); ctx.Selected=nil; ctx.Say("Respawn: speed OFF")
end)
ctx.Worker=task.spawn(function()
    while ctx.Alive do
        task.wait(2)
        if ctx.Alive then ctx.Refresh() end
    end
end)
end

end)()
local MODULE_ORDER={"World","Speed","Interface","Controls"}
local env=(type(getgenv)=="function" and getgenv()) or shared
assert(type(env)=="table","Executor environment unavailable")
assert(game.GameId==7326934954 or ((not game.GameId or game.GameId==0) and game.PlaceId==126509999114328),"Wrong game")
local old=env.MetaEpiphany99NightsRuntime
if old and old.Alive then error("99 Nights already running; stop through Universal Launcher") end
if not game:IsLoaded() then game.Loaded:Wait() end
local players=game:GetService("Players")
local player=players.LocalPlayer
while not player do task.wait(0.1); player=players.LocalPlayer end
local pg=player:WaitForChild("PlayerGui")
local ctx={Alive=true,Ready=false,Version=VERSION,Player=player,Connections={},
    Confirmed=setmetatable({}, {__mode="k"}),ImportantOnly=true,
    Priority={["Good Axe"]=true,["Cooked Morsel"]=true,["Cooked Turkey Leg"]=true,["Coal"]=true,["Leather Body"]=true}}
ctx.Say=function(s) warn(s) end
ctx.SpeedText=function() return "" end
function ctx.Connect(signal,fn)
    local c=signal:Connect(fn); table.insert(ctx.Connections,c); return c
end
function ctx.Stop()
    if not ctx.Alive then return end
    ctx.Alive=false; ctx.Ready=false
    if ctx.Worker and coroutine.running()~=ctx.Worker then task.cancel(ctx.Worker) end
    if ctx.StopSpeed then ctx.StopSpeed() end
    for _,c in ipairs(ctx.Connections) do c:Disconnect() end
    ctx.Connections={}
    if ctx.Gui then ctx.Gui:Destroy() end
end
env.MetaEpiphany99NightsRuntime=ctx
local ok,err=xpcall(function()
    ctx.Gui=Instance.new("ScreenGui")
    ctx.Gui.Name="MetaEpiphany99NightsUI"; ctx.Gui.ResetOnSpawn=false; ctx.Gui.Parent=pg
    ctx.Connect(ctx.Gui.Destroying,ctx.Stop)
    for _,name in ipairs(MODULE_ORDER) do MODULES[name](ctx) end
    ctx.Ready=true
end,debug.traceback)
if not ok then ctx.Stop(); error(err) end
