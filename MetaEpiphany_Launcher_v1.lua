-- Meta Epiphany | Universal Launcher v1.0.1
-- Install this as the ONLY launcher in your executor's auto-execute directory.
-- No gameplay code is embedded. Existing Iron Soul and Silly Seal releases remain separate.
local VERSION = "1.0.1"
local CONFIG_FILE = "MetaEpiphany_Launcher_v1.json"
local ENV_KEY = "MetaEpiphanyUniversalLauncher"
local COUNTDOWN = 5
local TIMEOUT = 60
local games = {
    { id = "ironsoul", name = "Iron Soul Dungeon", universe = 9910245722,
      root = 117533937949084, default = "Stable", channels = {
        { name = "Stable", url = "https://gist.githubusercontent.com/shockler/e5c91e83aa50c3ae26817319c25d153d/raw/245aa08b8ce9f4465bfbf045d9efec72009bbc46/IronSoul_DEV.lua", marker = "IronSoulMainRuntime", auto = true },
        { name = "Dev", url = "https://gist.githubusercontent.com/shockler/e5c91e83aa50c3ae26817319c25d153d/raw/IronSoul_DEV.lua", marker = "IronSoulMainRuntime", auto = true },
        { name = "Stall", url = "https://raw.githubusercontent.com/shockler/IronSoul-Release/main/Stall.lua", marker = "IronSoulMarketScanner", auto = false },
      } },
    { id = "sillyseal", name = "Be A Silly Seal", universe = 6624299680,
      root = 71816718496622, default = "Dev", channels = {
        { name = "Stable", unavailable = "Stable not released" },
        { name = "Dev", url = "https://raw.githubusercontent.com/shockler/SillySeal-Release/main/SillySeal.dev.lua", marker = "MetaEpiphanyGUI", auto = true },
      } },
    { id = "99nights", name = "99 Nights in the Forest", universe = 7326934954,
      root = 79546208627805, default = "Dev", channels = {
        { name = "Stable", unavailable = "Coming soon" },
        { name = "Dev", url = "https://raw.githubusercontent.com/shockler/99Nights-Release/main/99Nights.dev.lua", marker = "MetaEpiphany99NightsRuntime", auto = true },
      } },
}

local env = (type(getgenv) == "function" and getgenv()) or shared
if type(env) ~= "table" then error("Executor environment unavailable") end
if env[ENV_KEY] and type(env[ENV_KEY].Show) == "function" then
    env[ENV_KEY].Show()
    return
end
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local player = Players.LocalPlayer
while not player do task.wait(0.1); player = Players.LocalPlayer end
local playerGui = player:WaitForChild("PlayerGui")
local function detectGame()
    for _, g in ipairs(games) do
        -- Universe ID covers all subplaces; root fallback only if universe is unavailable.
        if game.GameId == g.universe or ((game.GameId == nil or game.GameId == 0) and game.PlaceId == g.root) then
            return g
        end
    end
end
local current = detectGame()
local selected = current or games[1]
local function channelFor(g, name)
    for _, ch in ipairs(g.channels) do if ch.name == name then return ch end end
end
local settings = { schema = 1, games = {} }
local storageNote = ""
local canRead = type(readfile) == "function"
local canWrite = type(writefile) == "function"
local saved
if canRead then
    local ok, value = pcall(function() return Http:JSONDecode(readfile(CONFIG_FILE)) end)
    if ok and type(value) == "table" and value.schema == 1 and type(value.games) == "table" then saved = value.games end
end
for _, g in ipairs(games) do
    local entry = saved and saved[g.id]
    local ch = type(entry) == "table" and channelFor(g, entry.channel) or nil
    if not ch or not ch.url then ch = channelFor(g, g.default) end
    settings.games[g.id] = { channel = ch.name, auto = ch.auto == true and type(entry) == "table" and entry.auto == true }
end
if not canRead or not canWrite then
    storageNote = " | File storage unavailable; settings are session-only."
end
local function save()
    if not canRead or not canWrite then return false end
    local ok = pcall(function()
        writefile(CONFIG_FILE, Http:JSONEncode(settings))
        local check = Http:JSONDecode(readfile(CONFIG_FILE))
        assert(check.schema == 1 and type(check.games) == "table")
        for _, g in ipairs(games) do
            local a, b = settings.games[g.id], check.games[g.id]
            assert(type(b) == "table" and a.channel == b.channel and a.auto == b.auto)
        end
    end)
    storageNote = ok and "" or " | Save failed; settings may be session-only."
    return ok
end

local oldGui = playerGui:FindFirstChild("MetaEpiphanyLauncherUI")
if oldGui then oldGui:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "MetaEpiphanyLauncherUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100020
gui.Parent = playerGui
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(440, 385)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(22, 28, 40)
panel.BorderSizePixel = 0
panel.Parent = gui
local scale = Instance.new("UIScale", panel)
local function resize()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800,600)
    scale.Scale = math.min(1, (vp.X - 20) / 440, (vp.Y - 20) / 385)
end
resize()
local cameraConn
local function watchCamera()
    if cameraConn then cameraConn:Disconnect(); cameraConn = nil end
    if workspace.CurrentCamera then cameraConn = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
    resize()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera()
local function corner(obj, radius)
    local c = Instance.new("UICorner", obj); c.CornerRadius = UDim.new(0, radius or 6)
end
corner(panel, 12)
local function label(text, x,y,w,h,size)
    local v = Instance.new("TextLabel")
    v.Position = UDim2.fromOffset(x,y); v.Size = UDim2.fromOffset(w,h)
    v.BackgroundTransparency = 1; v.TextColor3 = Color3.fromRGB(226,232,240)
    v.Font = Enum.Font.Gotham; v.TextSize = size or 14; v.TextWrapped = true
    v.Text = text; v.Parent = panel; return v
end
local function button(text,x,y,w,h,parent)
    local v = Instance.new("TextButton")
    v.Position = UDim2.fromOffset(x,y); v.Size = UDim2.fromOffset(w,h)
    v.BackgroundColor3 = Color3.fromRGB(43,52,70); v.TextColor3 = Color3.fromRGB(245,245,250)
    v.Font = Enum.Font.GothamSemibold; v.TextSize = 14; v.TextWrapped = true; v.BorderSizePixel = 0
    v.Text = text; v.Parent = parent or panel; corner(v); return v
end
local title = label("META EPIPHANY  |  v" .. VERSION,12,7,416,30,18)
title.Font = Enum.Font.GothamBold
local detected = label("Current: " .. (current and current.name or "Unsupported game"),12,39,416,25,13)
local gameBtns = {}
for i,g in ipairs(games) do gameBtns[i] = button(g.name,12,67+(i-1)*34,416,30) end
local channelBtns = {}
for i=1,3 do channelBtns[i] = button("",12+(i-1)*140,174,136,34) end
local autoBtn = button("Auto Execute: OFF",12,215,416,34)
local runBtn = button("RUN",12,256,270,34)
local hideBtn = button("HIDE",288,256,140,34)
local status = label("Ready",12,297,416,79,13)
local reopen = button("Launcher",0,0,100,32,gui)
reopen.Position = UDim2.new(1,-112,0,8)
reopen.Visible = false
local blue = Color3.fromRGB(41,96,169)
local grey = Color3.fromRGB(43,52,70)
local disabled = Color3.fromRGB(49,54,64)
local green = Color3.fromRGB(29,112,77)
local red = Color3.fromRGB(134,59,65)
local busy, attempted, generation = false, false, 0
local activeGame, activeChannel
local countdown = false
local function message(s) status.Text = tostring(s) .. storageNote end
local function show() panel.Visible = true; reopen.Visible = false end
local function hide() panel.Visible = false; reopen.Visible = true end
local function chosen() return channelFor(selected, settings.games[selected.id].channel) end
local function setButton(b, enabled, color)
    b.Active = enabled; b.AutoButtonColor = enabled; b.BackgroundColor3 = color or (enabled and grey or disabled)
end
local function render()
    local ch = chosen()
    for i,g in ipairs(games) do
        local b = gameBtns[i]
        b.Text = (selected == g and "[SELECTED] " or "") .. g.name .. (current == g and "  (CURRENT)" or "")
        setButton(b, not busy, selected == g and blue or grey)
    end
    for i,b in ipairs(channelBtns) do
        local c = selected.channels[i]
        b.Visible = c ~= nil
        if c then
            b.Text = c.name .. (c.unavailable and " (N/A)" or "")
            setButton(b, not busy and c.url ~= nil, c == ch and blue or (c.url and grey or disabled))
        end
    end
    local a = settings.games[selected.id].auto
    autoBtn.Text = (ch and ch.auto) and ("Auto Execute: " .. (a and "ON" or "OFF")) or "Auto Execute: unavailable / manual only"
    setButton(autoBtn, not busy and ch and ch.auto == true, a and green or grey)
    local allowed = not busy and not attempted and selected == current and ch and ch.url ~= nil
    runBtn.Text = busy and "LOADING..." or (attempted and "REJOIN TO RUN AGAIN" or (countdown and "RUN NOW" or "RUN SELECTED"))
    setButton(runBtn, allowed, allowed and green or disabled)
    hideBtn.Text = countdown and "CANCEL AUTO" or "HIDE"
    if attempted and (activeGame == "ironsoul" or activeGame == "99nights") and not busy then runBtn.Text = "STOP / BACK"; setButton(runBtn,true,red) end
end
local function cancelCountdown()
    generation = generation + 1; countdown = false
end
local function hasIronRuntime()
    for _, name in ipairs({"IronSoulMainRuntime", "IronSoulTradeBuyerF7", "IronSoulMarketScanner"}) do
        local r = env[name]
        if type(r) == "table" and r.Alive ~= false then return true end
    end
    return false
end
local function stopIron()
    for _, name in ipairs({"IronSoulMainRuntime", "IronSoulTradeBuyerF7", "IronSoulMarketScanner"}) do
        local r = env[name]
        if type(r) == "table" and r.Alive ~= false then
            if type(r.Stop) ~= "function" then error(name .. ": no Stop hook") end
            r.Stop()
            if r.Alive ~= false then error(name .. ": Stop not verified") end
        end
    end
end
local function ironReady(ch)
    if ch.name == "Stall" then
        local r = env.IronSoulMarketScanner
        local g = playerGui:FindFirstChild("IronSoulScrollMarketScannerV5")
        return type(r) == "table" and r.Alive == true and type(r.Stop) == "function" and g ~= nil
    end
    if ch.name == "Dev" then
        local r = env.IronSoulTradeBuyerF7
        if type(r) == "table" and r.Alive == true and r.IsTradeBuyer == true and type(r.Stop) == "function" then return true end
    end
    local r = env.IronSoulMainRuntime
    return type(r) == "table" and r.Alive == true and r.Gui and r.Gui.Parent ~= nil
end
local function hasSillyGui()
    local ok, result = pcall(function() return game:GetService("CoreGui"):FindFirstChild("MetaEpiphanyGUI") ~= nil end)
    return ok and result
end
local function nightsReady()
    local r=env.MetaEpiphany99NightsRuntime
    return type(r)=="table" and r.Alive==true and r.Ready==true and type(r.Stop)=="function" and r.Gui and r.Gui.Parent~=nil
end
local function hasNightsRuntime()
    local r=env.MetaEpiphany99NightsRuntime
    return type(r)=="table" and r.Alive~=false
end
local function start()
    if busy or attempted then return end
    local g, ch = selected, chosen()
    if g ~= current or detectGame() ~= g then message("Wrong game. Enter " .. g.name .. " first."); return end
    if not ch or not ch.url then message("No release available."); return end
    if env.IronSoulLauncher or hasIronRuntime() or hasSillyGui() or (g.id == "99nights" and hasNightsRuntime()) then
        message("Existing launcher/runtime detected. Disable old Auto Execute entries and rejoin."); return
    end
    if type(loadstring) ~= "function" then message("Executor cannot compile Lua."); return end
    cancelCountdown()
    local token = generation
    busy = true; message("Downloading " .. g.name .. " / " .. ch.name .. "..."); render()
    task.delay(TIMEOUT, function()
        if token ~= generation or not busy then return end
        if attempted then
            -- Do not cancel an entry that may already have spawned tasks.
            show(); message("Startup is slow or stuck. Do not launch again; rejoin if necessary.")
        else
            generation = generation + 1; busy = false; show(); message("Download timed out. Retry manually."); render()
        end
    end)
    task.spawn(function()
        local ok, err = pcall(function()
            local source = game:HttpGet(ch.url)
            if token ~= generation then return end
            if type(source) ~= "string" or #source < 1000 or not source:find(ch.marker,1,true) then error("Empty, invalid or unpublished release") end
            local entry, reason = loadstring(source, "MetaEpiphany_" .. g.id .. "_" .. ch.name)
            if not entry then error(reason or "Compile failed") end
            if token ~= generation then return end
            if detectGame() ~= g then error("Game changed before execution") end
            if env.IronSoulLauncher or hasIronRuntime() or hasSillyGui() or (g.id == "99nights" and hasNightsRuntime()) then error("Another runtime appeared during download; rejoin") end
            -- Once the entry starts, assume side effects exist even if it throws.
            attempted = true; activeGame = g.id; activeChannel = ch.name
            message("Starting " .. g.name .. " / " .. ch.name .. "..."); render()
            entry()
            if g.id == "99nights" and not nightsReady() then error("99 Nights readiness check failed") end
            if g.id == "ironsoul" and not ironReady(ch) then error("Iron Soul readiness check failed; rejoin recommended") end
            if g.id == "sillyseal" and not hasSillyGui() then error("Silly Seal GUI not detected; rejoin recommended") end
        end)
        if token ~= generation then return end
        busy = false
        if ok and attempted then
            message(g.name .. " / " .. ch.name .. " started. " .. (g.id == "sillyseal" and "Rejoin before loading another version." or "Use Launcher > Stop / Back to return.")); hide()
        elseif not ok then
            message("Launch failed: " .. tostring(err) .. (attempted and " | Rejoin before retrying if cleanup is uncertain." or "")); show()
        end
        render()
    end)
end
for i,g in ipairs(games) do
    gameBtns[i].Activated:Connect(function()
        if busy then return end
        cancelCountdown(); selected = g
        message(g == current and "Choose version and Auto Execute." or "Settings for " .. g.name .. ". Enter this game to run."); render()
    end)
end
for i,b in ipairs(channelBtns) do
    b.Activated:Connect(function()
        if busy then return end
        local ch = selected.channels[i]
        if not ch or not ch.url then return end
        cancelCountdown()
        local s = settings.games[selected.id]; s.channel = ch.name
        if not ch.auto then s.auto = false end
        save(); message("Selected " .. selected.name .. " / " .. ch.name); render()
    end)
end
autoBtn.Activated:Connect(function()
    if busy or not chosen() or not chosen().auto then return end
    cancelCountdown()
    local s = settings.games[selected.id]; s.auto = not s.auto
    save(); message("Auto Execute " .. (s.auto and "ON for next session" or "OFF") .. ": " .. selected.name); render()
end)
runBtn.Activated:Connect(function()
    if busy then return end
    if attempted and activeGame == "99nights" then
        local r=env.MetaEpiphany99NightsRuntime
        local ok,err=pcall(function()
            assert(type(r)=="table" and type(r.Stop)=="function","Missing cleanup hook")
            r.Stop()
            assert(r.Alive==false and (not r.Gui or not r.Gui.Parent),"Cleanup incomplete")
        end)
        if ok then
            attempted=false; activeGame=nil; activeChannel=nil
            message("99 Nights stopped. Select a version.")
        else message("Stop failed: "..tostring(err).." | Rejoin to switch.") end
        render(); return
    end
    if attempted and activeGame == "ironsoul" then
        -- Only allow same-session restart after observing a live registered runtime and successful Stop.
        if not hasIronRuntime() then message("Cannot verify cleanup. Rejoin to run again."); return end
        busy = true; render()
        local ok, err = pcall(stopIron)
        busy = false
        if ok and not hasIronRuntime() then
            attempted = false; activeGame = nil; activeChannel = nil; message("Iron Soul stopped. Select a version.")
        else message("Stop failed or not verified: " .. tostring(err) .. " | Rejoin to switch.") end
        render(); return
    end
    start()
end)
hideBtn.Activated:Connect(function()
    if countdown then cancelCountdown(); message("Auto start cancelled for this session."); render() else hide() end
end)
reopen.Activated:Connect(show)
env[ENV_KEY] = { Show = show, Version = VERSION }
render()
if current and settings.games[current.id].auto and chosen().auto then
    countdown = true; local token = generation
    task.spawn(function()
        for n=COUNTDOWN,1,-1 do
            if token ~= generation or not countdown then return end
            message("Auto Execute " .. selected.name .. " / " .. chosen().name .. " in " .. n .. "s. Cancel or turn OFF.")
            render(); task.wait(1)
        end
        if token == generation and countdown then start() end
    end)
else
    message(current and "Choose a version. Auto Execute is OFF by default." or "Unsupported game. You can configure other games, but cannot run them here.")
end
