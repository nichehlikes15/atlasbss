-- Atlas self-diagnostic: shows what's happening in a visible window.
-- Run in-game with:
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/nichehlikes15/atlasbss/fix/memory-match-stuck-watchdog/diag.lua"))()

local URL = "https://raw.githubusercontent.com/nichehlikes15/atlasbss/fix/memory-match-stuck-watchdog/script_dev.lua"
local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local lines = {}
local function log(fmt, ...)
	local msg = string.format(fmt, ...)
	table.insert(lines, msg)
	print(msg)
end

log("=== Atlas diagnostic ===")
log("game.Name        : %s", tostring(game.Name))
log("loadstring       : %s", type(loadstring))
log("getconnections   : %s", type(getconnections))
log("gethui           : %s", type(gethui))
log("queue_on_teleport: %s", type(queue_on_teleport))
log("_G.loading       : %s   (true = stuck guard, blocks the script)", tostring(_G.loading))
log("_G.atlas         : %s", tostring(_G.atlas))

-- Fetch test
local fetchOk, fetched = pcall(function() return game:HttpGet(URL) end)
if fetchOk and type(fetched) == "string" then
	log("HttpGet          : OK (%d bytes)", #fetched)
else
	log("HttpGet          : FAILED -> %s", tostring(fetched))
end

-- Result window: try hidden-UI, CoreGui, PlayerGui in order
local candidates = {}
local okHui, hui = pcall(function() return gethui() end)
if okHui and hui then table.insert(candidates, hui) end
table.insert(candidates, game:GetService("CoreGui"))
local okPg, pg = pcall(function() return Player.PlayerGui end)
if okPg and pg then table.insert(candidates, pg) end
for _, p in ipairs(candidates) do
	local old = p:FindFirstChild("AtlasDiag")
	if old then pcall(function() old:Destroy() end) end
end

local gui = Instance.new("ScreenGui")
gui.Name = "AtlasDiag"
local shown = false
for _, p in ipairs(candidates) do
	local ok = pcall(function() gui.Parent = p end)
	if ok then
		shown = true
		break
	end
end

local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 620, 0, 580)
label.Position = UDim2.new(0, 40, 0, 40)
label.TextWrapped = true
label.TextYAlignment = Enum.TextYAlignment.Top
label.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
label.TextColor3 = Color3.fromRGB(235, 235, 235)
label.Font = Enum.Font.Gotham
label.TextSize = 15
label.Text = "..."
label.Parent = gui

local function refresh()
	label.Text = table.concat(lines, "\n")
end
refresh()

-- Clear the stuck guard from previous failed runs, then try the real script
log("--- trying script run ---")
refresh()
_G.loading = nil
if fetchOk then
	local runOk, runErr = pcall(function()
		loadstring(fetched)()
	end)
	log("run returned     : %s", tostring(runOk))
	if not runOk then
		log("error              : %s", tostring(runErr))
	end
	pcall(function() task.wait(4) end)
	log("_G.atlas after   : %s", tostring(_G.atlas))
end
_G.loading = nil
refresh()