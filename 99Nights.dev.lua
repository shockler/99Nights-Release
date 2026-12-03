-- GENERATED DEV BUILD; edit src modules, not this artifact.
local VERSION="1.0.0-dev.6"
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
    -- Use a body clearance volume above the floor, not the entire avatar/tool bounding box at the root.
    if x:IsA("Model") then
        local ok,box=pcall(function() return x:GetBoundingBox() end)
        if ok then p=box.Position end
    end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={c,x}
    params.RespectCanCollide=true
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances={c}
    overlap.RespectCanCollide=true
    overlap.MaxParts=1
    local footDistance=math.max(0,h.HipHeight)+r.Size.Y/2
    if h.RigType==Enum.HumanoidRigType.R6 then
        local leg=c:FindFirstChild("Left Leg")
        if leg then footDistance=footDistance+leg.Size.Y end
    end
    local clearance=0.65
    local bodyHeight=math.max(3,footDistance+math.max(2,r.Size.Y)-clearance)
    local bodySize=Vector3.new(math.max(2.4,r.Size.X+0.4),bodyHeight,math.max(2.4,r.Size.Z+0.4))
    local angles={0,math.pi/2,math.pi,3*math.pi/2,math.pi/4,3*math.pi/4,5*math.pi/4,7*math.pi/4}
    local stats={missing=0,steep=0,blocked=0}
    local function findLanding()
        for _,radius in ipairs({4,6,8,12,16}) do
            for _,angle in ipairs(angles) do
                local offset=Vector3.new(radius*math.cos(angle),0,radius*math.sin(angle))
                -- Start near target height to reduce picking a roof above an indoor chest.
                local hit=workspace:Raycast(p+offset+Vector3.new(0,4,0),Vector3.new(0,-28,0),params)
                if not hit then stats.missing=stats.missing+1
                elseif hit.Normal.Y<=0.65 or hit.Position.Y>p.Y+2.5 then stats.steep=stats.steep+1
                else
                    local center=hit.Position+Vector3.new(0,clearance+bodyHeight/2,0)
                    if #workspace:GetPartBoundsInBox(CFrame.new(center),bodySize,overlap)==0 then
                        return hit.Position+Vector3.new(0,footDistance+0.2,0)
                    end
                    stats.blocked=stats.blocked+1
                end
            end
        end
    end
    local landing=findLanding()
    if not landing and stats.missing>0 and workspace.StreamingEnabled and (p-r.Position).Magnitude>80 then
        say("Requesting nearby terrain; retrying landing check")
        pcall(function() player:RequestStreamAroundAsync(p,2) end)
        local current=character()
        if current~=c or not position(x) or not ctx.Alive then
            say("Target/character changed; retry"); return false
        end
        landing=findLanding()
    end
    if not landing then
        say(string.format("No clear landing: no floor %d | steep/high %d | blocked %d",stats.missing,stats.steep,stats.blocked))
        return false
    end
    if not ctx.Alive or character()~=c or not position(x) then return false end
    c:PivotTo(c:GetPivot()+(landing-r.Position))
    r.AssemblyLinearVelocity=Vector3.zero
    r.AssemblyAngularVelocity=Vector3.zero
    say("Moved locally to "..x.Name.."; server acceptance unverified")
    return true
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
local speedState
local function say(s) ctx.Say(s) end
local character=ctx.Character
local function stopSpeed()
    local s=speedState
    speedState=nil
    if not s then return end
    if s.worker and coroutine.running()~=s.worker then
        pcall(task.cancel,s.worker)
    end
    if s.h.Parent and s.h.WalkSpeed==s.applied then
        s.h.WalkSpeed=s.before
    end
end
local function toggleSpeed()
    if speedState then stopSpeed(); say("Speed OFF"); return end
    local _,h=character()
    local v=tonumber(ctx.SpeedText())
    if not h or not v or v~=v or v==math.huge or v<=h.WalkSpeed then
        say("Enter a finite speed greater than current WalkSpeed; no verified preset") return
    end
    local s={h=h,before=h.WalkSpeed,applied=v}
    speedState=s
    h.WalkSpeed=v
    -- Check at a bounded interval so item-equipping speed resets do not
    -- cancel the user's toggle or cause recursive change-event writes.
    s.worker=task.spawn(function()
        while ctx.Alive and speedState==s do
            task.wait(0.15)
            if not ctx.Alive or speedState~=s then break end
            local _,current=character()
            if current~=s.h then
                stopSpeed(); say("Speed OFF: character unavailable"); break
            end
            local value=s.h.WalkSpeed
            if value~=s.applied then
                s.before=value
                -- Preserve a zero-speed movement lock; resume on normal movement.
                if value>0 then s.h.WalkSpeed=s.applied end
            end
        end
    end)
    say("Speed ON: "..v.." (local test)")
end

ctx.StopSpeed=stopSpeed
ctx.ToggleSpeed=toggleSpeed
end

end)()
MODULES["Farm"]=(function()
return function(ctx)
local player=ctx.Player
local UIS=game:GetService("UserInputService")
local cfg={FastChop=true,ChopAura=true,KillAura=true,AutoCollect=true,AutoPlant=true,
    Filter={Wood=true,RawMeat=true,CookedMeat=false,Scrap=true,Fuel=true,Sapling=false,Pelt=false}}
ctx.Farm=cfg
ctx.FarmInfo="FARM READY"
ctx.TreeDebug="TREE READY"
ctx.FarmRadiusText=function() return "100" end
ctx.FarmCapacityText=function() return "" end
local axes={["Old Axe"]=true,["Good Axe"]=true,["Strong Axe"]=true,Chainsaw=true}
local melee={["Old Axe"]=true,["Good Axe"]=true,["Strong Axe"]=true,Chainsaw=true,
    Spear=true,["Poison Spear"]=true}
local trees={["Small Tree"]=true,["Big Tree"]=true,
    TreeBig1=true,TreeBig2=true,TreeBig3=true,
    ["Fairy Small Tree"]=true,FairyTreeBig1=true,FairyTreeBig2=true,FairyTreeBig3=true,
    ["Snowy Small Tree"]=true,["Corrupted Small Tree"]=true,["Thanksgiving Small Tree"]=true,
    ThanksgivingTreeBig2=true,JungleTreeBig1=true,JungleTreeBig2=true,JungleTreeSmall1=true}
local mobs={Bunny=true,Turkey=true,Wolf=true,["Alpha Wolf"]=true,Bear=true,Cultist=true}
local groups={
    Log="Wood",Sapling="Sapling",Morsel="RawMeat",["Raw Morsel"]="RawMeat",
    ["Turkey Leg"]="RawMeat",["Raw Turkey Leg"]="RawMeat",["Raw Steak"]="RawMeat",
    ["Cooked Morsel"]="CookedMeat",["Cooked Turkey Leg"]="CookedMeat",["Cooked Steak"]="CookedMeat",
    Bolt="Scrap",["Sheet Metal"]="Scrap",["Old Radio"]="Scrap",Coal="Fuel",["Fuel Canister"]="Fuel",
    ["Bunny Foot"]="Pelt",["Wolf Pelt"]="Pelt",["Alpha Wolf Pelt"]="Pelt",["Bear Pelt"]="Pelt"}
local lastHit=setmetatable({},{__mode="k"})
local lastCollect=setmetatable({},{__mode="k"})
local lastPlant=setmetatable({},{__mode="k"})
local queued,queuedAt
local treeCalls,treeRejected,treeClicks=0,0,0
local seq=math.floor(os.time()*1000)+math.floor((os.clock()%1)*1000)
local counters={attack=0,collect=0,plant=0,errors=0}
local worker
local function folder(root,name) return root and root:FindFirstChild(name) end
local function radius()
    local n=tonumber(ctx.FarmRadiusText()) or 100
    if n~=n or n==math.huge or n==-math.huge then n=100 end
    return math.max(5,math.min(150,n))
end
local function remote(name)
    local rs=game:GetService("ReplicatedStorage")
    local r=folder(folder(rs,"RemoteEvents"),name)
    if r and r:IsA("RemoteFunction") then return r end
end
local function itemPosition(x)
    local main=folder(x,"Main")
    return ctx.Position(main) or ctx.Position(x)
end
local function isAxe(w)
    if not w then return false end
    if axes[w.Name] then return true end
    local tn=w:GetAttribute("ToolName")
    if tn=="GenericAxe" or tn=="Chainsaw" then return true end
    return w:GetAttribute("AxeLevel")~=nil or w:GetAttribute("WeaponResourceDamage")~=nil
end
local function isMelee(w)
    if not w then return false end
    if melee[w.Name] or isAxe(w) then return true end
    return w:GetAttribute("WeaponDamage")~=nil
end
local function isTree(x,w)
    if not x or x:GetAttribute("Destroyed")~=nil then return false end
    local res=x:GetAttribute("Resource")
    if not (trees[x.Name]==true or res~=nil) then return false end
    if w then
        local reqTier=x:GetAttribute("ToolTier")
        if reqTier then
            local myTier=w:GetAttribute("AxeLevel") or w:GetAttribute("ToolTier") or 1
            if myTier<reqTier then return false end
        end
    end
    return true
end
local function treeDistance(x,r)
    local trunk=folder(x,"Trunk") or folder(x,"TrunkPart") or folder(x,"Main")
    local p=ctx.Position(trunk) or ctx.Position(x)
    if not p then return end
    -- Measure to the nearest point on a real trunk when available,
    -- rather than the tall tree model's pivot.
    if trunk and trunk:IsA("BasePart") then
        local ok,near=pcall(function()
            local q=trunk.CFrame:PointToObjectSpace(r.Position)
            local s=trunk.Size/2
            return trunk.CFrame:PointToWorldSpace(Vector3.new(
                math.max(-s.X,math.min(s.X,q.X)),
                math.max(-s.Y,math.min(s.Y,q.Y)),
                math.max(-s.Z,math.min(s.Z,q.Z))))
        end)
        if ok then p=near end
    end
    return (p-r.Position).Magnitude
end
local function equipped(checkFn)
    local c=player.Character
    local handle=c and folder(c,"ToolHandle")
    local orig=handle and folder(handle,"OriginalItem")
    if orig and orig:IsA("ObjectValue") and orig.Value and checkFn(orig.Value) then
        return orig.Value
    end
    local inv=folder(player,"Inventory")
    if not inv then return end
    local pg=folder(player,"PlayerGui")
    local ui=folder(pg,"Interface")
    local hot=ui and ui:FindFirstChild("Hotbar",true)
    for _,x in ipairs(inv:GetChildren()) do
        if checkFn(x) then
            local b=folder(hot,"Button"..x.Name)
            local stroke=folder(b,"EquippedStroke")
            if (stroke and stroke.Enabled==true) or x:GetAttribute("Equipped")==true
                or x:GetAttribute("IsEquipped")==true then return x end
        end
    end
end
local function bagAndCount(c)
    local inv=folder(player,"Inventory")
    local contents=folder(player,"ItemBag")
    if not inv or not contents then return end
    local sack
    for _,x in ipairs(inv:GetChildren()) do
        if x.Name=="Old Sack" or x.Name=="Good Sack" or x.Name=="Giant Sack" then
            sack=x; break
        end
    end
    if not sack then return end
    local cap=tonumber(ctx.FarmCapacityText())
    if not cap or cap~=cap or cap<1 or cap>100 then
        cap=tonumber(sack:GetAttribute("Capacity"))
        if not cap or cap<1 or cap>100 then cap=sack.Name=="Old Sack" and 5 or nil end
        local handle=folder(c,"ToolHandle")
        local amount=handle and handle:FindFirstChild("BagAmount",true)
        local label=amount and amount:FindFirstChildWhichIsA("TextLabel",true)
        if label then
            local observed=tonumber(string.match(label.Text,"/%s*(%d+)"))
            if observed and observed>0 and observed<=100 then cap=observed end
        end
    end
    return sack,#contents:GetChildren(),cap
end
local function nearest(container,accept,r,now,last,interval,metric)
    local best,dist=nil,radius()
    if not container then return end
    for _,x in ipairs(container:GetChildren()) do
        if accept(x) and (not last[x] or now-last[x]>=interval) then
            local d
            if metric then d=metric(x,r) else
                local p=itemPosition(x); if p then d=(p-r.Position).Magnitude end
            end
            if d and d<=dist then best,dist=x,d end
        end
    end
    return best
end
local function nearby(container,accept,r,now,last,interval,metric,limit)
    local rows={}
    local maxDist=radius()
    if not container then return rows end
    for _,x in ipairs(container:GetChildren()) do
        if accept(x) and (not last[x] or now-last[x]>=interval) then
            local d
            if metric then d=metric(x,r) else
                local p=itemPosition(x); if p then d=(p-r.Position).Magnitude end
            end
            if d and d<=maxDist then table.insert(rows,{target=x,distance=d}) end
        end
    end
    table.sort(rows,function(a,b) return a.distance<b.distance end)
    local out={}
    local cap=limit or 6
    for i=1,math.min(#rows,cap) do out[i]=rows[i].target end
    return out
end
local function attack(target,weapon,r,now)
    local tree=isTree(target,weapon)
    local d
    if tree then d=treeDistance(target,r) else
        local p=itemPosition(target); if p then d=(p-r.Position).Magnitude end
    end
    if not d or d>radius() or not weapon then
        if tree then ctx.TreeDebug="TREE: out of range / missing trunk" end
        return
    end
    local rf=remote("ToolDamageObject")
    if not rf then ctx.FarmInfo="Attack remote unavailable"; if tree then ctx.TreeDebug="TREE: remote unavailable" end; return end
    lastHit[target]=now
    seq=seq+1
    local finalHit=false
    if tree then
        local hp=target:GetAttribute("Health")
        local dmg=weapon:GetAttribute("WeaponResourceDamage") or 10
        if type(hp)=="number" and hp<=dmg then finalHit=true end
    end
    local ok,result=pcall(function()
        return rf:InvokeServer(target,weapon,tostring(seq).."_"..tostring(player.UserId),r.CFrame,finalHit)
    end)
    local rejected=(not ok) or result==false or (type(result)=="table" and result.Success==false)
    counters.attack=counters.attack+1
    if rejected then counters.errors=counters.errors+1 end
    ctx.FarmInfo="Attack requests "..counters.attack.." | errors/rejections "..counters.errors
    if tree then
        treeCalls=treeCalls+1
        if rejected then treeRejected=treeRejected+1 end
        local replyStr=not ok and "error" or (type(result)=="table" and ("Success="..tostring(result.Success)) or tostring(result):sub(1,40))
        ctx.TreeDebug=string.format("TREE %s %.1f | calls %d | rejects %d | %s",target.Name,d,treeCalls,treeRejected,replyStr)
    end
end
local function collect(c,r,now)
    local sack,count,cap=bagAndCount(c)
    if not sack then ctx.FarmInfo="Collect: bag unavailable"; return end
    if not cap then ctx.FarmInfo="Collect: enter bag capacity"; return end
    if count>=cap then ctx.FarmInfo="Bag full "..count.."/"..cap; return end
    local items=folder(workspace,"Items")
    local target=nearest(items,function(x)
        local group=groups[x.Name]; return group and cfg.Filter[group] and not (cfg.AutoPlant and group=="Sapling")
    end,r,now,lastCollect,1.2)
    if not target then return end
    local rf=remote("RequestBagStoreItem")
    if not rf then ctx.FarmInfo="Collect remote unavailable"; return end
    lastCollect[target]=now
    local ok,result=pcall(function() return rf:InvokeServer(sack,target) end)
    counters.collect=counters.collect+1
    if not ok or result==false then counters.errors=counters.errors+1 end
    ctx.FarmInfo="Collect requests "..counters.collect.." | bag "..count.."/"..cap.." | errors/rejections "..counters.errors
end
local function plant(c,r,now)
    local items=folder(workspace,"Items")
    local target=nearest(items,function(x) return x.Name=="Sapling" end,r,now,lastPlant,3)
    if not target then return end
    local p=itemPosition(target)
    if not p or target.Parent~=items then return end
    local rf=remote("RequestPlantItem")
    if not rf then ctx.FarmInfo="Plant remote unavailable"; return end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={c,items}
    params.RespectCanCollide=true
    local hit=workspace:Raycast(p+Vector3.new(0,5,0),Vector3.new(0,-16,0),params)
    lastPlant[target]=now
    if not hit or hit.Normal.Y<0.8 or (hit.Position-r.Position).Magnitude>radius() then
        ctx.FarmInfo="Plant: no suitable ground"; return
    end
    if hit.Material==Enum.Material.Water then return end
    if not ctx.Alive or not cfg.AutoPlant or target.Parent~=items then return end
    local ok,result=pcall(function() return rf:InvokeServer(target,hit.Position) end)
    counters.plant=counters.plant+1
    if not ok or result==false then counters.errors=counters.errors+1 end
    ctx.FarmInfo="Plant requests "..counters.plant.." | errors/rejections "..counters.errors
end
local function isMob(x)
    if not x or x:GetAttribute("Dead")~=nil then return false end
    if x.Name~="Chick" and x:GetAttribute("Tamed")~=nil then return false end
    if not (mobs[x.Name] or (x:FindFirstChild("NPC") and x:HasTag("NPC"))) then return false end
    local h=x:FindFirstChildOfClass("Humanoid")
    return not h or h.Health>0
end
local function step()
    if not (cfg.FastChop or cfg.ChopAura or cfg.KillAura or cfg.AutoCollect or cfg.AutoPlant) then return end
    if game.PlaceId~=126509999114328 then return end
    local c,h,r=ctx.Character()
    if not c or not h or not r then return end
    local now=os.clock()
    local foliage=folder(folder(workspace,"Map"),"Foliage")
    local characters=folder(workspace,"Characters")
    local weapon=equipped(isMelee)
    local targets={}
    local seen={}
    local function addTarget(t)
        if t and not seen[t] then seen[t]=true; table.insert(targets,t) end
    end
    if not cfg.FastChop then queued=nil end
    if cfg.FastChop and queued then
        if now-queuedAt>=1.2 or not queued:IsDescendantOf(workspace) then
            queued=nil; ctx.TreeDebug="FAST: click expired / tree gone"
        elseif isAxe(weapon) and (not lastHit[queued] or now-lastHit[queued]>=0.25) then
            addTarget(queued); queued=nil
        elseif not isAxe(weapon) then
            ctx.TreeDebug="FAST: equip an axe"
        end
    end
    if cfg.ChopAura then
        if not foliage then ctx.TreeDebug="CHOP: foliage unavailable"
        elseif not isAxe(weapon) then ctx.TreeDebug="CHOP: equip an axe"
        else
            local function acceptTree(x) return isTree(x,weapon) end
            local found=nearby(foliage,acceptTree,r,now,lastHit,0.35,treeDistance,6)
            for _,t in ipairs(found) do addTarget(t) end
            if #found==0 and not nearest(foliage,acceptTree,r,now,lastHit,0,treeDistance) then
                ctx.TreeDebug="CHOP: no recognized tree in radius "..radius()
            end
        end
    end
    if weapon and cfg.KillAura then
        local foundMobs=nearby(characters,isMob,r,now,lastHit,0.35,nil,6)
        for _,m in ipairs(foundMobs) do addTarget(m) end
    end
    if #targets>0 then
        for _,t in ipairs(targets) do
            lastHit[t]=now
            task.spawn(attack,t,weapon,r,now)
        end
    elseif (cfg.ChopAura or cfg.KillAura or cfg.FastChop) and not weapon then
        ctx.FarmInfo="Equip a supported melee tool"
    end
    if cfg.AutoPlant and ctx.Alive then plant(c,r,now) end
    if cfg.AutoCollect and ctx.Alive then collect(c,r,now) end
end
ctx.FarmStep=step
local function queueTree(part)
    if not ctx.Alive or not cfg.FastChop or UIS:GetFocusedTextBox() then return end
    local foliage=folder(folder(workspace,"Map"),"Foliage")
    if not foliage then ctx.TreeDebug="FAST: foliage unavailable"; return end
    local target=part
    while target and target~=foliage do
        if isTree(target) and target:IsDescendantOf(foliage) then
            queued=target; queuedAt=os.clock(); treeClicks=treeClicks+1
            ctx.TreeDebug="FAST: click "..treeClicks.." | "..target.Name.." queued"
            return
        end
        target=target.Parent
    end
    ctx.TreeDebug="FAST: click did not identify a tree"
end
ctx.Connect(UIS.InputBegan,function(input,processed)
    if not cfg.FastChop or UIS:GetFocusedTextBox() then return end
    if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
    if processed then ctx.TreeDebug="FAST: click consumed by UI/game"; return end
    local ok,part=pcall(function() return player:GetMouse().Target end)
    if ok then queueTree(part) else ctx.TreeDebug="FAST: mouse target unavailable" end
end)
-- On touch-based emulators a world tap may not appear as MouseButton1.
-- Use the game's world-tap signal only, not taps consumed by the UI.
if UIS.TouchTapInWorld then
    ctx.Connect(UIS.TouchTapInWorld,function(point,processed)
        if processed or not cfg.FastChop or UIS:GetFocusedTextBox() then return end
        local c=ctx.Character()
        local camera=workspace.CurrentCamera
        if not c or not camera then return end
        local ok,hit=pcall(function()
            local ray=camera:ScreenPointToRay(point.X,point.Y)
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={c}
            return workspace:Raycast(ray.Origin,ray.Direction*500,params)
        end)
        if ok then queueTree(hit and hit.Instance)
        else ctx.TreeDebug="FAST: world tap target unavailable" end
    end)
end
function ctx.ResetFarm()
    cfg.FastChop=false; cfg.ChopAura=false; cfg.KillAura=false; cfg.AutoCollect=false; cfg.AutoPlant=false
    queued=nil; ctx.FarmInfo="FARM OFF"; ctx.TreeDebug="TREE OFF"
end
function ctx.StopFarm()
    ctx.ResetFarm()
    if worker and coroutine.running()~=worker then pcall(task.cancel,worker) end
    worker=nil
end
worker=task.spawn(function()
    while ctx.Alive do
        task.wait(0.25)
        if ctx.Alive then
            local ok,err=pcall(step)
            if not ok then ctx.FarmInfo="FARM error: "..tostring(err); ctx.ResetFarm(); ctx.FarmInfo="FARM paused: "..tostring(err) end
        end
    end
end)
end

end)()
MODULES["Kids"]=(function()
return function(ctx)
local names={dinokid="Dino Kid",krakenkid="Kraken Kid",squidkid="Squid Kid",koalakid="Koala Kid"}
local function label(x)
    local key=string.lower(x.Name):gsub("[%s_%-]","")
    return names[key]
end
local function folder(root,name)
    return root and root:FindFirstChild(name)
end
local function scan()
    local _,_,r=ctx.Character()
    local rows={}
    if not r then return rows end
    local missing=folder(folder(workspace,"Map"),"MissingKids")
    local characters=folder(workspace,"Characters")
    local seen={}
    local function add(x,name,source)
        if seen[x] then return end
        local p=ctx.Position(x)
        if not p then return end
        seen[x]=true
        table.insert(rows,{item=x,name=name,distance=(p-r.Position).Magnitude,source=source})
    end
    local function visit(x,inherited)
        local name=label(x) or inherited
        if ctx.Position(x) then
            add(x,name or (x.Name.." (?)"),"MissingKids")
            return
        end
        if x:IsA("Folder") or x:IsA("Model") then
            for _,child in ipairs(x:GetChildren()) do
                if child:IsA("Folder") or child:IsA("Model") or (name and child:IsA("BasePart")) then
                    visit(child,name)
                end
            end
        end
    end
    -- The dump confirms this world folder exists, but it was empty.
    -- Unknown physical entries are explicitly candidates, not verified child identities.
    if missing then
        for _,x in ipairs(missing:GetChildren()) do
            visit(x,nil)
        end
    end
    -- Some live builds may place named NPCs in Characters instead.
    -- Do not scan notice boards, replicated templates, GUI, or arbitrary descendants.
    if characters then
        for _,x in ipairs(characters:GetChildren()) do
            local name=label(x)
            if name then add(x,name,"Characters (?)") end
        end
    end
    table.sort(rows,function(a,b) return a.distance<b.distance end)
    return rows
end
function ctx.KidCandidates() return scan() end
function ctx.TeleportKid(target)
    for _,row in ipairs(scan()) do
        if row.item==target then return ctx.Teleport(target) end
    end
    ctx.Say("Kid candidate unavailable; scan again")
    return false
end
end

end)()
MODULES["Interface"]=(function()
return function(ctx)
local gui=ctx.Gui
local chestTab=false
local farmTab=false
local kidsTab=false
local candidates,teleport,chest=ctx.Candidates,ctx.Teleport,ctx.IsChest
local camp,nextChest,toggleSpeed=ctx.Camp,ctx.NextChest,ctx.ToggleSpeed
local function make(class, parent, props)
    local x = Instance.new(class)
    for k,v in pairs(props) do x[k] = v end
    x.Parent = parent
    return x
end
local panel = make("Frame", gui, {Size=UDim2.fromOffset(370,484),
    Position=UDim2.new(0,12,0.5,-242), BackgroundColor3=Color3.fromRGB(30,34,40)})
make("TextLabel",panel,{Position=UDim2.fromOffset(8,4),Size=UDim2.fromOffset(304,22),
    BackgroundTransparency=1,TextColor3=Color3.fromRGB(220,230,245),TextXAlignment=Enum.TextXAlignment.Left,
    TextSize=14,Text="99 Nights | v"..tostring(ctx.Version or "dev")})
local function button(parent, text, x,y,w, fn)
    local b = make("TextButton",parent,{Text=text,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,28), TextSize=13})
    b.Activated:Connect(fn)
    return b
end
local status = make("TextLabel",panel,{Position=UDim2.fromOffset(8,389),
    Size=UDim2.fromOffset(354,88),TextWrapped=true,TextSize=14,
    BackgroundTransparency=1,TextColor3=Color3.new(1,1,1),Text="Ready: B camp | C chest | R speed | H UI"})
local function say(s) status.Text=s end
local speedBox=make("TextBox",panel,{Position=UDim2.fromOffset(8,96),Size=UDim2.fromOffset(170,28),PlaceholderText="Speed: enter a test value",Text="",ClearTextOnFocus=false,TextSize=13})
ctx.SpeedText=function() return speedBox.Text end
ctx.Say=say
local list=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(8,168),Size=UDim2.fromOffset(354,214),
    CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=6})
local farmPanel=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(8,168),Size=UDim2.fromOffset(354,214),
    CanvasSize=UDim2.fromOffset(0,290),ScrollBarThickness=6,Visible=false})
local farmButtons={}
local groupButtons={}
for i,name in ipairs({"FastChop","ChopAura","KillAura","AutoCollect","AutoPlant"}) do
    farmButtons[name]=button(farmPanel,name..": OFF",0,(i-1)*30,330,function()
        ctx.Farm[name]=not ctx.Farm[name]
        farmButtons[name].Text=name..": "..(ctx.Farm[name] and "ON" or "OFF")
    end)
end
local farmRadius=make("TextBox",farmPanel,{Position=UDim2.fromOffset(0,150),Size=UDim2.fromOffset(164,28),
    PlaceholderText="Radius (5-150)",Text="100",ClearTextOnFocus=false,TextSize=13})
local farmCapacity=make("TextBox",farmPanel,{Position=UDim2.fromOffset(166,150),Size=UDim2.fromOffset(164,28),
    PlaceholderText="Bag cap (optional)",Text="",ClearTextOnFocus=false,TextSize=13})
ctx.FarmRadiusText=function() return farmRadius.Text end
ctx.FarmCapacityText=function() return farmCapacity.Text end
for i,name in ipairs({"Wood","RawMeat","CookedMeat","Scrap","Fuel","Sapling","Pelt"}) do
    local x=((i-1)%2)*165
    local y=180+math.floor((i-1)/2)*30
    groupButtons[name]=button(farmPanel,name,x,y,163,function()
        ctx.Farm.Filter[name]=not ctx.Farm.Filter[name]
        groupButtons[name].Text=name..": "..(ctx.Farm.Filter[name] and "ON" or "OFF")
    end)
end
local farmInfo=make("TextLabel",farmPanel,{Position=UDim2.fromOffset(0,300),Size=UDim2.fromOffset(330,50),
    TextWrapped=true,TextSize=13,Text="FARM OFF"})
local treeInfo=make("TextLabel",farmPanel,{Position=UDim2.fromOffset(0,354),Size=UDim2.fromOffset(330,58),
    TextWrapped=true,TextSize=13,Text="TREE OFF"})
farmPanel.CanvasSize=UDim2.fromOffset(0,416)
local function refresh()
    list.Visible=not farmTab; farmPanel.Visible=farmTab
    for name,b in pairs(farmButtons) do b.Text=name..": "..(ctx.Farm[name] and "ON" or "OFF") end
    for name,b in pairs(groupButtons) do b.Text=name..": "..(ctx.Farm.Filter[name] and "ON" or "OFF") end
    farmInfo.Text=ctx.FarmInfo
    treeInfo.Text=ctx.TreeDebug
    if farmTab then return end
    for _,x in ipairs(list:GetChildren()) do x:Destroy() end
    local rows=kidsTab and ctx.KidCandidates() or candidates(chestTab)
    if kidsTab and #rows==0 then
        make("TextLabel",list,{Text="No loaded kid candidates. Upgrade fire/explore, then recheck.",TextWrapped=true,
            Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(338,52),TextSize=13})
        list.CanvasSize=UDim2.fromOffset(0,52)
        return
    end
    for i,row in ipairs(rows) do
        local x=row.item
        button(list,kidsTab and string.format("%s | %.0f | TP",row.name,row.distance) or string.format("%s | %.0f studs%s",x.Name,row.distance,chestTab and " | ?" or ""),
            0,(i-1)*30,338,function()
                if kidsTab then ctx.TeleportKid(x)
                elseif teleport(x) and chest(x) then ctx.Selected=x end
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
button(panel,"B Camp",8,32,100,camp)
button(panel,"C Chest",116,32,100,nextChest)
button(panel,"R Speed",224,32,138,toggleSpeed)
button(panel,"Items",8,64,64,function() farmTab=false; kidsTab=false; chestTab=false; refresh() end)
button(panel,"Chests (?)",76,64,80,function() farmTab=false; kidsTab=false; chestTab=true; refresh() end)
button(panel,"KIDS",160,64,56,function() farmTab=false; kidsTab=true; chestTab=false; refresh() end)
button(panel,"FARM",220,64,64,function() farmTab=true; kidsTab=false; refresh() end)
local filter
filter=button(panel,"Priority: ON",288,64,74,function()
    ctx.ImportantOnly=not ctx.ImportantOnly
    filter.Text=ctx.ImportantOnly and "Priority: ON" or "Priority: OFF"
    refresh()
end)
button(panel,"Snapshot chest",186,96,176,snapshot)
button(panel,"I opened selected chest",8,132,200,function()
    if ctx.Selected then ctx.Confirmed[ctx.Selected]=true; say("Manual confirmation saved for this instance"); ctx.Selected=nil; refresh()
    else say("Select a chest first") end
end)
button(panel,"Reset list",216,132,100,function() table.clear(ctx.Confirmed); refresh(); say("Manual marks cleared") end)
button(panel,"H",318,2,20,function() ctx.ToggleUI() end)
button(panel,"X",342,2,20,function() ctx.Stop() end)
function ctx.ToggleUI()
    panel.Visible=not (panel.Visible~=false)
end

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
    elseif input.KeyCode==Enum.KeyCode.R then ctx.ToggleSpeed()
    elseif input.KeyCode==Enum.KeyCode.H then ctx.ToggleUI() end
end)
ctx.Connect(ctx.Player.CharacterAdded,function()
    ctx.StopSpeed(); ctx.ResetFarm(); ctx.Selected=nil; ctx.Say("Respawn: speed/FARM OFF")
end)
ctx.Worker=task.spawn(function()
    while ctx.Alive do
        task.wait(2)
        if ctx.Alive then ctx.Refresh() end
    end
end)
end

end)()
local MODULE_ORDER={"World","Speed","Farm","Kids","Interface","Controls"}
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
    if ctx.StopFarm then ctx.StopFarm() end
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
