if getgenv().MAXHubCleanup then pcall(getgenv().MAXHubCleanup) end
do
    local cg = game:GetService("CoreGui")
    for _, n in ipairs({ "MAXHub", "MAXHubIconGui", "MAXHubStats" }) do
        local g = cg:FindFirstChild(n)
        if g then g:Destroy() end
    end
end

local RUN = { conns = {}, cleanups = {} }
RUN.id = (getgenv().MAXHubRunId or 0) + 1
getgenv().MAXHubRunId = RUN.id
function RUN.alive() return getgenv().MAXHubRunId == RUN.id end
function RUN.track(c) table.insert(RUN.conns, c) return c end
getgenv().MAXHubLoaded = true
getgenv().AutoEndRound = false getgenv().AutoReset = false
getgenv().PlayerESPEnabled = false getgenv().RoleESPEnabled = false getgenv().GunESPEnabled = false getgenv().AutoGrabGun = false getgenv().AutoFarmEnabled = false getgenv().AutoShotEnabled = false getgenv().KillAuraEnabled = false getgenv().FlyEnabled = false getgenv().NoClipEnabled = false getgenv().AntiFlingEnabled = false getgenv().FullbrightEnabled = false getgenv().RainbowUIEnabled = false getgenv().GlassModeEnabled = false getgenv().AngelAuraEnabled = false getgenv().InfiniteJumpsEnabled = false

local Players = game:GetService("Players") local TweenService = game:GetService("TweenService") local UserInputService = game:GetService("UserInputService") local RunService = game:GetService("RunService") local HttpService = game:GetService("HttpService") local Lighting = game:GetService("Lighting") local LocalPlayer = Players.LocalPlayer local Camera = workspace.CurrentCamera
local onlineItems = {} local isLoaded = false local grabDebounce = false
local apiBase = "https://mm2-hub-api.max-gub.workers.dev/api"
local defaultWalkSpeed = 16 local defaultJumpPower = 50 getgenv().CurrentCustomSpeed = defaultWalkSpeed getgenv().CurrentCustomJump = defaultJumpPower getgenv().SpeedAndJumpLoop = true
local origAmbient = Lighting.Ambient local origOutdoorAmbient = Lighting.OutdoorAmbient local origBrightness = Lighting.Brightness local origFogEnd = Lighting.FogEnd

getgenv().MAXHubCleanup = function()
    getgenv().MAXHubRunId = (getgenv().MAXHubRunId or 0) + 1
    for _, c in ipairs(RUN.conns) do pcall(function() c:Disconnect() end) end
    table.clear(RUN.conns)

    if getgenv().InfiniteJumpConn then
        pcall(function() getgenv().InfiniteJumpConn:Disconnect() end)
        getgenv().InfiniteJumpConn = nil
    end
    local st = getgenv().MAXState
    if st then
        for _, k in ipairs({ "noclipConn", "flyConn" }) do
            if st[k] then pcall(function() st[k]:Disconnect() end) st[k] = nil end
        end
        st.farmPaused = false
        st.erRun = (st.erRun or 0) + 1
    end

    for _, fn in ipairs(RUN.cleanups) do pcall(fn) end

    for _, p in ipairs(Players:GetPlayers()) do
        local ch = p.Character
        if ch then
            for _, n in ipairs({ "MAXHubHighlight", "MAXHubBillboard" }) do
                local o = ch:FindFirstChild(n)
                if o then o:Destroy() end
            end
        end
    end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name == "GunMAXHighlight" then v:Destroy() end
    end

    pcall(function()
        Lighting.Ambient = origAmbient
        Lighting.OutdoorAmbient = origOutdoorAmbient
        Lighting.Brightness = origBrightness
        Lighting.FogEnd = origFogEnd
    end)
    local c = LocalPlayer.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
        hum.WalkSpeed = defaultWalkSpeed
        hum.JumpPower = defaultJumpPower
    end

    local cg = game:GetService("CoreGui")
    for _, n in ipairs({ "MAXHub", "MAXHubIconGui", "MAXHubStats" }) do
        local g = cg:FindFirstChild(n)
        if g then g:Destroy() end
    end
end

task.spawn(function() while getgenv().SpeedAndJumpLoop and RUN.alive() do task.wait(0.3) local c=LocalPlayer.Character local h=c and c:FindFirstChildOfClass("Humanoid") if h then if not h.UseJumpPower then h.UseJumpPower=true end if h.WalkSpeed~=getgenv().CurrentCustomSpeed and getgenv().CurrentCustomSpeed~=defaultWalkSpeed then h.WalkSpeed=getgenv().CurrentCustomSpeed end if h.JumpPower~=getgenv().CurrentCustomJump and getgenv().CurrentCustomJump~=defaultJumpPower then h.JumpPower=getgenv().CurrentCustomJump end end if getgenv().FullbrightEnabled then Lighting.Ambient=Color3.fromRGB(255,255,255) Lighting.OutdoorAmbient=Color3.fromRGB(255,255,255) Lighting.Brightness=2 Lighting.FogEnd=999999 end end end)

task.spawn(function() while RUN.alive() and task.wait(0.1) do if getgenv().AntiFlingEnabled then local c = LocalPlayer.Character local hrp = c and c:FindFirstChild("HumanoidRootPart") if hrp then local vel = hrp.Velocity if vel.Magnitude > 500 then hrp.Velocity = Vector3.new(0, 0, 0) hrp.RotVelocity = Vector3.new(0, 0, 0) end end end end end)

pcall(function() setfpscap(60) end)
task.spawn(function() local vu = game:GetService("VirtualUser") RUN.track(LocalPlayer.Idled:Connect(function() vu:CaptureController() vu:ClickButton2(Vector2.new()) end)) end)
getgenv().InfiniteJumpConn = nil
local function toggleInfiniteJump(v)
    getgenv().InfiniteJumpsEnabled = v
    if getgenv().InfiniteJumpConn then getgenv().InfiniteJumpConn:Disconnect() getgenv().InfiniteJumpConn = nil end
    if v then
        getgenv().InfiniteJumpConn = UserInputService.JumpRequest:Connect(function()
            if getgenv().InfiniteJumpsEnabled then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end)
    end
end

local OrionLib=(function() local Orion={} local TS=game:GetService("TweenService") local CG=game:GetService("CoreGui") local OrionGui=Instance.new("ScreenGui") OrionGui.Name="MAXHub" OrionGui.Parent=CG OrionGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local Accent=Color3.fromRGB(100,150,255) local Bg=Color3.fromRGB(25,25,30) local Panel=Color3.fromRGB(32,32,38) local Elem=Color3.fromRGB(40,40,46) local Text=Color3.fromRGB(220,220,220) local TextDim=Color3.fromRGB(140,140,150)
local ObjectsToColor={} local function Corner(p,r) local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 6) c.Parent=p return c end
function Orion:ChangeThemeColor(newColor) Accent=newColor for obj,prop in pairs(ObjectsToColor) do if obj and obj.Parent then obj[prop]=newColor else ObjectsToColor[obj]=nil end end end
function Orion:GetAccent() return Accent end
local Registry = { toggles = {}, boxes = {} }
local Loading = false
local SaveHook = nil
function Orion:SetSaveHook(fn) SaveHook = fn end
local Keybinds = {}

function Orion:Collect()
    local t = {}
    for name, r in pairs(Registry.toggles) do t["T:" .. name] = r.get() end
    for name, r in pairs(Registry.boxes) do
        local v = r.get()
        if v ~= "" then t["B:" .. name] = v end
    end
    for name, key in pairs(Keybinds) do t["K:" .. name] = key end
    return t
end

function Orion:Apply(t)
    if type(t) ~= "table" then return 0 end
    Loading = true
    local n = 0
    for key, val in pairs(t) do
        local kind, name = key:match("^([TBK]):(.+)$")
        if kind == "B" and Registry.boxes[name] then
            pcall(function() Registry.boxes[name].set(val) end)
            n = n + 1
        end
    end
    for key, val in pairs(t) do
        local kind, name = key:match("^([TBK]):(.+)$")
        if kind == "T" and Registry.toggles[name] then
            pcall(function() Registry.toggles[name].set(val) end)
            n = n + 1
        end
    end
    for key, val in pairs(t) do
        local kind, name = key:match("^([TBK]):(.+)$")
        if kind == "K" and Orion.SetBind then
            pcall(function() Orion:SetBind(name, val) end)
            n = n + 1
        end
    end
    Loading = false
    return n
end
local listening = nil
local BindButtons = {}

local function bindLabel(nm)
    local b = BindButtons[nm]
    if not b or not b.Parent then return end
    if listening == nm then
        b.Text = "..."
        b.TextColor3 = Accent
    else
        b.Text = Keybinds[nm] or "—"
        b.TextColor3 = Text
    end
end

function Orion:SetBind(nm, keyName)
    if keyName == nil or keyName == "" or keyName == "Unknown" then
        Keybinds[nm] = nil
    else
        Keybinds[nm] = keyName
    end
    bindLabel(nm)
end

function Orion:ToggleByName(nm)
    local r = Registry.toggles[nm]
    if not r then return end
    r.set(not r.get())
    if SaveHook and not Loading then SaveHook() end
end

RUN.track(game:GetService("UserInputService").InputBegan:Connect(function(input, gp)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local kn = input.KeyCode.Name

    if listening then
        local target = listening
        if kn == "Escape" then
            Orion:SetBind(target, nil)
        elseif kn ~= "Unknown" and kn ~= "RightShift" then
            Orion:SetBind(target, kn)
        end
        listening = nil
        for n in pairs(BindButtons) do bindLabel(n) end
        if SaveHook and not Loading then SaveHook() end
        return
    end

    if gp or kn == "Unknown" then return end
    for nm, key in pairs(Keybinds) do
        if key == kn then Orion:ToggleByName(nm) end
    end
end))
local notifQueue = {}
local NOTIF_MAX, NOTIF_STEP = 4, 66

local function relayoutNotifs()
    for i, n in ipairs(notifQueue) do
        if n and n.Parent then
            TS:Create(n, TweenInfo.new(0.25, Enum.EasingStyle.Quart),
                {Position = UDim2.new(0.5, 0, 0.05, (i - 1) * NOTIF_STEP)}):Play()
        end
    end
end

function Orion:MakeNotification(Cfg)
    task.spawn(function()
        local title, body = Cfg.Name or "MAX Hub", Cfg.Content or ""
        local key = title .. "|" .. body

        for _, old in ipairs(notifQueue) do
            if old and old.Parent and old:GetAttribute("Key") == key then
                old:SetAttribute("Expire", tick() + (Cfg.Time or 3))
                return
            end
        end

        local N = Instance.new("Frame")
        N.Parent = OrionGui
        N.BackgroundColor3 = Panel
        N.BorderSizePixel = 0
        N.AnchorPoint = Vector2.new(0.5, 0)
        N.Position = UDim2.new(0.5, 0, -0.15, 0)
        N.Size = UDim2.new(0, 300, 0, 60)
        Corner(N, 8)
        N:SetAttribute("Key", key)
        N:SetAttribute("Expire", tick() + (Cfg.Time or 3))

        local stripe = Instance.new("Frame")
        stripe.Parent = N stripe.BackgroundColor3 = Accent stripe.BorderSizePixel = 0
        stripe.Size = UDim2.new(0, 4, 1, 0)
        ObjectsToColor[stripe] = "BackgroundColor3"

        local T = Instance.new("TextLabel")
        T.Parent = N T.BackgroundTransparency = 1
        T.Size = UDim2.new(1, -20, 0, 18) T.Position = UDim2.new(0, 14, 0, 8)
        T.Font = Enum.Font.GothamBold T.Text = title
        T.TextColor3 = Text T.TextSize = 14
        T.TextXAlignment = Enum.TextXAlignment.Left

        local C = Instance.new("TextLabel")
        C.Parent = N C.BackgroundTransparency = 1
        C.Size = UDim2.new(1, -20, 0, 20) C.Position = UDim2.new(0, 14, 0, 30)
        C.Font = Enum.Font.Gotham C.Text = body
        C.TextColor3 = TextDim C.TextSize = 12
        C.TextXAlignment = Enum.TextXAlignment.Left

        table.insert(notifQueue, N)
        if #notifQueue > NOTIF_MAX then
            local old = table.remove(notifQueue, 1)
            if old and old.Parent then old:Destroy() end
        end
        relayoutNotifs()

        while N.Parent and tick() < (N:GetAttribute("Expire") or 0) do
            task.wait(0.1)
        end
        if not N.Parent then return end

        for i, n in ipairs(notifQueue) do
            if n == N then table.remove(notifQueue, i) break end
        end
        local out = TS:Create(N, TweenInfo.new(0.25),
            {Position = UDim2.new(0.5, 0, -0.15, 0), BackgroundTransparency = 1})
        out:Play()
        out.Completed:Wait()
        N:Destroy()
        relayoutNotifs()
    end)
end
local function MakeDraggable(handle, target)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            local endConn
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    endConn:Disconnect()
                end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    RUN.track(UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local d = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end
function Orion:MakeWindow(Cfg) local W={} local M=Instance.new("Frame") M.Name="MainWindow" M.Parent=OrionGui M.BackgroundColor3=Bg M.BorderSizePixel=0 M.Position=UDim2.new(0.5,-240,0.5,-180) M.Size=UDim2.new(0,480,0,360) M.Active=true M.ClipsDescendants=true Corner(M,10) local BgImage=Instance.new("ImageLabel") BgImage.Name="CustomBackground" BgImage.Parent=M BgImage.BackgroundTransparency=1 BgImage.Size=UDim2.new(1,0,1,0) BgImage.Position=UDim2.new(0,0,0,0) BgImage.Image="rbxassetid://131110531238687" BgImage.ImageTransparency=0.35 BgImage.ZIndex=0 BgImage.ScaleType=Enum.ScaleType.Crop local H=Instance.new("Frame") H.Parent=M H.BackgroundColor3=Panel H.BorderSizePixel=0 H.Size=UDim2.new(1,0,0,32) Corner(H,10) H.ZIndex=2 MakeDraggable(H,M) local Title=Instance.new("TextLabel") Title.Parent=H Title.BackgroundTransparency=1 Title.Size=UDim2.new(1,-10,1,0) Title.Position=UDim2.new(0,12,0,0) Title.Font=Enum.Font.GothamBold Title.Text=Cfg.Name or "MAX Hub" Title.TextColor3=Text Title.TextSize=14 Title.ZIndex=3 local S=Instance.new("Frame") S.Name="SidePanel" S.Parent=M S.BackgroundColor3=Panel S.BackgroundTransparency=0.2 S.BorderSizePixel=0 S.Position=UDim2.new(0,0,0,32) S.Size=UDim2.new(0,130,1,-32) S.ZIndex=2 local SL=Instance.new("UIListLayout") SL.Parent=S SL.SortOrder=Enum.SortOrder.LayoutOrder SL.Padding=UDim.new(0,2) local CT=Instance.new("Frame") CT.Name="ContainerPanel" CT.Parent=M CT.BackgroundTransparency=1 CT.BorderSizePixel=0 CT.Position=UDim2.new(0,130,0,32) CT.Size=UDim2.new(1,-130,1,-32) CT.ZIndex=2 local Tabs={}
function W:MakeTab(TC) local NT={} local B=Instance.new("TextButton") B.Parent=S B.BackgroundColor3=Panel B.BorderSizePixel=0 B.Size=UDim2.new(1,-8,0,32) B.Position=UDim2.new(0,4,0,0) B.Font=Enum.Font.Gotham B.Text="  "..(TC.Name or "Tab") B.TextColor3=TextDim B.TextSize=13 B.TextXAlignment=Enum.TextXAlignment.Left B.ZIndex=3 Corner(B,6) local P=Instance.new("ScrollingFrame") P.Parent=CT P.BackgroundTransparency=1 P.Size=UDim2.new(1,-10,1,-10) P.Position=UDim2.new(0,5,0,5) P.Visible=false P.ScrollBarThickness=2 P.CanvasSize=UDim2.new(0,0,0,0) P.ZIndex=3 local PL=Instance.new("UIListLayout") PL.Parent=P PL.SortOrder=Enum.SortOrder.LayoutOrder PL.Padding=UDim.new(0,5) PL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() P.CanvasSize=UDim2.new(0,0,0,PL.AbsoluteContentSize.Y+15) end) B.MouseButton1Click:Connect(function() for _,t in pairs(Tabs) do t.P.Visible=false t.B.BackgroundColor3=Panel t.B.TextColor3=TextDim ObjectsToColor[t.B]=nil end P.Visible=true B.BackgroundColor3=Accent B.TextColor3=Color3.fromRGB(255,255,255) ObjectsToColor[B]="BackgroundColor3" end) table.insert(Tabs,{B=B,P=P}) if #Tabs==1 then P.Visible=true B.BackgroundColor3=Accent B.TextColor3=Color3.fromRGB(255,255,255) ObjectsToColor[B]="BackgroundColor3" end
function NT:AddButton(BC) local Bt=Instance.new("TextButton") Bt.Parent=P Bt.BackgroundColor3=Elem Bt.BorderSizePixel=0 Bt.Size=UDim2.new(1,-4,0,30) Bt.Font=Enum.Font.Gotham Bt.Text=BC.Name or "Button" Bt.TextColor3=Text Bt.TextSize=13 Bt.ZIndex=4 Corner(Bt,6) Bt.MouseButton1Click:Connect(function() if BC.Callback then BC.Callback() end end) end
function NT:AddToggle(TC)
    local TF=Instance.new("Frame") TF.Parent=P TF.BackgroundColor3=Elem TF.BorderSizePixel=0 TF.Size=UDim2.new(1,-4,0,30) TF.ZIndex=4 Corner(TF,6)
    local L=Instance.new("TextLabel") L.Parent=TF L.BackgroundTransparency=1 L.Size=UDim2.new(1,-50,1,0) L.Position=UDim2.new(0,10,0,0) L.Font=Enum.Font.Gotham L.Text=TC.Name or "Toggle" L.TextColor3=Text L.TextSize=13 L.TextXAlignment=Enum.TextXAlignment.Left L.ZIndex=4
    local Sw=Instance.new("Frame") Sw.Parent=TF Sw.BackgroundColor3=Color3.fromRGB(60,60,65) Sw.BorderSizePixel=0 Sw.Position=UDim2.new(1,-36,0.5,-7) Sw.Size=UDim2.new(0,26,0,14) Sw.ZIndex=4 Corner(Sw,7)
    local Dt=Instance.new("Frame") Dt.Parent=Sw Dt.BackgroundColor3=Color3.fromRGB(255,255,255) Dt.BorderSizePixel=0 Dt.Position=UDim2.new(0,2,0,2) Dt.Size=UDim2.new(0,10,0,10) Dt.ZIndex=4 Corner(Dt,5)
    local a=TC.Default or false
    local function Upd()
        if a then Sw.BackgroundColor3=Accent Dt:TweenPosition(UDim2.new(1,-12,0,2),"Out","Quart",0.2) ObjectsToColor[Sw]="BackgroundColor3"
        else Sw.BackgroundColor3=Color3.fromRGB(60,60,65) Dt:TweenPosition(UDim2.new(0,2,0,2),"Out","Quart",0.2) ObjectsToColor[Sw]=nil end
    end
    Upd()
    TF.InputBegan:Connect(function(i)
        if (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then
            a=not a Upd()
            if TC.Callback then TC.Callback(a) end
            if SaveHook and not Loading then SaveHook() end
        end
    end)
    Registry.toggles[TC.Name or "Toggle"] = {
        get = function() return a end,
        set = function(v)
            v = v and true or false
            if a == v then return end
            a = v Upd()
            if TC.Callback then TC.Callback(a) end
        end,
    }
end
function NT:AddKeybind(KC)
    local nm = KC.Toggle
    local KF=Instance.new("Frame") KF.Parent=P KF.BackgroundColor3=Elem KF.BorderSizePixel=0 KF.Size=UDim2.new(1,-4,0,30) KF.ZIndex=4 Corner(KF,6)
    local L=Instance.new("TextLabel") L.Parent=KF L.BackgroundTransparency=1 L.Size=UDim2.new(1,-90,1,0) L.Position=UDim2.new(0,10,0,0) L.Font=Enum.Font.Gotham L.Text=KC.Name or nm L.TextColor3=TextDim L.TextSize=12 L.TextXAlignment=Enum.TextXAlignment.Left L.ZIndex=4
    local KB=Instance.new("TextButton") KB.Parent=KF KB.BackgroundColor3=Color3.fromRGB(30,30,35) KB.BorderSizePixel=0 KB.Size=UDim2.new(0,72,0,20) KB.Position=UDim2.new(1,-80,0.5,-10) KB.Font=Enum.Font.GothamBold KB.Text="—" KB.TextColor3=Text KB.TextSize=11 KB.ZIndex=4 Corner(KB,4)
    if not Registry.toggles[nm] then
        L.Text = (KC.Name or nm) .. " ❌"
        L.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
    BindButtons[nm] = KB
    KB.MouseButton1Click:Connect(function()
        listening = (listening == nm) and nil or nm
        for n in pairs(BindButtons) do bindLabel(n) end
    end)
    bindLabel(nm)
    return KB
end
function NT:AddRaw(height)
    local F=Instance.new("Frame") F.Parent=P F.BackgroundTransparency=1 F.BorderSizePixel=0 F.Size=UDim2.new(1,-4,0,height or 100) F.ZIndex=4
    return F
end
function NT:AddLabel(LC) local L=Instance.new("TextLabel") L.Parent=P L.BackgroundTransparency=1 L.Size=UDim2.new(1,-4,0,20) L.Font=Enum.Font.Gotham L.Text=LC.Text or "" L.TextColor3=TextDim L.TextSize=11 L.ZIndex=4 return L end
function NT:AddTextbox(BC)
    local BF=Instance.new("Frame") BF.Parent=P BF.BackgroundColor3=Elem BF.BorderSizePixel=0 BF.Size=UDim2.new(1,-4,0,44) BF.ZIndex=4 Corner(BF,6)
    local BL=Instance.new("TextLabel") BL.Parent=BF BL.BackgroundTransparency=1 BL.Size=UDim2.new(1,0,0,16) BL.Position=UDim2.new(0,8,0,3) BL.Font=Enum.Font.Gotham BL.Text=BC.Name or "Textbox" BL.TextColor3=TextDim BL.TextSize=11 BL.TextXAlignment=Enum.TextXAlignment.Left BL.ZIndex=4
    local BX=Instance.new("TextBox") BX.Parent=BF BX.BackgroundColor3=Color3.fromRGB(30,30,35) BX.BorderSizePixel=0 BX.Size=UDim2.new(1,-16,0,18) BX.Position=UDim2.new(0,8,0,21) BX.Font=Enum.Font.Gotham BX.PlaceholderText=BC.Placeholder or "" BX.Text="" BX.TextColor3=Text BX.TextSize=12 BX.TextXAlignment=Enum.TextXAlignment.Left BX.ZIndex=4 Corner(BX,4)
    BX.FocusLost:Connect(function(ep)
        if BC.Callback then BC.Callback(BX.Text,ep) end
        if ep and SaveHook and not Loading then SaveHook() end
    end)
    if BC.Callback and not BC.NoSave then
        Registry.boxes[BC.Name or "Textbox"] = {
            get = function() return BX.Text end,
            set = function(v)
                BX.Text = tostring(v)
                BC.Callback(BX.Text, true)
            end,
        }
    end
    return BX
end
return NT end
return W end
function Orion:Init() end
return Orion end)()

local Window=OrionLib:MakeWindow({Name="⚡ MAX Hub v2.1"}) OrionLib:Init()
local MainTab=Window:MakeTab({Name="🌾 Farm"})
local CombatTab=Window:MakeTab({Name="⚔️ Combat"})
local MoveTab=Window:MakeTab({Name="🏃 Move"})
local PlayersTab=Window:MakeTab({Name="👥 Players"})
local VisualsTab=Window:MakeTab({Name="👁 Visuals"})
local ValuesTab=Window:MakeTab({Name="💎 Values"})
local TradeTab=Window:MakeTab({Name="💱 Trade"})
local SettingsTab=Window:MakeTab({Name="⚙️ Settings"})
local SupportTab=Window:MakeTab({Name="💛 Support"})

local glassConnection = nil
local hoverConnections = {}
RUN.cleanups[#RUN.cleanups+1] = function()
    if glassConnection then glassConnection:Disconnect() glassConnection = nil end
    for _, conn in ipairs(hoverConnections) do pcall(function() conn:Disconnect() end) end
    hoverConnections = {}
end
local glassExtras = {}
local glassSaved = {}
local glassTarget = {}

local function glassKill()
    if glassConnection then glassConnection:Disconnect() glassConnection = nil end
    for _, c in ipairs(hoverConnections) do pcall(function() c:Disconnect() end) end
    hoverConnections = {}
    for _, o in ipairs(glassExtras) do pcall(function() o:Destroy() end) end
    glassExtras = {}
    for obj, t in pairs(glassSaved) do
        if obj and obj.Parent then pcall(function() obj.BackgroundTransparency = t end) end
    end
    glassSaved = {}
    glassTarget = {}
end
RUN.cleanups[#RUN.cleanups+1] = glassKill

local function applyGlassMode(enabled)
    getgenv().GlassModeEnabled = enabled

    local mainWin
    for _, gui in ipairs(game:GetService("CoreGui"):GetChildren()) do
        if gui.Name == "MAX Hub" or gui.Name == "MAXHub" then
            mainWin = gui:FindFirstChild("MainWindow")
            break
        end
    end
    if not mainWin then
        OrionLib:MakeNotification({Name="MAX Hub", Content="Window not found!", Time=2})
        return
    end

    glassKill()

    if not enabled then
        TweenService:Create(mainWin, TweenInfo.new(0.3), {BackgroundTransparency = 0}):Play()
        OrionLib:MakeNotification({Name="MAX Hub", Content="Lite Mode", Time=2})
        return
    end

    local TI = TweenInfo.new(0.35, Enum.EasingStyle.Quart)
    local function save(o, target)
        if glassSaved[o] == nil then glassSaved[o] = o.BackgroundTransparency end
        glassTarget[o] = target
        TweenService:Create(o, TI, {BackgroundTransparency = target}):Play()
    end

    save(mainWin, 0.15)

    for _, d in ipairs(mainWin:GetDescendants()) do
        if d:IsA("Frame") then
            local par = d.Parent
            local isHeader = par == mainWin and d.Size.Y.Scale == 0 and d.Size.Y.Offset == 32
            if d.Name == "SidePanel" or isHeader or (par and par:IsA("ScrollingFrame")) then
                save(d, 0.4)
            end
        end
    end

    local stroke = Instance.new("UIStroke")
    stroke.Name = "GlassStroke"
    stroke.Thickness = 0
    stroke.Transparency = 0.2
    stroke.Parent = mainWin
    table.insert(glassExtras, stroke)
    TweenService:Create(stroke, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Thickness = 1.5}):Play()

    local grad = Instance.new("UIGradient")
    grad.Name = "GlassGradient"
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 30)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(35, 25, 55)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 30, 75)),
    })
    grad.Rotation = 45
    grad.Parent = mainWin
    table.insert(glassExtras, grad)

    local sheen = Instance.new("Frame")
    sheen.Name = "GlassSheen"
    sheen.Parent = mainWin
    sheen.BackgroundColor3 = Color3.new(1, 1, 1)
    sheen.BackgroundTransparency = 0
    sheen.BorderSizePixel = 0
    sheen.Size = UDim2.new(1, 0, 1, 0)
    sheen.Position = UDim2.new(0, 0, 0, 0)
    sheen.ZIndex = 5
    sheen.Active = false
    local sg = Instance.new("UIGradient")
    sg.Rotation = 18
    sg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.40, 1),
        NumberSequenceKeypoint.new(0.50, 0.90),
        NumberSequenceKeypoint.new(0.60, 1),
        NumberSequenceKeypoint.new(1, 1),
    })
    sg.Parent = sheen
    table.insert(glassExtras, sheen)

    local rim = Instance.new("Frame")
    rim.Name = "GlassRim"
    rim.Parent = mainWin
    rim.BackgroundColor3 = Color3.new(1, 1, 1)
    rim.BackgroundTransparency = 0.5
    rim.BorderSizePixel = 0
    rim.Size = UDim2.new(1, -24, 0, 1)
    rim.Position = UDim2.new(0, 12, 0, 1)
    rim.ZIndex = 6
    rim.Active = false
    local rg = Instance.new("UIGradient")
    rg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    rg.Parent = rim
    table.insert(glassExtras, rim)

    for _, d in ipairs(mainWin:GetDescendants()) do
        local isBtn = d:IsA("TextButton")
        local isRow = d:IsA("Frame") and d.Parent and d.Parent:IsA("ScrollingFrame")
        if isBtn or isRow then
            local base = glassTarget[d]
            if base == nil then base = d.BackgroundTransparency end
            local hov = (base < 0.2) and (base + 0.2) or (base - 0.25)
            table.insert(hoverConnections, d.MouseEnter:Connect(function()
                TweenService:Create(d, TweenInfo.new(0.15), {BackgroundTransparency = hov}):Play()
            end))
            table.insert(hoverConnections, d.MouseLeave:Connect(function()
                TweenService:Create(d, TweenInfo.new(0.2), {BackgroundTransparency = base}):Play()
            end))
        end
    end

    local phase, acc = 0, 0
    glassConnection = RunService.RenderStepped:Connect(function(dt)
        phase = phase + dt
        acc = acc + dt
        if acc < 0.033 then return end
        acc = 0
        if not mainWin.Parent then glassKill() return end

        local pulse = (math.sin(phase * 2) + 1) / 2
        local h, s, v = OrionLib:GetAccent():ToHSV()
        stroke.Color = Color3.fromHSV(h, s, math.clamp(v + pulse * 0.3, 0, 1))
        stroke.Transparency = 0.4 - pulse * 0.25
        grad.Rotation = 45 + math.sin(phase * 0.35) * 25
        sg.Offset = Vector2.new(((phase * 0.25) % 1) * 2 - 1, 0)
    end)

    mainWin.Size = UDim2.new(0, 0, 0, 0)
    TweenService:Create(mainWin, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Size = UDim2.new(0, 480, 0, 360)}):Play()
    OrionLib:MakeNotification({Name="MAX Hub", Content="✦ Liquid Glass v2 ✦", Time=2})
end

local auraConnection = nil
local auraParticles = {}
local auraBeams = {}
local auraAttachments = {}
local wingColorConnection = nil

local function getWingColor()
    if getgenv().RainbowUIEnabled then
        return Color3.fromHSV((tick() * 0.2) % 1, 1, 1)
    else
        return OrionLib:GetAccent() or Color3.fromRGB(255, 215, 100)
    end
end

local function updateWingColors()
    local color = getWingColor()
    for _, beam in ipairs(auraBeams) do
        if beam and beam.Parent then
            beam.Color = ColorSequence.new(color, color)
        end
    end
end

local function createAngelAura()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if auraConnection then auraConnection:Disconnect() auraConnection = nil end
    if wingColorConnection then wingColorConnection:Disconnect() wingColorConnection = nil end
    for _, obj in ipairs(auraBeams) do if obj and obj.Parent then obj:Destroy() end end
    for _, obj in ipairs(auraAttachments) do if obj and obj.Parent then obj:Destroy() end end
    auraBeams = {} auraAttachments = {}

    local goldColor = Color3.fromRGB(255, 215, 100)
    local positions = {
        {Vector3.new(1.5, 1.5, 1), Vector3.new(4, 3, 1)},
        {Vector3.new(1.5, 1, 1), Vector3.new(4.5, 1.5, 1)},
        {Vector3.new(1.5, 0.5, 1), Vector3.new(3.5, 0, 1)}
    }
    for side = -1, 1, 2 do
        for i, pos in ipairs(positions) do
            local a1 = Instance.new("Attachment", hrp)
            a1.Position = Vector3.new(side * pos[1].X, pos[1].Y, pos[1].Z)
            table.insert(auraAttachments, a1)
            local a2 = Instance.new("Attachment", hrp)
            a2.Position = Vector3.new(side * pos[2].X, pos[2].Y, pos[2].Z)
            table.insert(auraAttachments, a2)
            local beam = Instance.new("Beam")
            beam.Attachment0 = a1 beam.Attachment1 = a2
            beam.Width0 = 1.5 beam.Width1 = 0.3
            beam.Color = ColorSequence.new(goldColor, goldColor)
            beam.Transparency = NumberSequence.new(0.4)
            beam.LightEmission = 1 beam.FaceCamera = true
            beam.Parent = hrp
            table.insert(auraBeams, beam)
        end
    end

    local pulsePhase = 0
    auraConnection = RunService.Heartbeat:Connect(function(dt)
        if not char or not char.Parent then
            if auraConnection then auraConnection:Disconnect() auraConnection = nil end
            if wingColorConnection then wingColorConnection:Disconnect() wingColorConnection = nil end
            for _, obj in ipairs(auraBeams) do if obj and obj.Parent then obj:Destroy() end end
            for _, obj in ipairs(auraAttachments) do if obj and obj.Parent then obj:Destroy() end end
            auraBeams = {} auraAttachments = {}
            return
        end
        pulsePhase = pulsePhase + dt * 2
        local pulse = (math.sin(pulsePhase) + 1) / 2
        local baseColor = getWingColor()
        local pulsedColor = baseColor:Lerp(Color3.new(1,1,1), pulse * 0.3)
        for _, beam in ipairs(auraBeams) do
            if beam and beam.Parent then
                beam.Color = ColorSequence.new(pulsedColor, pulsedColor)
            end
        end
    end)

    wingColorConnection = RunService.RenderStepped:Connect(function()
        if getgenv().RainbowUIEnabled then
            local rainbowColor = Color3.fromHSV((tick() * 0.2) % 1, 1, 1)
            for _, beam in ipairs(auraBeams) do
                if beam and beam.Parent then
                    beam.Color = ColorSequence.new(rainbowColor, rainbowColor)
                end
            end
        end
    end)
end

local function removeAngelAura()
    if auraConnection then auraConnection:Disconnect() auraConnection = nil end
    if wingColorConnection then wingColorConnection:Disconnect() wingColorConnection = nil end
    for _, obj in ipairs(auraBeams) do if obj and obj.Parent then obj:Destroy() end end
    for _, obj in ipairs(auraAttachments) do if obj and obj.Parent then obj:Destroy() end end
    auraBeams = {} auraAttachments = {}
end

RUN.cleanups[#RUN.cleanups+1] = removeAngelAura

ValuesTab:AddLabel({Text="💎 VALUES"}) local StatusLabel=ValuesTab:AddLabel({Text="Click Sync"}) local ResultLabel=ValuesTab:AddLabel({Text=" "})
local function syncPrices() StatusLabel.Text="Syncing..." task.spawn(function() local s,r=pcall(function() return game:HttpGet(apiBase.."/values") end) if s and r then local s2,d=pcall(function() return HttpService:JSONDecode(r) end) if s2 and d then onlineItems={} local count=0 if d.items and type(d.items)=="table" then for k,v in pairs(d.items) do if type(v)=="table" and v.name then onlineItems[k:lower()]=v count=count+1 end end isLoaded=true StatusLabel.Text="✅ "..count.." skins!" elseif type(d)=="table" then for k,v in pairs(d) do if type(v)=="table" and v.name then onlineItems[k:lower()]=v count=count+1 end end isLoaded=true StatusLabel.Text="✅ "..count.." skins!" else StatusLabel.Text="❌ Format" end else StatusLabel.Text="❌ JSON" end else StatusLabel.Text="❌ Offline" end end) end
ValuesTab:AddButton({Name="Sync",Callback=syncPrices}) ValuesTab:AddTextbox({Name="Search",Placeholder="chroma fang...",Callback=function(t,ep) if not ep or t=="" then return end local q=t:lower():gsub(" ",""):gsub("'","") if isLoaded and onlineItems[q] then ResultLabel.Text="🎯 "..onlineItems[q].name.." | "..onlineItems[q].supreme return end if isLoaded then for k,i in pairs(onlineItems) do if k:find(q) or (i.name and i.name:lower():find(t:lower())) then ResultLabel.Text="🎯 "..i.name.." | "..i.supreme return end end end ResultLabel.Text="❌" end}) task.delay(math.random() * 5, syncPrices)

TradeTab:AddLabel({Text="💱 TRADE"}) local TradeResultLabel=TradeTab:AddLabel({Text=" "})
local function getItemValue(n, tag)
    if not n then return 0, "?" end
    local function norm(s) return (tostring(s):lower():gsub("[%s']", "")) end
    local cn = norm(n)

    local function cv(v)
        if not v then return 0 end
        if type(v) == "number" then return v end
        local digits = (tostring(v):gsub("%D", ""))
        return tonumber(digits) or 0
    end

    if not isLoaded then return 0, n end

    if tag == "FX" then
        local it = onlineItems["chroma" .. cn]
        if it then return cv(it.supreme), it.name end
    end

    local it = onlineItems[cn]
    if it then return cv(it.supreme), it.name end

    local best, bestLen
    for k, i in pairs(onlineItems) do
        if type(i) == "table" and i.name
            and (k:find(cn, 1, true) or norm(i.name):find(cn, 1, true)) then
            if not bestLen or #k < bestLen then best, bestLen = i, #k end
        end
    end
    if best then return cv(best.supreme), best.name end
    return 0, n
end
local function scanTrade() TradeResultLabel.Text="" task.wait(0.05) if not isLoaded then TradeResultLabel.Text="❌ Sync!" return end TradeResultLabel.Text="Scanning..." task.spawn(function() local pg=LocalPlayer:FindFirstChild("PlayerGui") local tg=pg and (pg:FindFirstChild("TradeGUI") or pg:FindFirstChild("TradeGUI_Phone")) if not tg then TradeResultLabel.Text="❌ No trade!" return end local tr=tg:FindFirstChild("Container") and tg.Container:FindFirstChild("Trade") if not tr then TradeResultLabel.Text="❌ Error!" return end local yf=tr:FindFirstChild("YourOffer") local tff=tr:FindFirstChild("TheirOffer") if not yf or not tff then TradeResultLabel.Text="❌ Slots!" return end local mt,tt=0,0 local ml,tl={},{} local yc=yf:FindFirstChild("Slots") or yf local tc=tff:FindFirstChild("Slots") or tff for _,s in ipairs(yc:GetChildren()) do if s:IsA("Frame") and s.Name=="Container" then local iname=nil local tag=nil for _,c in ipairs(s:GetDescendants()) do if c.Name=="Label" and c.Text~="" and c.Text~="Loading" and c.Text~=".." then iname=c.Text end if c.Name=="TagName" and c.Text~="" then tag=c.Text end end if iname then local v,cn=getItemValue(iname,tag) mt=mt+v table.insert(ml,cn..": "..v) end end end for _,s in ipairs(tc:GetChildren()) do if s:IsA("Frame") and s.Name=="Container" then local iname=nil local tag=nil for _,c in ipairs(s:GetDescendants()) do if c.Name=="Label" and c.Text~="" and c.Text~="Loading" and c.Text~=".." then iname=c.Text end if c.Name=="TagName" and c.Text~="" then tag=c.Text end end if iname then local v,cn=getItemValue(iname,tag) tt=tt+v table.insert(tl,cn..": "..v) end end end local rp="YOU: "..mt.." | THEM: "..tt if mt>tt then rp=rp.." | ❌ -"..(mt-tt) elseif tt>mt then rp=rp.." | ✅ +"..(tt-mt) else rp=rp.." | 🤝" end TradeResultLabel.TextWrapped = true
TradeResultLabel.TextYAlignment = Enum.TextYAlignment.Top
TradeResultLabel.Text = rp .. "\n\nYOU:\n" .. table.concat(ml, "\n") .. "\n\nTHEM:\n" .. table.concat(tl, "\n")
TradeResultLabel.Size = UDim2.new(1, -4, 0, 15 * (#ml + #tl + 6)) end) end
TradeTab:AddButton({Name="Scan",Callback=scanTrade})

local function smoothTeleport(tgt) local c=LocalPlayer.Character local h=c and c:FindFirstChild("HumanoidRootPart") if not h then return end local tw=TweenService:Create(h,TweenInfo.new(math.clamp((h.Position-tgt.Position).Magnitude/25,0.3,4),Enum.EasingStyle.Linear),{CFrame=tgt}) tw:Play() return tw end
local function teleportToLobby() local c=LocalPlayer.Character local h=c and c:FindFirstChild("HumanoidRootPart") if not h then return end local l=workspace:FindFirstChild("Lobby") or workspace:FindFirstChild("LobbyWorkspace") if l then local s=l:FindFirstChildWhichIsA("SpawnLocation") or l:FindFirstChild("Spawn") or l:FindFirstChildWhichIsA("BasePart") if s then smoothTeleport(s.CFrame+Vector3.new(0,4,0)) return end end smoothTeleport(CFrame.new(-108,134,-12)) end

local function gmh()
    for _,p in ipairs(Players:GetPlayers()) do
        if p==LocalPlayer then continue end
        local pc=p.Character
        local pb=p:FindFirstChild("Backpack")
        if pc and (pc:FindFirstChild("Knife") or (pb and pb:FindFirstChild("Knife"))) then
            local h=pc:FindFirstChild("Head")
            if h then return h,pc end
        end
    end
    return nil,nil
end
local function iv(h,tc) if not h or not tc then return false end local o=Camera.CFrame.Position local d=(h.Position-o).Unit*500 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={LocalPlayer.Character,tc} local rr=workspace:Raycast(o,d,rp) return not (rr and rr.Instance and rr.Instance.CanCollide and not rr.Instance:IsDescendantOf(tc)) end
local function autoShotFire() local c=LocalPlayer.Character local t=c and c:FindFirstChildOfClass("Tool") if not t or t.Name~="Gun" then return end local h,tc=gmh() if not h then return end if iv(h,tc) then local handle=t:FindFirstChild("Handle") if handle then local oldCFrame=handle.CFrame handle.CFrame=CFrame.new(handle.Position,h.Position) t:Activate() task.defer(function() if handle and handle.Parent then handle.CFrame=oldCFrame end end) else t:Activate() end end end

local function applyHighlight(p,c,en,tag) local ch=p.Character if not ch then return end local hl=ch:FindFirstChild("MAXHubHighlight") local bgui=ch:FindFirstChild("MAXHubBillboard") if not en then if hl then hl:Destroy() end if bgui then bgui:Destroy() end return end if not hl then hl=Instance.new("Highlight") hl.Name="MAXHubHighlight" hl.OutlineTransparency=0.2 hl.FillTransparency=0.6 hl.Parent=ch end hl.FillColor=c hl.OutlineColor = tag and Color3.fromRGB(0,255,255) or Color3.new(1,1,1) local hrp=ch:FindFirstChild("HumanoidRootPart") if not hrp then return end if not bgui then bgui=Instance.new("BillboardGui") bgui.Name="MAXHubBillboard" bgui.Size=UDim2.new(0,160,0,40) bgui.AlwaysOnTop=true bgui.ExtentsOffset=Vector3.new(0,3,0) bgui.Parent=ch local tl=Instance.new("TextLabel") tl.Name="InfoLabel" tl.Size=UDim2.new(1,0,1,0) tl.BackgroundTransparency=1 tl.Font=Enum.Font.GothamBold tl.TextSize=13 tl.TextStrokeTransparency=0.3 tl.TextStrokeColor3=Color3.new(0,0,0) tl.Parent=bgui end local myHRP=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") if myHRP and bgui:FindFirstChild("InfoLabel") then local dist=math.floor((hrp.Position-myHRP.Position).Magnitude) local rn="Innocent" if c==Color3.fromRGB(255,0,0) then rn="MURDER" elseif c==Color3.fromRGB(0,0,255) then rn="SHERIFF" elseif c==Color3.fromRGB(0,255,255) then rn="HUB" end local nameLine=(tag and (tag.." ") or "")..p.Name bgui.InfoLabel.TextColor3=c bgui.InfoLabel.Text=nameLine.."\n["..rn.." | "..dist.."m]" end end
local playerColors={} task.spawn(function() while RUN.alive() and task.wait(0.3) do if not getgenv().RoleESPEnabled and not getgenv().PlayerESPEnabled then table.clear(playerColors) continue end for _,p in ipairs(Players:GetPlayers()) do if p==LocalPlayer then continue end if getgenv().RoleESPEnabled then local ch=p.Character local b=p:FindFirstChild("Backpack") if (ch and ch:FindFirstChild("Knife")) or (b and b:FindFirstChild("Knife")) then playerColors[p]=Color3.fromRGB(255,0,0) elseif (ch and ch:FindFirstChild("Gun")) or (b and b:FindFirstChild("Gun")) then playerColors[p]=Color3.fromRGB(0,0,255) else playerColors[p]=Color3.fromRGB(0,255,0) end elseif getgenv().PlayerESPEnabled then playerColors[p]=Color3.fromRGB(255,255,0) end end end end)
local lastESP = 0
local hubUserIds = {}
RUN.track(RunService.RenderStepped:Connect(function()
    if getgenv().RainbowUIEnabled then
        OrionLib:ChangeThemeColor(Color3.fromHSV((tick() * 0.2) % 1, 1, 1))
    end
    if getgenv().PlayerESPEnabled or getgenv().RoleESPEnabled or getgenv().HubUsersESPEnabled then
        local now = tick()
        if now - lastESP < 0.2 then return end
        lastESP = now
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer then continue end
            local ch = p.Character
            if ch and ch:FindFirstChild("HumanoidRootPart") then
                local isHub = hubUserIds[p.UserId] == true
                local col = playerColors[p]
                if not col and isHub then col = Color3.fromRGB(0, 255, 255) end
                if col then
                    applyHighlight(p, col, true, isHub and "⚡MAX" or nil)
                end
            end
        end
    end
end))
local function clearAllESP() for _,p in ipairs(Players:GetPlayers()) do applyHighlight(p,nil,false) end for _,v in ipairs(workspace:GetDescendants()) do if v.Name=="GunDrop" then if v:FindFirstChild("GunMAXHighlight") then v.GunMAXHighlight:Destroy() end end end end
local activeGunHighlights = {}
local function setupGunRainbow(gun) if not gun or not gun.Parent then return end local jointPart = gun:IsA("BasePart") and gun or gun:FindFirstChildWhichIsA("BasePart") or gun:FindFirstChild("Normal") if not jointPart then return end local highlight = gun:FindFirstChild("GunMAXHighlight") or Instance.new("Highlight") highlight.Name = "GunMAXHighlight" highlight.OutlineColor = Color3.fromRGB(255, 255, 255) highlight.OutlineTransparency = 0.1 highlight.FillTransparency = 0.3 highlight.Enabled = getgenv().GunESPEnabled highlight.Parent = gun activeGunHighlights[gun] = highlight if getgenv().AutoGrabGun and not grabDebounce then grabDebounce = true task.spawn(function() local c = LocalPlayer.Character local hrp = c and c:FindFirstChild("HumanoidRootPart") if hrp and jointPart and jointPart.Parent then local orig = hrp.CFrame hrp.CFrame = jointPart.CFrame + Vector3.new(0, 2, 0) task.wait(0.15) hrp.CFrame = orig OrionLib:MakeNotification({Name="MAX Hub", Content="Gun grabbed!", Time=2}) end task.wait(3.5) grabDebounce = false end) end end
RUN.track(workspace.DescendantAdded:Connect(function(descendant) if descendant.Name == "GunDrop" then task.wait(0.1) setupGunRainbow(descendant) end end))
RUN.track(workspace.DescendantRemoving:Connect(function(descendant) if descendant.Name == "GunDrop" then activeGunHighlights[descendant] = nil end end))
for _, obj in ipairs(workspace:GetDescendants()) do if obj.Name == "GunDrop" then setupGunRainbow(obj) end end
task.spawn(function() while RUN.alive() and task.wait(0.1) do if getgenv().GunESPEnabled then local hue = (tick() * 0.15) % 1 local rainbowColor = Color3.fromHSV(hue, 1, 1) for gun, highlight in pairs(activeGunHighlights) do if highlight and highlight.Parent then highlight.Enabled = true highlight.FillColor = rainbowColor else activeGunHighlights[gun] = nil end end else for gun, highlight in pairs(activeGunHighlights) do if highlight and highlight.Parent then highlight.Enabled = false end end end end end)

getgenv().FarmSpeed = 30
getgenv().FarmHeight = 0

local farmConn = nil
local noclipConn = nil
local farmCoin = nil
local farmContainer = nil
local lastScan = 0
local holdUntil = 0
local pickTime = 0
local pickLimit = 0
getgenv().FarmDebug = false

local lastDbg = 0
local virtPos = nil
local coinStart = nil
local tried = setmetatable({}, { __mode = "k" })
local banned = setmetatable({}, { __mode = "k" })

local function findContainer()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "CoinContainer" then
            return obj
        end
    end
end

local function pickCoin(hrp)
    if not (farmContainer and farmContainer.Parent) then
        local st = getgenv().MAXState
        if st and st.container then
            farmContainer = st.container()
        else
            if tick() - lastScan < 1 then return nil end
            lastScan = tick()
            farmContainer = findContainer()
        end
        if not farmContainer then return nil end
    end

    local best, bestDist
    local now = tick()
    for _, coin in ipairs(farmContainer:GetChildren()) do
        if coin:IsA("BasePart")
            and (not tried[coin] or now - tried[coin] > 3)
            and not (banned[coin] and banned[coin] > now) then
            local d = (coin.Position - hrp.Position).Magnitude
            if not bestDist or d < bestDist then
                best, bestDist = coin, d
            end
        end
    end
    return best, bestDist
end

local function stopAutoFarm()
    getgenv().AutoFarmEnabled = false
    if farmConn then
        farmConn:Disconnect()
        farmConn = nil
    end
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    farmCoin = nil
    holdUntil = 0
    virtPos = nil

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

RUN.cleanups[#RUN.cleanups+1] = stopAutoFarm

local function startAutoFarm()
    if farmConn then farmConn:Disconnect() end
    if noclipConn then noclipConn:Disconnect() end
    farmCoin = nil
    holdUntil = 0
    virtPos = nil

    noclipConn = RunService.Stepped:Connect(function()
        if not getgenv().AutoFarmEnabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)

    farmConn = RunService.Heartbeat:Connect(function(dt)
        if not getgenv().AutoFarmEnabled then return end

        local st = getgenv().MAXState
        if st and st.farmPaused then

            if not st.flinging then
                local pc = LocalPlayer.Character
                local ph = pc and pc:FindFirstChild("HumanoidRootPart")
                if ph then ph.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
            end
            return
        end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then
            farmCoin = nil
            return
        end

        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero

        if not (farmCoin and farmCoin.Parent) then
            holdUntil = 0
            local coin, d = pickCoin(hrp)
            farmCoin = coin
            if not farmCoin then
                virtPos = nil
                return
            end
            coinStart = farmCoin.Position
            local speed = math.max(tonumber(getgenv().FarmSpeed) or 30, 1)
            pickTime = tick()
            pickLimit = (d or 0) / speed + 2
        end

        if holdUntil == 0 and tick() - pickTime > pickLimit then
            tried[farmCoin] = tick()
            farmCoin = nil
            return
        end

        local target = farmCoin.Position + Vector3.new(0, tonumber(getgenv().FarmHeight) or 0, 0)
        local speed = math.max(tonumber(getgenv().FarmSpeed) or 30, 1)
        local rot = hrp.CFrame - hrp.CFrame.Position

        if not virtPos or (virtPos - hrp.Position).Magnitude > 15 then
            virtPos = hrp.Position
        end

        local delta = target - virtPos
        local dist = delta.Magnitude
        local step = speed * dt

        if dist <= step then

            virtPos = target
            hrp.CFrame = CFrame.new(target) * rot

            if holdUntil == 0 then
                holdUntil = tick() + 0.06
                local coin = farmCoin

                if st and st.onArrive then st.onArrive(coin) end
                task.spawn(function()
                    pcall(function()
                        if firetouchinterest then
                            firetouchinterest(hrp, coin, 0)
                            task.wait()
                            firetouchinterest(hrp, coin, 1)
                        end
                    end)
                end)
            elseif tick() >= holdUntil then
                tried[farmCoin] = tick()
                farmCoin = nil
                holdUntil = 0
            end
        else

            virtPos = virtPos + delta.Unit * step
            hrp.CFrame = CFrame.new(virtPos) * rot
        end
    end)
end

MainTab:AddToggle({
    Name = "Auto Farm Coins",
    Default = false,
    Callback = function(v)
        getgenv().AutoFarmEnabled = v
        if v then
            if not firetouchinterest then
                OrionLib:MakeNotification({
                    Name = "Auto Farm",
                    Content = "Executor без firetouchinterest: монеты не соберутся",
                    Time = 5
                })
            end
            startAutoFarm()
        else
            stopAutoFarm()
        end
    end
})

MainTab:AddTextbox({
    Name = "Farm Speed (30 = test)",
    Placeholder = "5-1000",
    Callback = function(t, enterPressed)
        if enterPressed and tonumber(t) then
            getgenv().FarmSpeed = math.clamp(tonumber(t), 5, 1000)
        end
    end
})

MainTab:AddTextbox({
    Name = "Farm Height (0 = on coin)",
    Placeholder = "-10 to 0",
    Callback = function(t, enterPressed)
        if enterPressed and tonumber(t) then
            getgenv().FarmHeight = math.clamp(tonumber(t), -10, 0)
        end
    end
})
do
    local function setLowPower(v)
        pcall(function() RunService:Set3dRenderingEnabled(not v) end)
        pcall(function() if setfpscap then setfpscap(v and 20 or 60) end end)
        pcall(function()
            settings().Rendering.QualityLevel = v and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
        end)
    end
    RUN.cleanups[#RUN.cleanups+1] = function() setLowPower(false) end

    MainTab:AddToggle({
        Name = "Low Power (мульти-окна)",
        Default = false,
        Callback = setLowPower
    })
end

getgenv().MAXState = getgenv().MAXState or {}
getgenv().FlySpeedMultiplier = getgenv().FlySpeedMultiplier or 1

function toggleNoClip()
    local S = getgenv().MAXState
    if S.noclipConn then
        S.noclipConn:Disconnect()
        S.noclipConn = nil
    end
    if not getgenv().NoClipEnabled then return end

    S.noclipConn = game:GetService("RunService").Stepped:Connect(function()
        if not getgenv().NoClipEnabled then return end
        local char = game:GetService("Players").LocalPlayer.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
end

getgenv().FlySpeed = getgenv().FlySpeed or 60

local function flyCleanup()
    local S = getgenv().MAXState
    if S.flyConn then pcall(function() S.flyConn:Disconnect() end) S.flyConn = nil end
    if S.flyBV then pcall(function() S.flyBV:Destroy() end) S.flyBV = nil end
    if S.flyBG then pcall(function() S.flyBG:Destroy() end) S.flyBG = nil end
    S.flyPos, S.flyVel = nil, nil
    local c = LocalPlayer.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if hrp then
        for _, n in ipairs({ "MAXFlyVel", "MAXFlyGyro" }) do
            local o = hrp:FindFirstChild(n)
            if o then o:Destroy() end
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end
RUN.cleanups[#RUN.cleanups+1] = flyCleanup

function enableFly()
    flyCleanup()
    if not getgenv().FlyEnabled then return end

    local S = getgenv().MAXState
    local UIS = UserInputService

    S.flyConn = RunService.RenderStepped:Connect(function()
        if not getgenv().FlyEnabled then flyCleanup() return end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end

        local bv, bg = S.flyBV, S.flyBG

        if not (bv and bv.Parent == hrp) then
            if bv then pcall(function() bv:Destroy() end) end
            bv = Instance.new("BodyVelocity")
            bv.Name = "MAXFlyVel"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.P = 9e4
            bv.Velocity = Vector3.zero
            bv.Parent = hrp
            S.flyBV = bv
        end

        if not (bg and bg.Parent == hrp) then
            if bg then pcall(function() bg:Destroy() end) end
            bg = Instance.new("BodyGyro")
            bg.Name = "MAXFlyGyro"
            bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            bg.P = 9e4
            bg.D = 500
            bg.CFrame = hrp.CFrame
            bg.Parent = hrp
            S.flyBG = bg
        end

        hum.PlatformStand = true

        local cf = workspace.CurrentCamera.CFrame
        local dir = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            dir = dir - Vector3.new(0, 1, 0)
        end

        local speed = math.clamp(tonumber(getgenv().FlySpeed) or 60, 1, 500)
        bv.Velocity = (dir.Magnitude > 0) and (dir.Unit * speed) or Vector3.zero

        local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
        if flat.Magnitude > 0.01 then
            bg.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
        end
    end)
end
function setTime(mode)
    local hours = { morning = 7, day = 14, evening = 18.5, night = 0 }
    local t = hours[mode]
    if t then
        game:GetService("Lighting").ClockTime = t
    end
end

getgenv().MAXState = getgenv().MAXState or {}
local S = getgenv().MAXState
getgenv().BagSize = getgenv().BagSize or 40

S.pending = setmetatable({}, { __mode = "k" })
S.collected = 0
S.failStreak = 0
S.phase = "farming"
S.farmPaused = false


function S.enabled()
    return getgenv().AutoFarmEnabled and (getgenv().AutoEndRound or getgenv().AutoReset)
end

function S.container()
    local c = S.cont
    if c and c.Parent then return c end
    S.cont = nil
    local now = tick()
    if now - (S.lastScan or 0) < 1 then return nil end
    S.lastScan = now

    for _, m in ipairs(workspace:GetChildren()) do
        local f = m:FindFirstChild("CoinContainer")
        if f then S.cont = f return f end
    end

    if now - (S.lastDeep or 0) > 5 then
        S.lastDeep = now
        for _, o in ipairs(workspace:GetDescendants()) do
            if o.Name == "CoinContainer" then S.cont = o return o end
        end
    end
    return nil
end

function S.active()
    return S.enabled() and S.container() ~= nil
end

function S.me()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then
        return char, hum, hrp
    end
    return nil
end

function S.role()
    local c = LocalPlayer.Character
    local b = LocalPlayer:FindFirstChild("Backpack")
    if (c and c:FindFirstChild("Knife")) or (b and b:FindFirstChild("Knife")) then return "murderer" end
    if (c and c:FindFirstChild("Gun")) or (b and b:FindFirstChild("Gun")) then return "sheriff" end
    return "innocent"
end

function S.murderer()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local c = p.Character
            local b = p:FindFirstChild("Backpack")
            if (c and c:FindFirstChild("Knife")) or (b and b:FindFirstChild("Knife")) then
                return p, c
            end
        end
    end
    return nil, nil
end

function S.alive(plr)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") ~= nil
end

function S.inMap(pos)
    local cont = S.container()
    local map = cont and cont.Parent
    if map and map:IsA("Model") then
        local ok, cf, size = pcall(map.GetBoundingBox, map)
        if ok and cf and size then
            local rel = cf:PointToObjectSpace(pos)
            return math.abs(rel.X) <= size.X / 2 + 80
                and math.abs(rel.Y) <= size.Y / 2 + 80
                and math.abs(rel.Z) <= size.Z / 2 + 80
        end
    end
    return true
end

function S.equip(name)
    local char, hum = S.me()
    if not char then return nil end
    local tool = char:FindFirstChild(name)
    if not tool then
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local t = bp and bp:FindFirstChild(name)
        if t then
            hum:EquipTool(t)
            task.wait(0.15)
        end
    end
    return char:FindFirstChild(name)
end

function S.nextVictim(skip)
    local _, _, myHrp = S.me()
    if not myHrp then return nil end
    local best, bestD
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and not skip[p] and S.alive(p) then
            local hrp = p.Character.HumanoidRootPart
            if S.inMap(hrp.Position) then
                local d = (hrp.Position - myHrp.Position).Magnitude
                if not bestD or d < bestD then
                    best, bestD = p, d
                end
            end
        end
    end
    return best
end

function S.sig(coin)
    return {
        tr = coin.Transparency,
        ct = coin.CanTouch,
        tt = coin:FindFirstChildWhichIsA("TouchTransmitter") ~= nil,
        n = #coin:GetDescendants(),
        pos = coin.Position,
    }
end

function S.changed(coin, sig)
    if not coin.Parent then return true end
    return coin.Transparency ~= sig.tr
        or coin.CanTouch ~= sig.ct
        or (coin:FindFirstChildWhichIsA("TouchTransmitter") ~= nil) ~= sig.tt
        or #coin:GetDescendants() ~= sig.n
        or (coin.Position - sig.pos).Magnitude > 3
end

function S.onArrive(coin)
    S.pending[coin] = { t = tick(), sig = S.sig(coin) }
end

function S.bagFull()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local bag = S.bag
    if not (bag and bag.Parent) then
        bag = nil
        if tick() - (S.bagScan or 0) > 3 then
            S.bagScan = tick()
            for _, o in ipairs(pg:GetDescendants()) do
                if o.Name == "CashBag" then bag = o break end
            end
            S.bag = bag
        end
    end
    if not bag then return nil end

    local full = bag:FindFirstChild("Full", true)
    if full and full:IsA("GuiObject") and full.Visible then return true end

    local coins = bag:FindFirstChild("Coins", true)
    if coins and (coins:IsA("TextLabel") or coins:IsA("TextButton")) then
        local n = tonumber(string.match(coins.Text, "%d+"))
        if n and n >= (tonumber(getgenv().BagSize) or 40) then return true end
    end
    return false
end

function S.bagCount()
    S.bagFull()
    local bag = S.bag
    if not (bag and bag.Parent) then return nil end
    local coins = bag:FindFirstChild("Coins", true)
    if coins and (coins:IsA("TextLabel") or coins:IsA("TextButton")) then
        return tonumber(string.match(coins.Text, "%d+"))
    end
    return nil
end

S.serverCount, S.serverMax = nil, nil
task.spawn(function()
    local RS = game:GetService("ReplicatedStorage")
    local ev
    for _ = 1, 10 do
        for _, o in ipairs(RS:GetDescendants()) do
            if o.Name == "CoinCollected" and o:IsA("RemoteEvent") then ev = o break end
        end
        if ev or not RUN.alive() then break end
        task.wait(1)
    end
    if not ev then return end
    RUN.track(ev.OnClientEvent:Connect(function(...)
        local a = { ... }
        local cur, mx = tonumber(a[2]), tonumber(a[3])
        if cur and mx and cur <= mx then
            S.serverCount, S.serverMax = cur, mx
        end
    end))
end)

function S.killAll()
    local knife = S.equip("Knife")
    if not knife then  return end

    local skip = {}
    local t0 = tick()
    while S.active() and tick() - t0 < 90 do
        local victim = S.nextVictim(skip)
        if not victim then break end

        local vt0 = tick()
        while S.active() and tick() - vt0 < 3 and S.alive(victim) do
            local _, _, myHrp = S.me()
            if not myHrp then return end
            local vh = victim.Character.HumanoidRootPart
            myHrp.CFrame = CFrame.lookAt(vh.Position - vh.CFrame.LookVector * 2, vh.Position)
            myHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            knife:Activate()
            task.wait(0.12)
        end
        if S.alive(victim) then skip[victim] = true end
    end
end

function S.shootMurdererClose()
    local gun = S.equip("Gun")
    if not gun then  return end
    local _, _, hrp0 = S.me()
    if not hrp0 then return end
    local origCF = hrp0.CFrame

    local t0, shots = tick(), 0
    while S.active() and tick() - t0 < 30 do
        local _, mc = S.murderer()
        local mhrp = mc and mc:FindFirstChild("HumanoidRootPart")
        local mhum = mc and mc:FindFirstChildOfClass("Humanoid")
        if not mhrp or not mhum or mhum.Health <= 0 then break end
        local _, _, hrp = S.me()
        if not hrp then return end

        local mp = mhrp.Position
        local look = mhrp.CFrame.LookVector
        local right = mhrp.CFrame.RightVector
        local cands = {
            mp - look * 12, mp + right * 12, mp - right * 12, mp + look * 12,
            mp - look * 25, mp + right * 25, mp - right * 25,
        }
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = { LocalPlayer.Character, mc }
        local best = cands[1]
        for _, c in ipairs(cands) do
            local from = c + Vector3.new(0, 2, 0)
            if not workspace:Raycast(from, mp - from, rp) then best = c break end
        end

        hrp.CFrame = CFrame.lookAt(best + Vector3.new(0, 2, 0), mp)
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        task.wait(0.12)
        local vel = mhrp.AssemblyLinearVelocity
        S.fireAt(gun, mhrp.Position + Vector3.new(vel.X, 0, vel.Z) * 0.15, ({2, 4, 3, 1, 5})[(shots % 5) + 1])
        shots = shots + 1
        task.wait(0.5)
    end

    local _, _, hrp = S.me()
    if hrp then hrp.CFrame = origCF end
end

function S.gunRemote(gun)
    local r = gun and gun:FindFirstChild("Shoot")
    if r and r:IsA("RemoteEvent") then return r end
    return nil
end

function S.fireAt(gun, pos, forceV)
    local char, hum, hrp = S.me()
    if not (char and hrp and gun) then return false end
    local rf = gun:FindFirstChild("Shoot")
    if not rf then return false end
    if gun.Parent ~= char then
        pcall(function() hum:EquipTool(gun) end)
        task.wait(0.15)
    end
    local v = forceV
    if not v then
        S.variant = ((S.variant or 0) % 5) + 1
        v = S.variant
    end
    local offsets = {
        Vector3.new(0, 0, 0), Vector3.new(0, 4, 6), Vector3.new(0, 8, 0),
        Vector3.new(6, 4, 0), Vector3.new(0, 15, 12),
    }
    local origin
    if v == 1 then
        local att = hrp:FindFirstChild("GunRaycastAttachment")
        origin = att and att.WorldCFrame or hrp.CFrame
    else
        origin = CFrame.lookAt(pos + offsets[v], pos)
    end
    pcall(function() rf:FireServer(origin, CFrame.new(pos)) end)

    return true
end

function S.shootMurderer()
    local gun = S.equip("Gun")
    if not gun then  return end
    local order = { 2, 4, 3, 1, 5 }
    local t0, shots = tick(), 0
    while S.active() and tick() - t0 < 120 do
        local _, mc = S.murderer()
        local mhrp = mc and mc:FindFirstChild("HumanoidRootPart")
        local mhum = mc and mc:FindFirstChildOfClass("Humanoid")
        if not mhrp or not mhum or mhum.Health <= 0 then return end
        if not S.me() then return end
        gun = S.equip("Gun") or gun
        local vel = mhrp.AssemblyLinearVelocity
        S.fireAt(gun, mhrp.Position + Vector3.new(vel.X, 0, vel.Z) * 0.15, order[(shots % #order) + 1])
        shots = shots + 1
        task.wait(0.6)
    end
end

function S.flingMurderer(targetChar)
    local deadline = tick() + 120
    while (S.active() or S.manualFling) and tick() < deadline do
        local mc = targetChar
        if not mc or not mc.Parent then
            local _, c = S.murderer()
            mc = c
        end
        local mh = mc and mc:FindFirstChildOfClass("Humanoid")
        if not mc or not mh or mh.Health <= 0 then break end

        if S.me() then
            S.flingOnce(mc)
            task.wait(0.2)
        else
            task.wait(0.3)
        end
    end
    S.flinging = false
end
function S.flingOnce(targetChar)
    local mc = targetChar
    if not mc then local _, c = S.murderer() mc = c end
    if not mc then return end
    local char, _, hrp = S.me()
    if not hrp then return end

    local origCF = hrp.CFrame
    local saved = {}
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            saved[part] = part.CustomPhysicalProperties
            part.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
        end
    end

    S.flinging = true
    local t0 = tick()
        while (S.active() or S.manualFling) and tick() - t0 < 25 do
        local _, _, myHrp = S.me()
        local mhrp = mc:FindFirstChild("HumanoidRootPart")
        local mhum = mc:FindFirstChildOfClass("Humanoid")
        if not myHrp or not mhrp or not mhum or mhum.Health <= 0 then break end

        myHrp.CFrame = mhrp.CFrame
        myHrp.AssemblyAngularVelocity = Vector3.new(0, 100000, 0)
        myHrp.AssemblyLinearVelocity = Vector3.new(100000, 100000, 100000)
        RunService.Heartbeat:Wait()
    end

    S.flinging = false

    local _, _, myHrp = S.me()
    if myHrp then
        myHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        myHrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        myHrp.CFrame = origCF
    end
    for part, props in pairs(saved) do
        if part.Parent then part.CustomPhysicalProperties = props end
    end
end

function S.reset()
    local _, hum = S.me()
    if hum then hum.Health = 0 end
end

function S.finish(reason)
    S.phase = "running"
    S.farmPaused = true

    task.spawn(function()
        if getgenv().AutoEndRound and S.me() then
            local role = S.role()
            local ok, err = pcall(function()
                if role == "murderer" then
                    S.killAll()
                elseif role == "sheriff" then
                    S.shootMurderer()
                else
                    S.flingMurderer()
                end
            end)
            S.flinging = false
            if not ok then  end
        end

        if getgenv().AutoReset and S.active() then
            S.reset()
        end
        S.phase = "done"
    end)
end

S.erRun = (S.erRun or 0) + 1

task.spawn(function()
    local run = S.erRun
    local lastCont = nil
    local emptySince = nil
    local lastPrint = 0

    while S.erRun == run do
        task.wait(0.4)

        if not S.enabled() then
            S.farmPaused = false
            S.phase = "farming"
            continue
        end

        local cont = S.container()
        if cont ~= lastCont then
            lastCont = cont
            S.collected = 0
            S.deadRun = false
            S.failStreak = 0
            S.serverCount = nil
            S.pending = setmetatable({}, { __mode = "k" })
            S.phase = "farming"
            S.farmPaused = false
            emptySince = nil
        end
        if not cont then continue end

        local now = tick()
        for coin, rec in pairs(S.pending) do
            if S.changed(coin, rec.sig) then
                S.collected = S.collected + 1
                S.failStreak = 0
                S.pending[coin] = nil
            elseif now - rec.t > 2.5 then
                S.failStreak = S.failStreak + 1
                S.pending[coin] = nil
            end
        end

        if S.phase == "farming" and S.me() then
            local coins = 0
            for _, c in ipairs(cont:GetChildren()) do
                if c:IsA("BasePart") then coins = coins + 1 end
            end
            if coins == 0 then
                emptySince = emptySince or now
            else
                emptySince = nil
            end

            local target = S.serverMax or tonumber(getgenv().BagSize) or 40
            local real = S.serverCount or S.bagCount()
            local guiState = S.bagFull()
            local full
            if real then
                full = real >= target
            else
                full = guiState == true or (guiState == nil and S.collected >= target)
            end
            local have = real or S.collected

            local stuck = have >= target * 0.7 and S.failStreak >= 8
            local noCoins = emptySince ~= nil and have > 0 and now - emptySince > 4

            if full or stuck or noCoins then
                local why = full and ("мешок полный (" .. tostring(have) .. "/" .. tostring(target) .. ")")
                    or stuck and ("монеты перестали собираться (" .. tostring(have) .. ")")
                    or ("монеты кончились (" .. tostring(have) .. ")")
S.finish(why)
            end
        end

        if S.phase == "farming" and not S.me() and getgenv().AutoEndRound and not S.deadRun then
            if S.role() ~= "murderer" and S.murderer() then
                S.deadRun = true
                S.phase = "running"
                S.farmPaused = true

                task.spawn(function()
                    pcall(S.flingMurderer)
                    S.flinging = false
                    S.phase = "done"
                end)
            end
        end
    end
end)

MainTab:AddToggle({
    Name = "Auto End Round",
    Default = false,
    Callback = function(v)
        getgenv().AutoEndRound = v
    end
})

MainTab:AddToggle({
    Name = "Auto Reset (full bag)",
    Default = false,
    Callback = function(v)
        getgenv().AutoReset = v
    end
})
function S.sheriff()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local c, b = p.Character, p:FindFirstChild("Backpack")
            if (c and c:FindFirstChild("Gun")) or (b and b:FindFirstChild("Gun")) then
                return p, c
            end
        end
    end
end
-- ===== COMBAT: та же логика, что в Auto End Round =====
getgenv().AutoShotRange = getgenv().AutoShotRange or 500
getgenv().KillAuraRange = getgenv().KillAuraRange or 25

task.spawn(function()
    local order = { 2, 4, 3, 1, 5 }
    local shots = 0
    while RUN.alive() do
        task.wait(0.6)
        if not getgenv().AutoShotEnabled then shots = 0 continue end
        if S.farmPaused then continue end

        local gun = S.equip("Gun")
        if not gun then continue end

        local _, mc = S.murderer()
        local mhrp = mc and mc:FindFirstChild("HumanoidRootPart")
        local mhum = mc and mc:FindFirstChildOfClass("Humanoid")
        if not mhrp or not mhum or mhum.Health <= 0 then continue end

        local _, _, myHrp = S.me()
        if not myHrp then continue end
        if (mhrp.Position - myHrp.Position).Magnitude > getgenv().AutoShotRange then continue end

        local vel = mhrp.AssemblyLinearVelocity
        local aim = mhrp.Position + Vector3.new(vel.X, 0, vel.Z) * 0.15
        S.fireAt(gun, aim, order[(shots % #order) + 1])
        shots = shots + 1
    end
end)

task.spawn(function()
    while RUN.alive() do
        task.wait(0.15)
        if not getgenv().KillAuraEnabled then continue end
        if S.farmPaused then continue end

        local _, _, myHrp = S.me()
        if not myHrp then continue end
        local knife = S.equip("Knife")
        if not knife then continue end

        local best, bestD
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and S.alive(p) then
                local hrp = p.Character.HumanoidRootPart
                local d = (hrp.Position - myHrp.Position).Magnitude
                if d <= getgenv().KillAuraRange and (not bestD or d < bestD) then
                    best, bestD = p, d
                end
            end
        end
        if not best then continue end

        local vh = best.Character.HumanoidRootPart
        local orig = myHrp.CFrame
        myHrp.CFrame = CFrame.lookAt(vh.Position - vh.CFrame.LookVector * 2, vh.Position)
        myHrp.AssemblyLinearVelocity = Vector3.zero
        knife:Activate()
        task.wait(0.1)
        local _, _, back = S.me()
        if back then back.CFrame = orig end
    end
end)
CombatTab:AddButton({
    Name = "Fling Sheriff (get gun)",
    Callback = function()
        local _, c = S.sheriff()
        if not c then return end
        task.spawn(function()
            S.manualFling = true
            pcall(S.flingMurderer, c)
            S.manualFling = false
            S.flinging = false
        end)
    end
})
CombatTab:AddButton({
    Name = "Fling Murderer",
    Callback = function()
        task.spawn(function()
            S.manualFling = true
            pcall(S.flingMurderer)
            S.manualFling = false
            S.flinging = false
        end)
    end
})
MainTab:AddButton({
    Name = "Server Hop",
    Callback = function()
        task.spawn(function()
        	task.wait(math.random() * 6)
            local TeleportService = game:GetService("TeleportService")
            local base = "https://games.roblox.com/v1/games/" .. game.PlaceId
                .. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"

            local function fetch(url)
                local ok, body = pcall(function() return game:HttpGet(url) end)
                if not ok or not body then
                    local req = (syn and syn.request) or http_request or request
                    if req then
                        local ok2, r = pcall(req, { Url = url, Method = "GET" })
                        if ok2 and r and r.Body then body, ok = r.Body, true end
                    end
                end
                if not ok or not body then return nil end
                local ok3, data = pcall(function() return HttpService:JSONDecode(body) end)
                return ok3 and data or nil
            end

            local list, cursor = {}, nil
            for _ = 1, 3 do
                local data = fetch(cursor and (base .. "&cursor=" .. cursor) or base)
                if not data or not data.data then

                    break
                end
                for _, sv in ipairs(data.data) do
                    if sv.id ~= game.JobId and sv.playing and sv.maxPlayers
                        and sv.playing < sv.maxPlayers - 1 then
                        table.insert(list, sv.id)
                    end
                end
                cursor = data.nextPageCursor
                if not cursor then break end
            end

            if #list == 0 then

                return
            end

            for attempt = 1, 5 do
                local id = list[math.random(#list)]

                local ok, err = pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer)
                end)
                if ok then return end

                task.wait(2)
            end
        end)
    end
})

getgenv().MAXTP = {}

getgenv().MAXTP.notify = function(text)
    pcall(function()
        OrionLib:MakeNotification({Name="MAX Hub", Content=text, Time=2})
    end)
end

getgenv().MAXTP.spawnsIn = function(root)
    local list = {}
    if not root then return list end
    for _, o in ipairs(root:GetDescendants()) do
        if o:IsA("BasePart") and (o:IsA("SpawnLocation") or string.find(string.lower(o.Name), "spawn")) then
            table.insert(list, o)
        end
    end
    return list
end

getgenv().MAXTP.above = function(part)
    return CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + 4, 0))
end

getgenv().MAXTP.lobby = function()
    local M = getgenv().MAXTP
    local S = getgenv().MAXState
    local c = LocalPlayer.Character
    local h = c and c:FindFirstChild("HumanoidRootPart")
    if not h then return end

    local cont = S and S.container and S.container()
    local map = cont and cont.Parent
    if map == workspace then map = nil end

    local real, named = {}, {}
    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("BasePart") then
            local isSpawn = o:IsA("SpawnLocation")
            local nm = string.find(string.lower(o.Name), "spawn") ~= nil
            if isSpawn or nm then
                local model = o:FindFirstAncestorOfClass("Model")
                local isChar = model and model:FindFirstChildOfClass("Humanoid")
                if not isChar and not (map and o:IsDescendantOf(map)) then
                    if isSpawn then table.insert(real, o) else table.insert(named, o) end
                end
            end
        end
    end

    if #real > 0 then
        smoothTeleport(M.above(real[math.random(#real)]))
    elseif getgenv().MAXLobbyCF then
        smoothTeleport(getgenv().MAXLobbyCF)
    elseif #named > 0 then
        smoothTeleport(M.above(named[math.random(#named)]))
    else
        M.notify("Lobby spawn not found")
    end
end

getgenv().MAXTP.map = function()
    local M = getgenv().MAXTP
    local S = getgenv().MAXState
    local c = LocalPlayer.Character
    local h = c and c:FindFirstChild("HumanoidRootPart")
    if not h then return end
    local cont = S and S.container and S.container()
    local map = cont and cont.Parent
    if not map or map == workspace then
        M.notify("Map not found (round not started?)")
        return
    end
    local list = M.spawnsIn(map)
    if #list > 0 then
        smoothTeleport(M.above(list[math.random(#list)]))
        return
    end
    for _, o in ipairs(cont:GetChildren()) do
        if o:IsA("BasePart") then
            smoothTeleport(CFrame.new(o.Position + Vector3.new(0, 3, 0)))
            return
        end
    end
    local ok, cf, size = pcall(map.GetBoundingBox, map)
    if ok and cf then
        smoothTeleport(CFrame.new(cf.Position + Vector3.new(0, size.Y / 2 + 5, 0)))
    end
end

-- запоминаем точку в лобби: пока карты нет и стоим на земле
task.spawn(function()
    while RUN.alive() and task.wait(3) do
        pcall(function()
            local c = LocalPlayer.Character
            local h = c and c:FindFirstChild("HumanoidRootPart")
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            if not h or not hum or hum.Health <= 0 then return end
            if hum.FloorMaterial == Enum.Material.Air then return end
            for _, m in ipairs(workspace:GetChildren()) do
                if m:FindFirstChild("CoinContainer") then return end
            end
            getgenv().MAXLobbyCF = h.CFrame
        end)
    end
end)

MoveTab:AddButton({Name="Teleport to Lobby",Callback=function() getgenv().MAXTP.lobby() end})
MoveTab:AddButton({Name="Teleport to Map",Callback=function() getgenv().MAXTP.map() end})
CombatTab:AddToggle({Name="Auto Shot (через стены)",Default=false,Callback=function(v) getgenv().AutoShotEnabled=v end})
CombatTab:AddTextbox({Name="Shot Range (500 = вся карта)",Placeholder="10-1000",Callback=function(t,ep) if ep and tonumber(t) then getgenv().AutoShotRange=math.clamp(tonumber(t),10,1000) end end})
CombatTab:AddToggle({Name="Kill Aura (TP за спину)",Default=false,Callback=function(v) getgenv().KillAuraEnabled=v end})
CombatTab:AddTextbox({Name="Aura Range (25)",Placeholder="5-60",Callback=function(t,ep) if ep and tonumber(t) then getgenv().KillAuraRange=math.clamp(tonumber(t),5,60) end end})
MainTab = MoveTab
MainTab:AddToggle({Name="Anti-Fling",Default=false,Callback=function(v) getgenv().AntiFlingEnabled=v if v then OrionLib:MakeNotification({Name="MAX Hub",Content="Anti-Fling ON!",Time=2}) else OrionLib:MakeNotification({Name="MAX Hub",Content="Anti-Fling OFF",Time=2}) end end})
MainTab:AddToggle({Name="Infinite Jumps",Default=false,Callback=function(v) toggleInfiniteJump(v) end})
MainTab:AddLabel({Text="SPEED & JUMP"})
MainTab:AddTextbox({Name="Speed",Placeholder="16",Callback=function(t,ep) if ep and tonumber(t) then getgenv().CurrentCustomSpeed=tonumber(t) local c=LocalPlayer.Character if c and c:FindFirstChildOfClass("Humanoid") then c:FindFirstChildOfClass("Humanoid").WalkSpeed=tonumber(t) end end end})
MainTab:AddButton({Name="Reset Speed",Callback=function() getgenv().CurrentCustomSpeed=defaultWalkSpeed local c=LocalPlayer.Character if c and c:FindFirstChildOfClass("Humanoid") then c:FindFirstChildOfClass("Humanoid").WalkSpeed=defaultWalkSpeed end end})
MainTab:AddTextbox({Name="Jump",Placeholder="50",Callback=function(t,ep) if ep and tonumber(t) then getgenv().CurrentCustomJump=tonumber(t) local c=LocalPlayer.Character if c and c:FindFirstChildOfClass("Humanoid") then c:FindFirstChildOfClass("Humanoid").UseJumpPower=true c:FindFirstChildOfClass("Humanoid").JumpPower=tonumber(t) end end end})
MainTab:AddButton({Name="Reset Jump",Callback=function() getgenv().CurrentCustomJump=defaultJumpPower local c=LocalPlayer.Character if c and c:FindFirstChildOfClass("Humanoid") then c:FindFirstChildOfClass("Humanoid").JumpPower=defaultJumpPower end end})
MoveTab:AddToggle({Name="Fly",Default=false,Callback=function(v) getgenv().FlyEnabled=v enableFly() end})
MoveTab:AddTextbox({Name="Fly Speed (60 = норм)",Placeholder="10-300",Callback=function(t,ep) if ep and tonumber(t) then getgenv().FlySpeed=math.clamp(tonumber(t),10,300) end end})
MoveTab:AddToggle({Name="NoClip",Default=false,Callback=function(v) getgenv().NoClipEnabled=v toggleNoClip() end})

VisualsTab:AddToggle({Name="Player ESP",Default=false,Callback=function(v) getgenv().PlayerESPEnabled=v if not v then clearAllESP() end end})
VisualsTab:AddToggle({Name="Role ESP",Default=false,Callback=function(v) getgenv().RoleESPEnabled=v if not v then clearAllESP() end end})
VisualsTab:AddToggle({Name="Gun Dropped ESP",Default=false,Callback=function(v) getgenv().GunESPEnabled=v if not v then clearAllESP() end end})
VisualsTab:AddToggle({Name="Auto Grab Gun",Default=false,Callback=function(v) getgenv().AutoGrabGun=v end})
VisualsTab:AddButton({Name="Teleport to Gun",Callback=function() local c=LocalPlayer.Character local hrp=c and c:FindFirstChild("HumanoidRootPart") if not hrp then return end for gun,_ in pairs(activeGunHighlights) do if gun and gun.Parent then local gp=gun:IsA("BasePart") and gun or gun:FindFirstChildWhichIsA("BasePart") or gun:FindFirstChild("Normal") if gp then local orig=hrp.CFrame hrp.CFrame=gp.CFrame+Vector3.new(0,2,0) task.wait(0.15) hrp.CFrame=orig OrionLib:MakeNotification({Name="MAX Hub",Content="Gun grabbed!",Time=2}) return end end end OrionLib:MakeNotification({Name="MAX Hub",Content="Gun not dropped!",Time=2}) end})
VisualsTab:AddLabel({Text="👼 AURAS"})
VisualsTab:AddToggle({Name="Angel Wings Aura",Default=false,Callback=function(v) getgenv().AngelAuraEnabled=v if v then createAngelAura() else removeAngelAura() end end})

SettingsTab:AddLabel({Text="🌫️ WORLD"})
SettingsTab:AddToggle({Name="Fullbright",Default=false,Callback=function(v) getgenv().FullbrightEnabled=v if not v then Lighting.Ambient=origAmbient Lighting.OutdoorAmbient=origOutdoorAmbient Lighting.Brightness=origBrightness Lighting.FogEnd=origFogEnd end end})
SettingsTab:AddLabel({Text="🕐 TIME OF DAY"})
SettingsTab:AddButton({Name="Morning",Callback=function() setTime("morning") end})
SettingsTab:AddButton({Name="Day",Callback=function() setTime("day") end})
SettingsTab:AddButton({Name="Evening",Callback=function() setTime("evening") end})
SettingsTab:AddButton({Name="Night",Callback=function() setTime("night") end})
SettingsTab:AddLabel({Text="🎨 UI THEME"})
SettingsTab:AddButton({Name="Blue",Callback=function() getgenv().RainbowUIEnabled=false OrionLib:ChangeThemeColor(Color3.fromRGB(100,150,255)) end})
SettingsTab:AddButton({Name="Red",Callback=function() getgenv().RainbowUIEnabled=false OrionLib:ChangeThemeColor(Color3.fromRGB(255,75,75)) end})
SettingsTab:AddButton({Name="Green",Callback=function() getgenv().RainbowUIEnabled=false OrionLib:ChangeThemeColor(Color3.fromRGB(50,220,120)) end})
SettingsTab:AddButton({Name="Purple",Callback=function() getgenv().RainbowUIEnabled=false OrionLib:ChangeThemeColor(Color3.fromRGB(180,80,255)) end})
SettingsTab:AddButton({Name="🌸 Pink",Callback=function() getgenv().RainbowUIEnabled=false OrionLib:MakeNotification({Name="MAX Hub",Content="Pink theme!",Time=1}) OrionLib:ChangeThemeColor(Color3.fromRGB(255,105,180)) end})
SettingsTab:AddButton({Name="🥇 Gold",Callback=function() getgenv().RainbowUIEnabled=false OrionLib:ChangeThemeColor(Color3.fromRGB(255,215,100)) end})
SettingsTab:AddToggle({Name="Rainbow UI",Default=false,Callback=function(v) getgenv().RainbowUIEnabled=v end})
SettingsTab:AddLabel({Text="🔮 GLASS MODE"})
SettingsTab:AddToggle({Name="Liquid Glass Theme",Default=false,Callback=function(v) applyGlassMode(v) end})
SettingsTab:AddLabel({Text="🚀 PERFORMANCE"})
SettingsTab:AddButton({Name="FPS Unlocker: ON",Callback=function() pcall(function() setfpscap(9999) end) OrionLib:MakeNotification({Name="MAX Hub",Content="FPS Unlocked!",Time=2}) end})
SettingsTab:AddButton({Name="FPS Unlocker: 60",Callback=function() pcall(function() setfpscap(60) end) OrionLib:MakeNotification({Name="MAX Hub",Content="FPS: 60",Time=2}) end})

do
    local label = SettingsTab:AddLabel({Text = "👥 Online: ..."})
    local sid = HttpService:GenerateGUID(false)

    local function ping()
                    local ok, res = pcall(function()
                local u = apiBase .. "/ping?id=" .. sid
                if getgenv().HubPresenceEnabled then
                    u = u .. "&uid=" .. tostring(LocalPlayer.UserId) .. "&job=" .. game.JobId
                end
                return game:HttpGet(u)
            end)
        if ok and res then
            local ok2, d = pcall(function() return HttpService:JSONDecode(res) end)
            if ok2 and type(d) == "table" and d.online then
                label.Text = "👥 Online: " .. tostring(d.online)
                return
            end
        end
        label.Text = "👥 Online: —"
    end

    task.spawn(function()
        while (not RUN) or RUN.alive() do
            ping()
            task.wait(60)
        end
    end)
end

local mainWindow = nil
local coreGui = game:GetService("CoreGui")
for _, gui in ipairs(coreGui:GetChildren()) do
    if gui.Name == "MAX Hub" or gui.Name == "MAXHub" then
        mainWindow = gui:FindFirstChild("MainWindow")
        break
    end
end

if mainWindow then

    local header = mainWindow:FindFirstChild("Frame") or mainWindow:GetChildren()[2]
    for _, child in ipairs(mainWindow:GetChildren()) do
        if child:IsA("Frame") and child.Size.Y.Scale == 0 and child.Size.Y.Offset == 32 then
            header = child
            break
        end
    end

    if header then
        local closeBtn = Instance.new("TextButton")
        closeBtn.Name = "CloseButton"
        closeBtn.Parent = header
        closeBtn.Size = UDim2.new(0, 24, 0, 24)
        closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
        closeBtn.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
        closeBtn.BorderSizePixel = 0
        closeBtn.Text = "✕"
        closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        closeBtn.TextSize = 16
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.ZIndex = 10

        local closeCorner = Instance.new("UICorner")
        closeCorner.CornerRadius = UDim.new(0, 6)
        closeCorner.Parent = closeBtn

        closeBtn.MouseButton1Click:Connect(function()
    TweenService:Create(mainWindow, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0)
    }):Play()
    task.wait(0.3)
    mainWindow.Visible = false
    if getgenv().HubIcon then
        getgenv().HubIcon.Visible = true
    end
end)

        closeBtn.MouseEnter:Connect(function()
            TweenService:Create(closeBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(255, 100, 100)}):Play()
        end)
        closeBtn.MouseLeave:Connect(function()
            TweenService:Create(closeBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(255, 75, 75)}):Play()
        end)
    end
end

local hubIconGui = Instance.new("ScreenGui")
hubIconGui.Name = "MAXHubIconGui"
hubIconGui.Parent = coreGui
hubIconGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
hubIconGui.ResetOnSpawn = false
hubIconGui.IgnoreGuiInset = true

local hubIcon = Instance.new("ImageButton")
hubIcon.Name = "MAXHubIcon"
hubIcon.Size = UDim2.new(0, 50, 0, 50)
hubIcon.Position = UDim2.new(0, 20, 0.5, -25)
hubIcon.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
hubIcon.BorderSizePixel = 0
hubIcon.Image = "rbxassetid://131110531238687"
hubIcon.ImageTransparency = 0.3
hubIcon.AutoButtonColor = false
hubIcon.Visible = true
hubIcon.Parent = hubIconGui

local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(1, 0)
iconCorner.Parent = hubIcon

local iconStroke = Instance.new("UIStroke")
iconStroke.Color = Color3.fromRGB(255, 215, 100)
iconStroke.Thickness = 2
iconStroke.Transparency = 0.2
iconStroke.Parent = hubIcon

getgenv().HubIcon = hubIcon

local dragging = false
local dragStart = nil
local startPos = nil

hubIcon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = hubIcon.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

hubIcon.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            local delta = input.Position - dragStart
            hubIcon.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end
end)

local clickStart = nil
hubIcon.MouseButton1Down:Connect(function()
    clickStart = tick()
end)

hubIcon.MouseButton1Up:Connect(function()
    if clickStart and (tick() - clickStart) < 0.2 then
        if mainWindow then
            if mainWindow.Visible then

                TweenService:Create(mainWindow, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    Size = UDim2.new(0, 0, 0, 0)
                }):Play()
                task.wait(0.3)
                mainWindow.Visible = false
                hubIcon.Visible = true
            else

                mainWindow.Visible = true
                mainWindow.Size = UDim2.new(0, 0, 0, 0)
                TweenService:Create(mainWindow, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, 480, 0, 360)
                }):Play()
                hubIcon.Visible = true
            end
        end
    end
    clickStart = nil
end)

task.spawn(function()
    while hubIconGui and hubIconGui.Parent do
        if hubIcon.Visible then
            TweenService:Create(iconStroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Transparency = 0.7,
                Thickness = 3
            }):Play()
            task.wait(1)
            TweenService:Create(iconStroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Transparency = 0.2,
                Thickness = 2
            }):Play()
            task.wait(1)
        else
            task.wait(0.5)
        end
    end
end)

local statsGui = Instance.new("ScreenGui")
statsGui.Name = "MAXHubStats"
statsGui.Parent = coreGui
statsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
statsGui.ResetOnSpawn = false
statsGui.IgnoreGuiInset = true

local statsFrame = Instance.new("Frame")
statsFrame.Name = "Stats"
statsFrame.Size = UDim2.new(0, 152, 0, 92)
statsFrame.Position = UDim2.new(1, -162, 0, 10)
statsFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
statsFrame.BackgroundTransparency = 0.25
statsFrame.BorderSizePixel = 0
statsFrame.Active = true
statsFrame.Parent = statsGui

local statsCorner = Instance.new("UICorner")
statsCorner.CornerRadius = UDim.new(0, 8)
statsCorner.Parent = statsFrame

local statsStroke = Instance.new("UIStroke")
statsStroke.Color = Color3.fromRGB(255, 215, 100)
statsStroke.Thickness = 1.5
statsStroke.Transparency = 0.3
statsStroke.Parent = statsFrame

local function mkStat(nm, x, y, w, sz)
    local l = Instance.new("TextLabel")
    l.Name = nm
    l.Size = UDim2.new(0, w, 0, 18)
    l.Position = UDim2.new(0, x, 0, y)
    l.BackgroundTransparency = 1
    l.Text = ""
    l.TextColor3 = Color3.fromRGB(220, 220, 220)
    l.TextSize = sz or 12
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = statsFrame
    return l
end

local pingLabel = mkStat("PingLabel", 8, 6, 70)
local fpsLabel  = mkStat("FpsLabel", 80, 6, 66)
local coinLabel = mkStat("CoinLabel", 8, 26, 138)
local roleLabel = mkStat("RoleLabel", 8, 46, 138)
local sessLabel = mkStat("SessLabel", 8, 66, 138, 11)
sessLabel.TextColor3 = Color3.fromRGB(150, 150, 160)

do
    local dragging, dragStart, startPos = false, nil, nil
    statsFrame.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = statsFrame.Position
            RUN.track(i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end))
        end
    end)
    RUN.track(UserInputService.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - dragStart
            statsFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end

task.spawn(function()
    local fpsCount, lastTime = 0, tick()
    RUN.track(RunService.RenderStepped:Connect(function()
        fpsCount = fpsCount + 1
    end))

    local session, rounds, lastCount = 0, 0, 0

    while statsGui and statsGui.Parent and RUN.alive() do
        local now = tick()
        local dt = now - lastTime
        local fps = (dt > 0) and math.floor(fpsCount / dt) or 0
        fpsCount, lastTime = 0, now

        local ping = 0
        pcall(function()
            ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        pingLabel.Text = "📡 " .. ping .. "ms"
        pingLabel.TextColor3 = (ping > 200) and Color3.fromRGB(255, 100, 100)
            or (ping > 100) and Color3.fromRGB(255, 255, 100)
            or Color3.fromRGB(100, 255, 150)

        fpsLabel.Text = "🎮 " .. fps
        fpsLabel.TextColor3 = (fps < 30) and Color3.fromRGB(255, 100, 100)
            or (fps < 60) and Color3.fromRGB(255, 255, 100)
            or Color3.fromRGB(100, 200, 255)

        local cur = S.serverCount or S.bagCount()
        if cur == nil then
            if lastCount > 0 then rounds = rounds + 1 end
            lastCount = 0
        else
            if cur > lastCount then
                session = session + (cur - lastCount)
            elseif cur < lastCount then
                rounds = rounds + 1
            end
            lastCount = cur
        end

        local target = S.serverMax or tonumber(getgenv().BagSize) or 40
        local shown = cur or 0
        coinLabel.Text = "💰 " .. shown .. " / " .. target
        coinLabel.TextColor3 = (shown >= target) and Color3.fromRGB(255, 215, 100)
            or Color3.fromRGB(120, 230, 140)

        local role = S.role()
        if role == "murderer" then
            roleLabel.Text, roleLabel.TextColor3 = "🔪 MURDERER", Color3.fromRGB(255, 80, 80)
        elseif role == "sheriff" then
            roleLabel.Text, roleLabel.TextColor3 = "🔫 SHERIFF", Color3.fromRGB(90, 150, 255)
        else
            roleLabel.Text, roleLabel.TextColor3 = "🙂 INNOCENT", Color3.fromRGB(90, 230, 120)
        end

        sessLabel.Text = "Σ " .. session .. "  ·  раундов " .. rounds
        statsStroke.Color = OrionLib:GetAccent()

        task.wait(0.5)
    end
end)
SettingsTab:AddLabel({Text="📊 STATS"})
SettingsTab:AddToggle({Name="Show Ping/FPS",Default=true,Callback=function(v)
    statsFrame.Visible = v
end})

do
    local PASSES = {
        { robux = 5,   id = 2025963239 },
        { robux = 10,  id = 2025579203 },
        { robux = 20,  id = 2026641220 },
        { robux = 50,  id = 2026215249 },
        { robux = 100, id = 2026041237 },
        { robux = 500, id = 2025279226 },
    }

    local title = SupportTab:AddLabel({Text = "💛 Support the author"})
    title.TextColor3 = Color3.fromRGB(255, 215, 100)
    title.TextSize = 14

    local info = SupportTab:AddLabel({Text = "Thanks for using MAX Hub! Pick any amount to support development."})
    info.TextWrapped = true
    info.TextYAlignment = Enum.TextYAlignment.Top
    info.Size = UDim2.new(1, -4, 0, 34)

    local linkBox = SupportTab:AddTextbox({Name = "Selected link (copy manually if needed)", Placeholder = "press a button below"})

    for _, p in ipairs(PASSES) do
        SupportTab:AddButton({
            Name = "💛 " .. p.robux .. " R$ - support",
            Callback = function()
                if not p.id or p.id == 0 then
                    OrionLib:MakeNotification({Name = "MAX Hub", Content = "This pass is not set up yet", Time = 3})
                    return
                end
                local url = "https://www.roblox.com/game-pass/" .. p.id
                linkBox.Text = url
                local copied = false
                if setclipboard then copied = pcall(setclipboard, url) end
                pcall(function() game:GetService("GuiService"):OpenBrowserWindow(url) end)
                OrionLib:MakeNotification({
                    Name = "MAX Hub",
                    Content = copied and (p.robux .. " R$ link copied! Paste it in your browser.") or "Copy the link from the box above",
                    Time = 3
                })
            end
        })
    end
end
do
    local busy = false
    local function setOpen(open)
        if busy or not mainWindow then return end
        busy = true
        if open then
            mainWindow.Visible = true
            mainWindow.Size = UDim2.new(0, 0, 0, 0)
            TweenService:Create(mainWindow, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                {Size = UDim2.new(0, 480, 0, 360)}):Play()
            task.delay(0.4, function() busy = false end)
        else
            TweenService:Create(mainWindow, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
                {Size = UDim2.new(0, 0, 0, 0)}):Play()
            task.delay(0.26, function()
                mainWindow.Visible = false
                busy = false
            end)
        end
    end
    RUN.track(UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            setOpen(not mainWindow.Visible)
        end
    end))
end
do
    local DIR, FILE = "MAXHub", "MAXHub/config.json"
    local hasFS = (writefile ~= nil) and (readfile ~= nil) and (isfile ~= nil)
    local autosave, pending = true, false

    local function save(silent)
        if not hasFS then
            if not silent then OrionLib:MakeNotification({Name="Config", Content="Executor без writefile", Time=3}) end
            return false
        end
        if makefolder and isfolder then
            pcall(function() if not isfolder(DIR) then makefolder(DIR) end end)
        end
        local ok = pcall(function() writefile(FILE, HttpService:JSONEncode(OrionLib:Collect())) end)
        if not silent then
            OrionLib:MakeNotification({Name="Config", Content = ok and "Сохранено ✅" or "Ошибка записи ❌", Time=2})
        end
        return ok
    end

    local function load(silent)
        if not hasFS or not isfile(FILE) then
            if not silent then OrionLib:MakeNotification({Name="Config", Content="Файла нет", Time=2}) end
            return 0
        end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(FILE)) end)
        if not ok or type(data) ~= "table" then
            if not silent then OrionLib:MakeNotification({Name="Config", Content="Файл битый ❌", Time=2}) end
            return 0
        end
        local n = OrionLib:Apply(data)
        if not silent then OrionLib:MakeNotification({Name="Config", Content="Загружено: "..n, Time=2}) end
        return n
    end

    OrionLib:SetSaveHook(function()
        if not autosave or pending then return end
        pending = true
        task.delay(1.5, function() pending = false save(true) end)
    end)

    SettingsTab:AddLabel({Text="💾 CONFIG"})
    SettingsTab:AddToggle({Name="Autosave", Default=true, Callback=function(v) autosave = v end})
    SettingsTab:AddButton({Name="Save now", Callback=function() save(false) end})
    SettingsTab:AddButton({Name="Load", Callback=function() load(false) end})
    SettingsTab:AddButton({Name="Delete config", Callback=function()
        if hasFS and isfile(FILE) and delfile then
            pcall(function() delfile(FILE) end)
            OrionLib:MakeNotification({Name="Config", Content="Удалён", Time=2})
        else
            OrionLib:MakeNotification({Name="Config", Content="Нечего удалять", Time=2})
        end
    end})

    local restored = load(true)
    if restored > 0 then
        OrionLib:MakeNotification({Name="MAX Hub", Content="Конфиг восстановлен ("..restored..")", Time=3})
    end
end
do
    SettingsTab:AddLabel({Text="⌨️ KEYBINDS"})
    SettingsTab:AddKeybind({Toggle="Fly", Name="Fly"})
    SettingsTab:AddKeybind({Toggle="NoClip", Name="NoClip"})
    SettingsTab:AddKeybind({Toggle="Role ESP", Name="Role ESP"})
    SettingsTab:AddKeybind({Toggle="Player ESP", Name="Player ESP"})
    SettingsTab:AddKeybind({Toggle="Auto Farm Coins", Name="Auto Farm"})
    SettingsTab:AddKeybind({Toggle="Auto Shot (через стены)", Name="Auto Shot"})
    SettingsTab:AddKeybind({Toggle="Kill Aura (TP за спину)", Name="Kill Aura"})
    SettingsTab:AddKeybind({Toggle="Liquid Glass Theme", Name="Glass"})
    SettingsTab:AddLabel({Text="клик по клавише → нажми нужную · Esc = сброс"})
end
do
    local function roleOf(p)
        local c, b = p.Character, p:FindFirstChild("Backpack")
        if (c and c:FindFirstChild("Knife")) or (b and b:FindFirstChild("Knife")) then
            return "MURDER", Color3.fromRGB(255, 70, 70)
        end
        if (c and c:FindFirstChild("Gun")) or (b and b:FindFirstChild("Gun")) then
            return "SHERIFF", Color3.fromRGB(80, 140, 255)
        end
        return "INNOCENT", Color3.fromRGB(80, 220, 120)
    end

    local function charOf(p)
        local c = p.Character
        if not c then return nil end
        local h = c:FindFirstChildOfClass("Humanoid")
        local r = c:FindFirstChild("HumanoidRootPart")
        if h and r then return c, h, r end
        return nil
    end

    PlayersTab:AddLabel({Text="👥 PLAYERS"})
    local info = PlayersTab:AddLabel({Text="..."})

    local tpTo, stopSpectate

    PlayersTab:AddButton({Name="Stop spectating", Callback=function()
        stopSpectate()
        OrionLib:MakeNotification({Name="Players", Content="Камера возвращена", Time=1})
    end})
    PlayersTab:AddButton({Name="TP to murderer", Callback=function()
        local mp = S.murderer()
        if mp then tpTo(mp)
        else OrionLib:MakeNotification({Name="Players", Content="Убийца не найден", Time=2}) end
    end})
    PlayersTab:AddButton({Name="TP to sheriff", Callback=function()
        local sp = S.sheriff()
        if sp then tpTo(sp)
        else OrionLib:MakeNotification({Name="Players", Content="Шериф не найден", Time=2}) end
    end})

    local panel = PlayersTab:AddRaw(0)
    local layout = Instance.new("UIListLayout")
    layout.Parent = panel
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 3)

    local rows = {}
    local spectating = nil

    stopSpectate = function()
        spectating = nil
        local c = LocalPlayer.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then workspace.CurrentCamera.CameraSubject = h end
    end

    tpTo = function(p)
        local _, _, tr = charOf(p)
        local c = LocalPlayer.Character
        local my = c and c:FindFirstChild("HumanoidRootPart")
        if not tr or not my then
            OrionLib:MakeNotification({Name="Players", Content=p.Name.." недоступен", Time=2})
            return
        end
        my.CFrame = CFrame.lookAt(tr.Position - tr.CFrame.LookVector * 4 + Vector3.new(0, 2, 0), tr.Position)
        my.AssemblyLinearVelocity = Vector3.zero
        OrionLib:MakeNotification({Name="Players", Content="→ "..p.Name, Time=1})
    end

    local function mkRow(p)
        local F = Instance.new("Frame")
        F.Parent = panel
        F.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
        F.BorderSizePixel = 0
        F.Size = UDim2.new(1, 0, 0, 34)
        local cn = Instance.new("UICorner")
        cn.CornerRadius = UDim.new(0, 6)
        cn.Parent = F

        local stripe = Instance.new("Frame")
        stripe.Parent = F
        stripe.BorderSizePixel = 0
        stripe.Size = UDim2.new(0, 3, 1, 0)
        stripe.BackgroundColor3 = Color3.fromRGB(80, 220, 120)

        local nick = Instance.new("TextLabel")
        nick.Parent = F
        nick.BackgroundTransparency = 1
        nick.Size = UDim2.new(0, 120, 1, 0)
        nick.Position = UDim2.new(0, 10, 0, 0)
        nick.Font = Enum.Font.GothamBold
        nick.Text = p.Name
        nick.TextColor3 = Color3.fromRGB(225, 225, 230)
        nick.TextSize = 12
        nick.TextXAlignment = Enum.TextXAlignment.Left
        nick.TextTruncate = Enum.TextTruncate.AtEnd

        local role = Instance.new("TextLabel")
        role.Parent = F
        role.BackgroundTransparency = 1
        role.Size = UDim2.new(0, 68, 1, 0)
        role.Position = UDim2.new(0, 132, 0, 0)
        role.Font = Enum.Font.Gotham
        role.Text = "—"
        role.TextColor3 = Color3.fromRGB(140, 140, 150)
        role.TextSize = 10
        role.TextXAlignment = Enum.TextXAlignment.Left

        local dist = Instance.new("TextLabel")
        dist.Parent = F
        dist.BackgroundTransparency = 1
        dist.Size = UDim2.new(0, 46, 1, 0)
        dist.Position = UDim2.new(0, 202, 0, 0)
        dist.Font = Enum.Font.Gotham
        dist.Text = "—"
        dist.TextColor3 = Color3.fromRGB(160, 160, 170)
        dist.TextSize = 11
        dist.TextXAlignment = Enum.TextXAlignment.Right

        local function mkBtn(txt, x, col, fn)
            local b = Instance.new("TextButton")
            b.Parent = F
            b.BackgroundColor3 = col
            b.BorderSizePixel = 0
            b.Size = UDim2.new(0, 34, 0, 22)
            b.Position = UDim2.new(0, x, 0.5, -11)
            b.Font = Enum.Font.GothamBold
            b.Text = txt
            b.TextColor3 = Color3.fromRGB(235, 235, 235)
            b.TextSize = 11
            local bc = Instance.new("UICorner")
            bc.CornerRadius = UDim.new(0, 4)
            bc.Parent = b
            b.MouseButton1Click:Connect(fn)
            return b
        end

        mkBtn("TP", 254, Color3.fromRGB(60, 70, 95), function() tpTo(p) end)
        local eye = mkBtn("👁", 292, Color3.fromRGB(55, 55, 62), function()
            if spectating == p then
                stopSpectate()
            else
                local _, h = charOf(p)
                if h then
                    spectating = p
                    workspace.CurrentCamera.CameraSubject = h
                    OrionLib:MakeNotification({Name="Players", Content="Слежу за "..p.Name, Time=1})
                end
            end
        end)

        rows[p] = {frame=F, stripe=stripe, nick=nick, role=role, dist=dist, eye=eye}
    end

    local function rebuild()
        for p, r in pairs(rows) do
            if r.frame then r.frame:Destroy() end
            rows[p] = nil
        end
        local n = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                mkRow(p)
                n = n + 1
            end
        end
        panel.Size = UDim2.new(1, -4, 0, math.max(n * 37 - 3, 0))
        info.Text = n .. " игроков · 👁 = слежение"
    end

    RUN.track(Players.PlayerAdded:Connect(rebuild))
    RUN.track(Players.PlayerRemoving:Connect(function(p)
        if spectating == p then stopSpectate() end
        task.defer(rebuild)
    end))

    rebuild()

    task.spawn(function()
        while RUN.alive() do
            task.wait(0.3)
            local c = LocalPlayer.Character
            local my = c and c:FindFirstChild("HumanoidRootPart")
            for p, r in pairs(rows) do
                if not p.Parent then
                    r.frame:Destroy()
                    rows[p] = nil
                else
                    local rn, col = roleOf(p)
                    local _, h, tr = charOf(p)
                    local dead = (not h) or h.Health <= 0
                    r.stripe.BackgroundColor3 = dead and Color3.fromRGB(90, 90, 95) or col
                    r.nick.TextColor3 = dead and Color3.fromRGB(120, 120, 125) or Color3.fromRGB(225, 225, 230)
                    r.role.Text = dead and "DEAD" or rn
                    r.role.TextColor3 = dead and Color3.fromRGB(120, 120, 125) or col
                    if my and tr then
                        r.dist.Text = math.floor((tr.Position - my.Position).Magnitude) .. "m"
                    else
                        r.dist.Text = "—"
                    end
                    r.eye.BackgroundColor3 = (spectating == p) and OrionLib:GetAccent() or Color3.fromRGB(55, 55, 62)
                end
            end
            if spectating then
                local _, h = charOf(spectating)
                if h then
                    if workspace.CurrentCamera.CameraSubject ~= h then
                        workspace.CurrentCamera.CameraSubject = h
                    end
                else
                    stopSpectate()
                end
            end
        end
    end)

    RUN.cleanups[#RUN.cleanups+1] = stopSpectate
end
do
    local DEFAULT_BG = "rbxassetid://131110531238687"

    local function normId(raw)
        if type(raw) ~= "string" then return nil end
        raw = raw:gsub("%s", "")
        if raw == "" then return nil end
        local id = raw:match("^rbxassetid://(%d+)$")
        if id then return id end
        id = raw:match("/library/(%d+)")
            or raw:match("/asset/(%d+)")
            or raw:match("/models/(%d+)")
            or raw:match("/items/(%d+)")
            or raw:match("[?&]id=(%d+)")
        if id then return id end
        if raw:match("^%d+$") then return raw end
        local best
        for run in raw:gmatch("%d+") do
            if #run >= 6 and (not best or #run > #best) then best = run end
        end
        return best
    end

    local function bgObjects()
        local list = {}
        if mainWindow then
            local b = mainWindow:FindFirstChild("CustomBackground")
            if b then table.insert(list, b) end
        end
        if hubIcon then table.insert(list, hubIcon) end
        return list
    end

        getgenv().MAXSetBg = function(raw, transparency)
        local id = normId(raw)
        if not id then
            OrionLib:MakeNotification({Name="Background", Content="Не понял ID: "..tostring(raw), Time=3})
            return false
        end
        local objs = bgObjects()
        if #objs == 0 then
            OrionLib:MakeNotification({Name="Background", Content="Окно/иконка не найдены", Time=2})
            return false
        end
        local prev = {}
        for _, o in ipairs(objs) do prev[o] = o.Image end
        local uri = "rbxassetid://" .. id
        for _, o in ipairs(objs) do o.Image = uri end
        if transparency then
            for _, o in ipairs(objs) do
                o.ImageTransparency = math.clamp(tonumber(transparency) or 0.35, 0, 1)
            end
        end
        task.delay(0.8, function()
            local dead = 0
            for _, o in ipairs(objs) do
                if o.Parent and not o.IsLoaded then dead = dead + 1 end
            end
            if dead == 0 then
                OrionLib:MakeNotification({Name="Background", Content="✅ "..id, Time=2})
            else
                for _, o in ipairs(objs) do
                    if o.Parent and prev[o] then o.Image = prev[o] end
                end
                OrionLib:MakeNotification({Name="Background", Content="❌ "..id.." мёртвый ID — вернул прежний фон", Time=4})
            end
        end)
        return true
    end
    SettingsTab:AddLabel({Text="🖼️ BACKGROUND"})
    SettingsTab:AddTextbox({
        Name = "Asset ID / ссылка",
        Placeholder = "131110531238687 или rbxassetid://...",
        Callback = function(t, ep)
            if not ep or t == "" then return end
            getgenv().MAXSetBg(t)
        end
    })
    SettingsTab:AddTextbox({
        Name = "Прозрачность фона (0.35)",
        Placeholder = "0 - 1",
        Callback = function(t, ep)
            if not ep or t == "" then return end
            local v = tonumber(t)
            if not v then return end
            for _, o in ipairs(bgObjects()) do
                o.ImageTransparency = math.clamp(v, 0, 1)
            end
        end
    })
    SettingsTab:AddButton({Name="Reset to default", Callback=function()
        getgenv().MAXSetBg(DEFAULT_BG)
    end})
end
do
    local old = coreGui:FindFirstChild("MAXHubWarn")
    if old then old:Destroy() end

    getgenv().MurdererWarnEnabled = false
    getgenv().MurdererWarnRange = getgenv().MurdererWarnRange or 25
    getgenv().MurdererWarnSound = getgenv().MurdererWarnSound or ""

    local warnGui = Instance.new("ScreenGui")
    warnGui.Name = "MAXHubWarn"
    warnGui.Parent = coreGui
    warnGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    warnGui.ResetOnSpawn = false
    warnGui.IgnoreGuiInset = true

    local vignette = Instance.new("Frame")
    vignette.Name = "Vignette"
    vignette.Parent = warnGui
    vignette.BackgroundTransparency = 1
    vignette.BorderSizePixel = 0
    vignette.Size = UDim2.new(1, 0, 1, 0)

    local vstroke = Instance.new("UIStroke")
    vstroke.Color = Color3.fromRGB(255, 45, 45)
    vstroke.Thickness = 0
    vstroke.Transparency = 0.35
    vstroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    vstroke.Parent = vignette

    local warnSound = Instance.new("Sound")
    warnSound.Name = "MAXWarnSound"
    warnSound.Volume = 1
    warnSound.Parent = warnGui

    RUN.cleanups[#RUN.cleanups+1] = function()
        if warnGui then warnGui:Destroy() end
    end

    local function playWarn()
        local id = getgenv().MurdererWarnSound
        if id == nil or id == "" then return end
        warnSound.SoundId = id:match("^rbxassetid://") and id
            or ("rbxassetid://" .. tostring(id):gsub("%D", ""))
        pcall(function() warnSound:Play() end)
    end

    local inDanger = false
    local phase = 0

    task.spawn(function()
        while RUN.alive() do
            task.wait(0.15)

            if not getgenv().MurdererWarnEnabled or S.role() == "murderer" then
                if inDanger then
                    inDanger = false
                    TweenService:Create(vstroke, TweenInfo.new(0.3), {Thickness = 0}):Play()
                end
                continue
            end

            local _, _, myHrp = S.me()
            local mp, mc = S.murderer()
            local mhrp = mc and mc:FindFirstChild("HumanoidRootPart")
            local mhum = mc and mc:FindFirstChildOfClass("Humanoid")
            local dist = nil
            if myHrp and mhrp and mhum and mhum.Health > 0 then
                dist = (mhrp.Position - myHrp.Position).Magnitude
            end

            local range = math.clamp(tonumber(getgenv().MurdererWarnRange) or 25, 5, 200)
            local danger
            if inDanger then
                danger = dist ~= nil and dist <= range + 5
            else
                danger = dist ~= nil and dist <= range
            end

            if danger and not inDanger then
                inDanger = true
                OrionLib:MakeNotification({
                    Name = "⚠️ WARNING",
                    Content = "Murderer рядом: "..math.floor(dist).."m ("..mp.Name..")",
                    Time = 3
                })
                playWarn()
            elseif not danger and inDanger then
                inDanger = false
                TweenService:Create(vstroke, TweenInfo.new(0.4), {Thickness = 0}):Play()
                OrionLib:MakeNotification({Name="WARNING", Content="Опасность миновала", Time=1})
            end

            if inDanger then
                phase = phase + 0.9
                local pulse = (math.sin(phase) + 1) / 2
                vstroke.Thickness = 8 + pulse * 14
                vstroke.Transparency = 0.55 - pulse * 0.3
            end
        end
    end)

    VisualsTab:AddLabel({Text="⚠️ MURDERER WARNING"})
    VisualsTab:AddToggle({Name="Murderer Warning", Default=false, Callback=function(v)
        getgenv().MurdererWarnEnabled = v
        if not v then
            inDanger = false
            TweenService:Create(vstroke, TweenInfo.new(0.3), {Thickness = 0}):Play()
        end
    end})
    VisualsTab:AddTextbox({Name="Warning distance (25)", Placeholder="5-200", Callback=function(t,ep)
        if ep and tonumber(t) then
            getgenv().MurdererWarnRange = math.clamp(tonumber(t), 5, 200)
        end
    end})
    VisualsTab:AddTextbox({Name="Warning sound ID (пусто = без звука)", Placeholder="rbxassetid://...", Callback=function(t,ep)
        if not ep then return end
        getgenv().MurdererWarnSound = t or ""
    end})
end
do
    local TSvc = game:GetService("TeleportService")
    getgenv().ShareServerEnabled = false
    local refreshServers

    local function shareNow()
        if game.JobId == "" then return end
        pcall(function()
            game:HttpGet(apiBase .. "/share?job=" .. game.JobId .. "&place=" .. tostring(game.PlaceId))
        end)
    end

    PlayersTab:AddLabel({Text="🌐 HUB SERVERS"})
    PlayersTab:AddToggle({Name="Share my server (others can join)", Default=false, Callback=function(v)
        getgenv().ShareServerEnabled = v
        if v then task.spawn(shareNow) end
    end})
    local srvInfo = PlayersTab:AddLabel({Text="нажми Refresh"})
    PlayersTab:AddButton({Name="Refresh servers", Callback=function() refreshServers() end})
    local srvPanel = PlayersTab:AddRaw(0)
    local srvLayout = Instance.new("UIListLayout")
    srvLayout.Parent = srvPanel
    srvLayout.SortOrder = Enum.SortOrder.LayoutOrder
    srvLayout.Padding = UDim.new(0, 3)

    local srvRows = {}
    local function clearSrv()
        for _, r in ipairs(srvRows) do if r then r:Destroy() end end
        srvRows = {}
    end

    refreshServers = function()
        srvInfo.Text = "загрузка..."
        task.spawn(function()
            local ok, body = pcall(function() return game:HttpGet(apiBase .. "/servers") end)
            if not ok then srvInfo.Text = "❌ offline" return end
            local ok2, d = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok2 or type(d) ~= "table" or not d.servers then srvInfo.Text = "❌ format" return end
            clearSrv()
            local n = 0
            for _, s in ipairs(d.servers) do
                n = n + 1
                local F = Instance.new("Frame")
                F.Parent = srvPanel
                F.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
                F.BorderSizePixel = 0
                F.Size = UDim2.new(1, 0, 0, 30)
                local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = F
                local L = Instance.new("TextLabel")
                L.Parent = F L.BackgroundTransparency = 1
                L.Size = UDim2.new(1, -96, 1, 0) L.Position = UDim2.new(0, 10, 0, 0)
                L.Font = Enum.Font.Gotham L.TextSize = 11
                L.TextXAlignment = Enum.TextXAlignment.Left
                L.TextColor3 = Color3.fromRGB(200, 200, 205)
                local mine = (s.job == game.JobId)
                L.Text = (mine and "▶ " or "") .. tostring(s.job):sub(1, 8) .. "… · " .. tostring(s.age) .. "s" .. (mine and " (you)" or "")
                local B = Instance.new("TextButton")
                B.Parent = F B.BorderSizePixel = 0
                B.Size = UDim2.new(0, 80, 0, 22) B.Position = UDim2.new(1, -88, 0.5, -11)
                B.Font = Enum.Font.GothamBold B.TextSize = 11
                B.TextColor3 = Color3.fromRGB(235, 235, 235)
                local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 4) bc.Parent = B
                if mine then
                    B.Text = "HERE" B.BackgroundColor3 = Color3.fromRGB(55, 55, 62)
                else
                    B.Text = "JOIN" B.BackgroundColor3 = Color3.fromRGB(60, 70, 95)
                    B.MouseButton1Click:Connect(function()
                        OrionLib:MakeNotification({Name="Servers", Content="Телепорт в сервер "..tostring(s.job):sub(1, 8), Time=2})
                        pcall(function() TSvc:TeleportToPlaceInstance(s.place, s.job, LocalPlayer) end)
                    end)
                end
                table.insert(srvRows, F)
            end
            srvPanel.Size = UDim2.new(1, -4, 0, math.max(n * 33 - 3, 0))
            srvInfo.Text = n .. " серверов с хабом (у них включён share)"
        end)
    end

    task.spawn(function()
        while RUN.alive() do
            task.wait(60)
            if getgenv().ShareServerEnabled then shareNow() end
        end
    end)
    task.spawn(function()
        while RUN.alive() do
            task.wait(30)
            pcall(refreshServers)
        end
    end)
    RUN.cleanups[#RUN.cleanups+1] = clearSrv
end
do
    VisualsTab:AddLabel({Text="⚡ HUB USERS"})
    VisualsTab:AddToggle({Name="Hub Users ESP (⚡MAX)", Default=false, Callback=function(v)
        getgenv().HubUsersESPEnabled = v
        if not v then
            for uid in pairs(hubUserIds) do
                local p = Players:GetPlayerByUserId(uid)
                if p and not playerColors[p] then applyHighlight(p, nil, false) end
            end
            table.clear(hubUserIds)
        end
    end})
    VisualsTab:AddToggle({Name="Let hub users see me (⚡)", Default=false, Callback=function(v)
        getgenv().HubPresenceEnabled = v
    end})

    task.spawn(function()
        while RUN.alive() do
            if getgenv().HubUsersESPEnabled and game.JobId ~= "" then
                local ok, body = pcall(function() return game:HttpGet(apiBase .. "/who?job=" .. game.JobId) end)
                if ok then
                    local ok2, d = pcall(function() return HttpService:JSONDecode(body) end)
                    if ok2 and type(d) == "table" and d.users then
                        local set = {}
                        for _, uid in ipairs(d.users) do set[tonumber(uid)] = true end
                        hubUserIds = set
                    end
                end
            end
            task.wait(20)
        end
    end)
end
