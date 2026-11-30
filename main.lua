if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer or Players:WaitForChild("LocalPlayer", 10)
local PlayerGui = LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10))
local gEnv = (getgenv and getgenv()) or _G

local CFG = {
    ApiUrl   = "http://127.0.0.1:8787", -- URL вашего server.py или Cloudflare Worker (https://...)
    BuyUrl   = "https://t.me/ForslerVisual",
    SaveFile = "VD_LICENSE.txt",
}

local function getHWID()
    local id = nil
    pcall(function() id = game:GetService("RbxAnalyticsService"):GetClientId() end)
    id = tostring(id or ""):match("^%s*(.-)%s*$") or ""
    return (id ~= "") and id or ("UID-" .. tostring(LocalPlayer and LocalPlayer.UserId or 0))
end

local function copyStr(txt)
    pcall(function()
        local fn = (gEnv and gEnv.setclipboard) or setclipboard or toclipboard
        if fn then fn(tostring(txt)) end
    end)
end

local function fetchPayload(key)
    key = tostring(key or ""):match("^%s*(.-)%s*$") or ""
    if key == "" then return false, "Enter license key" end
    local base, hwid, uid = CFG.ApiUrl:gsub("/+$", ""), getHWID(), tostring(LocalPlayer and LocalPlayer.UserId or 0)
    local raw, reqFn = nil, (syn and syn.request) or http_request or request or (http and http.request)
    if type(reqFn) == "function" then
        local okR, res = pcall(function()
            return reqFn({ Url = base .. "/load", Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode({ key = key, hwid = hwid, uid = uid }) })
        end)
        if okR and res and res.Body then raw = res.Body end
    end
    if not raw then
        local okG, body = pcall(function()
            return game:HttpGet(base .. "/load?key=" .. HttpService:UrlEncode(key) .. "&hwid=" .. HttpService:UrlEncode(hwid) .. "&uid=" .. uid, true)
        end)
        if okG and type(body) == "string" then raw = body end
    end
    if not raw or raw == "" then return false, "Server offline / no HTTP" end
    local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okJ or type(data) ~= "table" then return false, "Bad server response" end
    if data.ok == true and type(data.payload) == "string" and #data.payload > 0 then return true, data end
    return false, tostring(data.msg or "Invalid key")
end

local function launchPayload(key, res)
    pcall(function() if writefile then writefile(CFG.SaveFile, key) end end)
    gEnv.__VDKeyUrl = CFG.ApiUrl
    gEnv.__VDLicense = { key = key, plan = res.plan or "PRO", exp = res.exp, left = res.left }
    local fn, err = (loadstring or load)(res.payload)
    if type(fn) == "function" then task.spawn(fn) else warn("[FORSLER] Load error:", err) end
end

local savedKey = ""
pcall(function()
    if readfile and (not isfile or isfile(CFG.SaveFile)) then
        savedKey = tostring(readfile(CFG.SaveFile) or ""):match("^%s*(.-)%s*$") or ""
    end
end)

local initMsg, initErr = "Enter key to unlock client", false
if savedKey ~= "" then
    local okA, resA = fetchPayload(savedKey)
    if okA then return launchPayload(savedKey, resA) end
    initMsg, initErr = tostring(resA or "Saved key invalid"), true
end

local C_BG, C_HDR, C_SURF, C_ALT = Color3.fromRGB(11, 12, 15), Color3.fromRGB(15, 16, 20), Color3.fromRGB(18, 20, 25), Color3.fromRGB(27, 30, 38)
local C_BRD, C_DIV, C_TXT, C_SUB = Color3.fromRGB(36, 39, 49), Color3.fromRGB(30, 33, 42), Color3.fromRGB(244, 246, 250), Color3.fromRGB(178, 185, 200)
local C_MUT, C_ACC, C_ON = Color3.fromRGB(132, 140, 158), Color3.fromRGB(232, 236, 244), Color3.fromRGB(12, 13, 17)
local C_OK, C_ERR = Color3.fromRGB(95, 224, 154), Color3.fromRGB(242, 122, 140)

local pGui = nil
pcall(function() if gethui then pGui = gethui() end end)
if not pGui then pcall(function() pGui = game:GetService("CoreGui") end) end
local kGui = Instance.new("ScreenGui")
kGui.Name = "VDKeyLoader"; kGui.ResetOnSpawn = false; kGui.IgnoreGuiInset = true; kGui.DisplayOrder = 1000
kGui.Parent = pGui or PlayerGui

local box = Instance.new("Frame", kGui)
box.Size = UDim2.new(0, 356, 0, 214); box.Position = UDim2.new(0.5, -178, 0.5, -107)
box.BackgroundColor3 = C_BG; box.BackgroundTransparency = 0.05; box.BorderSizePixel = 0; box.ClipsDescendants = true; box.Active = true
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
local bSc = Instance.new("UIScale", box); bSc.Scale = 0.94
TweenService:Create(bSc, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
local st = Instance.new("UIStroke", box); st.Color = Color3.new(1, 1, 1); st.Thickness = 1.15
local stGrad = Instance.new("UIGradient", st)
stGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C_ACC), ColorSequenceKeypoint.new(0.45, C_BRD), ColorSequenceKeypoint.new(1, Color3.fromRGB(95, 104, 126)) })

local mod = Instance.new("TextButton", box); mod.Size = UDim2.new(0, 1, 0, 1); mod.BackgroundTransparency = 1; mod.Text = ""; mod.Modal = true
local hdr = Instance.new("Frame", box); hdr.Size = UDim2.new(1, 0, 0, 48); hdr.BackgroundColor3 = C_HDR; hdr.BorderSizePixel = 0
local hdrDiv = Instance.new("Frame", box); hdrDiv.Size = UDim2.new(1, 0, 0, 1); hdrDiv.Position = UDim2.new(0, 0, 0, 48); hdrDiv.BackgroundColor3 = C_DIV; hdrDiv.BorderSizePixel = 0

local crest = Instance.new("Frame", hdr); crest.Size = UDim2.new(0, 32, 0, 32); crest.Position = UDim2.new(0, 12, 0.5, -16); crest.BackgroundColor3 = C_ALT; crest.BorderSizePixel = 0
Instance.new("UICorner", crest).CornerRadius = UDim.new(0, 8); Instance.new("UIStroke", crest).Color = C_BRD
local duck = Instance.new("Frame", crest); duck.Size = UDim2.new(1, 0, 1, 0); duck.BackgroundTransparency = 1
local function dp(sz, pos, col, z, r, rot)
    local f = Instance.new("Frame", duck); f.Size = sz; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = pos; f.BackgroundColor3 = col; f.BorderSizePixel = 0; f.ZIndex = z
    if r then Instance.new("UICorner", f).CornerRadius = UDim.new(r, 0) end
    if rot then f.Rotation = rot end
end
dp(UDim2.new(0, 14, 0, 11), UDim2.new(0.5, -1, 0.5, 5), C_TXT, 2, 1)
dp(UDim2.new(0, 5, 0, 8), UDim2.new(0.5, -7, 0.5, 4), C_SUB, 3, 1, 18)
dp(UDim2.new(0, 14, 0, 12), UDim2.new(0.5, 1, 0.5, -4), C_TXT, 4, 1)
dp(UDim2.new(0, 2, 0, 3), UDim2.new(0.5, 3, 0.5, -5), C_ON, 5, 1)
dp(UDim2.new(0, 7, 0, 3), UDim2.new(0.5, 6, 0.5, -3), Color3.fromRGB(255, 168, 28), 6, 1)

local title = Instance.new("TextLabel", hdr); title.Size = UDim2.new(1, -92, 0, 18); title.Position = UDim2.new(0, 52, 0, 8); title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold; title.TextSize = 13; title.TextXAlignment = Enum.TextXAlignment.Left; title.TextColor3 = Color3.new(1, 1, 1); title.Text = "FORSLER VISUAL"
local tGrad = Instance.new("UIGradient", title); tGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C_SUB), ColorSequenceKeypoint.new(0.5, C_TXT), ColorSequenceKeypoint.new(1, C_SUB) })
local subLbl = Instance.new("TextLabel", hdr); subLbl.Size = UDim2.new(1, -92, 0, 12); subLbl.Position = UDim2.new(0, 52, 0, 27); subLbl.BackgroundTransparency = 1
subLbl.Font = Enum.Font.GothamSemibold; subLbl.TextSize = 9; subLbl.TextXAlignment = Enum.TextXAlignment.Left; subLbl.TextColor3 = C_MUT; subLbl.Text = "KEY AUTHENTICATION  •  SERVER LOADER"

local closeBtn = Instance.new("TextButton", hdr); closeBtn.Size = UDim2.new(0, 24, 0, 24); closeBtn.Position = UDim2.new(1, -34, 0.5, -12)
closeBtn.BackgroundColor3 = C_ALT; closeBtn.TextColor3 = C_SUB; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 11; closeBtn.Text = "X"; closeBtn.AutoButtonColor = false; closeBtn.BorderSizePixel = 0
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6); Instance.new("UIStroke", closeBtn).Color = C_BRD

local card = Instance.new("Frame", box); card.Size = UDim2.new(1, -24, 1, -68); card.Position = UDim2.new(0, 12, 0, 58); card.BackgroundColor3 = C_SURF; card.BorderSizePixel = 0
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8); Instance.new("UIStroke", card).Color = C_BRD
local lblRow = Instance.new("TextLabel", card); lblRow.Size = UDim2.new(1, -20, 0, 14); lblRow.Position = UDim2.new(0, 10, 0, 9); lblRow.BackgroundTransparency = 1
lblRow.Font = Enum.Font.GothamBold; lblRow.TextSize = 10; lblRow.TextXAlignment = Enum.TextXAlignment.Left; lblRow.TextColor3 = C_SUB; lblRow.Text = "LICENSE KEY"
local pill = Instance.new("TextLabel", card); pill.Size = UDim2.new(0, 68, 0, 15); pill.Position = UDim2.new(1, -78, 0, 8); pill.BackgroundColor3 = C_ALT; pill.TextColor3 = C_MUT
pill.Font = Enum.Font.GothamBold; pill.TextSize = 8; pill.Text = "HWID LOCK"; pill.BorderSizePixel = 0; Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 4)

local tb = Instance.new("TextBox", card); tb.Size = UDim2.new(1, -20, 0, 32); tb.Position = UDim2.new(0, 10, 0, 29); tb.BackgroundColor3 = C_ALT; tb.TextColor3 = C_TXT
tb.PlaceholderColor3 = C_MUT; tb.PlaceholderText = "FORSLER-XXXX-XXXX-XXXX"; tb.Text = savedKey; tb.ClearTextOnFocus = false; tb.Font = Enum.Font.GothamSemibold; tb.TextSize = 12; tb.BorderSizePixel = 0
Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6); local tbSt = Instance.new("UIStroke", tb); tbSt.Color = C_BRD
tb.Focused:Connect(function() tbSt.Color = C_ACC end); tb.FocusLost:Connect(function() tbSt.Color = C_BRD end)

local sDot = Instance.new("Frame", card); sDot.Size = UDim2.new(0, 6, 0, 6); sDot.Position = UDim2.new(0, 11, 0, 72); sDot.BackgroundColor3 = initErr and C_ERR or C_MUT; sDot.BorderSizePixel = 0
Instance.new("UICorner", sDot).CornerRadius = UDim.new(1, 0)
local statusLbl = Instance.new("TextLabel", card); statusLbl.Size = UDim2.new(1, -30, 0, 16); statusLbl.Position = UDim2.new(0, 22, 0, 67); statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.GothamMedium; statusLbl.TextSize = 11; statusLbl.TextXAlignment = Enum.TextXAlignment.Left; statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.TextColor3 = initErr and C_ERR or C_SUB; statusLbl.Text = initMsg

local function mkBtn(txt, x, w, acc)
    local b = Instance.new("TextButton", card); b.Size = UDim2.new(0, w, 0, 32); b.Position = UDim2.new(0, x, 0, 94)
    b.BackgroundColor3 = acc and C_ACC or C_ALT; b.TextColor3 = acc and C_ON or C_TXT; b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Text = txt; b.AutoButtonColor = false; b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6); if not acc then Instance.new("UIStroke", b).Color = C_BRD end
    return b
end
local btnCheck, btnBuy, btnHwid = mkBtn("Verify & Launch", 10, 164, true), mkBtn("Get Key", 180, 68, false), mkBtn("HWID", 254, 58, false)
local function setStatus(c, m) sDot.BackgroundColor3 = c; statusLbl.TextColor3 = c; statusLbl.Text = m end

local waiting, busy, winRes, winKey = true, false, nil, nil
local drag, dStart, dPos = false, nil, nil
local c1 = hdr.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; dStart = i.Position; dPos = box.Position end end)
local c2 = UserInputService.InputChanged:Connect(function(i)
    if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dStart; box.Position = UDim2.new(dPos.X.Scale, dPos.X.Offset + d.X, dPos.Y.Scale, dPos.Y.Offset + d.Y)
    end
end)
local c3 = UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)

local function submitKey()
    if busy then return end
    busy = true
    local k = tostring(tb.Text or ""):match("^%s*(.-)%s*$") or ""
    setStatus(C_ACC, "Loading client...")
    btnCheck.Text = "Loading..."
    task.spawn(function()
        local ok, res = fetchPayload(k)
        if ok then
            winRes, winKey = res, k
            setStatus(C_OK, "Unlocked (" .. tostring(res.plan or "PRO") .. ")")
            TweenService:Create(bSc, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.92 }):Play()
            task.wait(0.20)
            waiting = false
        else
            setStatus(C_ERR, tostring(res or "Invalid key"))
            btnCheck.Text = "Verify & Launch"; busy = false
            local p = box.Position
            for _, ox in ipairs({ -6, 6, -4, 4, 0 }) do box.Position = UDim2.new(p.X.Scale, p.X.Offset + ox, p.Y.Scale, p.Y.Offset); task.wait(0.03) end
        end
    end)
end
btnCheck.MouseButton1Click:Connect(submitKey)
tb.FocusLost:Connect(function(e) if e then submitKey() end end)
btnBuy.MouseButton1Click:Connect(function() copyStr(CFG.BuyUrl); setStatus(C_ACC, "Buy link copied to clipboard!") end)
btnHwid.MouseButton1Click:Connect(function() copyStr(getHWID()); setStatus(C_ACC, "HWID copied to clipboard!") end)
closeBtn.MouseButton1Click:Connect(function() waiting = false end)

local prevMB = UserInputService.MouseBehavior
while waiting and kGui and kGui.Parent do
    local now = os.clock()
    stGrad.Rotation = (now * 45) % 360; tGrad.Offset = Vector2.new(-0.6 + ((now * 0.45) % 1.2), 0)
    duck.Position = UDim2.new(0, 0, 0, -math.max(0, math.sin(now * 6.4)) * 2.5)
    UserInputService.MouseIconEnabled = true
    if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then UserInputService.MouseBehavior = Enum.MouseBehavior.Default end
    task.wait(0.03)
end
pcall(function() c1:Disconnect(); c2:Disconnect(); c3:Disconnect(); kGui:Destroy() end)
pcall(function() UserInputService.MouseBehavior = prevMB end)
if winRes and winKey then launchPayload(winKey, winRes) end
