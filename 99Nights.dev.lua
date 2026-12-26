-- GENERATED DEV BUILD; edit src modules, not this artifact.
local VERSION="1.0.0-dev.76"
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
local hiddenItems={["Cooked Morsel"]=true,["Cooked Turkey Leg"]=true,["Cooked Steak"]=true}
local function chest(x)
    return x and string.find(string.lower(x.Name),"chest",1,true)~=nil
end
local function teleportPos(pos,label)
    local c,_,r=character()
    if not c or not r or not pos then say("Character or destination unavailable"); return false end
    c:PivotTo(c:GetPivot()+(pos-r.Position))
    r.AssemblyLinearVelocity=Vector3.zero
    r.AssemblyAngularVelocity=Vector3.zero
    say("Teleported to "..tostring(label or "saved location"))
    return true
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
local function chestInfo(name)
    local l=string.lower(name or "")
    if string.find(l,"stronghold",1,true) or string.find(l,"diamond",1,true) then return 1,"DIAMOND" end
    if string.find(l,"ruby",1,true) or string.find(l,"strong chest",1,true) or string.find(l,"corrupt",1,true) then return 2,"RUBY" end
    if string.find(l,"gold",1,true) then return 3,"GOLD" end
    if string.find(l,"jungle",1,true) or string.find(l,"vine",1,true) then return 4,"JUNGLE" end
    if string.find(l,"alien",1,true) then return 5,"ALIEN" end
    if string.find(l,"obsidiron",1,true) or string.find(l,"vampire",1,true)
        or string.find(l,"frog",1,true) or string.find(l,"spooky",1,true)
        or string.find(l,"lid",1,true) then return 6,"EXCLUS" end
    if string.find(l,"infernal",1,true) or string.find(l,"volcan",1,true)
        or string.find(l,"ice",1,true) or string.find(l,"cold",1,true) or string.find(l,"stone",1,true) then return 7,"BIOME" end
    if string.find(l,"legend",1,true) or string.find(l,"chest6",1,true) or string.find(l,"chest5",1,true) then return 8,"LEGEND" end
    if string.find(l,"iron",1,true) or string.find(l,"chest4",1,true) or string.find(l,"chest3",1,true) then return 9,"IRON" end
    if string.find(l,"good",1,true) or string.find(l,"chest2",1,true) then return 10,"GOOD" end
    return 11,"COMMON"
end
local function candidates(wantChest)
    local items=workspace:FindFirstChild("Items")
    local _,_,r=character()
    local rows={}
    if not items or not r then return rows end
    for _,x in ipairs(items:GetChildren()) do
        local p=position(x)
        if p and ((wantChest and chest(x) and not ctx.Confirmed[x]) or
            (not wantChest and not chest(x) and not hiddenItems[x.Name] and (not ctx.ImportantOnly or ctx.Priority[x.Name]))) then
            local rk,tag=6,nil
            if wantChest then rk,tag=chestInfo(x.Name) end
            table.insert(rows,{item=x,distance=(p-r.Position).Magnitude,rank=rk,tag=tag})
        end
    end
    table.sort(rows,function(a,b)
        if a.rank~=b.rank then return a.rank<b.rank end
        return a.distance<b.distance
    end)
    return rows
end
local function camp() teleport(resolve({"Map","Campground","MainFire"})) end
local function nextChest()
    local row=candidates(true)[1]
    if not row then say("No unvisited chest found"); return end
    if teleport(row.item) then
        ctx.Selected=row.item
        ctx.Confirmed[row.item]=true
        say("Teleported to "..row.item.Name.." (marked visited)")
        if ctx.Refresh then ctx.Refresh() end
    end
end

local mainLandmarkDefs={
    {label="Rift",cat="RIFT",rank=0,kws={"rift"}},
    {label="Strong Hold",cat="MAIN",rank=1,kws={"stronghold","strong hold"}},
    {label="Tool Workshop",cat="MAIN",rank=2,kws={"toolworkshop","tool workshop","workshop"}},
    {label="Tool Smith",cat="MAIN",rank=3,kws={"toolsmith","tool smith","blacksmith","anvil","smith"}},
    {label="Fairy House",cat="MAIN",rank=4,kws={"fairyhouse","fairy house"}},
    {label="King Palace",cat="MAIN",rank=5,kws={"kingpalace","king palace","cultistking","cultist king","palace"}},
    {label="Volcano",cat="MAIN",rank=6,kws={"volcano","volcanic"}},
    {label="Frog Cave",cat="MAIN",rank=7,kws={"frogcave","frog cave","frogking","frog king","frog"}},
    {label="Cave Entrance",cat="MAIN",rank=8,kws={"caveentrance","cave entrance","cavern","cave"}},
    {label="Hellephant Spawn",cat="MAIN",rank=9,kws={"hellephant"}},
}
local ignoredLandmarkWords={"drift","chest","key","ring","tree","foliage","flower","bush","grass","rock","pebble","log","plank","twig"}
local function matchMainLandmark(name)
    local l=string.lower(name or "")
    if l=="" then return nil end
    if string.find(l,"drift",1,true) then return nil end
    if string.find(l,"rift",1,true) then
        return mainLandmarkDefs[1]
    end
    for _,bad in ipairs(ignoredLandmarkWords) do
        if string.find(l,bad,1,true) then return nil end
    end
    for _,def in ipairs(mainLandmarkDefs) do
        for _,kw in ipairs(def.kws) do
            if string.find(l,kw,1,true) then
                return def
            end
        end
    end
    return nil
end
local function landmarkPos(x)
    if not x or not x:IsDescendantOf(workspace) then return nil end
    if x:IsA("BasePart") then
        if x.Position.Magnitude>1 then return x.Position end
        return nil
    end
    if x:IsA("Model") then
        if x:FindFirstChildWhichIsA("BasePart",true) then
            local ok,box=pcall(function() return x:GetBoundingBox() end)
            if ok and typeof(box)=="CFrame" and box.Position.Magnitude>1 then return box.Position end
            local part=x.PrimaryPart or x:FindFirstChildWhichIsA("BasePart",true)
            if part and part.Position.Magnitude>1 then return part.Position end
        end
        local ok,cf=pcall(function() return x:GetPivot() end)
        if ok and typeof(cf)=="CFrame" and cf.Position.Magnitude>1 then return cf.Position end
    elseif x:IsA("Folder") then
        local part=x:FindFirstChildWhichIsA("BasePart",true)
        if part and part.Position.Magnitude>1 then return part.Position end
        for _,ch in ipairs(x:GetChildren()) do
            if ch:IsA("Model") then
                local p=landmarkPos(ch)
                if p then return p end
            end
        end
    end
    local attrPos=x:GetAttribute("Position") or x:GetAttribute("Origin")
    if typeof(attrPos)=="Vector3" and attrPos.Magnitude>1 then return attrPos end
    if typeof(attrPos)=="CFrame" and attrPos.Position.Magnitude>1 then return attrPos.Position end
    return nil
end
local landmarkIds=setmetatable({},{__mode="k"})
local landmarkCounts={}
local function landmarkCandidates()
    local _,_,r=character()
    local rows={}
    if not r then return rows end
    local seen={}
    local function tryAdd(x,riftsOnly)
        if not x or seen[x] or not (x:IsA("Model") or x:IsA("BasePart") or x:IsA("Folder")) then return false end
        local def=matchMainLandmark(x.Name)
        if not def then return false end
        if riftsOnly and def.cat~="RIFT" then return false end
        local p=landmarkPos(x)
        if not p then return false end
        for _,existing in ipairs(rows) do
            if existing.rank==def.rank and (existing.pos-p).Magnitude<35 then
                seen[x]=true
                return true
            end
        end
        seen[x]=true
        if not landmarkIds[x] then
            landmarkCounts[def.label]=(landmarkCounts[def.label] or 0)+1
            landmarkIds[x]=landmarkCounts[def.label]
        end
        local idx=landmarkIds[x]
        local baseName=def.label
        local rawName=x.Name
        if def.cat=="RIFT" and string.lower(rawName)=="rift" and x.Parent then
            local par=x.Parent
            if string.lower(par.Name)=="functional" and par.Parent then par=par.Parent end
            if par and par.Name~="Landmarks" and par.Name~="Rifts" and par.Name~="Map" then
                rawName=par.Name
            end
        end
        if string.lower(rawName)~=string.lower(def.label) then
            baseName=def.label.." ("..rawName..")"
        end
        local dispName=(def.cat=="RIFT" or (landmarkCounts[def.label] or 0)>1)
            and (baseName.." #"..tostring(idx)) or baseName
        table.insert(rows,{
            item=x,name=dispName,cat=def.cat,pos=p,
            distance=(p-r.Position).Magnitude,rank=def.rank
        })
        return true
    end
    local skipContainers={Foliage=true,Flowers=true,Water=true,Campground=true,Terrain=true}
    local function scanContainer(container,depth,riftsOnly)
        if not container then return end
        for _,x in ipairs(container:GetChildren()) do
            if not skipContainers[x.Name] then
                local matched=tryAdd(x,riftsOnly)
                if not matched and depth>0 and (x:IsA("Folder") or x:IsA("Model")) then
                    scanContainer(x,depth-1,riftsOnly)
                end
            end
        end
    end
    local landmarks=resolve({"Map","Landmarks"})
    scanContainer(landmarks,1,false)
    if landmarks then
        for _,d in ipairs(landmarks:GetDescendants()) do
            if (d:IsA("Model") or d:IsA("BasePart")) then
                local dl=string.lower(d.Name)
                if string.find(dl,"rift",1,true) and not string.find(dl,"drift",1,true) then
                    local par=d.Parent
                    if not (par and string.find(string.lower(par.Name),"rift",1,true)) then
                        tryAdd(d,true)
                    end
                end
            end
        end
    end
    scanContainer(workspace:FindFirstChild("Rifts") or resolve({"Map","Rifts"}),1,true)
    scanContainer(workspace:FindFirstChild("Map"),1,false)
    scanContainer(workspace:FindFirstChild("Structures"),0,false)
    scanContainer(workspace:FindFirstChild("Landmarks"),1,false)
    for _,container in ipairs({workspace,workspace:FindFirstChild("Items")}) do
        if container then
            for _,x in ipairs(container:GetChildren()) do
                if string.find(string.lower(x.Name),"rift",1,true) then tryAdd(x,true) end
            end
        end
    end
    table.sort(rows,function(a,b)
        if a.rank~=b.rank then return a.rank<b.rank end
        return a.distance<b.distance
    end)
    return rows
end
local function findGroundNear(origin,excludeList,minRadius,isRift)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances=excludeList
    params.RespectCanCollide=true
    local offsets={}
    local radii=(minRadius and minRadius>0) and {minRadius,minRadius+10,minRadius+22} or {10,20,34}
    if not minRadius or minRadius<=0 then table.insert(offsets,Vector3.zero) end
    for _,rad in ipairs(radii) do
        for i=0,11 do
            local a=i*(math.pi*2/12)
            table.insert(offsets,Vector3.new(rad*math.cos(a),0,rad*math.sin(a)))
        end
    end
    local startY=math.max(origin.Y+80,120)
    local minNormal=isRift and 0.78 or 0.55
    for _,off in ipairs(offsets) do
        local from=Vector3.new(origin.X+off.X,startY,origin.Z+off.Z)
        local hit=workspace:Raycast(from,Vector3.new(0,-280,0),params)
        if hit and hit.Normal.Y>minNormal then
            local okHit=true
            if isRift then
                if hit.Position.Y<origin.Y-5 then okHit=false end
                if hit.Instance and string.find(string.lower(hit.Instance.Name),"rift",1,true) then okHit=false end
            end
            if okHit then
                return hit.Position+Vector3.new(0,4.5,0)
            end
        end
    end
    return nil
end
local function riftSafeRadius(item)
    local rad=40
    if item and item:IsDescendantOf(workspace) and item:IsA("Model") then
        local okB,_,sz=pcall(function() return item:GetBoundingBox() end)
        if okB and typeof(sz)=="Vector3" then
            local halfSpan=math.max(sz.X,sz.Z)/2
            rad=math.clamp(math.ceil(halfSpan)+14,38,75)
        end
    end
    return rad
end
local function teleportLandmark(row)
    if not row then return false end
    local c,h,r=character()
    if not c or not h or not r then say("Character unavailable"); return false end
    local p=(row.item and landmarkPos(row.item)) or row.pos
    if not p then say("Landmark position unavailable"); return false end
    local baseTarget=p
    local isRift=(row.cat=="RIFT")
    if not isRift and row.item and row.item:IsDescendantOf(workspace) then
        local door=row.item:FindFirstChild("EntryDoors",true)
            or row.item:FindFirstChild("Entrance",true)
            or row.item:FindFirstChild("Door",true)
        local dp=door and landmarkPos(door)
        if dp and (dp-p).Magnitude<180 then
            baseTarget=dp
        end
    end
    local exclude={c}
    if isRift and row.item and row.item:IsDescendantOf(workspace) then
        table.insert(exclude,row.item)
    end
    local minRad=isRift and riftSafeRadius(row.item) or 10
    local groundPos=findGroundNear(baseTarget,exclude,minRad,isRift)
    local targetPos=groundPos or Vector3.new(baseTarget.X+minRad,math.max(baseTarget.Y+12,24),baseTarget.Z)
    if workspace.StreamingEnabled then
        task.spawn(function()
            pcall(function() player:RequestStreamAroundAsync(targetPos,1) end)
        end)
    end
    local prevAnchored=r.Anchored
    local ok=pcall(function()
        h.Sit=false
        r.Anchored=true
        c:PivotTo(CFrame.new(targetPos))
        r.AssemblyLinearVelocity=Vector3.zero
        r.AssemblyAngularVelocity=Vector3.zero
        task.wait(0.28)
        if isRift then
            local liveP=(row.item and landmarkPos(row.item)) or baseTarget
            local liveRad=riftSafeRadius(row.item)
            local settled=findGroundNear(liveP,exclude,liveRad,true)
            if settled then
                targetPos=settled
                c:PivotTo(CFrame.new(targetPos))
                r.AssemblyLinearVelocity=Vector3.zero
                r.AssemblyAngularVelocity=Vector3.zero
            elseif (Vector3.new(targetPos.X-liveP.X,0,targetPos.Z-liveP.Z)).Magnitude<liveRad-2 then
                targetPos=Vector3.new(liveP.X+liveRad,math.max(liveP.Y+12,24),liveP.Z)
                c:PivotTo(CFrame.new(targetPos))
                r.AssemblyLinearVelocity=Vector3.zero
                r.AssemblyAngularVelocity=Vector3.zero
            end
        elseif not groundPos then
            local settled=findGroundNear(baseTarget,exclude,minRad,false)
            if settled then
                targetPos=settled
                c:PivotTo(CFrame.new(targetPos))
                r.AssemblyLinearVelocity=Vector3.zero
                r.AssemblyAngularVelocity=Vector3.zero
            end
        end
    end)
    if r and r.Parent then r.Anchored=prevAnchored end
    if ok then
        say(string.format("Teleported to %s (%.0f, %.0f, %.0f)",tostring(row.name),targetPos.X,targetPos.Y,targetPos.Z))
        return true
    end
    say("Failed to teleport to "..tostring(row.name))
    return false
end

function ctx.RevealOpenedChest(chestObj)
    if not chestObj or not chestObj.Parent then return end
    pcall(function()
        for _,d in ipairs(chestObj:GetDescendants()) do
            if d:IsA("BasePart") then
                local nl=string.lower(d.Name)
                if string.find(nl,"lid",1,true) or string.find(nl,"top",1,true) or string.find(nl,"cover",1,true) or string.find(nl,"cap",1,true) then
                    d.LocalTransparencyModifier=1
                else
                    d.LocalTransparencyModifier=0.82
                end
                d.CanCollide=false
                d.CanQuery=false
                d.CanTouch=false
            elseif d:IsA("ProximityPrompt") then
                d.Enabled=false
            end
        end
    end)
end

local function instantOpenChest()
    local _,_,r=character()
    local items=workspace:FindFirstChild("Items")
    if not r or not items then say("Character or Items unavailable"); return false end
    local best,bestDist=nil,35
    for _,x in ipairs(items:GetChildren()) do
        if chest(x) then
            local p=position(x)
            if p then
                local d=(p-r.Position).Magnitude
                if d<=bestDist then best,bestDist=x,d end
            end
        end
    end
    if not best then say("No chest within 35 studs"); return false end
    local rs=game:GetService("ReplicatedStorage")
    local re=rs:FindFirstChild("RemoteEvents")
    local rf=re and re:FindFirstChild("RequestOpenItemChest")
    if not rf then say("Open chest remote unavailable"); return false end
    pcall(function()
        if rf:IsA("RemoteEvent") then rf:FireServer(best)
        elseif rf:IsA("RemoteFunction") then rf:InvokeServer(best) end
    end)
    task.delay(0.15,function() ctx.RevealOpenedChest(best) end)
    ctx.Confirmed[best]=true
    if ctx.Refresh then ctx.Refresh() end
    say("Instant opened: "..best.Name)
    return true
end

local function findPlayerBody(p)
    local c=p.Character
    if c and c:IsDescendantOf(workspace) then
        local pos=landmarkPos(c)
        if pos then return c,pos,false end
    end
    local nLow=string.lower(p.Name)
    local dLow=string.lower(p.DisplayName)
    local containers={workspace:FindFirstChild("Characters"),workspace:FindFirstChild("Items"),workspace}
    for _,f in ipairs(containers) do
        if f then
            for _,x in ipairs(f:GetChildren()) do
                if x:IsA("Model") then
                    local uid=x:GetAttribute("UserId") or x:GetAttribute("PlayerId") or x:GetAttribute("Owner")
                    local pAttr=string.lower(tostring(x:GetAttribute("PlayerName") or x:GetAttribute("Username") or ""))
                    local xLow=string.lower(x.Name)
                    local hum=x:FindFirstChildOfClass("Humanoid")
                    local hLow=hum and string.lower(hum.DisplayName or "") or ""
                    if uid==p.UserId or pAttr==nLow or xLow==nLow or xLow==dLow
                        or string.find(xLow,nLow,1,true) or (dLow~="" and string.find(xLow,dLow,1,true))
                        or (hLow~="" and (hLow==nLow or hLow==dLow)) then
                        local pos=landmarkPos(x)
                        if pos then return x,pos,true end
                    end
                end
            end
        end
    end
end
local function playerCandidates()
    local Players=game:GetService("Players")
    local _,_,r=character()
    local rows={}
    if not r then return rows end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=player then
            local body,pos,fromCorpse=findPlayerBody(p)
            if body and pos then
                local h=body:FindFirstChildOfClass("Humanoid")
                local dead=fromCorpse or (body:GetAttribute("Dead")~=nil) or (p:GetAttribute("Dead")~=nil)
                    or (body:GetAttribute("Downed")~=nil) or (h~=nil and h.Health<=0)
                table.insert(rows,{
                    item=p,
                    body=body,
                    name=p.DisplayName~=p.Name and (p.DisplayName.." (@"..p.Name..")") or p.Name,
                    pos=pos,
                    distance=(pos-r.Position).Magnitude,
                    dead=dead,
                })
            end
        end
    end
    table.sort(rows,function(a,b)
        if a.dead~=b.dead then return a.dead end
        return a.distance<b.distance
    end)
    return rows
end
local function teleportPlayer(row)
    if not row or not row.item then return false end
    local body,p=findPlayerBody(row.item)
    body=body or row.body
    p=p or row.pos
    if not p then say("Player position unavailable"); return false end
    local _,_,r=character()
    if workspace.StreamingEnabled and r and (p-r.Position).Magnitude>80 then
        pcall(function() player:RequestStreamAroundAsync(p,1.5) end)
    end
    if body and position(body) and teleport(body) then
        say(string.format("Teleported to %s (%.0f, %.0f, %.0f)",row.name,p.X,p.Y,p.Z))
        return true
    end
    return teleportPos(p+Vector3.new(0,8,0),string.format("%s (%.0f, %.0f, %.0f)",row.name,p.X,p.Y,p.Z))
end

local function revealMap()
    if ctx.RevealingMap then
        ctx.RevealingMap=false
        say("Stopping Reveal Map...")
        return
    end
    ctx.RevealingMap=true
    if ctx.Refresh then ctx.Refresh() end
    task.spawn(function()
        local rs=game:GetService("ReplicatedStorage")
        local reFolder=rs:FindFirstChild("RemoteEvents")
        local discoverRE=reFolder and reFolder:FindFirstChild("MapCellsDiscovered")
        local foundLandmarkRE=reFolder and reFolder:FindFirstChild("FoundLandmark")
        local shopsFolder=rs:FindFirstChild("Shops")
        local radarObj=shopsFolder and shopsFolder:FindFirstChild("Radar")

        -- Unlock landmark icons on client map
        pcall(function() rs:SetAttribute("UnlockMap",true) end)

        -- Locate MapDrawClient module
        local mod
        pcall(function()
            local ps=player:FindFirstChild("PlayerScripts")
            local client=ps and ps:FindFirstChild("Client")
            local sm=client and client:FindFirstChild("StructureModules")
            local ms=sm and sm:FindFirstChild("MapDrawClient")
            if ms then mod=require(ms) end
        end)

        local surfaceGrid,caveGrid
        local iconGrids={}
        local fullUpdateMap,updateRow,fullUpdateCaveMap,updateCaveRow,updateMapRange

        local getUpvals=(debug and debug.getupvalues) or getupvalues
        local function fnName(fn)
            if debug and debug.info then
                local ok,n=pcall(debug.info,fn,"n")
                if ok and type(n)=="string" then return n end
            end
            return ""
        end

        if type(mod)=="table" and type(getUpvals)=="function" then
            local visitedFn,visitedTbl={},{}
            local queue={}
            local function enqueue(fn,depth)
                if type(fn)=="function" and not visitedFn[fn] and depth<=4 then
                    visitedFn[fn]=true
                    table.insert(queue,{fn=fn,depth=depth})
                end
            end
            -- Prioritize functions that directly reference v_u_12 / v_u_13 / UpdateRow / Init
            enqueue(mod.RevealAlienSpot,1)
            enqueue(mod.IsAlienIconFound,1)
            enqueue(mod.Init,1)
            for _,v in pairs(mod) do
                if type(v)=="function" then enqueue(v,1) end
            end
            -- MapDrawClient defines FullUpdateMap/UpdateRow/UncoverTilesAroundPlayer as script globals (in getfenv)
            if type(getfenv)=="function" then
                local seenEnv={}
                for _,v in pairs(mod) do
                    if type(v)=="function" then
                        local okEnv,env=pcall(getfenv,v)
                        if okEnv and type(env)=="table" and not seenEnv[env] then
                            seenEnv[env]=true
                            for _,k in ipairs({
                                "FullUpdateMap","UpdateRow","FullUpdateCaveMap","UpdateCaveRow",
                                "UpdateMapRange","UncoverTilesAroundPlayer","LoadMapOnRejoin",
                                "PrepareMap","PrepareCaveMap"
                            }) do
                                local gfn=rawget(env,k)
                                if type(gfn)=="function" then
                                    if k=="FullUpdateMap" then fullUpdateMap=gfn
                                    elseif k=="UpdateRow" then updateRow=gfn
                                    elseif k=="FullUpdateCaveMap" then fullUpdateCaveMap=gfn
                                    elseif k=="UpdateCaveRow" then updateCaveRow=gfn
                                    elseif k=="UpdateMapRange" then updateMapRange=gfn
                                    end
                                    enqueue(gfn,1)
                                end
                            end
                        end
                    end
                end
            end

            local qi=1
            while qi<=#queue do
                local cur=queue[qi]; qi=qi+1
                local name=fnName(cur.fn)
                if name=="FullUpdateMap" then fullUpdateMap=cur.fn
                elseif name=="UpdateRow" then updateRow=cur.fn
                elseif name=="FullUpdateCaveMap" then fullUpdateCaveMap=cur.fn
                elseif name=="UpdateCaveRow" then updateCaveRow=cur.fn
                elseif name=="UpdateMapRange" then updateMapRange=cur.fn
                end
                local ok,ups=pcall(getUpvals,cur.fn)
                if ok and type(ups)=="table" then
                    for _,val in pairs(ups) do
                        local tv=type(val)
                        if tv=="function" then
                            enqueue(val,cur.depth+1)
                        elseif tv=="table" and not visitedTbl[val] then
                            visitedTbl[val]=true
                            local hasFogOrBound,hasUndisc,discCount,rowCount,isIconGrid=false,false,0,0,false
                            for r=0,70 do
                                local row=rawget(val,r)
                                if type(row)=="table" then
                                    rowCount=rowCount+1
                                    for c=0,70 do
                                        local cell=rawget(row,c)
                                        if cell=="Fog" or cell=="Boundary" then
                                            hasFogOrBound=true; break
                                        elseif cell=="Undiscovered" then
                                            hasUndisc=true; break
                                        elseif cell=="Discovered" then
                                            discCount=discCount+1; break
                                        elseif type(cell)=="table" then
                                            local _,first=next(cell)
                                            if typeof(first)=="Instance" and first:IsA("GuiObject") then
                                                isIconGrid=true; break
                                            end
                                        end
                                    end
                                    if hasFogOrBound or hasUndisc or isIconGrid then break end
                                end
                            end
                            if hasFogOrBound then
                                if not surfaceGrid then surfaceGrid=val end
                            elseif hasUndisc then
                                if not caveGrid then caveGrid=val end
                            elseif isIconGrid then
                                table.insert(iconGrids,val)
                            elseif discCount>0 then
                                if not surfaceGrid and rowCount>=65 then
                                    surfaceGrid=val
                                elseif not caveGrid and val~=surfaceGrid then
                                    caveGrid=val
                                end
                            end
                        end
                    end
                end
            end
        end

        if updateMapRange then pcall(updateMapRange) end

        local surfaceCells,caveCells={},{}
        if surfaceGrid then
            for r=0,70 do
                local row=rawget(surfaceGrid,r)
                if type(row)=="table" then
                    for c=0,70 do
                        if rawget(row,c)=="Fog" then
                            row[c]="Discovered"
                            table.insert(surfaceCells,{Row=r,Col=c})
                        end
                    end
                end
            end
        else
            -- Fallback when executor lacks debug.getupvalues: compute all cells within MapRange
            local mapRange=(tonumber(workspace:GetAttribute("MapRange")) or 1400)+25
            local maxSq=mapRange*mapRange
            for r=0,70 do
                local wz=r*40-1400
                for c=0,70 do
                    local wx=c*40-1400
                    if wx*wx+wz*wz<=maxSq then
                        table.insert(surfaceCells,{Row=r,Col=c})
                    end
                end
            end
        end

        if caveGrid then
            for r=0,70 do
                local row=rawget(caveGrid,r)
                if type(row)=="table" then
                    for c=0,70 do
                        if rawget(row,c)=="Undiscovered" then
                            row[c]="Discovered"
                            table.insert(caveCells,{Row=r,Col=c})
                        end
                    end
                end
            end
        end

        -- Reveal landmark icons on client map & report undiscovered landmarks
        local revealedIcons=0
        local function revealIconObj(obj)
            if typeof(obj)~="Instance" or not obj:IsA("GuiObject") then return end
            local sName=obj:GetAttribute("StructureName")
            if sName then
                if not obj.Visible then revealedIcons=revealedIcons+1 end
                obj.Visible=true
                if foundLandmarkRE and radarObj then
                    local key=string.gsub(string.gsub(tostring(sName),"%d","")," ","_")
                    if radarObj:GetAttribute(key)==false then
                        pcall(function() foundLandmarkRE:FireServer(sName) end)
                    end
                end
            else
                obj.Visible=true
            end
        end
        for _,ig in ipairs(iconGrids) do
            for r=0,70 do
                local row=rawget(ig,r)
                if type(row)=="table" then
                    for c=0,70 do
                        local list=rawget(row,c)
                        if type(list)=="table" then
                            for _,obj in pairs(list) do revealIconObj(obj) end
                        end
                    end
                end
            end
        end
        if type(mod)=="table" then
            pcall(function()
                if type(mod.RevealBeehiveTreeIcons)=="function" then mod.RevealBeehiveTreeIcons() end
            end)
            pcall(function()
                local mf=type(mod.GetMapFrame)=="function" and mod.GetMapFrame() or nil
                local holder=mf and mf.Parent or nil
                for _,root in ipairs({mf,holder}) do
                    if root then
                        for _,d in ipairs(root:GetDescendants()) do
                            if d:IsA("GuiObject") and d:GetAttribute("StructureName") then
                                revealIconObj(d)
                            end
                        end
                    end
                end
            end)
        end

        -- Instant local visual redraw
        if fullUpdateMap then
            pcall(fullUpdateMap)
        elseif updateRow then
            for r=0,70 do pcall(updateRow,r) end
        end
        if fullUpdateCaveMap then
            pcall(fullUpdateCaveMap)
        elseif updateCaveRow then
            for r=0,70 do pcall(updateCaveRow,r) end
        end

        -- Sync revealed cells to server (also updates teammates/alts) in safe chunks
        local totalCells=#surfaceCells+#caveCells
        if discoverRE and totalCells>0 then
            say(string.format("Map Revealed locally! Syncing %d cells...",totalCells))
            local CHUNK=200
            local si,ci=1,1
            while ctx.Alive and ctx.RevealingMap and (si<=#surfaceCells or ci<=#caveCells) do
                local sBatch,cBatch={},{}
                for _=1,CHUNK do
                    if si<=#surfaceCells then
                        table.insert(sBatch,surfaceCells[si]); si=si+1
                    else break end
                end
                for _=1,CHUNK do
                    if ci<=#caveCells then
                        table.insert(cBatch,caveCells[ci]); ci=ci+1
                    else break end
                end
                pcall(function() discoverRE:FireServer(sBatch,cBatch) end)
                if si<=#surfaceCells or ci<=#caveCells then task.wait(0.05) end
            end
        end

        local finished=ctx.RevealingMap
        ctx.RevealingMap=false
        ctx._mapRows=landmarkCandidates()
        if finished then
            say(string.format("Map Revealed! %d cells (%d landmarks)",totalCells,#ctx._mapRows))
        else
            say("Reveal Map stopped")
        end
        if ctx.Refresh then ctx.Refresh() end
    end)
end

ctx.Character=character
ctx.Position=position
ctx.IsChest=chest
ctx.Teleport=teleport
ctx.TeleportPos=teleportPos
ctx.Candidates=candidates
ctx.LandmarkCandidates=landmarkCandidates
ctx.TeleportLandmark=teleportLandmark
ctx.RevealMap=revealMap
ctx.InstantOpenChest=instantOpenChest
ctx.PlayerCandidates=playerCandidates
ctx.TeleportPlayer=teleportPlayer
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
local cfg={FastChop=true,ChopAura=true,KillAura=true,AutoCollect=true,AutoPlant=true,BringItems=false,
    Filter={Wood=true,RawMeat=true,CookedMeat=false,Scrap=true,Fuel=true,Sapling=false,Pelt=false,Rare=true,Flower=true,Cultist=false,Blueprint=true}}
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
local mobs={Bunny=true,Turkey=true,Wolf=true,["Alpha Wolf"]=true,Bear=true,Cultist=true,Mammoth=true,Boar=true}
local groups={
    Log="Wood",Sapling="Sapling",
    Morsel="RawMeat",["Raw Morsel"]="RawMeat",Steak="RawMeat",["Raw Steak"]="RawMeat",
    ["Turkey Leg"]="RawMeat",["Raw Turkey Leg"]="RawMeat",
    ["Cooked Morsel"]="CookedMeat",["Cooked Turkey Leg"]="CookedMeat",["Cooked Steak"]="CookedMeat",
    Bolt="Scrap",["Sheet Metal"]="Scrap",["Old Radio"]="Scrap",["Broken Fan"]="Scrap",
    ["Broken Microwave"]="Scrap",Tyre="Scrap",Tire="Scrap",["Metal Chair"]="Scrap",
    ["Washing Machine"]="Scrap",["Old Car Engine"]="Scrap",["UFO Junk"]="Scrap",["UFO Component"]="Scrap",
    ["Cultist Gem"]="Rare",["Gem Fragment"]="Rare",["Gem of the Forest Fragment"]="Rare",
    ["Gold Shard"]="Rare",["Meteor Shard"]="Rare",["Obsidiron Shard"]="Rare",
    Diamond="Rare",["Coin Stack"]="Rare",Bandage="Rare",Medkit="Rare",["Frog Key"]="Rare",
    Coal="Fuel",["Fuel Canister"]="Fuel",["Oil Barrel"]="Fuel",
    ["Bunny Foot"]="Pelt",["Wolf Pelt"]="Pelt",["Alpha Wolf Pelt"]="Pelt",["Bear Pelt"]="Pelt"}
local lastHit=setmetatable({},{__mode="k"})
local lastCollect=setmetatable({},{__mode="k"})
local lastPlant=setmetatable({},{__mode="k"})
local lastBring=setmetatable({},{__mode="k"})
local lastFlower=setmetatable({},{__mode="k"})
local queued,queuedAt
local treeCalls,treeRejected,treeClicks=0,0,0
local seq=math.floor(os.time()*1000)+math.floor((os.clock()%1)*1000)
local counters={attack=0,collect=0,plant=0,errors=0}
local worker
local function folder(root,name) return root and root:FindFirstChild(name) end
local function radius()
    local n=tonumber(ctx.FarmRadiusText()) or 100
    if n~=n or n==math.huge or n==-math.huge then n=100 end
    return math.max(5,math.min(5000,n))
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
    local items=folder(workspace,"Items")
    if not items then return end
    local sack,count,cap=bagAndCount(c)
    local bagReady=(sack~=nil and cap~=nil and count<cap)
    local function itemGroup(x)
        local l=string.lower(x.Name)
        if string.find(l,"chest",1,true) then return nil end
        local g=groups[x.Name]
        if g then return g end
        if string.find(l,"gem",1,true) or string.find(l,"shard",1,true)
            or string.find(l,"medkit",1,true) or string.find(l,"med kit",1,true)
            or string.find(l,"bandage",1,true) or string.find(l,"diamond",1,true)
            or string.find(l,"coin",1,true) or string.find(l,"frog key",1,true) then return "Rare" end
        if string.find(l,"blueprint",1,true) or string.find(l,"recipe",1,true) then return "Blueprint" end
        if string.find(l,"cultist",1,true) then return "Cultist" end
    end
    local function isDirectPickup(name)
        local l=string.lower(name)
        return string.find(l,"diamond",1,true) or string.find(l,"coin",1,true)
            or string.find(l,"bandage",1,true) or string.find(l,"medkit",1,true) or string.find(l,"med kit",1,true)
            or string.find(l,"blueprint",1,true) or string.find(l,"recipe",1,true)
    end
    local target=nearest(items,function(x)
        local group=itemGroup(x)
        if not group or not cfg.Filter[group] or (cfg.AutoPlant and group=="Sapling") then return false end
        if isDirectPickup(x.Name) then return true end
        return bagReady
    end,r,now,lastCollect,1.2)
    if not target then
        if sack and cap and count>=cap then ctx.FarmInfo="Bag full "..count.."/"..cap end
        return
    end
    lastCollect[target]=now
    local rs=game:GetService("ReplicatedStorage")
    local re=folder(rs,"RemoteEvents")
    local ok,result=false,nil
    local tl=string.lower(target.Name)
    if string.find(tl,"diamond",1,true) then
        local rf=folder(re,"RequestTakeDiamonds")
        if rf then ok,result=pcall(function() return rf:IsA("RemoteEvent") and rf:FireServer(target) or rf:InvokeServer(target) end) end
    elseif string.find(tl,"coin",1,true) then
        local rf=folder(re,"RequestCollectCoints") or folder(re,"RequestCollectCoins")
        if rf then ok,result=pcall(function() return rf:IsA("RemoteEvent") and rf:FireServer(target) or rf:InvokeServer(target) end) end
    elseif string.find(tl,"bandage",1,true) or string.find(tl,"medkit",1,true) or string.find(tl,"med kit",1,true) or string.find(tl,"blueprint",1,true) or string.find(tl,"recipe",1,true) then
        local rf=folder(re,"RequestHotbarItem")
        if rf then ok,result=pcall(function() return rf:IsA("RemoteFunction") and rf:InvokeServer(target) or rf:FireServer(target) end) end
        if (not ok or result==false) and bagReady then
            local bRF=remote("RequestBagStoreItem")
            if bRF then ok,result=pcall(function() return bRF:InvokeServer(sack,target) end) end
        end
    else
        local rf=remote("RequestBagStoreItem")
        if not rf then ctx.FarmInfo="Collect remote unavailable"; return end
        ok,result=pcall(function() return rf:InvokeServer(sack,target) end)
    end
    counters.collect=counters.collect+1
    if not ok or result==false then counters.errors=counters.errors+1 end
    ctx.FarmInfo="Collect requests "..counters.collect.." | bag "..tostring(count or 0).."/"..tostring(cap or "?").." | errors/rejections "..counters.errors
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
local function bringItems(r,now)
    local items=folder(workspace,"Items")
    if not items or not r then return end
    local rs=game:GetService("ReplicatedStorage")
    local re=folder(rs,"RemoteEvents")
    local startDrag=folder(re,"RequestStartDraggingItem")
    local stopDrag=folder(re,"StopDraggingItem")
    local dest=CFrame.new(r.Position+Vector3.new(0,3,0))
    local moved=0
    for _,x in ipairs(items:GetChildren()) do
        if moved>=12 then break end
        local l=string.lower(x.Name)
        if not string.find(l,"chest",1,true) then
            local g=groups[x.Name]
            if not g then
                if string.find(l,"gem",1,true) or string.find(l,"shard",1,true)
                    or string.find(l,"medkit",1,true) or string.find(l,"med kit",1,true)
                    or string.find(l,"bandage",1,true) or string.find(l,"diamond",1,true)
                    or string.find(l,"coin",1,true) or string.find(l,"frog key",1,true) then g="Rare"
                elseif string.find(l,"blueprint",1,true) or string.find(l,"recipe",1,true) then g="Blueprint"
                elseif string.find(l,"cultist",1,true) then g="Cultist" end
            end
            if g and cfg.Filter[g] and (not lastBring[x] or now-lastBring[x]>=1.5) then
                local p=itemPosition(x)
                if p and (p-r.Position).Magnitude>8 then
                    lastBring[x]=now
                    moved=moved+1
                    task.spawn(function()
                        if startDrag then pcall(function() startDrag:FireServer(x) end) end
                        pcall(function()
                            if x:IsA("Model") then x:PivotTo(dest)
                            elseif x:IsA("BasePart") then x.CFrame=dest end
                        end)
                        task.wait(0.05)
                        if stopDrag then pcall(function() stopDrag:FireServer(x) end) end
                    end)
                end
            end
        end
    end
end
local function step()
    if not (cfg.FastChop or cfg.ChopAura or cfg.KillAura or cfg.AutoCollect or cfg.AutoPlant or cfg.BringItems) then return end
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
        if now-queuedAt>=4 or not queued:IsDescendantOf(workspace) or queued:GetAttribute("Destroyed")~=nil then
            queued=nil; ctx.TreeDebug="FAST: tree felled / expired"
        elseif isAxe(weapon) then
            for _=1,3 do
                task.spawn(attack,queued,weapon,r,now)
            end
        else
            ctx.TreeDebug="FAST: equip an axe"
        end
    end
    if cfg.ChopAura then
        if not foliage then ctx.TreeDebug="CHOP: foliage unavailable"
        elseif not isAxe(weapon) then ctx.TreeDebug="CHOP: equip an axe"
        else
            local function acceptTree(x) return isTree(x,weapon) end
            local found=nearby(foliage,acceptTree,r,now,lastHit,0.12,treeDistance,10)
            for _,t in ipairs(found) do addTarget(t) end
            if #found==0 and not nearest(foliage,acceptTree,r,now,lastHit,0,treeDistance) then
                ctx.TreeDebug="CHOP: no recognized tree in radius "..radius()
            end
        end
    end
    if weapon and cfg.KillAura then
        local foundMobs=nearby(characters,isMob,r,now,lastHit,0.12,nil,10)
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
local function pickFlowers(r,now)
    local rf=remote("RequestPickFlower")
    if not rf or not r then return end
    local maxD=math.min(radius(),100)
    local map=folder(workspace,"Map")
    local containers={folder(map,"Foliage"),folder(map,"Flowers"),folder(map,"Landmarks"),folder(workspace,"Items"),folder(workspace,"Flowers")}
    local picked=0
    local function tryPick(x)
        if picked>=15 or not x or not x:IsA("Model") then return end
        if string.lower(x.Name)~="flower" then return end
        if x:GetAttribute("Destroyed")~=nil or x:GetAttribute("Picked")~=nil then return end
        if not lastFlower[x] or now-lastFlower[x]>=1.5 then
            local p=itemPosition(x)
            if p and (p-r.Position).Magnitude<=maxD then
                lastFlower[x]=now
                picked=picked+1
                task.spawn(function()
                    pcall(function() rf:InvokeServer(x) end)
                end)
            end
        end
    end
    for _,cont in ipairs(containers) do
        if cont then
            for _,x in ipairs(cont:GetChildren()) do
                if picked>=15 then return end
                tryPick(x)
                if x:IsA("Model") or x:IsA("Folder") then
                    for _,sub in ipairs(x:GetChildren()) do
                        if picked>=15 then return end
                        tryPick(sub)
                    end
                end
            end
        end
    end
end
    if cfg.BringItems and ctx.Alive then bringItems(r,now) end
    if cfg.AutoPlant and ctx.Alive then plant(c,r,now) end
    if cfg.AutoCollect and ctx.Alive then
        collect(c,r,now)
        if cfg.Filter.Flower then pickFlowers(r,now) end
    end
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
        task.wait(0.1)
        if ctx.Alive then
            local ok,err=pcall(step)
            if not ok then ctx.FarmInfo="FARM error: "..tostring(err); ctx.ResetFarm(); ctx.FarmInfo="FARM paused: "..tostring(err) end
        end
    end
end)
end

end)()
MODULES["AutoPlay"]=(function()
return function(ctx)
local player=ctx.Player
local cfg={AutoEat=false,AutoHeal=false,AutoFollow=false,AutoCampfire=false,AutoCraft=false,AutoGear=false,AutoEscape=false,AutoCook=false,AutoLoot=false,AutoChest=false,AutoNearChest=false,AutoFish=false,AutoTame=false,AutoRecipe=false,AutoHunt=false,AutoStronghold=false}
ctx.Auto=cfg
ctx.AutoInfo="AUTO READY"
ctx.FollowTarget="tunglamgaubeu"
ctx.RecipeNames={"Thorn Body","Chainsaw","Boar Helmet","Axe Trim Kit","Armour Trim Kit","Obsidiron Boots","Obsidiron Chest"}
ctx.SelectedRecipe=ctx.RecipeNames[1]

local cookedFoods={["Cooked Morsel"]=true,["Cooked Steak"]=true,["Cooked Turkey Leg"]=true}
local rawMeatItems={Morsel=true,["Raw Morsel"]=true,Steak=true,["Raw Steak"]=true,["Turkey Leg"]=true,["Raw Turkey Leg"]=true}
local fuelItems={Coal=true,["Fuel Canister"]=true,["Oil Barrel"]=true}
local craftItems={
    Log=true,Bolt=true,["Sheet Metal"]=true,["Old Radio"]=true,["Broken Fan"]=true,
    ["Broken Microwave"]=true,Tyre=true,Tire=true,["Metal Chair"]=true,
    ["Washing Machine"]=true,["Old Car Engine"]=true,["UFO Junk"]=true,["UFO Component"]=true
}
local sackTier={["Old Sack"]=1,["Good Sack"]=2,["Giant Sack"]=3}
local axeTier={["Old Axe"]=1,["Good Axe"]=2,["Strong Axe"]=3,Chainsaw=4}

local function folder(root,name) return root and root:FindFirstChild(name) end
local function remote(name)
    local rs=game:GetService("ReplicatedStorage")
    return folder(folder(rs,"RemoteEvents"),name)
end
local function getSack(c)
    local inv=folder(player,"Inventory")
    local contents=folder(player,"ItemBag")
    if not inv or not contents then return end
    local sack,bestTier=nil,0
    for _,x in ipairs(inv:GetChildren()) do
        local t=sackTier[x.Name]
        if t and t>bestTier then sack,bestTier=x,t end
    end
    if not sack then return end
    local cap=tonumber(ctx.FarmCapacityText and ctx.FarmCapacityText())
    if not cap or cap~=cap or cap<1 or cap>100 then
        cap=tonumber(sack:GetAttribute("Capacity"))
        if not cap or cap<1 or cap>100 then
            cap=sack.Name=="Giant Sack" and 25 or (sack.Name=="Good Sack" and 15 or 5)
        end
    end
    return sack,#contents:GetChildren(),cap,contents
end
local function currentBestTier(tierMap)
    local inv=folder(player,"Inventory")
    local best=0
    if not inv then return best end
    for _,x in ipairs(inv:GetChildren()) do
        local t=tierMap[x.Name]
        if t and t>best then best=t end
    end
    return best
end
local skipUntil=setmetatable({},{__mode="k"})
local function safeInvoke(rf,...)
    if not rf then return false end
    if rf:IsA("RemoteEvent") then
        local args={...}
        return pcall(function() rf:FireServer(table.unpack(args)) end)
    end
    local args={...}
    local done,ok,res=false,false,nil
    task.spawn(function()
        ok,res=pcall(function() return rf:InvokeServer(table.unpack(args)) end)
        done=true
    end)
    local t0=os.clock()
    while not done and (os.clock()-t0)<2.5 and ctx.Alive do
        task.wait(0.05)
    end
    return done and ok,res
end
local function nearestItem(accept,r)
    local items=folder(workspace,"Items")
    if not items or not r then return end
    local now=os.clock()
    local best,bestDist=nil,math.huge
    for _,x in ipairs(items:GetChildren()) do
        if (not skipUntil[x] or now>=skipUntil[x]) and accept(x) then
            local p=ctx.Position(folder(x,"Main")) or ctx.Position(x)
            if p then
                local d=(p-r.Position).Magnitude
                if d<bestDist then best,bestDist=x,d end
            end
        end
    end
    return best,bestDist
end
local function dropAllBagItems(c,r,dest,sack,contents)
    local dropRF=remote("RequestBagDropItem")
    if not dropRF or not sack or not contents then return false end
    local destPos=dest and ctx.Position(dest)
    if destPos and c and r then
        local dir=Vector3.new(r.Position.X-destPos.X,0,r.Position.Z-destPos.Z)
        if dir.Magnitude<0.1 then dir=Vector3.new(0,0,1) else dir=dir.Unit end
        local standPos=destPos+dir*4+Vector3.new(0,3,0)
        pcall(function()
            c:PivotTo(CFrame.lookAt(standPos,Vector3.new(destPos.X,standPos.Y,destPos.Z)))
            r.AssemblyLinearVelocity=Vector3.zero
            r.AssemblyAngularVelocity=Vector3.zero
        end)
        task.wait(0.15)
    end
    for _,item in ipairs(contents:GetChildren()) do
        if not ctx.Alive then break end
        if destPos and c and r then
            local standPos=r.Position
            pcall(function()
                c:PivotTo(CFrame.lookAt(standPos,Vector3.new(destPos.X,standPos.Y,destPos.Z)))
            end)
        end
        safeInvoke(dropRF,sack,item,true)
        task.wait(0.12)
    end
    return true
end

local eatingToFull=false
local function isEdibleFood(x)
    if not x then return false end
    if cookedFoods[x.Name] then return true end
    local l=string.lower(x.Name)
    return string.find(l,"cooked",1,true)~=nil or l=="stew" or l=="cake" or l=="carrot" or l=="berry" or l=="apple"
end
local function stepAutoEat(r)
    local hunger=player:GetAttribute("Hunger")
    local maxH=player:GetAttribute("MaxHunger") or 200
    if type(hunger)~="number" then return false end
    if hunger<=maxH*0.2 then eatingToFull=true end
    if hunger>=maxH*0.95 then eatingToFull=false end
    if not eatingToFull then return false end
    local rf=remote("RequestConsumeItem")
    if not rf then ctx.AutoInfo="AutoEat: remote unavailable"; return false end
    local inv=folder(player,"Inventory")
    if inv then
        local invStew=inv:FindFirstChild("Stew")
        if not invStew then
            for _,x in ipairs(inv:GetChildren()) do
                if string.find(string.lower(x.Name),"stew",1,true) then invStew=x; break end
            end
        end
        if invStew then
            local eq=remote("EquipItemHandle")
            local uneq=remote("UnequipItemHandle")
            if eq then pcall(function() eq:FireServer("FireAllClients",invStew) end) end
            task.wait(0.08)
            safeInvoke(rf,invStew)
            task.wait(0.08)
            if uneq then pcall(function() uneq:FireServer("FireAllClients",invStew) end) end
            ctx.AutoInfo=string.format("AutoEat: ate Inventory %s (Hunger %.0f/%.0f)",invStew.Name,hunger,maxH)
            return true
        end
    end
    local food=nearestItem(isEdibleFood,r)
    if not food then ctx.AutoInfo="AutoEat: no Stew or cooked food found"; return false end
    skipUntil[food]=os.clock()+8
    local ok,res=safeInvoke(rf,food)
    if (not ok or res==false) and food.Parent~=nil then
        local p=ctx.Position(food)
        if p and (p-r.Position).Magnitude>15 then
            ctx.Teleport(food); task.wait(0.2)
            safeInvoke(rf,food)
        end
    end
    ctx.AutoInfo=string.format("AutoEat: ate %s (Hunger %.0f/%.0f)",food.Name,hunger,maxH)
    return true
end

local lastHeal=0
local function stepAutoHeal(h)
    if not h or h.Health<=0 or h.MaxHealth<=0 then return false end
    if h.Health>h.MaxHealth*0.5 then return false end
    if (os.clock()-lastHeal)<2.5 then return false end
    local inv=folder(player,"Inventory")
    if not inv then return false end
    local item=inv:FindFirstChild("Bandage") or inv:FindFirstChild("MedKit") or inv:FindFirstChild("Medkit")
    if not item then
        for _,x in ipairs(inv:GetChildren()) do
            local l=string.lower(x.Name)
            if string.find(l,"bandage",1,true) or string.find(l,"medkit",1,true) then item=x; break end
        end
    end
    if not item then ctx.AutoInfo="AutoHeal: no Bandage/MedKit in Inventory"; return false end
    lastHeal=os.clock()
    local equipRE=remote("EquipItemHandle")
    local consumeRF=remote("RequestConsumeItem")
    local particlesRE=remote("HealParticles")
    if equipRE and equipRE:IsA("RemoteEvent") then
        pcall(function() equipRE:FireServer("FireAllClients",item) end)
        task.wait(0.15)
    end
    if consumeRF then
        safeInvoke(consumeRF,item)
    end
    if particlesRE and particlesRE:IsA("RemoteEvent") then
        pcall(function() particlesRE:FireServer("FireAllClients",true) end)
    end
    ctx.AutoInfo=string.format("AutoHeal: used %s (HP %.0f/%.0f)",item.Name,h.Health,h.MaxHealth)
    return true
end

local function stepAutoGear(r)
    local mySack=currentBestTier(sackTier)
    local myAxe=currentBestTier(axeTier)
    local target=nearestItem(function(x)
        return (sackTier[x.Name] and sackTier[x.Name]>mySack)
            or (axeTier[x.Name] and axeTier[x.Name]>myAxe)
    end,r)
    if not target then return false end
    local rf=remote("RequestHotbarItem")
    if not rf then return false end
    skipUntil[target]=os.clock()+15
    if ctx.Teleport(target) then
        task.wait(0.25)
        safeInvoke(rf,target)
        ctx.AutoInfo="AutoGear: picked up "..target.Name
        return true
    end
    return false
end

local function stepGatherAndDeliver(c,r,acceptMap,destParts,modeName)
    local sack,count,cap,contents=getSack(c)
    if not sack then ctx.AutoInfo=modeName..": bag unavailable"; return end
    local storeRF=remote("RequestBagStoreItem")
    if not storeRF then ctx.AutoInfo=modeName..": store remote unavailable"; return end

    if count>=cap then
        local dest=workspace
        for _,name in ipairs(destParts) do dest=dest and dest:FindFirstChild(name) end
        if not dest then ctx.AutoInfo=modeName..": destination not found"; return end
        ctx.AutoInfo=modeName..": delivering "..count.."/"..cap
        if ctx.Teleport(dest) then
            task.wait(0.25)
            dropAllBagItems(c,r,dest,sack,contents)
        end
        return
    end

    local target=nearestItem(function(x) return acceptMap[x.Name]==true end,r)
    if not target then
        if count>0 then
            local dest=workspace
            for _,name in ipairs(destParts) do dest=dest and dest:FindFirstChild(name) end
            if dest and ctx.Teleport(dest) then
                task.wait(0.25)
                dropAllBagItems(c,r,dest,sack,contents)
            end
        else
            ctx.AutoInfo=modeName..": no items in map"
        end
        return
    end

    skipUntil[target]=os.clock()+15
    ctx.AutoInfo=string.format("%s: collecting %s (%d/%d)",modeName,target.Name,count,cap)
    if ctx.Teleport(target) then
        task.wait(0.2)
        safeInvoke(storeRF,sack,target)
    end
end

local function stepAutoLoot(c,r)
    local target=nearestItem(function(x)
        local l=string.lower(x.Name)
        if string.find(l,"chest",1,true)~=nil then return false end
        return string.find(l,"diamond",1,true)~=nil or string.find(l,"coin",1,true)~=nil
            or string.find(l,"bandage",1,true)~=nil or string.find(l,"medkit",1,true)~=nil
            or string.find(l,"med kit",1,true)~=nil or string.find(l,"gem",1,true)~=nil
            or string.find(l,"shard",1,true)~=nil
    end,r)
    if not target then return false end
    local n=target.Name
    local l=string.lower(n)
    skipUntil[target]=os.clock()+15
    if string.find(l,"gem",1,true)~=nil or string.find(l,"shard",1,true)~=nil then
        local sack,count,cap=getSack(c)
        if not sack or count>=cap then return false end
        local storeRF=remote("RequestBagStoreItem")
        if not storeRF then return false end
        if ctx.Teleport(target) then
            task.wait(0.2)
            safeInvoke(storeRF,sack,target)
            ctx.AutoInfo="AutoLoot: stored "..n
            return true
        end
        return false
    end
    if ctx.Teleport(target) then
        task.wait(0.2)
        if string.find(l,"diamond",1,true)~=nil then
            safeInvoke(remote("RequestTakeDiamonds"),target)
        elseif string.find(l,"coin",1,true)~=nil then
            safeInvoke(remote("RequestCollectCoints") or remote("RequestCollectCoins"),target)
        else
            local ok,res=safeInvoke(remote("RequestHotbarItem"),target)
            if (not ok or res==false) and target.Parent~=nil then
                local sack,count,cap=getSack(c)
                if sack and cap and count<cap then
                    safeInvoke(remote("RequestBagStoreItem"),sack,target)
                end
            end
        end
        ctx.AutoInfo="AutoLoot: collected "..n
        return true
    end
    return false
end

local function stepAutoChest()
    local rows=ctx.Candidates and ctx.Candidates(true) or {}
    local row=nil
    for _,rItem in ipairs(rows) do
        if rItem and rItem.item and not string.find(string.lower(rItem.item.Name),"alien",1,true) then
            row=rItem; break
        end
    end
    if not row or not row.item then ctx.AutoInfo="AutoChest: no unvisited chests"; return false end
    local chestObj=row.item
    local rf=remote("RequestOpenItemChest")
    if not rf then ctx.AutoInfo="AutoChest: remote unavailable"; return false end
    ctx.Confirmed[chestObj]=true
    ctx.AutoInfo="AutoChest: opening "..chestObj.Name
    if ctx.Teleport(chestObj) then
        task.wait(0.25)
        safeInvoke(rf,chestObj)
        if ctx.RevealOpenedChest then ctx.RevealOpenedChest(chestObj) end
        if ctx.Refresh then ctx.Refresh() end
        task.wait(0.5)
        return true
    end
    ctx.AutoInfo="AutoChest: skipped "..chestObj.Name.." (no landing)"
    if ctx.Refresh then ctx.Refresh() end
    return true
end

local nearChestCd=setmetatable({},{__mode="k"})
local function stepAutoNearChest(r)
    local items=folder(workspace,"Items")
    if not items or not r then return false end
    local rf=remote("RequestOpenItemChest")
    if not rf then return false end
    local now=os.clock()
    for _,x in ipairs(items:GetChildren()) do
        if x and x.Parent==items and (not nearChestCd[x] or now>=nearChestCd[x]) then
            local l=string.lower(x.Name)
            if string.find(l,"chest",1,true) and not string.find(l,"alien",1,true) then
                local p=ctx.Position(x)
                if p and (p-r.Position).Magnitude<=20 then
                    nearChestCd[x]=now+5
                    ctx.Confirmed[x]=true
                    ctx.AutoInfo="AutoNearChest: opened "..x.Name
                    task.spawn(function()
                        safeInvoke(rf,x)
                        task.wait(0.15)
                        if ctx.RevealOpenedChest then ctx.RevealOpenedChest(x) end
                    end)
                end
            end
        end
    end
    return false
end

local function findRod()
    local inv=folder(player,"Inventory")
    if not inv then return nil end
    for _,name in ipairs({"Strong Rod","Good Rod","Old Rod"}) do
        local r=inv:FindFirstChild(name)
        if r then return r end
    end
    for _,x in ipairs(inv:GetChildren()) do
        if x:GetAttribute("ToolName")=="Fishing Rod" or string.find(string.lower(x.Name),"rod",1,true) then
            return x
        end
    end
    return nil
end
local function findNearestWater(r)
    if not r then return nil,nil end
    local map=folder(workspace,"Map")
    if not map then return nil,nil end
    local bestPart,bestPos,bestD=nil,nil,120
    local function checkPart(p)
        if not p or not p:IsA("BasePart") then return end
        local q=p.CFrame:PointToObjectSpace(r.Position)
        local s=p.Size*0.5
        local near=p.CFrame:PointToWorldSpace(Vector3.new(
            math.max(-s.X,math.min(s.X,q.X)),
            s.Y,
            math.max(-s.Z,math.min(s.Z,q.Z))))
        local d=(near-r.Position).Magnitude
        if d<bestD then bestD=d; bestPart=p; bestPos=near end
    end
    local wf=folder(map,"Water")
    if wf then
        if wf:IsA("BasePart") then checkPart(wf) end
        for _,d in ipairs(wf:GetDescendants()) do checkPart(d) end
    end
    if not bestPart then
        for _,d in ipairs(map:GetDescendants()) do
            if d:IsA("BasePart") then
                local nl=string.lower(d.Name)
                local pl=d.Parent and string.lower(d.Parent.Name) or ""
                if string.find(nl,"water",1,true) or string.find(pl,"water",1,true) or string.find(pl,"pond",1,true) then
                    checkPart(d)
                end
            end
        end
    end
    return bestPart,bestPos
end
local fishCount=0
local function stepAutoFish(r)
    local rod=findRod()
    if not rod then ctx.AutoInfo="AutoFish: no Fishing Rod in Inventory"; return false end
    local water,castPos=findNearestWater(r)
    if not water or not castPos then ctx.AutoInfo="AutoFish: stand near water/pond (<=120s)"; return false end
    local startRF=remote("StartCatchTimer")
    local bobbleRE=remote("PlayerRodBobbleInWater")
    local confirmRE=remote("ConfirmCatchItem")
    local endRE=remote("EndCatching")
    if not startRF or not confirmRE then ctx.AutoInfo="AutoFish: remotes unavailable"; return false end
    local equipRE=remote("EquipItemHandle")
    if equipRE then pcall(function() equipRE:FireServer("FireAllClients",rod) end) end
    if bobbleRE then pcall(function() bobbleRE:FireServer("FireAllClients",CFrame.new(castPos)) end) end
    ctx.AutoInfo="AutoFish: casting "..rod.Name.."..."
    ctx.Say(ctx.AutoInfo)
    local done,ok,res=false,false,nil
    task.spawn(function()
        ok,res=pcall(function() return startRF:InvokeServer(rod,water,castPos) end)
        done=true
    end)
    local t0=os.clock()
    while not done and ctx.Alive and cfg.AutoFish and (os.clock()-t0)<10 do
        task.wait(0.03)
    end
    if not ctx.Alive or not cfg.AutoFish then return true end
    if not done then
        ctx.AutoInfo="AutoFish: StartCatchTimer timeout (10s)"
        ctx.Say(ctx.AutoInfo)
        if endRE then pcall(function() endRE:FireServer() end) end
        return true
    end
    task.wait(0.05)
    pcall(function() confirmRE:FireServer() end)
    task.wait(0.05)
    if endRE then pcall(function() endRE:FireServer() end) end
    fishCount=fishCount+1
    ctx.AutoInfo=string.format("AutoFish #%d (%s) | res=%s (%.1fs)",fishCount,rod.Name,tostring(res),os.clock()-t0)
    ctx.Say(ctx.AutoInfo)
    task.wait(0.05)
    return true
end

local function findFlute()
    local inv=folder(player,"Inventory")
    if not inv then return nil end
    for _,name in ipairs({"Strong Taming Flute","Good Taming Flute","Old Taming Flute"}) do
        local f=inv:FindFirstChild(name)
        if f then return f end
    end
    for _,x in ipairs(inv:GetChildren()) do
        if string.find(string.lower(x.Name),"flute",1,true) then return x end
    end
    return nil
end
local herbFoods={Carrot=true,Berry=true,Apple=true,Cake=true,Stew=true,Pumpkin=true}
local carnFoods={Steak=true,["Raw Steak"]=true,["Cooked Steak"]=true,Morsel=true,["Raw Morsel"]=true,["Cooked Morsel"]=true,["Turkey Leg"]=true,["Raw Turkey Leg"]=true,["Cooked Turkey Leg"]=true}
local function findTameFood(animalName,r)
    local items=folder(workspace,"Items")
    if not items or not r then return nil end
    local al=string.lower(animalName or "")
    local isCarn=string.find(al,"wolf",1,true) or string.find(al,"bear",1,true) or string.find(al,"boar",1,true)
    local pref=isCarn and carnFoods or herbFoods
    local bestPref,bestPrefD,bestAny,bestAnyD=nil,math.huge,nil,math.huge
    local now=os.clock()
    for _,x in ipairs(items:GetChildren()) do
        if x and x.Parent==items and (not skipUntil[x] or now>=skipUntil[x]) then
            if pref[x.Name] then
                local p=ctx.Position(x)
                if p then
                    local d=(p-r.Position).Magnitude
                    if d<bestPrefD then bestPrefD=d; bestPref=x end
                end
            elseif herbFoods[x.Name] or carnFoods[x.Name] then
                local p=ctx.Position(x)
                if p then
                    local d=(p-r.Position).Magnitude
                    if d<bestAnyD then bestAnyD=d; bestAny=x end
                end
            end
        end
    end
    return bestPref or bestAny
end
local function stepAutoTame(r)
    local flute=findFlute()
    if not flute then ctx.AutoInfo="AutoTame: no Taming Flute in Inventory"; return false end
    local chars=folder(workspace,"Characters")
    if not chars then return false end
    local target,bestD=nil,60
    for _,m in ipairs(chars:GetChildren()) do
        if m~=player.Character and m:GetAttribute("Dead")==nil and m:GetAttribute("Tamed")==nil then
            local ml=string.lower(m.Name)
            if not string.find(ml,"cultist",1,true) and not string.find(ml,"deer",1,true) and not string.find(ml,"child",1,true) and not string.find(ml,"kid",1,true) then
                local h=m:FindFirstChildOfClass("Humanoid")
                local p=ctx.Position(m)
                if p and (not h or h.Health>0) then
                    local d=(p-r.Position).Magnitude
                    if d<bestD then bestD=d; target=m end
                end
            end
        end
    end
    if not target then ctx.AutoInfo="AutoTame: no untamed animal within 60 studs"; return false end
    local neutRE=remote("RequestTame_Neutral")
    local hungRE=remote("RequestTame_Hungry")
    local feedRF=remote("RequestTame_Feed")
    if not neutRE or not hungRE or not feedRF then ctx.AutoInfo="AutoTame: remotes unavailable"; return false end
    local equipRE=remote("EquipItemHandle")
    if equipRE then pcall(function() equipRE:FireServer("FireAllClients",flute) end) end
    pcall(function() neutRE:FireServer(target,flute) end)
    task.wait(0.15)
    pcall(function() hungRE:FireServer(target,flute) end)
    task.wait(0.15)
    local food=findTameFood(target.Name,r)
    if not food then ctx.AutoInfo="AutoTame: no food found for "..target.Name; return true end
    skipUntil[food]=os.clock()+5
    safeInvoke(feedRF,target,food,1)
    ctx.AutoInfo=string.format("AutoTame: fed %s to %s",food.Name,target.Name)
    task.wait(0.35)
    return true
end

local RECIPES={
    ["Thorn Body"]={{item="Cultist Gem",need=3},{item="Bear Pelt",need=2,mob="Bear"},{item="Alpha Wolf Pelt",need=3,mob="Alpha Wolf"},{item="Scrap",need=10,isScrap=true}},
    ["Chainsaw"]={{item="Cultist Gem",need=3},{item="Bear Pelt",need=2,mob="Bear"},{item="Wolf Pelt",need=4,mob="Wolf"},{item="Bunny Foot",need=4,mob="Bunny"},{item="Scrap",need=10,isScrap=true}},
    ["Boar Helmet"]={{item="Mammoth Tusk",need=2,mob="Mammoth"},{item="Boar Tusk",need=4,mob="Boar"}},
    ["Axe Trim Kit"]={{item="Meteor Shard",need=10,node="Meteor"},{item="Gold Shard",need=3,node="Meteor"}},
    ["Armour Trim Kit"]={{item="Meteor Shard",need=10,node="Meteor"},{item="Gold Shard",need=5,node="Meteor"}},
    ["Obsidiron Boots"]={{item="Meteor Shard",need=10,node="Meteor"},{item="Obsidiron Ingot",need=1,node="Obsidiron"}},
    ["Obsidiron Chest"]={{item="Meteor Shard",need=10,node="Meteor"},{item="Gold Shard",need=5,node="Meteor"},{item="Obsidiron Ingot",need=3,node="Obsidiron"}},
}
local function countInBag(contents,req)
    local n=0
    if not contents then return 0 end
    for _,x in ipairs(contents:GetChildren()) do
        if req.isScrap then
            if craftItems[x.Name] and x.Name~="Log" then n=n+1 end
        elseif x.Name==req.item then
            n=n+1
        end
    end
    return n
end
local function nearestMobByName(mobName,r)
    local chars=folder(workspace,"Characters")
    if not chars or not r then return end
    local best,bestDist=nil,math.huge
    local targetLow=string.lower(mobName)
    for _,x in ipairs(chars:GetChildren()) do
        if x:IsA("Model") and x:GetAttribute("Dead")==nil then
            local h=x:FindFirstChildOfClass("Humanoid")
            if not h or h.Health>0 then
                local xl=string.lower(x.Name)
                if xl==targetLow or (targetLow~="wolf" and string.find(xl,targetLow,1,true)) then
                    local p=ctx.Position(x)
                    if p then
                        local d=(p-r.Position).Magnitude
                        if d<bestDist then best,bestDist=x,d end
                    end
                end
            end
        end
    end
    return best
end
local function nearestNodeByName(nodeKey,r)
    local foliage=folder(folder(workspace,"Map"),"Foliage")
    if not foliage or not r then return end
    local best,bestDist=nil,math.huge
    local kl=string.lower(nodeKey)
    for _,x in ipairs(foliage:GetChildren()) do
        if x:GetAttribute("Destroyed")==nil and string.find(string.lower(x.Name),kl,1,true) then
            local p=ctx.Position(x)
            if p then
                local d=(p-r.Position).Magnitude
                if d<bestDist then best,bestDist=x,d end
            end
        end
    end
    return best
end
local function stepAutoRecipe(c,r)
    local rName=ctx.SelectedRecipe or "Thorn Body"
    local reqs=RECIPES[rName]
    if not reqs then return false end
    local sack,count,cap,contents=getSack(c)
    if not sack then ctx.AutoInfo="AutoRecipe: bag unavailable"; return false end
    if count>=cap then ctx.AutoInfo="AutoRecipe: bag full ("..count.."/"..cap..")"; return false end
    local storeRF=remote("RequestBagStoreItem")
    -- 1. First check if any needed ingredient is already on the ground
    for _,req in ipairs(reqs) do
        local have=countInBag(contents,req)
        if have<req.need then
            local ground=nearestItem(function(x)
                if req.isScrap then return craftItems[x.Name]==true and x.Name~="Log" end
                return x.Name==req.item
            end,r)
            if ground then
                skipUntil[ground]=os.clock()+15
                ctx.AutoInfo=string.format("Recipe[%s]: loot %s (%d/%d)",rName,ground.Name,have,req.need)
                if ctx.Teleport(ground) then
                    task.wait(0.2)
                    safeInvoke(storeRF,sack,ground)
                end
                return true
            end
        end
    end
    -- 2. Otherwise hunt the matching mob or mine the matching node
    for _,req in ipairs(reqs) do
        local have=countInBag(contents,req)
        if have<req.need then
            if req.mob then
                local mob=nearestMobByName(req.mob,r)
                if mob then
                    local mp=ctx.Position(mob)
                    if mp then
                        ctx.AutoInfo=string.format("Recipe[%s]: hunting %s for %s (%d/%d)",rName,mob.Name,req.item,have,req.need)
                        if (mp-r.Position).Magnitude>14 then
                            ctx.TeleportPos(mp+Vector3.new(0,8,0),mob.Name)
                        end
                        return true
                    end
                end
            elseif req.node then
                local node=nearestNodeByName(req.node,r)
                if node then
                    local np=ctx.Position(node)
                    if np then
                        ctx.AutoInfo=string.format("Recipe[%s]: mining %s for %s (%d/%d)",rName,node.Name,req.item,have,req.need)
                        if (np-r.Position).Magnitude>14 then
                            ctx.Teleport(node)
                        end
                        return true
                    end
                end
            end
        end
    end
    ctx.AutoInfo="Recipe["..rName.."]: waiting for spawns / done"
    return false
end

local RunService=game:GetService("RunService")
local huntTarget=nil
local function isTargetBearOrAlpha(x)
    if not x or not x:IsA("Model") or not x:IsDescendantOf(workspace) then return false end
    if x:GetAttribute("Dead")~=nil or x:GetAttribute("Tamed")~=nil then return false end
    local h=x:FindFirstChildOfClass("Humanoid")
    if h and h.Health<=0 then return false end
    local l=string.lower(x.Name)
    return l=="bear" or l=="alpha wolf" or string.find(l,"bear",1,true)~=nil or string.find(l,"alpha wolf",1,true)~=nil
end
local function findNearestBearOrAlpha(r)
    local chars=folder(workspace,"Characters")
    if not chars or not r then return nil end
    local best,bestDist=nil,math.huge
    for _,x in ipairs(chars:GetChildren()) do
        if isTargetBearOrAlpha(x) then
            local p=ctx.Position(x)
            if p then
                local d=(p-r.Position).Magnitude
                if d<bestDist then best,bestDist=x,d end
            end
        end
    end
    return best
end
local shTarget=nil
local function getStronghold()
    local map=folder(workspace,"Map")
    local lm=folder(map,"Landmarks")
    return folder(lm,"Stronghold")
end
local function isStrongholdEnemy(x,shPos)
    if not x or not x:IsA("Model") or not x:IsDescendantOf(workspace) then return false end
    if x:GetAttribute("Dead")~=nil or x:GetAttribute("Tamed")~=nil then return false end
    local h=x:FindFirstChildOfClass("Humanoid")
    if h and h.Health<=0 then return false end
    local l=string.lower(x.Name)
    if not (string.find(l,"cultist",1,true) or x:HasTag("NPC")) then return false end
    local p=ctx.Position(x)
    return p~=nil and (p-shPos).Magnitude<=140
end
local function findStrongholdEnemy(shPos,r)
    local chars=folder(workspace,"Characters")
    if not chars or not r then return nil end
    local best,bestDist=nil,math.huge
    for _,x in ipairs(chars:GetChildren()) do
        if isStrongholdEnemy(x,shPos) then
            local p=ctx.Position(x)
            if p then
                local d=(p-r.Position).Magnitude
                if d<bestDist then best,bestDist=x,d end
            end
        end
    end
    return best
end
local function openStrongholdDoor(doorModel,prompt)
    local toggleDoor=remote("ToggleDoor")
    if prompt and type(fireproximityprompt)=="function" then
        pcall(fireproximityprompt,prompt)
    end
    if toggleDoor and doorModel then
        pcall(function() toggleDoor:FireServer("FireAllClients",doorModel,true) end)
    end
end
local shReturned=false
local function stepAutoStronghold(c,r)
    local sh=getStronghold()
    if not sh then ctx.AutoInfo="Stronghold: not found on map"; return false end
    local shPos=ctx.Position(sh)
    if not shPos then
        local ok,cf=pcall(function() return sh:GetPivot() end)
        if ok and typeof(cf)=="CFrame" then shPos=cf.Position end
    end
    if not shPos then return false end

    -- 1. If enemies are alive in Stronghold, let Heartbeat hover handle them
    local enemy=findStrongholdEnemy(shPos,r)
    if enemy then
        shTarget=enemy
        shReturned=false
        return true
    end
    shTarget=nil

    -- 2. Check for openable doors in Stronghold (ordered by Y ascending: Entry -> Floor 1 -> Floor 2 -> Floor 3)
    local func=folder(sh,"Functional")
    local doorsFolder=folder(func,"Doors")
    local doorOrder={}
    if func then
        local entry=folder(func,"EntryDoors")
        if entry then table.insert(doorOrder,{model=entry,isEntry=true}) end
    end
    if doorsFolder then
        for _,name in ipairs({"LockedDoorsFloor1","LockedDoorsFloor2","LockedDoorsFloor3"}) do
            local d=folder(doorsFolder,name)
            if d then table.insert(doorOrder,{model=d,isEntry=false}) end
        end
    end
    local function triggerFloor1()
        local entry=func and folder(func,"EntryDoors")
        local f1=doorsFolder and folder(doorsFolder,"LockedDoorsFloor1")
        local ep=entry and ctx.Position(entry)
        local f1p=f1 and ctx.Position(f1)
        local insidePos=nil
        if f1p and ep then
            insidePos=ep:Lerp(f1p,0.75)+Vector3.new(0,3,0)
        elseif f1p then
            insidePos=f1p+Vector3.new(0,3,0)
        elseif ep then
            local dir=(shPos-ep)
            dir=Vector3.new(dir.X,0,dir.Z)
            dir=(dir.Magnitude>0.1 and dir.Unit or Vector3.new(0,0,1))
            insidePos=ep+dir*20+Vector3.new(0,3,0)
        else
            insidePos=shPos+Vector3.new(0,3,0)
        end
        ctx.AutoInfo="Stronghold: entering Floor 1 to spawn Cultists"
        ctx.TeleportPos(insidePos,"Stronghold Floor 1")
        local _,hum=ctx.Character()
        if hum and f1p then pcall(function() hum:MoveTo(f1p) end) end
        task.wait(1.5)
    end
    for _,entry in ipairs(doorOrder) do
        local pr=entry.model:FindFirstChildWhichIsA("ProximityPrompt",true)
        if pr and pr.Enabled==true then
            local dp=ctx.Position(pr.Parent) or ctx.Position(entry.model)
            if dp then
                shReturned=false
                ctx.AutoInfo="Stronghold: opening "..entry.model.Name
                ctx.TeleportPos(dp+Vector3.new(0,3,0),entry.model.Name)
                task.wait(0.25)
                openStrongholdDoor(entry.model,pr)
                task.wait(0.4)
                if entry.isEntry then
                    triggerFloor1()
                end
                return true
            end
        end
    end
    -- If EntryDoors is already open but LockedDoorsFloor1 is still locked & no enemies yet, walk inside Floor 1 once to trigger spawns
    local f1Door=doorsFolder and folder(doorsFolder,"LockedDoorsFloor1")
    local f1Prompt=f1Door and f1Door:FindFirstChildWhichIsA("ProximityPrompt",true)
    if f1Door and (not f1Prompt or f1Prompt.Enabled==false) and not shReturned then
        triggerFloor1()
        if findStrongholdEnemy(shPos,r) then return true end
    end

    -- 3. Loot Stronghold Diamond & Ruby chests + Diamonds
    local items=folder(workspace,"Items")
    if items then
        for _,x in ipairs(items:GetChildren()) do
            local l=string.lower(x.Name)
            if (string.find(l,"diamond",1,true) or string.find(l,"ruby",1,true)) and string.find(l,"chest",1,true) and not ctx.Confirmed[x] then
                local cp=ctx.Position(x)
                if cp and (cp-shPos).Magnitude<=140 then
                    shReturned=false
                    ctx.Confirmed[x]=true
                    ctx.AutoInfo="Stronghold: opening "..x.Name
                    if ctx.Teleport(x) then
                        task.wait(0.25)
                        safeInvoke(remote("RequestOpenItemChest"),x)
                        task.wait(0.6)
                    end
                    return true
                end
            end
        end
        for _,x in ipairs(items:GetChildren()) do
            if string.find(string.lower(x.Name),"diamond",1,true) and not string.find(string.lower(x.Name),"chest",1,true) then
                local dp=ctx.Position(x)
                if dp and (dp-shPos).Magnitude<=140 then
                    ctx.AutoInfo="Stronghold: collecting Diamond"
                    ctx.TeleportPos(dp+Vector3.new(0,3,0),"Diamond")
                    task.wait(0.2)
                    safeInvoke(remote("RequestTakeDiamonds"),x)
                    return true
                end
            end
        end
    end

    -- 4. Cleared! Return to CampFire and wait for 20m reset
    if not shReturned then
        shReturned=true
        pcall(ctx.Camp)
    end
    ctx.AutoInfo="Stronghold: cleared! Waiting for next 20m reset"
    return false
end

ctx.Connect(RunService.Heartbeat,function()
    if not ctx.Alive or game.PlaceId~=126509999114328 then
        huntTarget=nil; shTarget=nil
        return
    end
    local c,h,r=ctx.Character()
    if not c or not h or not r then return end
    if cfg.AutoStronghold and shTarget then
        local sh=getStronghold()
        local shPos=sh and (ctx.Position(sh) or (select(2,pcall(function() return sh:GetPivot().Position end))))
        if shPos and isStrongholdEnemy(shTarget,shPos) then
            local mp=ctx.Position(shTarget)
            if mp then
                local hoverPos=mp+Vector3.new(0,14,0)
                c:PivotTo(c:GetPivot()+(hoverPos-r.Position))
                r.AssemblyLinearVelocity=Vector3.zero
                r.AssemblyAngularVelocity=Vector3.zero
                ctx.AutoInfo="Stronghold: clearing "..shTarget.Name
            end
        else
            shTarget=nil
        end
        return
    end
    if not cfg.AutoHunt then
        huntTarget=nil
        return
    end
    if not isTargetBearOrAlpha(huntTarget) then
        huntTarget=findNearestBearOrAlpha(r)
    end
    if huntTarget then
        local mp=ctx.Position(huntTarget)
        if mp then
            local hoverPos=mp+Vector3.new(0,20,0)
            c:PivotTo(c:GetPivot()+(hoverPos-r.Position))
            r.AssemblyLinearVelocity=Vector3.zero
            r.AssemblyAngularVelocity=Vector3.zero
            ctx.AutoInfo="AutoHunt: hovering +20 over "..huntTarget.Name
        end
    else
        ctx.AutoInfo="AutoHunt: no Bear / Alpha Wolf on map"
    end
end)

local function stepAutoFollow(c,r)
    local targetName=string.lower(tostring(ctx.FollowTarget or "tunglamgaubeu"))
    local Players=game:GetService("Players")
    local leader=nil
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=player and (string.lower(p.Name)==targetName or string.lower(p.DisplayName)==targetName) then
            leader=p; break
        end
    end
    if not leader then ctx.AutoInfo="AutoFollow: "..targetName.." not in server"; return false end
    local lc=leader.Character
    local lr=lc and lc:FindFirstChild("HumanoidRootPart")
    if not lr then ctx.AutoInfo="AutoFollow: waiting for "..leader.Name; return false end
    local dist=(lr.Position-r.Position).Magnitude
    if dist>10 then
        if workspace.StreamingEnabled and dist>80 then
            pcall(function() player:RequestStreamAroundAsync(lr.Position,1) end)
        end
        local destCF=lr.CFrame*CFrame.new(3,0,4)
        c:PivotTo(c:GetPivot()+(destCF.Position-r.Position))
        r.AssemblyLinearVelocity=Vector3.zero
        r.AssemblyAngularVelocity=Vector3.zero
        ctx.AutoInfo=string.format("AutoFollow: following %s (%.0f studs)",leader.Name,dist)
    end
    if ctx.RevealOpenedChest then
        local items=folder(workspace,"Items")
        if items then
            local nearChests,nearLoot={},{}
            for _,x in ipairs(items:GetChildren()) do
                local p=ctx.Position(x)
                if p and (p-r.Position).Magnitude<=22 then
                    if string.find(string.lower(x.Name),"chest",1,true) then
                        table.insert(nearChests,{obj=x,pos=p})
                    else
                        table.insert(nearLoot,p)
                    end
                end
            end
            for _,ch in ipairs(nearChests) do
                local opened=ch.obj:GetAttribute("Opened")==true or ch.obj:GetAttribute("LocalOpened")==true
                if not opened then
                    for _,lp in ipairs(nearLoot) do
                        if (lp-ch.pos).Magnitude<=5.5 then opened=true; break end
                    end
                end
                if opened then ctx.RevealOpenedChest(ch.obj) end
            end
        end
    end
    return true
end

local function findCrockPot()
    local st=folder(workspace,"Structures")
    if not st then return nil end
    local cp=st:FindFirstChild("Crock Pot")
    if cp then return cp end
    for _,x in ipairs(st:GetChildren()) do
        if string.find(string.lower(x.Name),"crock",1,true) then return x end
    end
    return nil
end
local function stepAutoCook(c,r)
    local pot=findCrockPot()
    if not pot then
        return stepGatherAndDeliver(c,r,rawMeatItems,{"Map","Campground","MainFire"},"AutoCook")
    end
    local items=folder(workspace,"Items")
    if not items then return false end
    -- 1. Pick up any finished Stew into Inventory (hotbar)
    local hotbarRF=remote("RequestHotbarItem")
    if hotbarRF then
        local stew=nearestItem(function(x) return string.lower(x.Name)=="stew" end,r)
        if stew then
            skipUntil[stew]=os.clock()+6
            safeInvoke(hotbarRF,stew)
            ctx.AutoInfo="AutoCook: picked up Stew to Inventory"
            return true
        end
    end
    -- 2. Feed Raw Meat into Crock Pot
    local crockRF=remote("RequestCrockpotItem")
    if not crockRF then ctx.AutoInfo="AutoCook: RequestCrockpotItem unavailable"; return false end
    local meat=nearestItem(function(x) return rawMeatItems[x.Name]==true end,r)
    if not meat then ctx.AutoInfo="AutoCook: waiting for Raw Meat / Stew"; return false end
    skipUntil[meat]=os.clock()+6
    local startDrag=remote("RequestStartDraggingItem")
    local stopDrag=remote("StopDraggingItem")
    local potPos=ctx.Position(pot)
    if startDrag then pcall(function() startDrag:FireServer(meat) end) end
    if potPos then
        pcall(function()
            local dest=CFrame.new(potPos+Vector3.new(0,2,0))
            if meat:IsA("Model") then meat:PivotTo(dest)
            elseif meat:IsA("BasePart") then meat.CFrame=dest end
        end)
    end
    task.wait(0.05)
    safeInvoke(crockRF,pot,meat)
    if stopDrag then pcall(function() stopDrag:FireServer(meat) end) end
    ctx.AutoInfo="AutoCook: added "..meat.Name.." to Crock Pot"
    return true
end

local lastHp,lastEscape=nil,0
local worker=task.spawn(function()
    while ctx.Alive do
        task.wait(0.25)
        if ctx.Alive and game.PlaceId==126509999114328 then
            local c,h,r=ctx.Character()
            if c and h and r then
                if cfg.AutoEscape then
                    local hp=h.Health
                    if lastHp and hp<lastHp-0.5 and (os.clock()-lastEscape)>=1.5 then
                        lastEscape=os.clock()
                        ctx.AutoInfo="AutoEscape: attacked! Returning to CampFire"
                        pcall(ctx.Camp)
                    end
                    lastHp=hp
                else
                    lastHp=h.Health
                end
                if cfg.AutoEat or cfg.AutoHeal or cfg.AutoFollow or cfg.AutoCampfire or cfg.AutoCraft or cfg.AutoGear or cfg.AutoCook or cfg.AutoLoot or cfg.AutoChest or cfg.AutoNearChest or cfg.AutoFish or cfg.AutoTame or cfg.AutoRecipe or cfg.AutoStronghold then
                    local ok,err=pcall(function()
                        if cfg.AutoNearChest then stepAutoNearChest(r) end
                        if cfg.AutoHeal and stepAutoHeal(h) then return end
                        if cfg.AutoEat and stepAutoEat(r) then return end
                        if cfg.AutoFollow and stepAutoFollow(c,r) then return end
                        if cfg.AutoHunt then return end
                        if cfg.AutoFish and stepAutoFish(r) then return end
                        if cfg.AutoTame and stepAutoTame(r) then return end
                        if cfg.AutoStronghold and stepAutoStronghold(c,r) then return end
                        if cfg.AutoGear and stepAutoGear(r) then return end
                        if cfg.AutoLoot and stepAutoLoot(c,r) then return end
                        if cfg.AutoChest and stepAutoChest() then return end
                        if cfg.AutoRecipe and stepAutoRecipe(c,r) then return end
                        if cfg.AutoCampfire then
                            stepGatherAndDeliver(c,r,fuelItems,{"Map","Campground","MainFire"},"AutoCampfire")
                        elseif cfg.AutoCraft then
                            stepGatherAndDeliver(c,r,craftItems,{"Map","Campground","CraftingBench"},"AutoCraft")
                        elseif cfg.AutoCook then
                            stepAutoCook(c,r)
                        end
                    end)
                    if not ok then ctx.AutoInfo="AUTO error: "..tostring(err) end
                end
            else
                lastHp=nil
            end
        end
    end
end)

function ctx.StopAuto()
    cfg.AutoEat=false; cfg.AutoHeal=false; cfg.AutoFollow=false; cfg.AutoCampfire=false; cfg.AutoCraft=false; cfg.AutoGear=false; cfg.AutoEscape=false; cfg.AutoCook=false; cfg.AutoLoot=false; cfg.AutoChest=false; cfg.AutoNearChest=false; cfg.AutoFish=false; cfg.AutoTame=false; cfg.AutoRecipe=false; cfg.AutoHunt=false; cfg.AutoStronghold=false
    huntTarget=nil; shTarget=nil
    if worker and coroutine.running()~=worker then pcall(task.cancel,worker) end
    worker=nil
end
end

end)()
MODULES["Kids"]=(function()
return function(ctx)
local names={
    dinokid="Dino Kid",krakenkid="Kraken Kid",squidkid="Squid Kid",koalakid="Koala Kid",
    lostchild="Lost Child 1",lostchild1="Lost Child 1",lostchild2="Lost Child 2",
    lostchild3="Lost Child 3",lostchild4="Lost Child 4",
}
local function label(x)
    if not x or not x.Name then return nil end
    local key=string.lower(x.Name):gsub("[%s_%-]","")
    if names[key] then return names[key] end
    if string.find(key,"lostchild",1,true) or string.find(key,"missingchild",1,true) or string.find(key,"kid",1,true) then
        if not string.find(key,"board",1,true) and not string.find(key,"poster",1,true) and not string.find(key,"sign",1,true) then
            return x.Name
        end
    end
    return nil
end
local function folder(root,name)
    return root and root:FindFirstChild(name)
end
local remembered={}
local function scan()
    local _,_,r=ctx.Character()
    local rows={}
    if not r then return rows end
    local missing=folder(folder(workspace,"Map"),"MissingKids")
    local characters=folder(workspace,"Characters")
    local seen={}
    local function kidPos(x)
        local p=ctx.Position(x)
        if p then return p end
        if x:IsA("Model") then
            local ok,cf=pcall(function() return x:GetPivot() end)
            if ok and typeof(cf)=="CFrame" and cf.Position.Magnitude>1 then
                return cf.Position
            end
        end
    end
    local function add(x,name,source)
        if seen[x] then return end
        local p=kidPos(x)
        if not p then return end
        seen[x]=true
        remembered[name]={item=x,name=name,pos=p,source=source}
        table.insert(rows,{item=x,name=name,pos=p,distance=(p-r.Position).Magnitude,source=source})
    end
    local function visit(x,inherited)
        local name=label(x) or inherited
        if kidPos(x) then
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
    local seenNames={}
    for _,row in ipairs(rows) do seenNames[row.name]=true end
    for name,cached in pairs(remembered) do
        if not seenNames[name] and cached.pos then
            table.insert(rows,{item=cached.item,name=name,pos=cached.pos,distance=(cached.pos-r.Position).Magnitude,source="Cached"})
        end
    end
    table.sort(rows,function(a,b) return a.distance<b.distance end)
    return rows
end
function ctx.KidCandidates() return scan() end
function ctx.TeleportKid(target)
    for _,row in ipairs(scan()) do
        if row.item==target then
            if target and target:IsDescendantOf(workspace) and ctx.Position(target) then
                return ctx.Teleport(target)
            elseif row.pos then
                if workspace.StreamingEnabled then
                    pcall(function() ctx.Player:RequestStreamAroundAsync(row.pos,2) end)
                end
                if target and target:IsDescendantOf(workspace) and ctx.Position(target) then return ctx.Teleport(target) end
                if ctx.TeleportPos then return ctx.TeleportPos(row.pos+Vector3.new(0,5,0),row.name) end
            end
        end
    end
    ctx.Say("Kid candidate unavailable; scan again")
    return false
end
function ctx.ScanKidsMap()
    local _,_,r=ctx.Character()
    if not r then ctx.Say("Character unavailable"); return end
    if not workspace.StreamingEnabled then
        ctx.Say("Streaming disabled; refreshed Kids list")
        if ctx.Refresh then ctx.Refresh() end
        return
    end
    ctx.Say("Scanning map chunks (up to 1350 studs)...")
    task.spawn(function()
        local center=r.Position
        local mf=workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Campground") and workspace.Map.Campground:FindFirstChild("MainFire")
        local mp=mf and ctx.Position(mf)
        if mp then center=mp end
        local radii={350,700,1050,1350}
        for _,rad in ipairs(radii) do
            for stepIdx=0,11 do
                if not ctx.Alive then return end
                local ang=(stepIdx/12)*math.pi*2
                local pt=center+Vector3.new(rad*math.cos(ang),10,rad*math.sin(ang))
                pcall(function() ctx.Player:RequestStreamAroundAsync(pt,0.5) end)
                scan()
                task.wait(0.04)
            end
        end
        if ctx.Alive then
            ctx.Say("Map scan complete; Kids list refreshed")
            if ctx.Refresh then ctx.Refresh() end
        end
    end)
end
end

end)()
MODULES["Interface"]=(function()
return function(ctx)
local UIS=game:GetService("UserInputService")
local gui=ctx.Gui
local activeTab="items"
local candidates,teleport,chest=ctx.Candidates,ctx.Teleport,ctx.IsChest
local camp,nextChest,toggleSpeed=ctx.Camp,ctx.NextChest,ctx.ToggleSpeed

local C={
    bg=Color3.fromRGB(20,25,36),
    header=Color3.fromRGB(28,35,50),
    card=Color3.fromRGB(32,40,56),
    input=Color3.fromRGB(26,32,46),
    text=Color3.fromRGB(240,244,250),
    muted=Color3.fromRGB(160,174,196),
    accent=Color3.fromRGB(37,99,235),
    green=Color3.fromRGB(34,197,94),
    red=Color3.fromRGB(220,38,38),
    amber=Color3.fromRGB(245,158,11),
}

local function make(class,parent,props)
    local x=Instance.new(class)
    if x:IsA("GuiObject") then x.BorderSizePixel=0 end
    for k,v in pairs(props) do x[k]=v end
    x.Parent=parent
    return x
end
local function corner(obj,r)
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 6); c.Parent=obj; return c
end
local function button(parent,text,x,y,w,h,bg,fn)
    local b=make("TextButton",parent,{
        Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h or 28),
        BackgroundColor3=bg or C.card,TextColor3=C.text,Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=true
    })
    corner(b,6)
    if fn then b.Activated:Connect(fn) end
    return b
end

local panel=make("Frame",gui,{
    Size=UDim2.fromOffset(386,506),Position=UDim2.new(0,14,0.5,-253),BackgroundColor3=C.bg
})
corner(panel,10)

local titleBar=make("Frame",panel,{
    Size=UDim2.new(1,0,0,34),BackgroundColor3=C.header
})
corner(titleBar,10)
make("TextLabel",titleBar,{
    Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-76,1,0),BackgroundTransparency=1,
    TextColor3=Color3.fromRGB(250,204,21),TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBold,TextSize=13,Text="META EPIPHANY  •  99 Nights v"..tostring(ctx.Version or "dev")
})
button(titleBar,"H",326,5,24,24,C.card,function() ctx.ToggleUI() end)
button(titleBar,"X",354,5,24,24,C.red,function() ctx.Stop() end)

-- Draggable title bar
local dragging,dragStart,startPos
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true; dragStart=input.Position; startPos=panel.Position
    end
end)
ctx.Connect(UIS.InputChanged,function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local d=input.Position-dragStart
        panel.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)
ctx.Connect(UIS.InputEnded,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
end)

-- Quick action bar
button(panel,"B Camp",10,42,87,28,C.card,camp)
button(panel,"C Chest",103,42,87,28,C.card,nextChest)
button(panel,"R Speed",196,42,87,28,C.card,toggleSpeed)
local noclipBtn
noclipBtn=button(panel,"N Noclip",289,42,87,28,C.card,function()
    if ctx.ToggleNoclip then ctx.ToggleNoclip() end
end)
ctx.UpdateNoclipUI=function()
    if noclipBtn and noclipBtn.Parent then
        noclipBtn.BackgroundColor3=ctx.Noclip and C.green or C.card
        noclipBtn.Text=ctx.Noclip and "Noclip: ON" or "N Noclip"
    end
end

-- Speed input + Priority filter
local speedBox=make("TextBox",panel,{
    Position=UDim2.fromOffset(10,76),Size=UDim2.fromOffset(180,28),
    BackgroundColor3=C.input,TextColor3=C.text,PlaceholderColor3=C.muted,
    PlaceholderText="Speed (e.g. 32)",Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12
})
corner(speedBox,6)
speedBox.FocusLost:Connect(function() if ctx.SaveProfile then ctx.SaveProfile() end end)
ctx.SpeedText=function() return speedBox.Text end

local priorityBtn
priorityBtn=button(panel,"Priority: ON",196,76,90,28,C.green,function()
    ctx.ImportantOnly=not ctx.ImportantOnly
    priorityBtn.Text=ctx.ImportantOnly and "Priority: ON" or "Priority: OFF"
    priorityBtn.BackgroundColor3=ctx.ImportantOnly and C.green or C.card
    if ctx.SaveProfile then ctx.SaveProfile() end
    ctx.Refresh()
end)
button(panel,"Reset Chests",292,76,84,28,C.card,function()
    table.clear(ctx.Confirmed); ctx.Refresh(); ctx.Say("Visited chests reset")
end)

-- 8 Tabs
local tabButtons={}
local tabDefs={
    {id="items",label="Items"},
    {id="chests",label="Chests"},
    {id="kids",label="Kids"},
    {id="map",label="Map"},
    {id="players",label="Plrs"},
    {id="farm",label="Farm"},
    {id="saves",label="Saves"},
    {id="quest",label="Quest"},
}
for i,t in ipairs(tabDefs) do
    local x=10+(i-1)*46
    tabButtons[t.id]=button(panel,t.label,x,110,43,28,C.card,function()
        activeTab=t.id; ctx.Refresh()
    end)
end

-- Content area
local list=make("ScrollingFrame",panel,{
    Position=UDim2.fromOffset(10,146),Size=UDim2.fromOffset(366,294),
    BackgroundColor3=C.input,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=5
})
corner(list,8)

local farmPanel=make("ScrollingFrame",panel,{
    Position=UDim2.fromOffset(10,146),Size=UDim2.fromOffset(366,294),
    BackgroundColor3=C.input,CanvasSize=UDim2.fromOffset(0,420),ScrollBarThickness=5,Visible=false
})
corner(farmPanel,8)

local savesPanel=make("Frame",panel,{
    Position=UDim2.fromOffset(10,146),Size=UDim2.fromOffset(366,294),
    BackgroundColor3=C.input,Visible=false
})
corner(savesPanel,8)

local saveNameBox=make("TextBox",savesPanel,{
    Position=UDim2.fromOffset(8,8),Size=UDim2.fromOffset(266,30),
    BackgroundColor3=C.card,TextColor3=C.text,PlaceholderColor3=C.muted,
    PlaceholderText="Note (vd: Co Good Axe)...",Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12
})
corner(saveNameBox,6)

local savesList=make("ScrollingFrame",savesPanel,{
    Position=UDim2.fromOffset(8,46),Size=UDim2.fromOffset(350,240),
    BackgroundTransparency=1,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=5
})

button(savesPanel,"SAVE",280,8,78,30,C.green,function()
    local _,_,r=ctx.Character()
    if not r then ctx.Say("Character unavailable"); return end
    local label=saveNameBox.Text
    if label=="" then label="Pin #"..tostring(#ctx.SavedLocations+1) end
    table.insert(ctx.SavedLocations,{label=label,pos=r.Position})
    saveNameBox.Text=""
    if ctx.SaveProfile then ctx.SaveProfile() end
    ctx.Say("Saved: "..label)
    ctx.Refresh()
end)

-- Quest checklist panel (left list + right detail)
local QUESTS={
    {name="Vegetarian",desc="Survive 99 Days without eating any Meat."},
    {name="Self-Preservation",desc="Survive 99 Days without rescuing any of the Missing Children."},
    {name="Mastery",desc="Unlock all fire tiers, rescue all 4 of the missing kids, unlock all crafting tiers and finish all the Pelt Trader's requests before reaching 99 days."},
    {name="Dueling",desc="Defeat all waves of enemies in the Fight Pit."},
    {name="Blessing II",desc="Activate all blessings in the world. This can be done in the caves."},
    {name="Homemaking",desc="Place over 50 pieces of furniture at your base in one game."},
    {name="Botany",desc="Revive the tree in the fairy biome. Its roots are thirsty."},
    {name="Pathfinding",desc="Enter the Hedge Maze and escape it alive."},
    {name="Hunting",desc="Complete all of the Pelt Trader's quests."},
    {name="Taming",desc="Use a Taming Flute to tame an animal."},
    {name="Gardening",desc="Buy a box of Seeds from the Fairy."},
    {name="Free Throwing",desc="Shoot a basketball through a basketball hoop."},
    {name="Beastmaster",desc="Defeat the Frog King."},
}
local selectedQuestKey="badge:1"
local questPanel=make("Frame",panel,{
    Position=UDim2.fromOffset(10,146),Size=UDim2.fromOffset(366,294),
    BackgroundColor3=C.input,Visible=false
})
corner(questPanel,8)

local function cleanQuestText(s)
    if type(s)~="string" then return "" end
    s=s:gsub("<[^>]+>",""):gsub("%s+"," "):gsub("^%s+",""):gsub("%s+$","")
    return s
end
local function isDailyQuestSentence(s)
    if #s<12 then return false end
    local l=string.lower(s)
    if string.find(l,"resets in",1,true) or string.find(l,"update in",1,true)
        or string.find(l,"view quest",1,true) or string.find(l,"daily quest",1,true)
        or l=="incomplete" or l=="complete" or l=="completed" or l=="claimed" then return false end
    if string.match(l,"^%d+%s*hours?") or string.match(l,"^%d+%s*minutes?") or string.match(l,"^[%d/%sx]+$") then return false end
    return string.find(s," ",1,true)~=nil
end
local function scanDailyQuests(silent)
    local found={}
    local boards=workspace:FindFirstChild("Boards")
    local dq=boards and boards:FindFirstChild("DailyQuest")
    local mb=dq and dq:FindFirstChild("MainBoard")
    local func=mb and mb:FindFirstChild("Functional")
    if func then
        for i=1,3 do
            local slot=func:FindFirstChild("Slot"..i)
            local tumbler=slot and slot:FindFirstChild("Tumbler")
            local sg=tumbler and tumbler:FindFirstChild("SurfaceGui")
            local cont=sg and sg:FindFirstChild("Container")
            local qLbl=cont and cont:FindFirstChild("Quest")
            if qLbl and qLbl:IsA("TextLabel") then
                local txt=cleanQuestText(qLbl.Text)
                if txt~="" then
                    local isDone=false
                    for _,d in ipairs(slot:GetDescendants()) do
                        if d:IsA("TextLabel") and string.lower(cleanQuestText(d.Text))=="completed" then
                            isDone=true; break
                        end
                    end
                    table.insert(found,{text=txt,done=isDone})
                end
            end
        end
    end
    if #found>0 then
        local oldDone={}
        if ctx.DailyQuests then
            for _,q in ipairs(ctx.DailyQuests) do if q.done then oldDone[q.text]=true end end
        end
        for _,q in ipairs(found) do if oldDone[q.text] then q.done=true end end
        ctx.DailyQuests=found
        selectedQuestKey="daily:1"
        if ctx.SaveProfile then ctx.SaveProfile() end
        if not silent then ctx.Say("Scanned "..#found.." Daily Quests (saved to profile)") end
        ctx.Refresh()
        return true
    else
        if not silent then ctx.Say("DailyQuest board not found (only available in Lobby)") end
        return false
    end
end
task.delay(2.5,function()
    if ctx.Alive and game.PlaceId==79546208627805 then scanDailyQuests(true) end
end)

button(questPanel,"Scan Daily",6,6,92,26,C.accent,function()
    scanDailyQuests(false)
end)
local dailyStatusLbl=make("TextLabel",questPanel,{
    Position=UDim2.fromOffset(104,6),Size=UDim2.fromOffset(256,26),BackgroundTransparency=1,
    TextColor3=C.muted,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamBold,TextSize=11,
    Text="Daily: 0 (Scan in Lobby)"
})
local questList=make("ScrollingFrame",questPanel,{
    Position=UDim2.fromOffset(6,38),Size=UDim2.fromOffset(176,250),
    BackgroundTransparency=1,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=4
})
local questDetail=make("Frame",questPanel,{
    Position=UDim2.fromOffset(188,38),Size=UDim2.fromOffset(172,250),
    BackgroundColor3=C.card
})
corner(questDetail,8)
local questTitleLbl=make("TextLabel",questDetail,{
    Position=UDim2.fromOffset(10,10),Size=UDim2.fromOffset(152,24),BackgroundTransparency=1,
    TextColor3=Color3.fromRGB(250,204,21),TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBold,TextSize=14,Text=""
})
local questStateLbl=make("TextLabel",questDetail,{
    Position=UDim2.fromOffset(10,36),Size=UDim2.fromOffset(152,20),BackgroundTransparency=1,
    TextColor3=C.amber,TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBold,TextSize=11,Text=""
})
local questDescLbl=make("TextLabel",questDetail,{
    Position=UDim2.fromOffset(10,64),Size=UDim2.fromOffset(152,150),BackgroundTransparency=1,
    TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
    TextWrapped=true,Font=Enum.Font.Gotham,TextSize=12,Text=""
})
local questProgLbl=make("TextLabel",questDetail,{
    Position=UDim2.fromOffset(10,222),Size=UDim2.fromOffset(152,22),BackgroundTransparency=1,
    TextColor3=C.muted,TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.GothamBold,TextSize=11,Text=""
})

-- Farm controls
local farmButtons={}
local groupButtons={}
for i,name in ipairs({"FastChop","ChopAura","KillAura","AutoCollect","AutoPlant","BringItems"}) do
    farmButtons[name]=button(farmPanel,name..": OFF",8,8+(i-1)*32,344,28,C.card,function()
        ctx.Farm[name]=not ctx.Farm[name]
        if ctx.SaveProfile then ctx.SaveProfile() end
        ctx.Refresh()
    end)
end
local farmRadius=make("TextBox",farmPanel,{
    Position=UDim2.fromOffset(8,202),Size=UDim2.fromOffset(168,28),
    BackgroundColor3=C.card,TextColor3=C.text,PlaceholderColor3=C.muted,
    PlaceholderText="Radius (5-5000)",Text="100",ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12
})
corner(farmRadius,6)
farmRadius.FocusLost:Connect(function() if ctx.SaveProfile then ctx.SaveProfile() end end)
local farmCapacity=make("TextBox",farmPanel,{
    Position=UDim2.fromOffset(184,202),Size=UDim2.fromOffset(168,28),
    BackgroundColor3=C.card,TextColor3=C.text,PlaceholderColor3=C.muted,
    PlaceholderText="Bag cap (optional)",Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12
})
corner(farmCapacity,6)
farmCapacity.FocusLost:Connect(function() if ctx.SaveProfile then ctx.SaveProfile() end end)
ctx.FarmRadiusText=function() return farmRadius.Text end
ctx.FarmCapacityText=function() return farmCapacity.Text end
function ctx.ApplyProfileInputs(data)
    if type(data.SpeedText)=="string" then speedBox.Text=data.SpeedText end
    if type(data.RadiusText)=="string" and data.RadiusText~="" then farmRadius.Text=data.RadiusText end
    if type(data.CapacityText)=="string" then farmCapacity.Text=data.CapacityText end
    priorityBtn.Text=ctx.ImportantOnly and "Priority: ON" or "Priority: OFF"
    priorityBtn.BackgroundColor3=ctx.ImportantOnly and C.green or C.card
end

for i,name in ipairs({"Wood","RawMeat","CookedMeat","Scrap","Fuel","Sapling","Pelt","Rare","Flower","Cultist","Blueprint"}) do
    local x=8+((i-1)%2)*176
    local y=238+math.floor((i-1)/2)*32
    groupButtons[name]=button(farmPanel,name,x,y,168,28,C.card,function()
        ctx.Farm.Filter[name]=not ctx.Farm.Filter[name]
        if ctx.SaveProfile then ctx.SaveProfile() end
        ctx.Refresh()
    end)
end

local farmInfo=make("TextLabel",farmPanel,{
    Position=UDim2.fromOffset(8,434),Size=UDim2.fromOffset(344,36),
    BackgroundColor3=C.card,TextColor3=C.text,TextWrapped=true,Font=Enum.Font.Gotham,TextSize=11,Text="FARM READY"
})
corner(farmInfo,6)
local treeInfo=make("TextLabel",farmPanel,{
    Position=UDim2.fromOffset(8,476),Size=UDim2.fromOffset(344,44),
    BackgroundColor3=C.card,TextColor3=C.muted,TextWrapped=true,Font=Enum.Font.Gotham,TextSize=11,Text="TREE READY"
})
corner(treeInfo,6)

local autoButtons={}
local autoDefs={
    {key="AutoEat",label="AutoEat (<=20%)"},
    {key="AutoHeal",label="AutoHeal (<=50% HP)"},
    {key="AutoFollow",label="AutoFollow (tunglamgaubeu)"},
    {key="AutoEscape",label="AutoEscape (On Hit)"},
    {key="AutoStronghold",label="AutoStronghold (Diamond)"},
    {key="AutoHunt",label="AutoHunt (Bear/Alpha Wolf)"},
    {key="AutoChest",label="AutoChest (Open All)"},
    {key="AutoNearChest",label="AutoOpen Nearby Chest (<=20s)"},
    {key="AutoFish",label="AutoFish (Instant)"},
    {key="AutoTame",label="AutoTame (Nearby <=60s)"},
    {key="AutoLoot",label="AutoLoot (Gem/Dia/Coin/Heal)"},
    {key="AutoCampfire",label="AutoCampfire (Coal/Fuel/Oil)"},
    {key="AutoCraft",label="AutoCraft (Wood/Scrap)"},
    {key="AutoCook",label="AutoCook (CrockPot Stew)"},
    {key="AutoGear",label="AutoGear (Bag/Axe)"},
    {key="AutoRecipe",label="AutoRecipe (Hunt & Loot)"},
}
for i,def in ipairs(autoDefs) do
    autoButtons[def.key]=button(farmPanel,def.label..": OFF",8,528+(i-1)*32,344,28,C.card,function()
        if not ctx.Auto then return end
        ctx.Auto[def.key]=not ctx.Auto[def.key]
        if (def.key=="AutoCampfire" or def.key=="AutoCraft" or def.key=="AutoCook" or def.key=="AutoRecipe" or def.key=="AutoHunt" or def.key=="AutoStronghold" or def.key=="AutoFollow" or def.key=="AutoFish" or def.key=="AutoTame") and ctx.Auto[def.key] then
            for _,other in ipairs({"AutoCampfire","AutoCraft","AutoCook","AutoRecipe","AutoHunt","AutoStronghold","AutoFollow","AutoFish","AutoTame"}) do
                if other~=def.key then ctx.Auto[other]=false end
            end
        end
        if ctx.SaveProfile then ctx.SaveProfile() end
        ctx.Refresh()
    end)
end
local recipeSelectBtn
recipeSelectBtn=button(farmPanel,"Recipe: "..tostring(ctx.SelectedRecipe or "Thorn Body"),8,1044,344,28,C.accent,function()
    local listR=ctx.RecipeNames or {"Thorn Body"}
    local idx=1
    for i,n in ipairs(listR) do if n==ctx.SelectedRecipe then idx=i; break end end
    ctx.SelectedRecipe=listR[(idx%#listR)+1]
    recipeSelectBtn.Text="Recipe: "..ctx.SelectedRecipe
    ctx.Say("Selected recipe: "..ctx.SelectedRecipe)
end)
local autoInfo=make("TextLabel",farmPanel,{
    Position=UDim2.fromOffset(8,1078),Size=UDim2.fromOffset(344,36),
    BackgroundColor3=C.card,TextColor3=C.amber,TextWrapped=true,Font=Enum.Font.Gotham,TextSize=11,Text="AUTO READY"
})
corner(autoInfo,6)
farmPanel.CanvasSize=UDim2.fromOffset(0,1122)

-- Status footer
local status=make("TextLabel",panel,{
    Position=UDim2.fromOffset(10,446),Size=UDim2.fromOffset(366,52),
    BackgroundColor3=C.header,TextColor3=C.text,TextWrapped=true,Font=Enum.Font.Gotham,TextSize=12,
    Text="Ready: B camp | C chest | T open | R speed | H hide"
})
corner(status,8)
local function say(s) status.Text=s end
ctx.Say=say

local function refresh(background)
    for id,b in pairs(tabButtons) do
        b.BackgroundColor3=(activeTab==id) and C.accent or C.card
    end
    list.Visible=(activeTab=="items" or activeTab=="chests" or activeTab=="kids" or activeTab=="map" or activeTab=="players")
    farmPanel.Visible=(activeTab=="farm")
    savesPanel.Visible=(activeTab=="saves")
    questPanel.Visible=(activeTab=="quest")

    for name,b in pairs(farmButtons) do
        local on=ctx.Farm[name]==true
        b.Text=name..": "..(on and "ON" or "OFF")
        b.BackgroundColor3=on and C.green or C.card
    end
    for name,b in pairs(groupButtons) do
        local on=ctx.Farm.Filter[name]==true
        b.Text=name..": "..(on and "ON" or "OFF")
        b.BackgroundColor3=on and C.green or C.card
    end
    farmInfo.Text=ctx.FarmInfo
    treeInfo.Text=ctx.TreeDebug
    if ctx.Auto then
        for _,def in ipairs(autoDefs) do
            local b=autoButtons[def.key]
            local on=ctx.Auto[def.key]==true
            if b then
                b.Text=def.label..": "..(on and "ON" or "OFF")
                b.BackgroundColor3=on and C.green or C.card
            end
        end
        autoInfo.Text=ctx.AutoInfo or "AUTO READY"
    end

    if activeTab=="farm" then return end
    if background and (activeTab=="map" or activeTab=="chests" or activeTab=="items" or activeTab=="quest") then
        return
    end

    if activeTab=="quest" then
        for _,x in ipairs(questList:GetChildren()) do x:Destroy() end
        local daily=ctx.DailyQuests or {}
        dailyStatusLbl.Text=#daily>0 and ("Daily: "..#daily.." saved (from Lobby)") or "Daily: 0 (Scan in Lobby)"
        dailyStatusLbl.TextColor3=#daily>0 and Color3.fromRGB(250,204,21) or C.muted
        local rowIdx=0
        local selTitle,selDesc,selDone="","",false
        for i,dq in ipairs(daily) do
            local key="daily:"..i
            local y=rowIdx*32
            rowIdx=rowIdx+1
            button(questList,dq.done and "✓" or "",0,y,26,28,dq.done and C.green or C.card,function()
                dq.done=not dq.done
                if ctx.SaveProfile then ctx.SaveProfile() end
                ctx.Refresh()
            end)
            local rowBg=(selectedQuestKey==key) and C.accent or Color3.fromRGB(52,44,24)
            button(questList,"★ Daily #"..i,30,y,140,28,rowBg,function()
                selectedQuestKey=key
                ctx.Refresh()
            end)
            if selectedQuestKey==key then
                selTitle="★ Daily Quest #"..i; selDesc=dq.text; selDone=dq.done==true
            end
        end
        local doneCount=0
        for i,q in ipairs(QUESTS) do
            local key="badge:"..i
            local done=ctx.CompletedQuests and ctx.CompletedQuests[q.name]==true
            if done then doneCount=doneCount+1 end
            local y=rowIdx*32
            rowIdx=rowIdx+1
            button(questList,done and "✓" or "",0,y,26,28,done and C.green or C.card,function()
                if not ctx.CompletedQuests then ctx.CompletedQuests={} end
                ctx.CompletedQuests[q.name]=not (ctx.CompletedQuests[q.name]==true)
                if ctx.SaveProfile then ctx.SaveProfile() end
                ctx.Refresh()
            end)
            local rowBg=(selectedQuestKey==key) and C.accent or C.card
            button(questList,q.name,30,y,140,28,rowBg,function()
                selectedQuestKey=key
                ctx.Refresh()
            end)
            if selectedQuestKey==key then
                selTitle=q.name; selDesc=q.desc; selDone=done
            end
        end
        questList.CanvasSize=UDim2.fromOffset(0,rowIdx*32)
        if selTitle=="" then
            if #daily>0 then
                selTitle="★ Daily Quest #1"; selDesc=daily[1].text; selDone=daily[1].done==true
            else
                local cur=QUESTS[1]
                selTitle=cur.name; selDesc=cur.desc; selDone=ctx.CompletedQuests and ctx.CompletedQuests[cur.name]==true
            end
        end
        questTitleLbl.Text=selTitle
        questStateLbl.Text=selDone and "STATUS: DONE ✓" or "STATUS: NOT DONE"
        questStateLbl.TextColor3=selDone and C.green or C.amber
        questDescLbl.Text=selDesc
        questProgLbl.Text=string.format("Daily: %d | Badges: %d/%d",#daily,doneCount,#QUESTS)
        return
    end

    if activeTab=="saves" then
        for _,x in ipairs(savesList:GetChildren()) do x:Destroy() end
        local _,_,r=ctx.Character()
        for i,entry in ipairs(ctx.SavedLocations) do
            local distStr=r and string.format(" | %.0f studs",(entry.pos-r.Position).Magnitude) or ""
            local row=make("Frame",savesList,{
                Position=UDim2.fromOffset(0,(i-1)*34),Size=UDim2.fromOffset(344,30),BackgroundColor3=C.card
            })
            corner(row,6)
            make("TextLabel",row,{
                Position=UDim2.fromOffset(8,0),Size=UDim2.fromOffset(236,30),BackgroundTransparency=1,
                TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamBold,TextSize=12,
                TextTruncate=Enum.TextTruncate.AtEnd,Text=entry.label..distStr
            })
            button(row,"TP",248,3,56,24,C.accent,function()
                if ctx.TeleportPos then ctx.TeleportPos(entry.pos,entry.label) end
            end)
            button(row,"X",308,3,30,24,C.red,function()
                table.remove(ctx.SavedLocations,i)
                if ctx.SaveProfile then ctx.SaveProfile() end
                ctx.Refresh()
            end)
        end
        savesList.CanvasSize=UDim2.fromOffset(0,#ctx.SavedLocations*34)
        return
    end

    for _,x in ipairs(list:GetChildren()) do x:Destroy() end
    local yOffset=6
    if activeTab=="kids" then
        button(list,"Scan Map (Find Missing Kids)",6,yOffset,348,30,C.accent,function()
            if ctx.ScanKidsMap then ctx.ScanKidsMap() end
        end)
        yOffset=yOffset+36
    end

    if activeTab=="chests" then
        button(list,"Scan Chests",6,6,348,30,C.accent,function()
            ctx._chestRows=candidates(true)
            ctx.Say("Scanned "..tostring(#ctx._chestRows).." chests")
            ctx.Refresh()
        end)
        local rows=ctx._chestRows
        if not rows then
            make("TextLabel",list,{
                Text="Click 'Scan Chests' above to scan.",TextWrapped=true,
                Position=UDim2.fromOffset(8,44),Size=UDim2.fromOffset(344,40),BackgroundTransparency=1,
                TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12
            })
            list.CanvasSize=UDim2.fromOffset(0,90)
            return
        end
        if #rows==0 then
            make("TextLabel",list,{
                Text="No chests in list. Click 'Scan Chests' to rescan.",TextWrapped=true,
                Position=UDim2.fromOffset(8,44),Size=UDim2.fromOffset(344,40),BackgroundTransparency=1,
                TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12
            })
            list.CanvasSize=UDim2.fromOffset(0,90)
            return
        end
        if not ctx._chestOpen then
            ctx._chestOpen={DIAMOND=true,RUBY=true,GOLD=true}
        end
        local catOrder={"DIAMOND","RUBY","GOLD","JUNGLE","ALIEN","EXCLUS","BIOME","LEGEND","IRON","GOOD","COMMON"}
        local catColor={
            DIAMOND=Color3.fromRGB(29,78,216),RUBY=Color3.fromRGB(185,28,28),GOLD=Color3.fromRGB(161,98,7),
            JUNGLE=Color3.fromRGB(21,128,61),ALIEN=Color3.fromRGB(15,118,110),EXCLUS=Color3.fromRGB(126,34,206),
            BIOME=Color3.fromRGB(88,28,135),LEGEND=Color3.fromRGB(109,40,217),
            IRON=Color3.fromRGB(71,85,105),GOOD=Color3.fromRGB(51,65,85),COMMON=Color3.fromRGB(38,48,66),
        }
        local grouped={}
        for idx,row in ipairs(rows) do
            local tag=row.tag or "COMMON"
            if not grouped[tag] then grouped[tag]={} end
            table.insert(grouped[tag],{row=row,idx=idx})
        end
        local y=42
        for _,tag in ipairs(catOrder) do
            local itemsInCat=grouped[tag]
            if itemsInCat and #itemsInCat>0 then
                local open=ctx._chestOpen[tag]==true
                local hdr=string.format("%s  %s (%d)",open and "▼" or "▶",tag,#itemsInCat)
                button(list,hdr,6,y,348,28,catColor[tag] or C.card,function()
                    ctx._chestOpen[tag]=not (ctx._chestOpen[tag]==true)
                    ctx.Refresh()
                end)
                y=y+32
                if open then
                    for _,entry in ipairs(itemsInCat) do
                        local row=entry.row
                        local x=row.item
                        local label=string.format("   %s  •  %.0f studs",x.Name,row.distance)
                        button(list,label,14,y,340,26,C.card,function()
                            if teleport(x) then
                                ctx.Selected=x
                                ctx.Confirmed[x]=true
                                for k,rItem in ipairs(ctx._chestRows) do
                                    if rItem.item==x then table.remove(ctx._chestRows,k); break end
                                end
                                ctx.Refresh()
                            end
                        end)
                        y=y+30
                    end
                end
            end
        end
        list.CanvasSize=UDim2.fromOffset(0,y+6)
        return
    end

    if activeTab=="map" then
        button(list,"Scan Map",6,6,170,30,C.accent,function()
            ctx._mapRows=ctx.LandmarkCandidates and ctx.LandmarkCandidates() or {}
            ctx.Say("Scanned "..tostring(#ctx._mapRows).." main landmarks")
            ctx.Refresh()
        end)
        local revOn=ctx.RevealingMap==true
        button(list,revOn and "Stop Reveal" or "Reveal Map",184,6,170,30,revOn and C.red or C.green,function()
            if ctx.RevealMap then ctx.RevealMap() end
        end)
        local rows=ctx._mapRows
        if not rows then
            make("TextLabel",list,{
                Text="Click 'Scan Map' above to scan main landmarks & rifts.",TextWrapped=true,
                Position=UDim2.fromOffset(8,44),Size=UDim2.fromOffset(344,40),BackgroundTransparency=1,
                TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12
            })
            list.CanvasSize=UDim2.fromOffset(0,90)
            return
        end
        if #rows==0 then
            make("TextLabel",list,{
                Text="No main landmarks found yet. Explore map or click 'Scan Map' again.",TextWrapped=true,
                Position=UDim2.fromOffset(8,44),Size=UDim2.fromOffset(344,40),BackgroundTransparency=1,
                TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12
            })
            list.CanvasSize=UDim2.fromOffset(0,90)
            return
        end
        if not ctx._mapOpen then ctx._mapOpen={RIFT=true,MAIN=true} end
        local mapOrder={"RIFT","MAIN"}
        local mapLabel={RIFT="RIFTS (HARD MODE)",MAIN="MAIN LANDMARKS"}
        local mapColor={
            RIFT=Color3.fromRGB(185,28,28),MAIN=Color3.fromRGB(29,78,216),
        }
        local grouped={}
        for _,row in ipairs(rows) do
            local cat=row.cat or (string.find(string.lower(row.name or ""),"rift",1,true) and "RIFT" or "MAIN")
            if not grouped[cat] then grouped[cat]={} end
            table.insert(grouped[cat],row)
        end
        local y=42
        for _,cat in ipairs(mapOrder) do
            local listInCat=grouped[cat]
            if listInCat and #listInCat>0 then
                local open=ctx._mapOpen[cat]==true
                local hdr=string.format("%s  %s (%d)",open and "▼" or "▶",mapLabel[cat] or cat,#listInCat)
                button(list,hdr,6,y,348,28,mapColor[cat] or C.card,function()
                    ctx._mapOpen[cat]=not (ctx._mapOpen[cat]==true)
                    ctx.Refresh()
                end)
                y=y+32
                if open then
                    for _,row in ipairs(listInCat) do
                        local label=string.format("   %s  •  %.0f studs  •  TP",row.name,row.distance)
                        button(list,label,14,y,340,26,C.card,function()
                            task.spawn(function()
                                if ctx.TeleportLandmark then ctx.TeleportLandmark(row) end
                            end)
                        end)
                        y=y+30
                    end
                end
            end
        end
        list.CanvasSize=UDim2.fromOffset(0,y+6)
        return
    end

    if activeTab=="items" then
        button(list,"Scan Items",6,6,348,30,C.accent,function()
            ctx._itemRows=candidates(false)
            ctx.Say("Scanned "..tostring(#ctx._itemRows).." items")
            ctx.Refresh()
        end)
        local rows=ctx._itemRows
        if not rows then
            make("TextLabel",list,{
                Text="Click 'Scan Items' above to scan.",TextWrapped=true,
                Position=UDim2.fromOffset(8,44),Size=UDim2.fromOffset(344,40),BackgroundTransparency=1,
                TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12
            })
            list.CanvasSize=UDim2.fromOffset(0,90)
            return
        end
        if #rows==0 then
            make("TextLabel",list,{
                Text="No items in list. Click 'Scan Items' to rescan.",TextWrapped=true,
                Position=UDim2.fromOffset(8,44),Size=UDim2.fromOffset(344,40),BackgroundTransparency=1,
                TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12
            })
            list.CanvasSize=UDim2.fromOffset(0,90)
            return
        end
        local y=42
        for _,row in ipairs(rows) do
            local x=row.item
            local label=string.format("%s  •  %.0f studs",x.Name,row.distance)
            button(list,label,6,y,348,28,C.card,function()
                if teleport(x) then
                    for k,rItem in ipairs(ctx._itemRows) do
                        if rItem.item==x then table.remove(ctx._itemRows,k); break end
                    end
                    ctx.Refresh()
                end
            end)
            y=y+32
        end
        list.CanvasSize=UDim2.fromOffset(0,y+6)
        return
    end

    local rows=activeTab=="kids" and ctx.KidCandidates()
        or (activeTab=="players" and (ctx.PlayerCandidates and ctx.PlayerCandidates() or {}))
        or {}
    if #rows==0 then
        make("TextLabel",list,{
            Text=activeTab=="players" and "No other players in server." or "No loaded entries yet. Click Scan Map or explore, then recheck.",TextWrapped=true,
            Position=UDim2.fromOffset(8,yOffset),Size=UDim2.fromOffset(344,48),BackgroundTransparency=1,
            TextColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12
        })
        list.CanvasSize=UDim2.fromOffset(0,yOffset+54)
        return
    end
    for i,row in ipairs(rows) do
        local x=row.item
        local label=activeTab=="kids" and string.format("%s  •  %.0f studs  •  TP",row.name,row.distance)
            or string.format("%s%s  •  %.0f studs  •  TP",row.dead and "[DEAD] " or "",row.name,row.distance)
        local rowBg=(activeTab=="players" and row.dead) and C.red or C.card
        button(list,label,6,yOffset+(i-1)*34,348,30,rowBg,function()
            if activeTab=="kids" then
                ctx.TeleportKid(x)
            elseif activeTab=="players" then
                if ctx.TeleportPlayer then ctx.TeleportPlayer(row) end
            end
        end)
    end
    list.CanvasSize=UDim2.fromOffset(0,yOffset+6+#rows*34)
end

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
local RunService=game:GetService("RunService")
ctx.Noclip=false
local noclipConn=nil
local function setNoclip(on)
    ctx.Noclip=on==true
    if noclipConn then noclipConn:Disconnect(); noclipConn=nil end
    if ctx.Noclip then
        noclipConn=ctx.Connect(RunService.Stepped,function()
            if not ctx.Alive or not ctx.Noclip then return end
            local ch=ctx.Player.Character
            if not ch then return end
            for _,p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end
            end
        end)
    else
        local ch=ctx.Player.Character
        if ch then
            for _,name in ipairs({"HumanoidRootPart","Torso","UpperTorso","LowerTorso","Head"}) do
                local p=ch:FindFirstChild(name)
                if p and p:IsA("BasePart") then p.CanCollide=true end
            end
        end
    end
    if ctx.UpdateNoclipUI then ctx.UpdateNoclipUI() end
    ctx.Say(ctx.Noclip and "Noclip: ON (N to toggle)" or "Noclip: OFF")
end
ctx.ToggleNoclip=function() setNoclip(not ctx.Noclip) end
local function joinRoom(num)
    local rs=game:GetService("ReplicatedStorage")
    local re=rs:FindFirstChild("RemoteEvents")
    local te=re and re:FindFirstChild("TeleportEvent")
    if te and te:IsA("RemoteEvent") then
        pcall(function() te:FireServer("Add",num) end)
        ctx.Say("Room "..tostring(num)..": sent TeleportEvent")
    end
end
ctx.Connect(UIS.InputBegan,function(input,processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode==Enum.KeyCode.B then ctx.Camp()
    elseif input.KeyCode==Enum.KeyCode.C then ctx.NextChest()
    elseif input.KeyCode==Enum.KeyCode.T then if ctx.InstantOpenChest then ctx.InstantOpenChest() end
    elseif input.KeyCode==Enum.KeyCode.R then ctx.ToggleSpeed()
    elseif input.KeyCode==Enum.KeyCode.N then ctx.ToggleNoclip()
    elseif input.KeyCode==Enum.KeyCode.H then ctx.ToggleUI()
    elseif input.KeyCode==Enum.KeyCode.One then joinRoom(1)
    elseif input.KeyCode==Enum.KeyCode.Two then joinRoom(2)
    elseif input.KeyCode==Enum.KeyCode.Three then joinRoom(3) end
end)
ctx.Connect(ctx.Player.CharacterAdded,function()
    ctx.StopSpeed(); setNoclip(false); ctx.ResetFarm(); ctx.Selected=nil; ctx.Say("Respawn: speed/noclip/FARM OFF")
end)
ctx.Connect(ctx.Player.Idled,function()
    pcall(function()
        local vu=game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)
ctx.Worker=task.spawn(function()
    while ctx.Alive do
        task.wait(2)
        if ctx.Alive then ctx.Refresh(true) end
    end
end)
end

end)()
local MODULE_ORDER={"World","Speed","Farm","AutoPlay","Kids","Interface","Controls"}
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
    Confirmed=setmetatable({}, {__mode="k"}),ImportantOnly=true,SavedLocations={},CompletedQuests={},DailyQuests={},
    Priority={["Good Axe"]=true,["Strong Axe"]=true,["Chainsaw"]=true,["Good Sack"]=true,["Giant Sack"]=true,["Coal"]=true,["Fuel Canister"]=true,["Oil Barrel"]=true,["Iron Body"]=true,["Thorn Body"]=true}}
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
    if ctx.StopAuto then ctx.StopAuto() end
    for _,c in ipairs(ctx.Connections) do c:Disconnect() end
    ctx.Connections={}
    if ctx.Gui then ctx.Gui:Destroy() end
end
env.MetaEpiphany99NightsRuntime=ctx
local Http=game:GetService("HttpService")
local profileFile="MetaEpiphany_99Nights_Profile_"..tostring(player.UserId)..".json"
function ctx.SaveProfile()
    if type(writefile)~="function" then return false end
    local pins={}
    for _,e in ipairs(ctx.SavedLocations) do
        if e and e.pos then
            table.insert(pins,{label=e.label,x=e.pos.X,y=e.pos.Y,z=e.pos.Z})
        end
    end
    local data={
        schema=1,
        ImportantOnly=ctx.ImportantOnly,
        SpeedText=ctx.SpeedText and ctx.SpeedText() or "",
        RadiusText=ctx.FarmRadiusText and ctx.FarmRadiusText() or "100",
        CapacityText=ctx.FarmCapacityText and ctx.FarmCapacityText() or "",
        Farm=ctx.Farm,
        Auto=ctx.Auto,
        SavedLocations=pins,
        CompletedQuests=ctx.CompletedQuests,
        DailyQuests=ctx.DailyQuests,
    }
    return pcall(function() writefile(profileFile,Http:JSONEncode(data)) end)
end
function ctx.LoadProfile()
    if type(readfile)~="function" then return false end
    local ok,raw=pcall(readfile,profileFile)
    if not ok or type(raw)~="string" or raw=="" then return false end
    local ok2,data=pcall(function() return Http:JSONDecode(raw) end)
    if not ok2 or type(data)~="table" or data.schema~=1 then return false end
    if type(data.ImportantOnly)=="boolean" then ctx.ImportantOnly=data.ImportantOnly end
    if type(data.Farm)=="table" and ctx.Farm then
        for k,v in pairs(data.Farm) do
            if k=="Filter" and type(v)=="table" and ctx.Farm.Filter then
                for fk,fv in pairs(v) do if type(fv)=="boolean" then ctx.Farm.Filter[fk]=fv end end
            elseif type(v)=="boolean" then ctx.Farm[k]=v end
        end
    end
    if type(data.Auto)=="table" and ctx.Auto then
        for k,v in pairs(data.Auto) do if type(v)=="boolean" then ctx.Auto[k]=v end end
    end
    if type(data.SavedLocations)=="table" then
        table.clear(ctx.SavedLocations)
        for _,e in ipairs(data.SavedLocations) do
            if type(e)=="table" and type(e.x)=="number" and type(e.y)=="number" and type(e.z)=="number" then
                table.insert(ctx.SavedLocations,{label=tostring(e.label or "Pin"),pos=Vector3.new(e.x,e.y,e.z)})
            end
        end
    end
    if type(data.CompletedQuests)=="table" then
        table.clear(ctx.CompletedQuests)
        for k,v in pairs(data.CompletedQuests) do
            if type(v)=="boolean" then ctx.CompletedQuests[k]=v end
        end
    end
    if type(data.DailyQuests)=="table" then
        table.clear(ctx.DailyQuests)
        for _,q in ipairs(data.DailyQuests) do
            if type(q)=="table" and type(q.text)=="string" and q.text~="" then
                table.insert(ctx.DailyQuests,{text=q.text,done=q.done==true})
            end
        end
    end
    if ctx.ApplyProfileInputs then ctx.ApplyProfileInputs(data) end
    return true
end
local ok,err=xpcall(function()
    ctx.Gui=Instance.new("ScreenGui")
    ctx.Gui.Name="MetaEpiphany99NightsUI"; ctx.Gui.ResetOnSpawn=false; ctx.Gui.Parent=pg
    ctx.Connect(ctx.Gui.Destroying,ctx.Stop)
    for _,name in ipairs(MODULE_ORDER) do MODULES[name](ctx) end
    if ctx.LoadProfile() and ctx.Refresh then ctx.Refresh(); ctx.Say("Profile loaded ("..#ctx.SavedLocations.." saved pins)") end
    ctx.Ready=true
end,debug.traceback)
if not ok then ctx.Stop(); error(err) end
