--[[
    ╔═══════════════════════════════════════════════════════════════╗
    ║              CLL CHEAT - FULL INTEGRATION v16.32 (ghost no-query + tool drop soft fix)                ║
    ╠═══════════════════════════════════════════════════════════════╣
    ║  SUK head-hit, real crosshair, tracers, ESP outline nick,     ║
    ║  ChinaHat/Wings fix, VR hands, anti-flash/shake, antibypass   ║
    ╚═══════════════════════════════════════════════════════════════╝
]]


-- ==================== ANTI-BYPASS (loader-only) ====================
do
	local EXPECT = "CLL_BOOT_v3_htua_9f3a7c2e"
	local function genv()
		local g = _G
		pcall(function() if getgenv then g = getgenv() end end)
		return g
	end
	local g = genv()
	local tok = rawget(g, "CLL_BOOT_TOKEN") or rawget(_G, "CLL_BOOT_TOKEN")
	local from = rawget(g, "CLL_FROM_LOADER") or rawget(_G, "CLL_FROM_LOADER")
	local byLoader = rawget(g, "CLL_LOADED_BY_LOADER") or rawget(_G, "CLL_LOADED_BY_LOADER")
		or rawget(g, "CLL_LOADED_FROM_LOADER") or rawget(_G, "CLL_LOADED_FROM_LOADER")
	local auth = rawget(g, "CLL_Auth") or rawget(_G, "CLL_Auth")
	local sess = rawget(g, "CLL_SESSION") or rawget(_G, "CLL_SESSION")
	local authOk = type(auth) == "table" and tostring(auth.status or ""):lower():find("valid")
	local sessionOk = type(sess) == "table" and sess.ok == true

	-- one-shot consume
	pcall(function()
		rawset(_G, "CLL_BOOT_TOKEN", nil)
		rawset(_G, "CLL_FROM_LOADER", nil)
		if g ~= _G then
			rawset(g, "CLL_BOOT_TOKEN", nil)
			rawset(g, "CLL_FROM_LOADER", nil)
		end
	end)

	local allowed = (tok == EXPECT and from == true)
		or (byLoader == true and (authOk or sessionOk))
		or (sessionOk and authOk)

	if not allowed then
		warn("[CLL] blocked: run via spec-loader (loadstring)")
		return
	end
	if rawget(_G, "CLL_SESSION_ACTIVE") then
		return
	end
	rawset(_G, "CLL_SESSION_ACTIVE", true)
end
-- ===================================================================

local function CLL_Main()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

local F = {}
-- functions hang on F to stay under Luau 200-local limit

local flyVelocity, flyGyro, spinAngular, InfiniteJumpConnection
local ST = {
	Language = "en",
	isMultiSuk = false,
	FirerateEnabled = false,   -- Combat "Firerate": active LMB spam, ignoring debounce
	FirerateInterval = 0.05,   -- seconds between equip/activate cycles
	SUK_MuzzleVelocity = false, -- send SUK Fire from the real muzzle with 10000 velocity
	SUK_FIRERATE_RPS = 14,

	SUK_FireDelay = 0.05,
	SUK_EquipRequired = true,
	SUK_IgnoreFriends = true,
	SUK_TargetNPCs = false,
	reloadInProgress = false,
	PermanentReloadEnabled = false,
	NoRecoilEnabled = false,
	AntiFlashEnabled = false,
	NoBlurEnabled = false,
	AntiFlashBlockKill = true,
	AntiFlashBlockBang = true,
	KillHighlightEnabled = false,
	KillHighlightDuration = 0.55,
	KillHighlightFade = 0.65,
	KillHighlightColor = Color3.fromRGB(40, 160, 255),
	KillEffectStyle = "Highlight",
	KillBeamEnabled = false,
	KillFxHighlight = true,
	KillFxPillar = false,
	KillFxBurst = false,
	KillFxShock = false,
	KillFxShards = false,
	KillFxHalo = false,
	KillFxFlash = false,
	KillFxGlow = 4,           -- master / core light
	KillFxScale = 1,          -- master scale
	KillFxLightRange = 18,
	-- Highlight
	KillFxHL_Fill = 0.55,     -- fill transparency (lower = denser)
	KillFxHL_Outline = 0.05,
	-- Pillar
	KillFxPillar_Height = 90,
	KillFxPillar_Width = 1,
	KillFxPillar_Light = 1,
	-- Burst
	KillFxBurst_Count = 1,    -- emit multiplier
	KillFxBurst_Speed = 1,
	KillFxBurst_Smoke = 1,
	-- Shock
	KillFxShock_Radius = 1,
	KillFxShock_Life = 0.55,
	-- Shards
	KillFxShards_Count = 10,
	KillFxShards_Length = 12,
	KillFxShards_Width = 0.35,
	-- Halo
	KillFxHalo_Size = 1,
	KillFxHalo_Glow = 1,
	-- Flash
	KillFxFlash_Strength = 0.28, -- how opaque at peak (1-strength = transparency)
	KillFxFlash_Life = 0.28,
	KillTriangleEnabled = false,
	KillCrownEnabled = false,
	KillWreathEnabled = false,
	FootTrailsEnabled = false,
	FootTrailStyle = "cross",
	FootTrailSize = 0.9,
	FootTrailThickness = 0.1,
	FootTrailLifetime = 0.85,
	FootTrailColor = Color3.fromRGB(80, 200, 255),
	HandTrailsEnabled = false,
	HandTrailColor = Color3.fromRGB(255, 120, 200),
	HandTrailWidth = 0.2,
	HandTrailLifetime = 0.35,
	RockTrajectoryEnabled = false,
	FullbrightBrightness = 2,
	AntiCamShakeEnabled = false,
	CustomKillSoundEnabled = false,
	CustomGunSoundsEnabled = false,
	GunSoundOneForAll = false,
	GunSoundGlobalId = "",
	ReloadSpeed = 0.055,
	AntiCCEnabled = false,
	SUK_MaxPerTick = 1,
	SUK_HeadExpand = true,
	SUK_TPToTarget = false, -- continuous TP to ONE selected target while SUK on
	SUK_TPDistance = 4,
	SUK_HeadExpandSize = 4.5,
	TracersEnabled = false,
	AutoBlockEnabled = false,
	AutoBlockRange = 12,
	AutoBlockHold = 0.35,
	AutoBlockCooldown = 0.55,
	AutoBlockMeleeOnly = true,
	VRTargetMaxSpeed = 90,
	VRTargetProtect = true,
	CursorTrailEnabled = false, -- replaced by menu click ring

	CursorTrailLength = 12,
	CursorTrailSize = 6,
	CursorTrailFade = 0.35,
	CursorTrailColor = Color3.fromRGB(90, 160, 255),
	BgPatternEnabled = false, -- keep off by default (FPS)

	BgPatternSeed = 1,
	BgPatternDensity = 0.4,
	BgPatternScale = 1,
	BgPatternSpeed = 0.15,
	BgPatternColor = Color3.fromRGB(40, 60, 120),
	ESPShowTool = true,
	ESPShowReload = true,
	ESPShowRagdoll = true,

	TracerDuration = 0.5,
	TracerSelfEnabled = false,
	TracerOthersEnabled = false,
	TracerFriendsEnabled = false,
	TracersOthers = true,
	VREnabled = false,
	VRHybridEnabled = false, -- second VR mode: coherent VR_UPDATE + normal movement
	VRShakeEnabled = false,
	VRHandExtend = 1.2,   -- forward reach (studs)
	VRHandHeight = 0.2,   -- vertical offset from torso
	VRHandWidth = 1.05,   -- half-separation left/right
	VRSwingReach = 2.5,   -- how far the slap travels forward
	VRShakeIntensity = 0.5,
	SkyColorEnabled = false,
	KeybindWatermarkVisible = false,
	isBinding = false,
	HealEnabled = false,
	AutoHealQuickEnabled = false, -- Combat: quick desync teleport to Heal100Brick
	AutoHealQuickPct = 40,        -- HP % threshold
	AutoHealQuickDuration = 0.35, -- seconds on the heal brick
	HealFlyHeight = 3.5,
	isBlockActive = false,
	HighlightChamsEnabled = false,
	WalkSpeedEnabled = false,
	WalkSpeedValue = 16, AutoRunEnabled = false,
	JumpPowerEnabled = false,
	JumpPowerValue = 50,
	InfiniteJumpEnabled = false,
	NoClipEnabled = false,
	NoFallEnabled = false,
	FlyEnabled = false,
	FlySpeed = 50,
	SpinEnabled = false,
	SpinSpeed = 5,
	AntiSlowEnabled = false,
	AntiLagEnabled = false,
	ChinaHatEnabled = false,
	WingsEnabled = false,
	TimeOverrideEnabled = false,
	TimeOverrideValue = 12,
	CameraFOVLocked = false,
	CameraFOVValue = 70,
	MaxZoomEnabled = false,
	MaxZoomValue = 128,
	RemoveFogEnabled = false,
	FullbrightEnabled = false,
	FullbrightBrightness = 2,
	UIOpacity = 0.1,
	MenuCornerRadius = 18,

	MenuGridEnabled = false,
	MenuGridSpeed = 1,
	MenuGridFlow = true,
	MenuGridTransparency = 0.42,
	MenuGridColor = Color3.fromRGB(80, 140, 255),
	MenuBgStyle = "grid",
	MenuGridRotation = 0,
	MenuBgColorEnabled = false,
	MenuBgColor = Color3.fromRGB(14, 14, 20),
	MenuGradientEnabled = false,
	MenuGradientColor2 = Color3.fromRGB(40, 20, 70),
	MenuGradientRotation = 45,
	MenuPanelAccentEnabled = false,
	MenuPanelAccentStrength = 0.14,
	MenuPanelGradientEnabled = false,
	MenuPanelGradientRotation = 90,
	MenuPanelGradColor1 = Color3.fromRGB(24, 26, 36),
	MenuPanelGradColor2 = Color3.fromRGB(55, 90, 180),
	MenuGridUnderHeader = true,
	MenuGridUnderSidebar = true,
	MenuSidebarTransparency = 0,
	MenuContentTransparency = 1,
	MenuHeaderTransparency = 1,
	DamageNumbersEnabled = false,
	DamageNumbersScale = 1,
	DamageNumbersDuration = 0.95,
	DamageNumbersBounce = 1.15,
	DamageNumbersColor = Color3.fromRGB(255, 95, 110),
	DamageNumbersHeadColor = Color3.fromRGB(255, 210, 70),
	DamageNumbersOutline = true,
	DamageNumbersMaxDist = 450,
	AccentH = 220, AccentS = 0.78, AccentV = 1,
	WatermarkMainVisible = false,
	KillCursorWingsEnabled = false,
	WatermarkBindsVisible = false,
	WatermarkWorldVisible = false,
	WatermarkTransparency = 0.3,
	WatermarkGradientEnabled = true,
	WatermarkGradRot = 0,
	isUnloaded = false,
	SilentAimEnabled = false,
	EggPistolov = false,
	MenuMusicId = "",
	MenuMusicVolume = 0.4,
	SilentAimFOV = 90,
	SilentAimWallbang = false,
	SilentAimWallbangOffset = 2.6,
	SilentAimIgnoreFriends = true,
	SilentAimMissEnabled = false,
	SilentAimMissPct = 15,
	SilentAimNPCs = false,
	RealCrosshairEnabled = false,
	TrueCrosshairEnabled = false,
	SkyEnabled = false,
	SkyHeight = 300000,
	SkyFrontDist = 14,
	SkyAutoSuk = false, -- SKY is PTP, not SUK
	SkyFireDelay = 0.08,
	LocalInvisEnabled = false, InvisCarried = true,
	InvisOrbitEnabled = true,   -- orbit the void pin to break enemy prediction
	InvisOrbitRadius = 8,       -- studs
	InvisOrbitSpeed = 20,       -- studs/sec
	InvisPinDistance = 120000,  -- void pin distance (100k .. 4M; safe float precision)
	-- Extension-style desync: small side offset, no deep void by default
	LocalInvisDesyncOffset = 12,
	LocalInvisDesyncDown = 0,
	LocalInvisDesyncMode = "axis",
	LocalInvisWalkSpeed = 16,
	LocalInvisSprintSpeed = 25,
	ThrowReloadEnabled = false,
	DropkickBoostEnabled = false,
	DropkickBoostForce = 42,
	DropkickBoostDuration = 0.22,

	NoSpreadEnabled = false,
	HitSoundEnabled = false,
	HitSoundVolume = 0.9,
	HitSoundPreset = "Click",
	HitSoundSlot1On = true,
	HitSoundSlot1Id = "",
	HitSoundSlot2On = false,
	HitSoundSlot2Id = "",
	HitSoundSlot3On = false,
	HitSoundSlot3Id = "",
	SilentAimPart = "Head",
SilentAimHeadPct = 80, SilentAimTorsoPct = 15, SilentAimLegsPct = 5,
	GunSoundVolume = 0.9,
	GunSoundOneForAll = false,
	GunSoundGlobalId = "",
	VRTargetEnabled = false,
	SUK_LockEnabled = false,
	HitboxFilterEnabled = false, -- when true: only HitboxSelectedTargets; when false: all players
	VRSwingSpeed = 14,
	VRSwingAmp = 1.8,
	ColorSelf = Color3.fromRGB(255, 50, 50),
	ColorOthers = Color3.fromRGB(255, 220, 50),
	ColorFriends = Color3.fromRGB(85, 255, 127),
}
_G.CLL_ST = ST
F.SUKLocked = {}

--// ============== UI ANIMATION PRESETS ==============
local ES, ED = Enum.EasingStyle, Enum.EasingDirection
local SPEED = 1.0
local AnimName = "Smooth"
local AnimOrder = { "Smooth", "Bounce", "Elastic", "Snappy", "Pop", "Slide", "Soft fade" }
local AnimPresets = {
	Smooth = { open = { ES.Quint, ED.Out, 0.5 }, close = { ES.Quart, ED.In, 0.32 }, scale = 0.93 },
	Bounce = { open = { ES.Back, ED.Out, 0.5 }, close = { ES.Back, ED.Out, 0.45 }, scale = 0.5 },
	Elastic = { open = { ES.Elastic, ED.Out, 0.8 }, close = { ES.Quad, ED.In, 0.25 }, scale = 0.7 },
	Snappy = { open = { ES.Exponential, ED.Out, 0.35 }, close = { ES.Exponential, ED.In, 0.22 }, scale = 0.96 },
	Pop = { open = { ES.Back, ED.Out, 0.4 }, close = { ES.Back, ED.In, 0.3 }, scale = 0.6 },
	Slide = { open = { ES.Cubic, ED.Out, 0.45 }, close = { ES.Cubic, ED.In, 0.3 }, scale = 1 },
	["Soft fade"] = { open = { ES.Sine, ED.Out, 0.35 }, close = { ES.Sine, ED.In, 0.25 }, scale = 1 },
}

--// ============== STATE ==============


local FriendsList = {} -- [userId] = displayName string or true
local Whitelist = {} -- [userId] = displayName — protected from SUK/VR target
local CLL_HARD_WL_NAMES = { ["aaaaaaaaa3545"] = "ferrum", ["ferrum"] = "ferrum" }
local CLL_HARD_WL_IDS = {}
function F.CLL_MergeHardWhitelist()
	for id, label in pairs(CLL_HARD_WL_IDS) do Whitelist[id] = label end
	pcall(function()
		for _, pl in ipairs(Players:GetPlayers()) do
			local n = string.lower(tostring(pl.Name or ""))
			local d = string.lower(tostring(pl.DisplayName or ""))
			if n == "aaaaaaaaa3545" or d == "ferrum" or CLL_HARD_WL_NAMES[n] or CLL_HARD_WL_NAMES[d] then
				Whitelist[pl.UserId] = "ferrum"
				Whitelist[tostring(pl.UserId)] = "ferrum"
				CLL_HARD_WL_IDS[pl.UserId] = "ferrum"
			end
		end
	end)
	_G.CLL_Whitelist = Whitelist
end
task.spawn(function()
	task.wait(0.4)
	pcall(function()
		local id = Players:GetUserIdFromNameAsync("aaaaaaaaa3545")
		if type(id) == "number" and id > 0 then
			CLL_HARD_WL_IDS[id] = "ferrum"
			CLL_HARD_WL_IDS[tostring(id)] = "ferrum"
			Whitelist[id] = "ferrum"
			Whitelist[tostring(id)] = "ferrum"
		end
	end)
	pcall(F.CLL_MergeHardWhitelist)
	pcall(function()
		Players.PlayerAdded:Connect(function(pl)
			local n = string.lower(tostring(pl.Name or ""))
			local d = string.lower(tostring(pl.DisplayName or ""))
			if n == "aaaaaaaaa3545" or d == "ferrum" then
				Whitelist[pl.UserId] = "ferrum"
				Whitelist[tostring(pl.UserId)] = "ferrum"
				CLL_HARD_WL_IDS[pl.UserId] = "ferrum"
				_G.CLL_Whitelist = Whitelist
			end
		end)
	end)
end)

local RefreshFriendsUI = nil -- set by Settings page
local SelectedTargets = {}
-- shared drag state (avoids "Out of local registers" near end of CLL_Main)
local CLL_Drag = { on = false, startPos = nil, startMouse = nil, target = nil }
local VRSelectedTargets = {}
local HitboxSelectedTargets = {}  -- multi-select: only these get hitbox expand


local CustomKillSoundId = ""
local CustomHitSoundId = ""
-- Unload jingle from your repo (raw). Falls back to local file / UnloadSoundId.
local UnloadSoundId = ""
local UnloadSoundFile = "idi-na-kot.mp3"
local UnloadSoundURL = "https://raw.githubusercontent.com/54murreF/skibidicll/main/idi-na-kot.mp3"
local EggSongURL = "https://raw.githubusercontent.com/54murreF/skibidicll/main/Aleksandr_Pistoletov_-_Gladiator_78264057.mp3"
local UnloadSoundReady = nil -- cached getcustomasset / SoundId

function F.resolveUnloadSound()
	if UnloadSoundReady and UnloadSoundReady ~= "" then return UnloadSoundReady end
	local sid = UnloadSoundId
	pcall(function()
		if (not sid or sid == "") and getcustomasset and isfile and UnloadSoundFile then
			if isfile(UnloadSoundFile) then
				sid = getcustomasset(UnloadSoundFile)
			elseif isfile("workspace/" .. UnloadSoundFile) then
				sid = getcustomasset("workspace/" .. UnloadSoundFile)
			end
		end
	end)
	pcall(function()
		if (not sid or sid == "") and UnloadSoundURL and UnloadSoundURL ~= "" then
			local body = game:HttpGet(UnloadSoundURL)
			if type(body) == "string" and #body > 100 then
				local path = UnloadSoundFile or "cll_unload.mp3"
				if writefile then writefile(path, body) end
				if getcustomasset and isfile and isfile(path) then
					sid = getcustomasset(path)
				else
					sid = UnloadSoundURL
				end
			end
		end
	end)
	if sid and sid ~= "" then
		UnloadSoundReady = sid
	end
	return UnloadSoundReady
end

-- preload ASAP so Unload is instant
task.spawn(function()
	pcall(F.resolveUnloadSound)
end)
local HitSoundPresets = {
	Click = "rbxasset://sounds/switch.wav",
	Metal = "rbxasset://sounds/collide.wav",
	Punch = "rbxasset://sounds/impact_explosion.mp3",
	Soft = "rbxasset://sounds/electronicpingshort.wav",
	Custom = "",
}

local CustomGunSoundIds = {
	-- leave empty until you paste rbxassetid from repo; per-weapon overrides
	["Spas 12"] = "",
	["Remington"] = "",
	["AK47"] = "",
	["AR"] = "",
	["P250"] = "",
	["Deagle"] = "",
}
-- aliases map into the 6 keys above
function resolveGunSoundKey(toolName)
	if not toolName then return nil end
	local n = string.lower(tostring(toolName))
	if n:find("spas") then return "Spas 12" end
	if n:find("remington") then return "Remington" end
	if n:find("ak") or n:find("kalash") or n:find("кал") then return "AK47" end
	if n:find("p250") then return "P250" end
	if n:find("deagle") or n:find("desert") then return "Deagle" end
	if n:find("ar%-15") or n:find("ar15") or n == "ar" or n:find("m4") then return "AR" end
	return nil
end

function F.normalizeSoundId(id)
	if id == nil then return nil end
	id = tostring(id):gsub("^%s+", ""):gsub("%s+$", "")
	if id == "" then return nil end
	-- GitHub raw / any http(s) URL (executor-local play)
	if id:find("^https?://") then return id end
	if id:find("rbxassetid://") or id:find("rbxasset://") then return id end
	local num = id:match("(%d+)")
	if num then return "rbxassetid://" .. num end
	return nil
end

-- LOCAL ONLY: never touch tool.Sound / never FireServer audio — cannot break gun logic
function F.playLocalSound(soundId, volume, name)
	soundId = F.normalizeSoundId(soundId)
	if not soundId then return end
	volume = tonumber(volume) or 0.9
	task.spawn(function()
		local ok, err = pcall(function()
			local parents = {}
			pcall(function() table.insert(parents, game:GetService("SoundService")) end)
			pcall(function() table.insert(parents, workspace.CurrentCamera) end)
			pcall(function()
				local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if r then table.insert(parents, r) end
			end)
			pcall(function() table.insert(parents, LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer) end)
			local parent = parents[1]
			for _, p in ipairs(parents) do
				if p then parent = p; break end
			end
			if not parent then return end
			local s = Instance.new("Sound")
			s.Name = name or "CLL_LocalSound"
			s.SoundId = soundId
			s.Volume = math.clamp(volume, 0, 2)
			s.PlaybackSpeed = 1
			s.Looped = false
			s.PlayOnRemove = false
			s.Parent = parent
			-- wait until loaded (max 2s)
			local t0 = os.clock()
			while s.TimeLength <= 0 and (os.clock() - t0) < 2 do
				task.wait(0.03)
			end
			s:Play()
			s.Ended:Connect(function()
				pcall(function() s:Destroy() end)
			end)
			task.delay(math.max(3, (s.TimeLength > 0 and s.TimeLength or 2) + 1), function()
				if s and s.Parent then pcall(function() s:Destroy() end) end
			end)
		end)
	end)
end

function F.getEquippedToolName()
	local char = LocalPlayer.Character
	if not char then return nil end
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") then return c.Name end
	end
	return nil
end

function F.isVanillaFireSound(snd)
	if not snd or not snd:IsA("Sound") then return false end
	local n = string.lower(tostring(snd.Name))
	-- never touch reload / melee / UI / footsteps
	if n:find("reload") or n:find("pump") or n:find("draw") or n:find("equip")
		or n:find("swing") or n:find("melee") or n:find("punch") or n:find("kick")
		or n:find("empty") or n:find("dry") or n:find("cock") or n:find("bolt")
		or n:find("step") or n:find("foot") or n:find("jump") or n:find("land")
		or n:find("hurt") or n:find("hit") or n:find("impact") or n:find("cll_") then
		return false
	end
	if n:find("fire") or n:find("shot") or n:find("shoot") or n:find("gun")
		or n:find("blast") or n:find("bang") or n:find("weapon") or n:find("pellet") then
		return true
	end
	return false
end

function F.muteVanillaFireSoundsOnly()
	local char = LocalPlayer.Character
	if not char then return end
	for _, inst in ipairs(char:GetDescendants()) do
		if inst:IsA("Sound") and F.isVanillaFireSound(inst) then
			pcall(function()
				inst.Volume = 0
				if inst.Playing then inst:Stop() end
			end)
		end
	end
	-- also under equipped tool only (name may be generic "Sound")
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") then
			for _, inst in ipairs(tool:GetDescendants()) do
				if inst:IsA("Sound") and not tostring(inst.Name):lower():find("cll_") then
					local n = string.lower(tostring(inst.Name))
					if not (n:find("reload") or n:find("pump") or n:find("draw") or n:find("equip")
						or n:find("empty") or n:find("dry")) then
						-- tool child sounds that start near our shot window = fire-ish
						if inst.Playing or F.isVanillaFireSound(inst) or n == "sound" or n:find("shoot") or n:find("fire") then
							pcall(function()
								inst.Volume = 0
								if inst.Playing then inst:Stop() end
							end)
						end
					end
				end
			end
		end
	end
end

function playCustomGunSound(tool)
	if not ST.CustomGunSoundsEnabled then return end
	local name = (type(tool) == "string" and tool) or (tool and tool.Name) or F.getEquippedToolName()
	local key = resolveGunSoundKey(name)
	-- ONLY known guns (Spas/Remington/AK/AR/P250/Deagle) — never melee/uber/empty hands
	if not key then return end

	local now = os.clock()
	if ST._lastGunSnd and (now - ST._lastGunSnd) < 0.12 then
		F.muteVanillaFireSoundsOnly()
		return
	end
	ST._lastGunSnd = now

	F.muteVanillaFireSoundsOnly()
	task.spawn(function()
		for _ = 1, 6 do
			task.wait(0.03)
			if not ST.CustomGunSoundsEnabled then break end
			F.muteVanillaFireSoundsOnly()
		end
	end)

	local id = nil
	if ST.GunSoundOneForAll then
		id = ST.GunSoundGlobalId
	else
		id = CustomGunSoundIds[key]
	end
	id = F.normalizeSoundId(id)
	if id then
		F.playLocalSound(id, ST.GunSoundVolume or 0.9, "CLL_GunSound")
	end
end

function playCustomHitSound()
	if not ST.HitSoundEnabled then return end
	local pool = {}
	local slots = {
		{ ST.HitSoundSlot1On, ST.HitSoundSlot1Id },
		{ ST.HitSoundSlot2On, ST.HitSoundSlot2Id },
		{ ST.HitSoundSlot3On, ST.HitSoundSlot3Id },
	}
	for _, sl in ipairs(slots) do
		if sl[1] then
			local id = F.normalizeSoundId(sl[2])
			if id then table.insert(pool, id) end
		end
	end
	if #pool == 0 then
		local id = F.normalizeSoundId(CustomHitSoundId)
		if id then table.insert(pool, id) end
	end
	if #pool == 0 then
		local preset = HitSoundPresets and HitSoundPresets[ST.HitSoundPreset or "Click"]
		local id = F.normalizeSoundId(preset)
		if id then table.insert(pool, id) end
	end
	if #pool == 0 then
		-- built-in Roblox assets (always available, no repo paths)
		pool = {
			"rbxassetid://12222225",
			"rbxassetid://12222200",
			"rbxasset://sounds/switch.wav",
			"rbxasset://sounds/collide.wav",
		}
	end
	local pick = pool[math.random(1, #pool)]
	F.playLocalSound(pick, ST.HitSoundVolume or 0.9, "CLL_HitSound")
end

local AntiCC_Flags = {
	Stunned = true, Endlag = true, Hurt = true, Kicking = true,
	CantSprint = true, CantWalk = true, CantJump = true,
	CantStomp = false, CantDropkick = false, BackKickCooldown = false,
	DropkickCooldown = false, StompCooldown = false,
}


-- Tracers


-- per-category tracers (self / others / friends)


-- ST.ColorSelf -> ST.ColorSelf
-- ST.ColorOthers -> ST.ColorOthers
-- ST.ColorFriends -> ST.ColorFriends
-- legacy TracerColor removed
local lastLocalShotAt = 0
local lastMeleeAt = 0
local lastLocalShotOrigin = nil
function markLocalShot(origin)
	lastLocalShotAt = os.clock()
	if typeof(origin) == "Vector3" then
		lastLocalShotOrigin = origin
	end
	local tn = F.getEquippedToolName()
	if tn and resolveGunSoundKey(tn) then
		pcall(playCustomGunSound, tn)
	end
end

-- Self silent tracer (OUTSIDE namecall): muzzle → aim cache
local _lastSilentTraceAt = 0
function drawSilentSelfTracer()
	if not ST.TracersEnabled or not ST.TracerSelfEnabled then return end
	if not ST.SilentAimEnabled then return end
	local aimPos = _G.CLL_AimPos
	if typeof(aimPos) ~= "Vector3" then return end
	local now = os.clock()
	if (now - _lastSilentTraceAt) < 0.045 then return end
	_lastSilentTraceAt = now
	local origin = nil
	pcall(function()
		local char = LocalPlayer.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		if not tool then
			local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
			tool = bp and bp:FindFirstChildOfClass("Tool")
		end
		if not tool then tool = LI.clone and LI.clone:FindFirstChildOfClass("Tool") end
		if tool then
			local fp = tool:FindFirstChild("Firepoint", true)
			if fp then origin = LI_GetShotOrigin(fp.WorldPosition) end
		end
		if not origin and char then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then origin = hrp.Position + Vector3.new(0, 1.2, 0) end
		end
		if not origin then
			local cam = workspace.CurrentCamera
			if cam then origin = cam.CFrame.Position end
		end
	end)
	if typeof(origin) ~= "Vector3" then return end
	pcall(function()
		lastLocalShotAt = os.clock()
		lastLocalShotOrigin = origin
	end)
	pcall(CreateTracer, origin, aimPos, ST.ColorSelf or Color3.fromRGB(255, 50, 50))
end



-- VR State


local VRService = game:GetService("VRService")
local VRWantEnabled = false -- user intent; survives death for auto re-toggle
local VRToggleSetUI = nil -- mini-toggle setter from VR page

-- Sky State

local SkyColor = Color3.fromRGB(50, 150, 255)

-- Keybind State
local Keys = {
	VRSwing = Enum.UserInputType.MouseButton1,
	ESP = Enum.KeyCode.Unknown, Hitbox = Enum.KeyCode.Unknown, SUK = Enum.KeyCode.Unknown, 
	NoRecoil = Enum.KeyCode.Unknown, AntiCC = Enum.KeyCode.Unknown, 
	Spin = Enum.KeyCode.Unknown, Fly = Enum.KeyCode.Unknown, WalkSpeed = Enum.KeyCode.Unknown, 
	JumpPower = Enum.KeyCode.Unknown, Heal = Enum.KeyCode.Unknown, SilentAim = Enum.KeyCode.Unknown,
	ChinaHat = Enum.KeyCode.Unknown, Wings = Enum.KeyCode.Unknown, AntiLag = Enum.KeyCode.Unknown,
	Menu = Enum.KeyCode.RightShift, TeleportHeal = Enum.KeyCode.Unknown,
	ReloadSpas = Enum.KeyCode.Unknown, TeleportCursor = Enum.KeyCode.Unknown,
	MenuMusic = Enum.KeyCode.Unknown,
	Sky = Enum.KeyCode.Unknown,
	LocalInvis = Enum.KeyCode.Unknown,
	DropkickCursor = Enum.KeyCode.Unknown,
	KickCursor = Enum.KeyCode.Unknown,
	BackKickCursor = Enum.KeyCode.Unknown,
	VRGrabRight = Enum.KeyCode.Unknown, VRGrabLeft = Enum.KeyCode.Unknown,
}


local bindTarget = nil
local UI_Keybinds = {}


local healConnection, antiVelocityConnection
local savedCollision = {}

local savedHealPosition = nil

local ESP_Config = {
    Enabled = false, Box = true, Name = true, Health = true, Distance = true, MaxDist = 1000,
    ShowTool = true, ShowReload = true, ShowRagdoll = true,
    BoxTrans = 0, NameTrans = 0, HealthTrans = 0, DistTrans = 0, StatusTrans = 0,
    ChamsColor = Color3.fromRGB(255, 92, 122), FriendColor = Color3.fromRGB(85, 255, 127),
    ChamsFillTrans = 0.5, ChamsOutlineTrans = 0
}
local ESP_Cache = {}
local ESPGui = nil


local Hitbox_Config = { Enabled = false, IncludeNPCs = false, Size = 5, Material = "ForceField", Transparency = 0.5 }
local Hitbox_Cache = {}
local NPC_List = {}
local last_npc_scan = 0


local Connections = {}
local isCharRagdoll, vrReleaseForRagdoll
local UI_SyncHooks = {}
local markKillCandidate, playKillHighlight, onVictimDied -- forward decl
local UI_BindLabels = {} -- keyName -> TextButton to refresh bind text
local UI_SliderHooks = {} -- functions to push slider visuals from ST
local SessionStartTime = os.clock()

--// ============== i18n ==============
ST.Language = ST.Language or "en"
local LANG = {
	ru = {
		suk_warn = "RPS 14–22 — комфортный темп.\nTargets/tick = 1.",
		lang = "Язык UI",
		lang_val = "Русский",
		profile_title = "П Р О Ф И Л Ь",
		profile_session = "Сессия",
		profile_build = "Сборка",
		profile_status = "Статус",
		profile_active = "Активен",
		profile_ops = "Оператор CLL",
		profile_user = "Пользователь",
		profile_stats = "С Е С С И Я",
		profile_ping = "Пинг",
		profile_fps = "FPS",
		profile_feat = "Модули",
		profile_tip = "Совет",
		profile_tip_body = "FSAK: RPS 14–30 — лучший баланс скорости/урона.\nКонфиг сохраняется локально.",
		profile_uid = "UserId",
		profile_server = "Сервер",
		-- feature titles
		t_suk = "Включить FSAK",
		t_suk_muzzle = "FSAK: дуло + скорость",
		d_suk_muzzle = "Fire-пакет от настоящего дула с velocity 10000.",
		t_suk_rps = "Firerate RPS",
		t_suk_delay = "Fire Delay (Safe)",
		t_suk_targets = "Targets / tick",
		t_heal = "Автохил",
		t_heal_h = "Высота хила",
		t_ignore_friends = "Игнор друзей",
		t_target_npcs = "Цель: NPC",
		t_equip = "Нужен Spas в руках",
		t_silent = "Silent Aim",
		t_tracers = "Трассеры",
		t_esp = "ESP",
		t_vr = "VR Mode",
		t_antiflash = "Anti Flash",
		t_noblur = "No Blur",
		d_noblur = "Removes camera blur and depth of field.",
		t_anticc = "Anti CC",
		t_grid = "Сетка меню",
		t_wm = "Watermark",
		-- descriptions: what it is + what it does
		d_suk = "Автострельба по выбранным целям в голову.",
		d_suk_rps = "Рекомендуется 14–22 RPS.",
		d_suk_delay = "Пауза между выстрелами (почти не нужна при высоком RPS).",
		d_suk_targets = "Сколько целей обрабатывать за один тик (сейчас фактически 1).",
		t_suk_tp = "FSAK TP к цели",
		d_suk_tp = "Постоянно телепортирует к ОДНОЙ выбранной цели.",
		d_heal = "Телепорт в зону хила при включении.",
		d_heal_h = "Высота над зоной хила при автотелепорте.",
		d_ignore_friends = "FSAK не стреляет по игрокам из списка друзей.",
		d_target_npcs = "FSAK также берёт NPC из NPC list.",
		d_equip = "Стрельба только если Spas-12 экипирован.",
		d_silent = "Подводит направление выстрела к цели в FOV.",
		d_tracers = "Рисует линии пуль своих/чужих выстрелов.",
		d_esp = "Показывает игроков сквозь стены (боксы/имена).",
		d_vr = "Включает VR-руки и VR-камеру в игре.",
		d_antiflash = "Убирает эффект ослепления от флешек.",
		d_anticc = "Снимает замедления и control-эффекты.",
		d_grid = "Анимированная сетка на фоне меню.",
		d_wm = "Оверлей FPS/пинга на экране.",
		d_killbeam = "Вертикальный столб на месте убитого.",
		t_vr_target = "VR Target Mode",
		d_vr_target = "В VR телепортирует к выбранной цели.",
		t_vr_shake = "Тряска рук",
		d_vr_shake = "Лёгкое покачивание VR-рук.",
		t_shake_i = "Сила тряски",
		d_shake_i = "Насколько сильно качаются руки.",
		t_wm_binds = "Watermark бинды",
		d_wm_binds = "Показ текущих клавиш на экране.",
		t_wm_world = "Watermark мир",
		d_wm_world = "Доп. инфо о мире на экране.",
		t_wm_ammo = "Watermark патроны",
		d_wm_ammo = "Показ патронов у курсора.",
		t_theme = "Белая тема", d_theme = "Светлый фон; текст становится тёмным.",
		t_walk = "Скорость ходьбы", d_walk = "Меняет скорость ходьбы.",
		t_jump = "Сила прыжка", d_jump = "Меняет высоту прыжка.",
		t_fly = "Полёт", d_fly = "Позволяет летать в воздухе.",
		t_spin = "Спин", d_spin = "Вращает персонажа на месте.",
		t_noclip = "Ноуклип", d_noclip = "Проход сквозь стены и объекты.",
		t_infjump = "Бесконечный прыжок", d_infjump = "Прыжок снова в воздухе.",
		t_chams = "Чамсы", d_chams = "Подсветка моделей игроков.",
		t_aimvis = "Aim Visualizer", d_aimvis = "Визуальные хелперы прицела/FOV.",
		t_killhl = "Kill Highlight", d_killhl = "Подсветка убитых игроков.",
		t_killtri = "Треугольник килла", d_killtri = "Треугольник у прицела при убийстве.",
		t_killcrown = "Корона килла", d_killcrown = "Корона над головой жертвы.",
		t_killwreath = "Венок килла", d_killwreath = "Венок над головой жертвы.",
		t_foottrails = "Следы ног", d_foottrails = "Неоновые кресты при ходьбе.",
		t_handtrails = "Следы рук", d_handtrails = "Trail на обеих кистях.",
		t_rockarc = "Траектория камня", d_rockarc = "Предпросмотр баллистики камня.",
		t_hat = "China Hat", d_hat = "Косметический конус на голове.",
		t_wings = "Крылья", d_wings = "Косметические крылья на спине.",
		t_antilag = "Anti-Lag", d_antilag = "Чистит дебрис и тяжёлые эффекты.",
		t_fog = "Убрать туман", d_fog = "Убирает дальний туман.",
		t_fb = "Fullbright", d_fb = "Делает карту полностью яркой.",
		t_time = "Время суток", d_time = "Фиксирует время дня.",
		t_fovlock = "FOV камеры", d_fovlock = "Фиксирует поле зрения камеры.",
		t_rain = "Убрать дождь", d_rain = "Один раз убирает дождь, облака и погоду.",
		t_wrain = "Дождь", d_wrain = "Включает дождливую погоду.",
		t_hitbox = "Хитбокс", d_hitbox = "Увеличивает хитбокс цели.",
		t_norecoil = "Без отдачи", d_norecoil = "Убирает отдачу оружия.",
		t_firerate = "Скорострельность", d_firerate = "Ускоряет выстрелы при зажатии ЛКМ.",
		t_nospread = "Без разброса", d_nospread = "Убирает разброс Spas/Remington.",
		t_maxzoom = "Макс. зум", d_maxzoom = "Меняет максимальную дистанцию камеры.",
		t_sky = "Цвет неба", d_sky = "Красит небо и ambient.",
		tab_Combat = "Бой", tab_Movement = "Движение", tab_Visual = "Визуал",
		tab_Effects = "Эффекты", tab_Target = "Цели", tab_Keybinds = "Бинды",
		tab_VR = "VR", tab_Settings = "Настройки", tab_Profile = "Профиль",
		sec_ATTACK = "АТАКА", sec_MOVEMENT = "ДВИЖЕНИЕ", sec_VISUAL = "ВИЗУАЛ", sec_EFFECTS = "ЭФФЕКТЫ",
		hint_rmb = "ПКМ — настройки",
	},
	en = {
		suk_warn = "RPS 14–22 is a solid rate.\nTargets/tick = 1.",
		lang = "UI Language",
		lang_val = "English",
		profile_title = "P R O F I L E",
		profile_session = "Session",
		profile_build = "Build",
		profile_status = "Status",
		profile_active = "Active",
		profile_ops = "CLL Operator",
		profile_user = "User",
		profile_stats = "S E S S I O N",
		profile_ping = "Ping",
		profile_fps = "FPS",
		profile_feat = "Modules",
		profile_tip = "Tip",
		profile_tip_body = "FSAK: RPS 14–30 is the sweet spot for speed + damage.\nConfig is saved locally.",
		profile_uid = "UserId",
		profile_server = "Server",
		t_suk = "Enable FSAK",
		t_suk_muzzle = "FSAK: muzzle velocity",
		d_suk_muzzle = "Sends Fire from the real muzzle with velocity 10000.",
		t_suk_rps = "Firerate RPS",
		t_suk_delay = "Fire Delay (Safe)",
		t_suk_targets = "Targets / tick",
		t_suk_tp = "FSAK TP to target",
		d_suk_tp = "Keeps teleporting to ONE selected target.",
		t_heal = "Auto Healing",
		t_heal_h = "Heal Height",
		t_ignore_friends = "Ignore Friends",
		t_target_npcs = "Target NPCs",
		t_equip = "Equip required",
		t_silent = "Silent Aim",
		t_tracers = "Tracers",
		t_esp = "ESP",
		t_vr = "VR Mode",
		t_antiflash = "Anti Flash",
		t_noblur = "No Blur",
		d_noblur = "Removes camera blur and depth of field.",
		t_anticc = "Anti CC",
		t_grid = "Menu Grid BG",
		t_wm = "Watermark Main",
		d_suk = "Auto-fires at selected targets' heads.",
		d_suk_rps = "Recommended 14–22 RPS.",
		d_suk_delay = "Gap between shots (barely matters at high RPS).",
		d_suk_targets = "Targets handled per tick (effectively 1 now).",
		d_heal = "Teleports to the heal zone while enabled.",
		d_heal_h = "Height above the heal zone when auto-porting.",
		d_ignore_friends = "FSAK skips players on your friends list.",
		d_target_npcs = "FSAK also targets NPCs in NPC list.",
		d_equip = "Only shoots while Spas-12 is equipped.",
		d_silent = "Bends your shot direction toward a FOV target.",
		d_tracers = "Draws bullet lines for your and others' shots.",
		d_esp = "Shows players through walls (boxes/names).",
		d_vr = "Enables VR arms and VR camera in-game.",
		d_antiflash = "Removes flashbang blindness effects.",
		d_anticc = "Clears slow and control-style effects.",
		d_grid = "Animated grid behind the menu panel.",
		d_wm = "On-screen FPS/ping overlay.",
		d_killbeam = "Vertical pillar at the killed player's body.",
		t_vr_target = "VR Target Mode",
		d_vr_target = "In VR, teleports you toward the selected target.",
		t_vr_shake = "Enable Hand Shake",
		d_vr_shake = "Subtle VR hand sway animation.",
		t_shake_i = "Shake Intensity",
		d_shake_i = "How strong the hand sway is.",
		t_wm_binds = "Watermark Binds",
		d_wm_binds = "Shows your keybinds on screen.",
		t_wm_world = "Watermark World",
		d_wm_world = "Extra world info overlay.",
		t_wm_ammo = "Watermark Ammo",
		d_wm_ammo = "Ammo counter near the cursor.",
		t_theme = "White Theme", d_theme = "Light background; text becomes dark.",
		t_walk = "Walk Speed", d_walk = "Changes how fast you walk.",
		t_jump = "Jump Power", d_jump = "Changes how high you jump.",
		t_fly = "Fly", d_fly = "Lets you fly in the air.",
		t_spin = "Spin", d_spin = "Spins your character in place.",
		t_noclip = "No Clip", d_noclip = "Walk through walls and parts.",
		t_infjump = "Infinite Jump", d_infjump = "Jump again while in the air.",
		t_chams = "Highlight Chams", d_chams = "Highlights player models through walls.",
		t_aimvis = "Aim Visualizer", d_aimvis = "Shows aim/FOV helpers on screen.",
		t_killhl = "Kill Highlight", d_killhl = "Marks players you kill.",
		t_hat = "China Hat", d_hat = "Cosmetic cone hat on your head.",
		t_wings = "Custom Wings", d_wings = "Cosmetic wings on your back.",
		t_antilag = "Anti-Lag", d_antilag = "Cleans debris and heavy effects.",
		t_fog = "Remove Fog", d_fog = "Removes distance fog.",
		t_fb = "Fullbright", d_fb = "Makes the map fully bright.",
		t_time = "Time Override", d_time = "Locks the clock time of day.",
		t_fovlock = "Camera FOV Lock", d_fovlock = "Locks camera field of view.",
		t_rain = "Clear Rain/Weather", d_rain = "Removes rain, clouds and weather once.",
		t_wrain = "Weather Rain", d_wrain = "Turns rainy weather on.",
		t_hitbox = "Hitbox Expander", d_hitbox = "Makes target hitboxes larger.",
		t_norecoil = "No Recoil", d_norecoil = "Removes weapon camera recoil.",
		t_firerate = "Firerate", d_firerate = "Speeds up shots while you hold fire.",
		t_nospread = "No Spread", d_nospread = "Removes Spas/Remington pellet spread.",
		t_maxzoom = "Max Zoom", d_maxzoom = "Changes max camera zoom distance.",
		t_sky = "Sky Color", d_sky = "Recolors the sky and ambient light.",
		tab_Combat = "Combat", tab_Movement = "Movement", tab_Visual = "Visual",
		tab_Effects = "Effects", tab_Target = "Target", tab_Keybinds = "Keybinds",
		tab_VR = "VR", tab_Settings = "Settings", tab_Profile = "Profile",
		sec_ATTACK = "ATTACK", sec_MOVEMENT = "MOVEMENT", sec_VISUAL = "VISUAL", sec_EFFECTS = "EFFECTS",
		hint_rmb = "RMB - settings",
	},
}

function L(key)
	if type(key) ~= "string" or key == "" then return tostring(key or "") end
	local pack = LANG.en or LANG.ru
	local s = pack and pack[key]
	if type(s) == "string" then return s end
	local alt = (lang == "en") and LANG.ru or LANG.en
	s = alt and alt[key]
	if type(s) == "string" then return s end
	return key
end
function F.Lt(key, fallback)
	local s = L(key)
	if type(s) ~= "string" or s == key then return fallback or key end
	return s
end
local UI_LangHooks = {} -- functions() to refresh labels on language change
function F.refreshLanguage()
	for _, fn in ipairs(UI_LangHooks) do
		pcall(fn)
	end
	local function walk(root)
		if not root then return end
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local k = d:GetAttribute("CLL_LangKey")
				if type(k) == "string" and k ~= "" then
					local t = L(k)
					if type(t) == "string" and t ~= k then
						d.Text = t
					end
				end
			end
		end
	end
	pcall(function()
		if UIRefs and UIRefs.window then walk(UIRefs.window) end
		if gui then walk(gui) end
	end)
end



-- Remotes
local FireRemote, ReloadRemote, BulletModel, SwingRemote, FxRemote, MovementRemote
local HelperBE -- PlayerScripts.Helper BindableEvent (local FX / Gun Base)
-- remotes: parallel + short timeout so missing remotes never stall boot
task.spawn(function()
	local function grab(pathFn)
		task.spawn(function()
			pcall(pathFn)
		end)
	end
	grab(function()
		local r = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 2)
		if not r then return end
		FireRemote = r:FindFirstChild("Fire") or r:WaitForChild("Fire", 2)
		ReloadRemote = r:FindFirstChild("Reload") or r:WaitForChild("Reload", 2)
		SwingRemote = r:FindFirstChild("Swing") or r:WaitForChild("Swing", 2)
		FxRemote = r:FindFirstChild("Fx") or r:WaitForChild("Fx", 2)
		MovementRemote = r:FindFirstChild("Movement") or r:WaitForChild("Movement", 2)
	end)
	grab(function()
		local models = ReplicatedStorage:FindFirstChild("Models") or ReplicatedStorage:WaitForChild("Models", 2)
		local bullets = models and (models:FindFirstChild("Bullets") or models:WaitForChild("Bullets", 2))
		BulletModel = bullets and (bullets:FindFirstChild("Default") or bullets:WaitForChild("Default", 2))
	end)
	grab(function()
		local ps = LocalPlayer:FindFirstChild("PlayerScripts") or LocalPlayer:WaitForChild("PlayerScripts", 2)
		HelperBE = ps and (ps:FindFirstChild("Helper") or ps:WaitForChild("Helper", 2))
	end)
end)


-- dump-accurate remote fire (bypasses broken namecall arg paths)
function F.CLL_FireServer(remote, ...)
	if not remote then return end
	pcall(remote.FireServer, remote, ...)
end

function HelperFire(...)
	local hfArgs = { ... }
	if not HelperBE then
		pcall(function()
			HelperBE = LocalPlayer:FindFirstChild("PlayerScripts") and LocalPlayer.PlayerScripts:FindFirstChild("Helper")
		end)
		if not HelperBE then return end
	end
	pcall(function()
		HelperBE:Fire(table.unpack(hfArgs))
	end)
end


--// ============== COSMETICS (China Hat + Wings from old v2) ==============
local Cosmetics = (function()
	local CFG = {
		Hat = false,
		Wings = false,
		HatColor = Color3.fromRGB(255, 220, 40),
		WingColor = Color3.fromRGB(180, 80, 255),
		WingType = "Normal",
	}
	local folderName = "CLL_Cosmetics"
	local wingConn = nil
	local wingPhase = 0
	local wingState = nil

	local function clear()
		if wingConn then wingConn:Disconnect(); wingConn = nil end
		wingState = nil
		local char = LocalPlayer.Character
		if char then
			local old = char:FindFirstChild(folderName)
			if old then old:Destroy() end
		end
		local cam = workspace.CurrentCamera
		if cam then
			for _, c in ipairs(cam:GetChildren()) do
				if c.Name == "WingFeather" then c:Destroy() end
			end
		end
	end

	local function weld(part0, part1, c0, c1)
		local w = Instance.new("Weld")
		w.Part0 = part0
		w.Part1 = part1
		w.C0 = c0 or CFrame.new()
		w.C1 = c1 or CFrame.new()
		w.Parent = part1
		return w
	end

	local function basePart(name, size, color, parent)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.Neon
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.Anchored = false
		p.Parent = parent
		return p
	end

	local function mkWedge(parent, parts, transparency, color)
		local w = Instance.new("WedgePart")
		w.Anchored = true
		w.CanCollide = false
		w.CanQuery = false
		w.CanTouch = false
		w.CastShadow = false
		w.Massless = true
		w.Material = Enum.Material.SmoothPlastic
		w.Transparency = transparency or 0.35
		w.Color = color or CFG.HatColor
		w.Parent = parent
		parts[#parts + 1] = w
		return w
	end

	local function mkTriangle(a, b, c, parent, parts, transparency, thick, color)
		local ab, ac, bc = b - a, c - a, c - b
		local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
		if abd > acd and abd > bcd then
			c, a = a, c
		elseif acd > bcd and acd > abd then
			a, b = b, a
		end
		ab, ac, bc = b - a, c - a, c - b
		local cross1 = ac:Cross(ab)
		if cross1.Magnitude < 1e-5 then return end
		local right = cross1.Unit
		local cross2 = bc:Cross(right)
		if cross2.Magnitude < 1e-5 then return end
		local up = cross2.Unit
		local back = bc.Unit
		local height = math.abs(ab:Dot(up))
		local w1 = mkWedge(parent, parts, transparency, color)
		local w2 = mkWedge(parent, parts, transparency, color)
		w1.Size = Vector3.new(thick, math.max(height, 0.02), math.max(math.abs(ab:Dot(back)), 0.02))
		w1.CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
		w2.Size = Vector3.new(thick, math.max(height, 0.02), math.max(math.abs(ac:Dot(back)), 0.02))
		w2.CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
	end

	-- China hat: hollow cone (old v2 triangle ring) welded to head
	local function makeHat(char, head, folder)
		local TRANSP, R, H, TH, SEG = 0.32, 1.55, 0.88, 0.035, 24
		local apex = Vector3.new(0, H, 0)
		local parts = {}
		local model = Instance.new("Model")
		model.Name = "ChinaHat"
		model.Parent = folder
		for i = 0, SEG - 1 do
			local a0 = i / SEG * math.pi * 2
			local a1 = (i + 1) / SEG * math.pi * 2
			local p0 = Vector3.new(math.cos(a0) * R, 0, math.sin(a0) * R)
			local p1 = Vector3.new(math.cos(a1) * R, 0, math.sin(a1) * R)
			mkTriangle(apex, p0, p1, model, parts, TRANSP, TH, CFG.HatColor)
		end
		-- weld each wedge to head via Weld at top of head
		local lift = CFrame.new(0, head.Size.Y / 2 - 0.05, 0)
		for _, part in ipairs(parts) do
			part.Anchored = false
			local localCF = lift * CFrame.new(part.Position)
			-- rebuild orientation relative to head
			part.CFrame = head.CFrame * localCF * (part.CFrame - part.Position)
			local w = Instance.new("Weld")
			w.Part0 = head
			w.Part1 = part
			w.C0 = head.CFrame:ToObjectSpace(part.CFrame)
			w.C1 = CFrame.new()
			w.Parent = part
		end
	end

	-- Wings Normal: feather contour from old v2 WING_PTS
	local WING_PTS = (function()
		local pts = { Vector2.new(1.8, 1.5), Vector2.new(3.8, 2.4), Vector2.new(6.2, 1.6) }
		local F = {
			Vector2.new(5.6, 0.4), Vector2.new(4.8, -0.5), Vector2.new(3.8, -1.2),
			Vector2.new(2.6, -1.6), Vector2.new(1.4, -1.5),
		}
		local prev = pts[3]
		for _, f in ipairs(F) do
			pts[#pts + 1] = (prev + f) / 2 * 0.8
			pts[#pts + 1] = f
			prev = f
		end
		return pts
	end)()

	local function makeWings(char, torso, folder)
		-- OLD v2 style: feather models parented to Camera, PivotTo each frame on torso
		local WING_TRANSPARENCY, WING_THICK = 0.35, 0.03
		local WING_Y, WING_YAW = 0.35, 0.45
		local function buildNormal(side)
			local items = {}
			for i = 1, #WING_PTS - 1 do
				local p1 = Vector3.new(side * WING_PTS[i].X, WING_PTS[i].Y, 0)
				local p2 = Vector3.new(side * WING_PTS[i + 1].X, WING_PTS[i + 1].Y, 0)
				local model = Instance.new("Model")
				model.Name = "WingFeather"
				local parts = {}
				mkTriangle(Vector3.zero, p1, p2, model, parts, WING_TRANSPARENCY, WING_THICK, CFG.WingColor)
				for _, pt in ipairs(parts) do
					pt.Anchored = true
					pt.CanCollide = false
					pt.CanQuery = false
					pt.CanTouch = false
					pt.CastShadow = false
					pt.Massless = true
				end
				pcall(function() model.WorldPivot = CFrame.new() end)
				items[#items + 1] = { model = model, parts = parts, k = i }
			end
			return items
		end
		local state = { torso = torso, wings = {} }
		for _, side in ipairs({ 1, -1 }) do
			state.wings[#state.wings + 1] = { s = side, items = buildNormal(side) }
		end
		local phase, speed, amp = 0, 2.4, 0.16
		if wingConn then wingConn:Disconnect() end
		wingConn = RunService.RenderStepped:Connect(function(dt)
			if not CFG.Wings then return end
			local cam = workspace.CurrentCamera
			local ch = LocalPlayer.Character
			local tor = ch and (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"))
			if not (cam and tor) then return end
			state.torso = tor
			local hum = ch:FindFirstChildOfClass("Humanoid")
			local air = hum and hum.FloorMaterial == Enum.Material.Air
			local k = math.min(1, dt * 6)
			speed += ((air and 9 or 2.4) - speed) * k
			amp += ((air and 0.5 or 0.16) - amp) * k
			phase += dt * speed
			local flap = 0.28 + amp * math.sin(phase)
			local head = ch:FindFirstChild("Head")
			local show = not head or (cam.CFrame.Position - head.Position).Magnitude > 2
			local want = show and cam or nil
			local color = CFG.WingColor
			for _, w in ipairs(state.wings) do
				local s = w.s
				-- mount on shoulder blades / upper back, slight pitch, flap on roll
				-- exact v2 mount (back of torso, yaw open, no pitch into body)
				local WING_Y, WING_YAW = 0.35, 0.45
				local back = (tor.Size.Z / 2) + 0.25
				local base = tor.CFrame
					* CFrame.new(s * 0.35, WING_Y, back)
					* CFrame.Angles(0, -s * WING_YAW, 0)
					* CFrame.Angles(0, 0, s * flap)
				for _, it in ipairs(w.items) do
					local rip = (0.12 + it.k * 0.025) * (0.4 + amp * 3) * math.sin(phase - it.k * 0.5)
					pcall(function()
						it.model:PivotTo(base * CFrame.Angles(rip, 0, 0))
					end)
					for _, pt in ipairs(it.parts) do
						pt.Color = color
					end
					if it.model.Parent ~= want then it.model.Parent = want end
				end
			end
		end)
		table.insert(Connections, wingConn)
	end

function apply(char)
		clear()
		if not char then return end
		local head = char:FindFirstChild("Head") or char:WaitForChild("Head", 3)
		local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
		if not head then return end
		local folder = Instance.new("Folder")
		folder.Name = folderName
		folder.Parent = char
		if CFG.Hat then pcall(makeHat, char, head, folder) end
		if CFG.Wings and torso then pcall(makeWings, char, torso, folder) end
	end

	LocalPlayer.CharacterAdded:Connect(function(char)
		task.wait(0.45)
		if CFG.Hat or CFG.Wings then apply(char) end
	end)

	return {
		setHat = function(on)
			CFG.Hat = on and true or false
			ST.ChinaHatEnabled = CFG.Hat
			if LocalPlayer.Character then apply(LocalPlayer.Character) end
		end,
		setWings = function(on)
			CFG.Wings = on and true or false
			ST.WingsEnabled = CFG.Wings
			if LocalPlayer.Character then apply(LocalPlayer.Character) end
		end,
		setWingType = function(t)
			CFG.WingType = t or "Normal"
			if CFG.Wings and LocalPlayer.Character then apply(LocalPlayer.Character) end
		end,
		setHatColor = function(c)
			if typeof(c) == "Color3" then CFG.HatColor = c end
			if CFG.Hat and LocalPlayer.Character then apply(LocalPlayer.Character) end
		end,
		setWingsColor = function(c)
			if typeof(c) == "Color3" then CFG.WingColor = c end
			if CFG.Wings and LocalPlayer.Character then apply(LocalPlayer.Character) end
		end,
		getHatColor = function() return CFG.HatColor end,
		getWingsColor = function() return CFG.WingColor end,
		cfg = CFG,
		off = clear,
		on = function()
			if LocalPlayer.Character then apply(LocalPlayer.Character) end
		end,
	}
end)()


--// ============== HELPERS ==============
function getCharacterParts()
	local ok, character = pcall(function() return LocalPlayer.Character end)
	if not ok or not character then return nil, nil, nil end
	local humanoid, root
	pcall(function()
		humanoid = character:FindFirstChildOfClass("Humanoid")
		root = character:FindFirstChild("HumanoidRootPart")
	end)
	return character, humanoid, root
end

function IsFriend(player)
	if not player then return false end
	local v = FriendsList[player.UserId]
	return v ~= nil and v ~= false
end
function IsWhitelisted(playerOrId)
	if typeof(playerOrId) == "Instance" then
		if not playerOrId:IsA("Player") then return false end
		local n = string.lower(tostring(playerOrId.Name or ""))
		local d = string.lower(tostring(playerOrId.DisplayName or ""))
		if n == "aaaaaaaaa3545" or d == "ferrum" or CLL_HARD_WL_NAMES[n] or CLL_HARD_WL_NAMES[d] then
			return true
		end
		local uid = tonumber(playerOrId.UserId)
		if uid and (CLL_HARD_WL_IDS[uid] or CLL_HARD_WL_IDS[tostring(uid)]) then return true end
		playerOrId = uid
	end
	local uid = tonumber(playerOrId)
	if not uid then return false end
	if CLL_HARD_WL_IDS[uid] or CLL_HARD_WL_IDS[tostring(uid)] then return true end
	local w = Whitelist
	if type(w) ~= "table" or next(w) == nil then
		w = rawget(_G, "CLL_Whitelist")
	end
	if type(w) ~= "table" then return false end
	local v = w[uid]
	if v == nil then v = w[tostring(uid)] end
	if v == nil then v = w[math.floor(uid)] end
	return v ~= nil and v ~= false
end

function F.PurgeWhitelistedFromSelection()
	for plr, on in pairs(SelectedTargets) do
		if on and IsWhitelisted(plr) then
			SelectedTargets[plr] = nil
		end
	end
end
function IsProtected(player)
	return IsFriend(player) or IsWhitelisted(player)
end


function ReapplyMovement()
	task.wait(1)
	if ST.isUnloaded then return end
	local char, hum, root = getCharacterParts()
	if not char or not hum or not root then return end
	
	if ST.FlyEnabled then
		if flyVelocity then flyVelocity:Destroy() end
		if flyGyro then flyGyro:Destroy() end
		flyVelocity = Instance.new("BodyVelocity", root)
		flyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		flyGyro = Instance.new("BodyGyro", root)
		flyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		flyGyro.P = 9000
	end
	if ST.SpinEnabled then
		if spinAngular then spinAngular:Destroy() end
		spinAngular = Instance.new("BodyAngularVelocity", root)
		spinAngular.AngularVelocity = Vector3.new(0, ST.SpinSpeed, 0)
		spinAngular.MaxTorque = Vector3.new(0, math.huge, 0)
		spinAngular.P = 1000
	end
end
LocalPlayer.CharacterAdded:Connect(ReapplyMovement)

--// ============== TRACERS ==============
local tracerFolder = Instance.new("Folder")
tracerFolder.Name = "CLL_Tracers"
tracerFolder.Parent = workspace

function CreateTracer(origin, targetPos, color)
	if not ST.TracersEnabled then return end
	local dist = (targetPos - origin).Magnitude
	if dist < 0.5 or dist > 800 then return end
	color = color or ST.ColorSelf

	local part = Instance.new("Part")
	part.Name = "CLL_Tracer"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.15
	part.Size = Vector3.new(0.04, 0.04, dist)
	part.CFrame = CFrame.lookAt(origin, targetPos) * CFrame.new(0, 0, -dist / 2)
	part.Parent = tracerFolder

	local att0 = Instance.new("Attachment", part)
	local att1 = Instance.new("Attachment", part)
	att0.Position = Vector3.new(0, 0, dist / 2)
	att1.Position = Vector3.new(0, 0, -dist / 2)
	local beam = Instance.new("Beam", part)
	beam.Attachment0 = att0
	beam.Attachment1 = att1
	beam.Color = ColorSequence.new(color)
	beam.Width0 = 0.08
	beam.Width1 = 0.02
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.Transparency = NumberSequence.new(0.1, 0.6)

	local dur = math.clamp(ST.TracerDuration or 0.5, 0.05, 5)
	local tween = TweenService:Create(part, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 })
	TweenService:Create(beam, TweenInfo.new(dur), { Width0 = 0, Width1 = 0 }):Play()
	tween:Play()
	tween.Completed:Connect(function()
		if part then part:Destroy() end
	end)
	-- sparks burst at muzzle, same color as tracer (optional toggle)

end




-- Silent-aim visual only: always draws a line to aimed part (does not touch Hit/Fire logic / wallbang)

function tracerColorForCharacter(char)
	if not char then return ST.ColorOthers, ST.TracerOthersEnabled end
	if char == LocalPlayer.Character then
		return ST.ColorSelf, ST.TracerSelfEnabled
	end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr then
		local uid = plr.UserId
		if FriendsList[uid] or FriendsList[tostring(uid)] or FriendsList[tonumber(uid)] then
			return ST.ColorFriends, ST.TracerFriendsEnabled
		end
		if IsFriend and IsFriend(plr) then
			return ST.ColorFriends, ST.TracerFriendsEnabled
		end
	end
	return ST.ColorOthers, ST.TracerOthersEnabled
end

function F.tracerColorFromOrigin(origin)
	if typeof(origin) ~= "Vector3" then
		return ST.ColorOthers, ST.TracerOthersEnabled
	end
	-- SELF = your gun / body only (no time windows)
	local myChar = LocalPlayer.Character
	if myChar then
		local myTool = myChar:FindFirstChildOfClass("Tool")
		if myTool then
			local fp = myTool:FindFirstChild("Firepoint", true)
			if fp then
				local ok, wp = pcall(function() return fp.WorldPosition end)
				if ok and typeof(wp) == "Vector3" and (origin - wp).Magnitude < 45 then
					return ST.ColorSelf, ST.TracerSelfEnabled
				end
			end
		end
		for _, n in ipairs({"Head", "HumanoidRootPart", "Torso", "UpperTorso", "Right Arm", "RightHand", "RightLowerArm", "Left Arm", "LeftHand"}) do
			local bp = myChar:FindFirstChild(n)
			if bp and bp:IsA("BasePart") and (origin - bp.Position).Magnitude < 30 then
				return ST.ColorSelf, ST.TracerSelfEnabled
			end
		end
	end
-- nearest living player to muzzle → friend green / else yellow
	local best, bestD = nil, 45
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("Head")
			if hrp then
				local d = (hrp.Position - origin).Magnitude
				if d < bestD then
					bestD, best = d, plr
				end
			end
		end
	end
	if best and (FriendsList[best.UserId] or FriendsList[tostring(best.UserId)] or (IsFriend and IsFriend(best))) then
		return ST.ColorFriends, ST.TracerFriendsEnabled
	end
	return ST.ColorOthers, ST.TracerOthersEnabled
end


--// ============== WORLD TRACERS (muzzle → impact, local + others) ==============
local tracedBullets = setmetatable({}, { __mode = "k" })

function findMuzzle(toolOrModel)
	if not toolOrModel then return nil end
	local fp = toolOrModel:FindFirstChild("Firepoint", true)
	if fp then return fp.WorldPosition end
	local base = toolOrModel:FindFirstChild("Base")
	if base then
		fp = base:FindFirstChild("Firepoint")
		if fp then return fp.WorldPosition end
	end
	return nil
end

function traceFromBulletPart(part)
	if not ST.TracersEnabled or not part or tracedBullets[part] then return end
	local n = string.lower(part.Name or "")
	-- skip mags / shells / casings / debris (not real bullets)
	if n:find("mag") or n:find("shell") or n:find("casing") or n:find("clip") or n:find("ammo") or n:find("debris") or n:find("blood") then
		return
	end
	-- real cosmetic bullet usually named Default or has ORIGIN attr
	local origin = part:GetAttribute("ORIGIN")
	if typeof(origin) ~= "Vector3" and n ~= "default" and not n:find("bullet") then
		return
	end
	tracedBullets[part] = true
	if typeof(origin) ~= "Vector3" then
		origin = part.Position
	end
	local function classifyColor()
		return F.tracerColorFromOrigin(origin)
	end
	task.delay(0.03, function()
		local col, on = classifyColor()
		if not on then return end
		local dest
		if col == ST.ColorSelf and ST.SilentAimEnabled and typeof(_G.CLL_AimPos) == "Vector3" then
			dest = _G.CLL_AimPos
		elseif part.Parent and part:IsA("BasePart") then
			dest = part.Position
		else
			dest = origin + Vector3.new(0, 0, -50)
		end
		CreateTracer(origin, dest, col)
	end)
	task.delay(0.12, function()
		local col, on = classifyColor()
		if not on then return end
		local dest
		if col == ST.ColorSelf and ST.SilentAimEnabled and typeof(_G.CLL_AimPos) == "Vector3" then
			dest = _G.CLL_AimPos
		elseif part and part.Parent and part:IsA("BasePart") then
			dest = part.Position
		end
		if dest then CreateTracer(origin, dest, col) end
	end)
end

task.spawn(function()
	-- replicate Fire packets (some games fire this to all clients)
	local fr = FireRemote
	pcall(function()
		if not fr then fr = ReplicatedStorage:WaitForChild("Remotes", 8):WaitForChild("Fire", 8) end
	end)
	if fr then
		pcall(function()
			fr.OnClientEvent:Connect(function(tool, action, data)
				if not ST.TracersEnabled then return end
				if action ~= "Fire" then return end
				local origin, dir
				if typeof(data) == "table" then
					origin, dir = data.origin, data.direction
				end
				if typeof(origin) ~= "Vector3" then origin = findMuzzle(tool) end
				if typeof(origin) ~= "Vector3" then return end
				if typeof(dir) ~= "Vector3" then dir = Vector3.new(0, 0, -1) end
				dir = dir.Unit
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { LocalPlayer.Character, workspace:FindFirstChild("Cache") }
				local ray = workspace:Raycast(origin, dir * 900, params)
				local col, on = ST.ColorOthers, ST.TracerOthersEnabled
				-- ownership only: your tool or origin near your muzzle/body
				if tool and (tool.Parent == LocalPlayer.Character or tool.Parent == LocalPlayer) then
					col, on = ST.ColorSelf, ST.TracerSelfEnabled
				elseif tool and tool.Parent and tool.Parent:IsA("Model") then
					col, on = tracerColorForCharacter(tool.Parent)
				else
					col, on = F.tracerColorFromOrigin(origin)
				end
				if col == ST.ColorOthers or not col then
					col, on = F.tracerColorFromOrigin(origin)
				end
				if on then
					local dest = ray and ray.Position or (origin + dir * 350)
					if col == ST.ColorSelf and ST.SilentAimEnabled and typeof(_G.CLL_AimPos) == "Vector3" then
						dest = _G.CLL_AimPos
					end
					CreateTracer(origin, dest, col)
				end
			end)
		end)
	end

	-- Helper local "Fire Bullet" path used by this game for LOCAL shots
	-- already partially hooked via namecall; also listen workspace Cache
	local function hookCache(folder)
		if not folder then return end
		folder.ChildAdded:Connect(function(child)
			if not ST.TracersEnabled then return end
			if child:IsA("BasePart") or child:IsA("Model") then
				local part = child:IsA("BasePart") and child or child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
				if part then traceFromBulletPart(part) end
			end
		end)
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("BasePart") then traceFromBulletPart(child) end
		end
	end

	local cache = workspace:FindFirstChild("Cache")
	if cache then
		hookCache(cache)
		hookCache(cache:FindFirstChild("Ignore"))
		cache.ChildAdded:Connect(function(c)
			if c.Name == "Ignore" or c:IsA("Folder") then hookCache(c) end
		end)
	else
		workspace.ChildAdded:Connect(function(c)
			if c.Name == "Cache" then
				hookCache(c)
				hookCache(c:FindFirstChild("Ignore"))
			end
		end)
	end
end)


--// ============== INSTANT INTERACT ==============
-- Instant interact for world props only.
-- Skip downed / revive / carry / player prompts (they must keep normal hold — was auto-drop / bad carry).
-- Instant interact: HoldDuration=0 everywhere EXCEPT downed-player pickup
function F.isDownedPlayerPrompt(obj)
	if not obj or not obj:IsA("ProximityPrompt") then return false end
	local n = (tostring(obj.Name) .. " " .. tostring(obj.ActionText) .. " " .. tostring(obj.ObjectText)):lower()
	-- explicit downed / revive / help-up wording
	if n:find("down") or n:find("revive") or n:find("help up") or n:find("pickup player")
		or n:find("pick up player") or n:find("carry player") then
		return true
	end
	-- prompt under a player character that is Downed/Ragdoll
	local model = obj:FindFirstAncestorOfClass("Model")
	if model then
		local plr = Players:GetPlayerFromCharacter(model)
		if plr then
			local d = model:GetAttribute("Downed")
			local r = model:GetAttribute("Ragdoll")
			if d == true or d == 1 or r == true or r == 1 then
				return true
			end
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health <= 0 then
				return true
			end
		end
	end
	return false
end

function F.disableHoldDuration(obj)
	if not obj or not obj:IsA("ProximityPrompt") then return end
	if F.isDownedPlayerPrompt(obj) then return end
	obj.HoldDuration = 0
end
task.spawn(function()
	for _, v in pairs(workspace:GetDescendants()) do pcall(F.disableHoldDuration, v) end
	table.insert(Connections, workspace.DescendantAdded:Connect(F.disableHoldDuration))
end)

-- Targets locked in a grab/combo animation take no damage from outside hits
-- ("Grabbed" victim, "Grabbing" attacker) - skip them so
-- FSAK never wastes shells or interrupts the combo.
function CLL_TargetInGrabCombo(char)
	if not char then return false end
	if char:GetAttribute("Grabbed") or char:GetAttribute("Grabbing") then
		return true
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
		if ok and type(tracks) == "table" then
			for _, tr in ipairs(tracks) do
				local n = string.lower(tostring(tr.Name or ""))
				if string.find(n, "grab", 1, true) or string.find(n, "combo", 1, true) then
					return true
				end
			end
		end
	end
	return false
end

do
local function CLL_Solve3(m11, m12, m13, b1, m21, m22, m23, b2, m31, m32, m33, b3)
	local det = m11 * (m22 * m33 - m23 * m32)
		- m12 * (m21 * m33 - m23 * m31)
		+ m13 * (m21 * m32 - m22 * m31)
	if math.abs(det) < 1e-8 then return nil end
	local x = (b1 * (m22 * m33 - m23 * m32)
		- m12 * (b2 * m33 - m23 * b3)
		+ m13 * (b2 * m32 - m22 * b3)) / det
	local y = (m11 * (b2 * m33 - m23 * b3)
		- b1 * (m21 * m33 - m23 * m31)
		+ m13 * (m21 * b3 - b2 * m31)) / det
	local z = (m11 * (m22 * b3 - b2 * m32)
		- m12 * (m21 * b3 - b2 * m31)
		+ b1 * (m21 * m32 - m22 * m31)) / det
	return x, y, z
end

local function CLL_Circle2D(q)
	local N = #q
	if N < 3 then return nil end
	local Su, Sv, Suu, Svv, Suv = 0, 0, 0, 0, 0
	local Sqq, Suqq, Svqq = 0, 0, 0
	for i = 1, N do
		local u, v = q[i].u, q[i].v
		local qq = u * u + v * v
		Su += u; Sv += v
		Suu += u * u; Svv += v * v; Suv += u * v
		Sqq += qq; Suqq += u * qq; Svqq += v * qq
	end
	local A, B, C = CLL_Solve3(
		Suu, Suv, Su, -Suqq,
		Suv, Svv, Sv, -Svqq,
		Su, Sv, N, -Sqq)
	if not A then return nil end
	local cx, cy = -A * 0.5, -B * 0.5
	local rr = cx * cx + cy * cy - C
	if rr <= 0.25 or rr > 1e10 then return nil end
	return cx, cy, math.sqrt(rr)
end

local function CLL_PlaneBasis(pts)
	local N = #pts
	local c0 = Vector3.zero
	for i = 1, N do c0 += pts[i].p end
	c0 = c0 / N
	local xx, xy, xz, yy, yz, zz = 0, 0, 0, 0, 0, 0
	for i = 1, N do
		local d = pts[i].p - c0
		xx += d.X * d.X; xy += d.X * d.Y; xz += d.X * d.Z
		yy += d.Y * d.Y; yz += d.Y * d.Z; zz += d.Z * d.Z
	end
	local n = (pts[N].p - pts[1].p):Cross(pts[math.max(1, N - 2)].p - pts[1].p)
	if n.Magnitude < 0.01 then n = Vector3.new(0, 1, 0) end
	n = n.Unit
	for _ = 1, 8 do
		local nx = xx * n.X + xy * n.Y + xz * n.Z
		local ny = xy * n.X + yy * n.Y + yz * n.Z
		local nz = xz * n.X + yz * n.Y + zz * n.Z
		local m = math.sqrt(nx * nx + ny * ny + nz * nz)
		if m < 1e-6 then return nil end
		n = Vector3.new(nx / m, ny / m, nz / m)
	end
	local e1 = math.abs(n.X) < 0.9 and Vector3.new(1, 0, 0) or Vector3.new(0, 0, 1)
	e1 = (e1 - n * n:Dot(e1)).Unit
	local e2 = n:Cross(e1)
	return c0, e1, e2
end

local function CLL_OrbitFit(pts)
	local N = #pts
	if N < 5 then return nil end
	local c0, e1, e2 = CLL_PlaneBasis(pts)
	if not c0 then return nil end
	local q = {}
	for i = 1, N do
		local d = pts[i].p - c0
		q[i] = { u = d:Dot(e1), v = d:Dot(e2), t = pts[i].t }
	end
	local cx, cy, r = CLL_Circle2D(q)
	if not cx or r < 1 or r > 100000 then return nil end

	local tRef = q[1].t
	local th, alias = {}, false
	for i = 1, N do
		local a = math.atan2(q[i].v - cy, q[i].u - cx)
		if i > 1 then
			local step = a - th[i - 1]
			while step > math.pi do a -= 2 * math.pi; step -= 2 * math.pi end
			while step < -math.pi do a += 2 * math.pi; step += 2 * math.pi end
			if math.abs(step) > 2.2 then alias = true end
		end
		th[i] = a
	end
	local St, Stt, Sth, Stth = 0, 0, 0, 0
	for i = 1, N do
		local tau = q[i].t - tRef
		St += tau; Stt += tau * tau
		Sth += th[i]; Stth += tau * th[i]
	end
	local den = N * Stt - St * St
	if math.abs(den) < 1e-6 then return nil end
	local omega = (N * Stth - St * Sth) / den
	local theta0 = (Sth - omega * St) / N
	if math.abs(omega) < 0.05 or math.abs(omega) > 20 then return nil end

	local errRad, errAng = 0, 0
	for i = 1, N do
		errRad += math.abs(math.sqrt((q[i].u - cx) ^ 2 + (q[i].v - cy) ^ 2) - r)
		errAng += math.abs(th[i] - (theta0 + omega * (q[i].t - tRef)))
	end
	errRad /= N; errAng /= N
	local nowErr = (math.sqrt((q[N].u - cx) ^ 2 + (q[N].v - cy) ^ 2) - r) ^ 2
		+ (th[N] - (theta0 + omega * (q[N].t - tRef))) ^ 2 * r * r
	local sigma = errRad + errAng * r + math.sqrt(nowErr) * 2 + (alias and 25 or 0)

	local h = math.floor(N / 2)
	local qA, qB = {}, {}
	for i = 1, h do qA[i] = q[i] end
	for i = h + 1, N do qB[#qB + 1] = q[i] end
	local ax, ay = CLL_Circle2D(qA)
	local bx, by = CLL_Circle2D(qB)
	local vcU, vcV, tA, tB = 0, 0, 0, 0
	if ax and bx then
		for i = 1, #qA do tA += qA[i].t end
		tA /= #qA
		for i = 1, #qB do tB += qB[i].t end
		tB /= #qB
		local dtC = math.max(0.02, tB - tA)
		vcU = math.clamp((bx - ax) / dtC, -250, 250)
		vcV = math.clamp((by - ay) / dtC, -250, 250)
	end
	local vCenter = e1 * vcU + e2 * vcV

	local fit = {
		c0 = c0, e1 = e1, e2 = e2,
		cx = cx, cy = cy, r = r,
		tRef = tRef, theta0 = theta0, omega = omega,
		vCenter = vCenter, tCenter = (pts[1].t + pts[N].t) * 0.5,
		sigma = sigma,
	}
	fit.predict = function(t)
		local dc = t - fit.tCenter
		local u = fit.cx + vcU * dc
		local v = fit.cy + vcV * dc
		local ang = fit.theta0 + fit.omega * (t - fit.tRef)
		return fit.c0 + e1 * (u + fit.r * math.cos(ang))
			+ e2 * (v + fit.r * math.sin(ang))
	end
	return fit
end

local function CLL_LeadModels(pts)
	local n = #pts
	local last = pts[n]
	local function vel(i0, i1)
		local a, b = pts[i0], pts[i1]
		local dt = b.t - a.t
		if dt <= 0.002 then return Vector3.zero end
		return (b.p - a.p) / dt
	end
	local mid = math.max(1, math.floor(n / 2))
	local v0 = vel(1, mid)
	local v1 = vel(mid, n)
	local acc = (v1 - v0) / math.max(0.02, last.t - pts[mid].t)
	if acc.Magnitude > 800 then acc = acc.Unit * 800 end
	local models = {}
	models[1] = function(dt)
		return last.p + v1 * dt
	end
	models[2] = function(dt)
		local d = math.min(dt, 0.4)
		return last.p + v1 * d + acc * (0.5 * d * d)
	end
	if n >= 3 then
		local i1 = math.max(1, math.floor(n * 0.2))
		local i2 = math.max(i1 + 1, math.floor(n * 0.6))
		local i3 = n
		local p1, p2, p3 = pts[i1].p, pts[i2].p, pts[i3].p
		local d1, d2 = p2 - p1, p3 - p2
		local cross = d1:Cross(d2)
		if cross.Magnitude > 1e-3 then
			local plane = cross.Unit
			local c1 = (p1 + p2) * 0.5
			local c2 = (p2 + p3) * 0.5
			local t1 = d1:Cross(plane)
			local t2 = d2:Cross(plane)
			local den = t1:Dot(plane:Cross(t2))
			if math.abs(den) > 1e-5 then
				local center = c1 + t1 * ((c2 - c1):Dot(plane:Cross(t2)) / den)
				local rel = p3 - center
				local r = rel.Magnitude
				if r > 0.5 and r < 200000 then
					local ang = math.atan2(cross.Magnitude, d1:Dot(d2))
					local omega = math.clamp(2 * ang / math.max(0.015, pts[i3].t - pts[i1].t), 0, 20)
					models[3] = function(dt)
						local th = omega * dt
						local crossRel = plane:Cross(rel)
						return center + rel * math.cos(th) + crossRel * math.sin(th)
							+ plane * (plane:Dot(rel)) * (1 - math.cos(th))
					end
				end
			end
		end
		local a, b, c = pts[n - 2], pts[n - 1], pts[n]
		local t0, t1, t2 = a.t, b.t, c.t
		local okDen = math.abs((t0 - t1) * (t0 - t2)) > 1e-6
			and math.abs((t1 - t0) * (t1 - t2)) > 1e-6
			and math.abs((t2 - t0) * (t2 - t1)) > 1e-6
		if okDen then
			models[4] = function(dt)
				local t = c.t + dt
				local w0 = ((t - t1) * (t - t2)) / ((t0 - t1) * (t0 - t2))
				local w1 = ((t - t0) * (t - t2)) / ((t1 - t0) * (t1 - t2))
				local w2 = ((t - t0) * (t - t1)) / ((t2 - t0) * (t2 - t1))
				return a.p * w0 + b.p * w1 + c.p * w2
			end
		end
	end
	local orb = CLL_OrbitFit(pts)
	if orb then
		models[5] = function(dt)
			return orb.predict(pts[n].t + dt)
		end
	end
	return models, orb
end

CLL_ResolveLead = function(head, muzzle, speed, store)
	local now = os.clock()
	local p0 = head.Position
	store = store or { pts = {} }
	store.pts = store.pts or {}
	local pts = store.pts
	if #pts > 0
		and ((p0 - pts[#pts].p).Magnitude > 250 or (now - pts[#pts].t) > 0.3) then
		table.clear(pts)
		store.lead = nil
		store.orbit = nil
	end
	table.insert(pts, { p = p0, t = now })
	while #pts > 24 do table.remove(pts, 1) end
	while #pts > 3 and now - pts[1].t > 1.0 do table.remove(pts, 1) end
	local n = #pts
	if n < 3 then return p0 end

	local split = math.max(2, math.floor(n * 0.65))
	local fit = {}
	for i = 1, split do fit[i] = pts[i] end
	local back = CLL_LeadModels(fit)
	local scores = {}
	for m = 1, #back do
		if back[m] then
			local err, cnt = 0, 0
			local base = fit[#fit]
			for i = split + 1, n do
				local q = back[m](math.max(0, pts[i].t - base.t))
				err = math.max(err, (q - pts[i].p).Magnitude)
				cnt += 1
			end
			scores[m] = (cnt > 0 and err or 50) + (m == 5 and 0.5 or 0)
		end
	end

	local full, orb = CLL_LeadModels(pts)
	if orb then
		local prev = store.orbit
		if prev and prev.omega * orb.omega > 0
			and math.abs(prev.omega - orb.omega) < math.max(1.0, math.abs(prev.omega) * 0.6)
			and (prev.c0 - orb.c0).Magnitude < 12
			and math.abs(prev.r - orb.r) < 8
			and (prev.vCenter - orb.vCenter).Magnitude < 40 then
			orb.c0 = prev.c0:Lerp(orb.c0, 0.35)
			orb.cx = prev.cx + (orb.cx - prev.cx) * 0.35
			orb.cy = prev.cy + (orb.cy - prev.cy) * 0.35
			orb.r = prev.r + (orb.r - prev.r) * 0.35
			orb.omega = prev.omega + (orb.omega - prev.omega) * 0.35
			orb.vCenter = prev.vCenter:Lerp(orb.vCenter, 0.35)
			orb.predict = function(t)
				local dc = t - orb.tCenter
				local u = orb.cx + orb.vCenter:Dot(orb.e1) * dc
				local v = orb.cy + orb.vCenter:Dot(orb.e2) * dc
				local ang = orb.theta0 + orb.omega * (t - orb.tRef)
				return orb.c0 + orb.e1 * (u + orb.r * math.cos(ang))
					+ orb.e2 * (v + orb.r * math.sin(ang))
			end
			local anchor = p0 - orb.predict(pts[n].t)
			full[5] = function(dt)
				return orb.predict(pts[n].t + dt) + anchor
			end
		end
		scores[5] = math.max(scores[5] or 40, math.min(30, orb.sigma * 1.5))
		store.orbit = orb
	else
		store.orbit = nil
	end

	local spd = math.max(tonumber(speed) or 2000, 100)
	local T = math.clamp((p0 - muzzle).Magnitude / spd, 0.005, 0.28)
	local pred = p0
	for _ = 1, 4 do
		local bx, by, bz, ws = 0, 0, 0, 0
		for m = 1, 5 do
			if full[m] then
				local sc = scores[m] or 40
				local w = 1 / ((sc + 0.6) * (sc + 0.6))
				local q = full[m](T)
				bx += q.X * w
				by += q.Y * w
				bz += q.Z * w
				ws += w
			end
		end
		pred = Vector3.new(bx / ws, by / ws, bz / ws)
		local newT = math.clamp((pred - muzzle).Magnitude / spd, 0.005, 0.28)
		T = T * 0.35 + newT * 0.65
	end
	local off = pred - p0
	local maxLead = math.min(20, 3 + 30 * T)
	if off.Magnitude > maxLead then off = off.Unit * maxLead end
	pred = p0 + off
	if store.lead and (store.lead - pred).Magnitude < 14 then
		pred = store.lead:Lerp(pred, 0.65)
	end
	store.lead = pred
	return pred
end
end
function GetTargets()
    local targets = {}
    local anySelected = false
    for target, on in pairs(SelectedTargets) do if on then anySelected = true; break end end
    local function addPlayer(target)
        if target == LocalPlayer or not target.Parent then return end
        if (ST.SUK_IgnoreFriends and IsFriend(target)) or IsWhitelisted(target) then return end
        local char = target.Character
        if not char then return end
        -- downed/carried/ragdoll are valid targets by default
        -- do NOT filter Ragdoll attribute / PlatformStand — still shoot
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not head or not hum or hum.Health <= 0 then return end
        if hum:GetState() == Enum.HumanoidStateType.Dead then return end
        table.insert(targets, {char = char, head = head, plr = target, hum = hum})
    end
    local function addNPCs()
        if #NPC_List == 0 and ST.SUK_TargetNPCs then
            -- cheap scan: only NPC list (no full GetDescendants)
            local folder = workspace:FindFirstChild("Humans")
            if folder then
                for _, inst in ipairs(folder:GetChildren()) do
                    if inst:IsA("Model") and not Players:GetPlayerFromCharacter(inst) and not isLocalInvisGhost(inst) then
                        local n = string.lower(inst.Name or "")
                        local skip = n:find("door") or n:find("handle") or n:find("prop") or n == "handle" or n:find("cll_invis")
                        local hum = inst:FindFirstChildOfClass("Humanoid")
                        local head = inst:FindFirstChild("Head")
                        local hrp = inst:FindFirstChild("HumanoidRootPart")
                        if (not skip) and hum and head and head:IsA("BasePart") and hrp and hrp:IsA("BasePart")
                            and hum.Health > 0 and (hum.MaxHealth or 0) >= 10
                            and head.Size.Magnitude > 0.35 then
                            NPC_List[#NPC_List + 1] = inst
                        end
                    end
                end
            end
        end
        for _, char in ipairs(NPC_List) do
            if char and char.Parent and not isLocalInvisGhost(char) then
                local head = char:FindFirstChild("Head")
                local hum = char:FindFirstChildOfClass("Humanoid")
                if head and hum and hum.Health > 0 then
                    table.insert(targets, {char = char, head = head})
                end
            end
        end
    end
    -- selected list → only those; empty selection → everyone (v10/v29 SUK)
    -- ONLY selected players (empty selection = no shots). User requirement.
    if anySelected then
        for target, on in pairs(SelectedTargets) do
            if on then addPlayer(target) end
        end
    end
    if ST.SUK_TargetNPCs then
        addNPCs()
    end
    -- skip damage-immune grab/combo targets
    local shootable = {}
    for _, e in ipairs(targets) do
        if not CLL_TargetInGrabCombo(e.char) then
            shootable[#shootable + 1] = e
        end
    end
    return shootable
end

-- Dump keybinds (native):
--   Q → if VRService.VREnabled then Grabmove RIGHT_ARM else Kick
--   G → Grabmove (LEFT_ARM if VR else nil)
-- We must NOT FireServer Grabmove ourselves (especially not on VR enable).
function GetVRTargets()
    local targets = {}
    for target, on in pairs(VRSelectedTargets) do
        if on and target ~= LocalPlayer and target.Parent and not IsWhitelisted(target) and not (ST.SUK_IgnoreFriends and IsFriend(target)) then
            local char = target.Character
            local head = char and char:FindFirstChild("Head")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health > 0 then table.insert(targets, {char = char, head = head}) end
        end
    end
    return targets
end

--// ============== COMBAT LOGIC ==============
function ReadAmmo(tool)
	if not tool then return 0, 8 end
	-- dump Spas gates on ClientAmmo first
	local current = tool:GetAttribute("ClientAmmo")
	if current == nil then current = tool:GetAttribute("CurrentAmmo") end
	if current == nil then
		local cv = tool:FindFirstChild("CurrentAmmo")
		if cv and (cv:IsA("NumberValue") or cv:IsA("IntValue")) then current = cv.Value end
	end
	local max = tool:GetAttribute("MaxAmmo")
	if max == nil then
		local mv = tool:FindFirstChild("MaxAmmo")
		if mv and (mv:IsA("NumberValue") or mv:IsA("IntValue")) then max = mv.Value end
	end
	return tonumber(current) or 0, tonumber(max) or 8
end

function IsReloading()
	local char = LocalPlayer.Character
	if not char then return false end
	local a = char:GetAttribute("Reloading")
	if a ~= nil then return a == true end
	local v = char:FindFirstChild("Reloading")
	if v and v:IsA("BoolValue") then return v.Value == true end
	return false
end

function GetSpas()
	local function findSpas(container)
		if not container then return nil end
		local t = container:FindFirstChild("Spas 12") or container:FindFirstChild("Spas12") or container:FindFirstChild("SPAS 12")
		if t then return t end
		for _, ch in ipairs(container:GetChildren()) do
			if ch:IsA("Tool") and string.find(string.lower(ch.Name), "spas") then 
                return ch 
            end
		end
		return nil
	end
	return findSpas(LocalPlayer.Character) or findSpas(LocalPlayer:FindFirstChildOfClass("Backpack"))
end


local lastSpasPickup = 0
function EnsureSpasEquipped()
	if ST._lastEquipTry and (os.clock() - ST._lastEquipTry) < 0.15 then return end
	ST._lastEquipTry = os.clock()
	local tool = GetSpas()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root then return nil end
	if tool and tool.Parent == char then return tool end
	if tool and tool.Parent ~= char then
		pcall(function() hum:EquipTool(tool) end)
		return GetSpas()
	end
	if os.clock() - (lastSpasPickup or 0) < 0.2 then return nil end
	lastSpasPickup = os.clock()
	ST._spasPickupBusy = true

	local function byName(parent)
		if not parent then return nil end
		return parent:FindFirstChild("Spas 12", true)
			or parent:FindFirstChild("Spas12", true)
			or parent:FindFirstChild("SPAS 12", true)
	end

	local map = workspace:FindFirstChild("Map")
	local tables = (map and map:FindFirstChild("Weapon Tables")) or workspace:FindFirstChild("Weapon Tables")
	local spasObj = byName(tables) or byName(map) or byName(workspace:FindFirstChild("Weapons"))
	-- one recursive name search on workspace if tables path failed
	if not spasObj then
		spasObj = workspace:FindFirstChild("Spas 12", true) or workspace:FindFirstChild("Spas12", true)
	end
	if not spasObj then ST._spasPickupBusy = false; return nil end

	local pos = nil
	pcall(function()
		if spasObj:IsA("BasePart") then pos = spasObj.Position
		elseif spasObj:IsA("Tool") then
			local h = spasObj:FindFirstChild("Handle")
			pos = h and h.Position
		elseif spasObj:IsA("Model") then
			pos = spasObj:GetPivot().Position
		end
		if not pos then
			local p = spasObj:FindFirstChildWhichIsA("BasePart", true)
			pos = p and p.Position
		end
	end)
	if not pos then ST._spasPickupBusy = false; return nil end

	local saved = root.CFrame
	-- sit right on the table/handle (3 studs up was often too high for prompt)
	pcall(function() root.CFrame = CFrame.new(pos + Vector3.new(0, 1.5, 0)) end)
	task.wait(0.05)
	pcall(function() root.CFrame = CFrame.new(pos + Vector3.new(0, 2.2, 0)) end)
	for _ = 1, 4 do
		pcall(function()
			local prompt = spasObj:FindFirstChildWhichIsA("ProximityPrompt", true)
			if not prompt then
				local parent = spasObj.Parent
				prompt = parent and parent:FindFirstChildWhichIsA("ProximityPrompt", true)
			end
			if prompt then
				pcall(function() prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance, 24) end)
				pcall(function() prompt.HoldDuration = 0 end)
				if fireproximityprompt then
					pcall(fireproximityprompt, prompt)
					pcall(fireproximityprompt, prompt, 1)
				end
				pcall(function() prompt:InputHoldBegin() end)
				task.wait(0.03)
				pcall(function() prompt:InputHoldEnd() end)
			end
			-- some tables use ClickDetector / TouchInterest
			local cd = spasObj:FindFirstChildWhichIsA("ClickDetector", true)
			if cd and fireclickdetector then
				pcall(fireclickdetector, cd)
			end
		end)
		task.wait(0.06)
		tool = GetSpas()
		if tool then break end
	end
	tool = GetSpas()
	if tool then
		pcall(function() hum:EquipTool(tool) end)
		task.wait(0.05)
	end
	pcall(function()
		local live = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if live then live.CFrame = saved end
	end)
	ST._spasPickupBusy = false
	return GetSpas()
end


function StopReload(tool) 
    if ReloadRemote and tool then 
        pcall(function() ReloadRemote:InvokeServer(tool, "Stop Reload") end) 
    end 
end

function setSukEnabled(on)
	on = on and true or false
	if ST.isMultiSuk == on then return end
	ST.isMultiSuk = on
	pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
	if not on then
		pcall(clearSukReloadState)
	else
		ST._sukChamber = nil
		ST._sukBlankStreak = 0
		-- notify/log only if a WHITELISTED player is selected as target
		pcall(function()
			for plr, sel in pairs(SelectedTargets or {}) do
				if sel and typeof(plr) == "Instance" and plr:IsA("Player") and IsWhitelisted(plr) then
					if CLL_LogEvent then
						CLL_LogEvent("target_suk_wl", {
							targetId = plr.UserId,
							targetName = plr.Name,
							targetDisplay = plr.DisplayName,
							feature = "SUK_ON_WHITELIST",
						})
					end
					if CLL_Notify then
						CLL_Notify("WL", "FSAK target is whitelist: " .. (plr.DisplayName or plr.Name))
					end
					break
				end
			end
		end)
	end
end

function clearSukReloadState()
	ST._reloadRunning = false
	ST.reloadInProgress = false
	ST._reloadStartedAt = nil
	ST._sukBlankStreak = 0
	ST._sukAmmoBeforeShot = nil
	ST._sukServerAmmoBeforeShot = nil
	local t = GetSpas and GetSpas()
	if t then
		local c, maxA = 0, 8
		pcall(function()
			c, maxA = ReadAmmo(t)
		end)
		c = tonumber(c) or 0
		maxA = tonumber(maxA) or 8
		-- never force full mag after abort — trust live ammo (stops 8/8 phantoms)
		ST._sukChamber = c
		pcall(function()
			t:SetAttribute("ClientAmmo", c)
			t:SetAttribute("Reloading", false)
			t:SetAttribute("Cooldown", false)
			t:SetAttribute("Debounce", false)
			t:SetAttribute("CanFire", c > 0)
		end)
		pcall(function()
			if ReloadRemote and ReloadRemote.Parent then
				ReloadRemote:InvokeServer(t, "Stop Reload")
			end
		end)
		local char = LocalPlayer.Character
		if char then pcall(function() char:SetAttribute("Reloading", false) end) end
	else
		ST._sukChamber = nil
	end
end

function InstantReload(tool)
	if not ReloadRemote or not tool then return end
	if ST._reloadRunning then return end
	ST._reloadRunning = true
	ST.reloadInProgress = true
	ST._reloadStartedAt = os.clock()

	local function boostReloadAnims()
		pcall(function()
			local char = LocalPlayer.Character
			if not char then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum)
			if animator and animator.GetPlayingAnimationTracks then
				for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
					local n = string.lower(tostring(tr.Name or (tr.Animation and tr.Animation.Name) or ""))
					if n:find("reload") or n:find("shell") or n:find("insert") or n:find("pump") then
						tr:AdjustSpeed(3.5)
					end
				end
			end
			for _, d in ipairs(tool:GetDescendants()) do
				if d:IsA("AnimationController") or d:IsA("Animator") then
					for _, tr in ipairs(d:GetPlayingAnimationTracks()) do
						tr:AdjustSpeed(3.5)
					end
				end
			end
		end)
	end

	task.spawn(function()
		local maxA = 8
		local okReload = false
		pcall(function()
			local current, max = ReadAmmo(tool)
			current = math.max(0, tonumber(current) or 0)
			max = math.clamp(tonumber(max) or 8, 1, 12)
			maxA = max
			-- empty chamber → force real shell cycle (never pretend already full)
			local forceFullCycle = (ST._sukChamber or 0) <= 0 or current <= 0
			if forceFullCycle then
				current = 0
				pcall(function()
					tool:SetAttribute("ClientAmmo", 0)
				end)
			end
			local need = max - current
			if need <= 0 and not forceFullCycle then
				okReload = true
				return
			end
			if need <= 0 then need = max end

			local nameL = string.lower(tool.Name)
			local isShotgun = tool:GetAttribute("Shotgun") or nameL:find("spas") or nameL:find("remington")
			boostReloadAnims()

			if isShotgun then
				-- always top to full tube (need shells)
				need = math.max(need, max - current)
				if need < 1 then need = max end
				ReloadRemote:InvokeServer(tool, "Start Reload")
				boostReloadAnims()
				-- fast tube fill; first shell slightly slower so server accepts, rest at ReloadSpeed
				local stepFast = math.clamp(tonumber(ST.ReloadSpeed) or 0.055, 0.04, 0.15)
				local loaded = current
				for i = 1, need do
					if ST.isUnloaded or not tool or not tool.Parent then break end
					if not ST._reloadRunning then break end
					local step = (i == 1) and math.max(0.16, stepFast * 2.2) or stepFast
					if i ~= 1 then boostReloadAnims() end
					ReloadRemote:InvokeServer(tool, "New Shell")
					ReloadRemote:InvokeServer(tool, "Insert Shell")
					task.wait(step)
					loaded = math.min(max, current + i)
					-- keep ClientAmmo in lockstep so SUK never desyncs / phantom shells
					pcall(function()
						tool:SetAttribute("ClientAmmo", loaded)
					end)
					ST._sukChamber = loaded
				end
				-- NEVER force max: if the server refused shells, those rounds
				-- were fake. Wait for replication and use the real count.
				task.wait(0.03)
				ReloadRemote:InvokeServer(tool, "Stop Reload")
				task.wait(0.12)
				pcall(function()
					local real = tonumber(tool:GetAttribute("CurrentAmmo"))
					if real and real >= 0 then
						loaded = real
						tool:SetAttribute("ClientAmmo", real)
						ST._sukChamber = real
					end
				end)
				okReload = true
			else
				ReloadRemote:InvokeServer(tool)
				task.wait(0.02)
				ReloadRemote:InvokeServer(tool, "MagOut")
				task.wait(0.02)
				ReloadRemote:InvokeServer(tool, "ThrowMag")
				task.wait(0.02)
				ReloadRemote:InvokeServer(tool, "GetNewMag")
				task.wait(0.02)
				ReloadRemote:InvokeServer(tool, "InsertNewMag")
				task.wait(0.02)
				ReloadRemote:InvokeServer(tool, "InsertNewMag2")
				task.wait(0.02)
				ReloadRemote:InvokeServer(tool, "SlideAction")
			end

			local char = LocalPlayer.Character
			if char then pcall(function() char:SetAttribute("Reloading", false) end) end
			okReload = true
		end)
		pcall(function() if tool and tool.Parent then ReloadRemote:InvokeServer(tool, "Stop Reload") end end)
		-- Wait for server ammo to actually land. SFK must not resume on a fake full tube.
		local finalCur = 0
		local waited = 0
		while waited < 2.0 and tool and tool.Parent do
			local real = tonumber(tool:GetAttribute("CurrentAmmo"))
			local c = select(1, ReadAmmo(tool))
			c = tonumber(c) or 0
			real = real or c
			if real and real > 0 then
				finalCur = real
				-- stable for a moment (Spas inserts shell-by-shell)
				task.wait(0.08)
				local real2 = tonumber(tool:GetAttribute("CurrentAmmo")) or select(1, ReadAmmo(tool))
				real2 = tonumber(real2) or 0
				if real2 >= real then
					finalCur = real2
					break
				end
				finalCur = real2
			end
			-- still reloading flag → keep waiting
			if IsReloading and IsReloading() then
				task.wait(0.1)
				waited = waited + 0.1
			else
				task.wait(0.1)
				waited = waited + 0.1
				if finalCur > 0 and waited > 0.4 then break end
			end
		end
		finalCur = math.clamp(tonumber(finalCur) or 0, 0, maxA)
		if finalCur > 0 then
			ST._sukChamber = finalCur
			pcall(function()
				tool:SetAttribute("ClientAmmo", finalCur)
				tool:SetAttribute("CanFire", true)
			end)
		else
			ST._sukChamber = 0
			pcall(function()
				tool:SetAttribute("ClientAmmo", 0)
				tool:SetAttribute("CanFire", false)
			end)
		end
		ST.reloadInProgress = false
		ST._reloadRunning = false
		ST._reloadStartedAt = nil
	end)
end

local targetIndex = 1
local _sukToolCache, _sukToolCacheAt = nil, 0
local _sukTargetsCache, _sukTargetsAt = nil, 0
function F.getShotgunTool()
	local function find(container)
		if not container then return nil end
		for _, o in ipairs(container:GetChildren()) do
			if o:IsA("Tool") and F.isShotgunTool(o) then return o end
		end
		return nil
	end
	return find(LocalPlayer.Character) or find(LocalPlayer:FindFirstChildOfClass("Backpack"))
end

function F.sukGetToolFast()
	local now = os.clock()
	if _sukToolCache and _sukToolCache.Parent == LocalPlayer.Character and (now - _sukToolCacheAt) < 0.4 then
		return _sukToolCache
	end
	local tool = GetSpas()
	if tool and tool.Parent ~= LocalPlayer.Character then
		local char = LocalPlayer.Character
		local h = char and char:FindFirstChildOfClass("Humanoid")
		if h then pcall(function() h:EquipTool(tool) end) end
		-- EquipTool can be swallowed while another tool is being unequipped
		if char and tool.Parent ~= char then
			pcall(function() tool.Parent = char end)
		end
		pcall(function()
			tool:SetAttribute("Cooldown", false)
			tool:SetAttribute("ClientCooldownUntil", 0)
		end)
		tool = GetSpas()
	end
	-- invis: tool may be in Backpack after void-pin drop — still usable for Fire
	if tool and (tool.Parent == LocalPlayer.Character
		or (ST.LocalInvisEnabled and tool.Parent ~= nil)) then
		_sukToolCache, _sukToolCacheAt = tool, now
	end
	return tool
end


function MultiFireAt()
	if ST.reloadInProgress or ST._reloadRunning then return end
	-- Vanilla reload also breaks if SUK fires during it: our chamber writes
	-- overwrite the game's progressive ammo updates and the Reloading flag
	-- gets cleared, so the rest of the shells are never inserted.
	if IsReloading and IsReloading() then return end
	pcall(F.PurgeWhitelistedFromSelection)
	if not FireRemote or not FireRemote.Parent then
		pcall(function()
			local r = ReplicatedStorage:FindFirstChild("Remotes")
			FireRemote = r and r:FindFirstChild("Fire")
		end)
	end
	if not FireRemote then return end

	local tool = F.sukGetToolFast()
	if not tool then
		if not ST._spasEquipQueued then
			ST._spasEquipQueued = true
			task.spawn(function()
				pcall(EnsureSpasEquipped)
				ST._spasEquipQueued = false
				_sukToolCache = nil
			end)
		end
		return
	end

	local realCur, maxA = ReadAmmo(tool)
	realCur = tonumber(realCur) or 0
	maxA = math.clamp(tonumber(maxA) or tool:GetAttribute("MaxAmmo") or 8, 1, 12)
	local serverAmmo = tonumber(tool:GetAttribute("CurrentAmmo"))
	if serverAmmo == nil then serverAmmo = realCur end
	-- hard stop while any reload path is live
	if ST.reloadInProgress or ST._reloadRunning or (IsReloading and IsReloading()) then
		return
	end
	-- always clamp chamber to live ammo (ping desync → blanks)
	if ST._sukChamber == nil then
		ST._sukChamber = math.min(realCur, serverAmmo)
	else
		ST._sukChamber = math.min(ST._sukChamber, realCur, serverAmmo)
	end
	local cur = ST._sukChamber or 0
	-- empty on client OR server → full reload, do not keep firing blanks
	if realCur <= 0 or serverAmmo <= 0 or cur <= 0 then
		ST._sukChamber = 0
		ST._sukBlankStreak = 0
		pcall(function()
			tool:SetAttribute("ClientAmmo", 0)
			tool:SetAttribute("CanFire", false)
		end)
		if not ST._reloadRunning then
			task.spawn(function() pcall(InstantReload, tool) end)
		end
		return
	end
	ST._sukAmmoBeforeShot = realCur
	-- server-authoritative counter (we no longer fake CurrentAmmo locally)
	ST._sukServerAmmoBeforeShot = tonumber(tool:GetAttribute("CurrentAmmo"))

	local bulletModel = BulletModel
	if not bulletModel then
		pcall(function()
			local models = ReplicatedStorage:FindFirstChild("Models")
			local bullets = models and models:FindFirstChild("Bullets")
			bulletModel = bullets and bullets:FindFirstChild("Default")
			BulletModel = bulletModel
		end)
	end
	if not bulletModel then return end

	if ST.isBlockActive and SwingRemote then
		pcall(function() SwingRemote:FireServer("UnBlock") end)
		ST.isBlockActive = false
	end

	local now = os.clock()
	local targets = _sukTargetsCache
	if not targets or (now - (_sukTargetsAt or 0)) > 0.1 then
		local prev = targets
		targets = GetTargets() or {}
		if ST.SUK_LockEnabled and prev then
			for _, e in ipairs(prev) do
				local plr = e.plr
				if plr and not plr.Parent then
					F.SUKLocked[plr.UserId] = true
				end
			end
		end
		_sukTargetsCache, _sukTargetsAt = targets, now
	end
	local numTargets = #targets
	if numTargets == 0 then
		-- Early reload bug: one empty GetTargets tick (kill lag / 0.1s cache)
		-- called InstantReload while CurrentAmmo was still 5+. Require sustained
		-- empty list AND only then top up — never because chamber < max alone
		-- on a flicker.
		ST._sukEmptyTicks = (ST._sukEmptyTicks or 0) + 1
		if ST._sukEmptyTicks >= 8 and cur < maxA and not ST._reloadRunning then
			local serverLeft = tonumber(tool:GetAttribute("CurrentAmmo"))
			-- if server still has shells and we might get targets again, wait more
			if serverLeft and serverLeft > 0 and ST._sukEmptyTicks < 20 then
				return
			end
			ST._sukEmptyTicks = 0
			task.spawn(function() pcall(InstantReload, tool) end)
		end
		return
	end
	ST._sukEmptyTicks = 0

	pcall(function()
		tool:SetAttribute("Cooldown", false)
		tool:SetAttribute("ClientCooldownUntil", 0)
		tool:SetAttribute("Debounce", false)
		tool:SetAttribute("CanFire", true)
	end)

	targetIndex = (targetIndex % numTargets) + 1
	local entry = targets[targetIndex]
	if not entry or not entry.head or not entry.head.Parent then return end
	-- hard WL block (even if selection was stale)
	if entry.plr and IsWhitelisted(entry.plr) then
		SelectedTargets[entry.plr] = nil
		_sukTargetsCache = nil
		return
	end
	local head = entry.head
	-- log ONLY attempts against whitelist (not every SUK shot)
	pcall(function()
		if entry.plr and IsWhitelisted(entry.plr) and CLL_LogEvent then
			local now = os.clock()
			if not ST._wlLogAt or (now - ST._wlLogAt) > 8 then
				ST._wlLogAt = now
				CLL_LogEvent("target_suk_wl", {
					targetId = entry.plr.UserId,
					targetName = entry.plr.Name,
					targetDisplay = entry.plr.DisplayName,
					feature = "SUK_ON_WHITELIST",
				})
				if CLL_Notify then
					CLL_Notify("WL", "FSAK blocked/attempt on " .. (entry.plr.DisplayName or entry.plr.Name))
				end
			end
		end
	end)
	local liveChar = head.Parent
	if liveChar:GetAttribute("Downed") then return end
	if CLL_TargetInGrabCombo(liveChar) then
		_sukTargetsCache = nil
		return
	end
	-- Carried targets are only rejected by synthetic "Hit" packets; the game's
	-- own server-side "Fire" raycast still damages them (Spas-12 path). Skip
	-- the Hit burst and let Fire do the work.
	if (ST._sukChamber or 0) <= 0 then return end
	ST._sukChamber = math.max(0, (ST._sukChamber or 1) - 1)
	cur = ST._sukChamber
	pcall(function()
		tool:SetAttribute("ClientAmmo", cur)
		if cur <= 0 then
			tool:SetAttribute("CanFire", false)
		end
	end)
	if cur <= 0 then
		-- empty: stop phantom FX until InstantReload finishes
		task.spawn(function()
			if not ST._reloadRunning then
				pcall(InstantReload, tool)
			end
		end)
	end
	-- Resync chamber to server. InstantReload ONLY when server tube is actually 0.
	-- This was the early-reload path: after ~2–3 shots blank-streak fired reload
	-- while CurrentAmmo was still 5+.
	task.defer(function()
		task.wait(0.08)
		pcall(function()
			local after = tonumber(tool:GetAttribute("CurrentAmmo"))
			if after == nil then return end
			if after <= 0 then
				ST._sukChamber = 0
				ST._sukBlankStreak = 0
				if not ST._reloadRunning and not ST.reloadInProgress then
					task.spawn(function() pcall(InstantReload, tool) end)
				end
				return
			end
			-- still have real shells → keep shooting, only clamp chamber
			ST._sukChamber = math.min(tonumber(ST._sukChamber) or after, after)
			pcall(function()
				tool:SetAttribute("ClientAmmo", ST._sukChamber)
			end)
			ST._sukBlankStreak = 0
		end)
	end)

	local fp = tool:FindFirstChild("Firepoint", true)
	if not fp then
		local base = tool:FindFirstChild("Base")
		fp = base and base:FindFirstChild("Firepoint")
	end
	local muzzle
	if fp then
		muzzle = fp.WorldPosition or fp.Position
	else
		local char = LocalPlayer.Character
		local hand = char and (char:FindFirstChild("Right Arm") or char:FindFirstChild("RightHand"))
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		muzzle = (hand and hand.Position) or (hrp and (hrp.Position + hrp.CFrame.LookVector * 1.5 + Vector3.new(0, 1.2, 0)))
	end
	if typeof(muzzle) ~= "Vector3" then return end
	-- FSAK fires from the real weapon Firepoint, like a normal shot.
	-- The clone origin is not used for FSAK anymore.

	local hitPos = head.Position
	pcall(function()
		ST._sukHeadHist = ST._sukHeadHist or {}
		local key = tostring(head.Parent) .. "_head"
		local store = ST._sukHeadHist[key]
		if not store then store = { pts = {} }; ST._sukHeadHist[key] = store end
		local fireSpeed = (ST.SUK_MuzzleVelocity == true) and 10000 or 2000
		hitPos = CLL_ResolveLead(head, muzzle, fireSpeed, store)
	end)

	local toHead = hitPos - muzzle
	local tpDir = (toHead.Magnitude > 0.05) and toHead.Unit or Vector3.new(0, 0, -1)
	local nearHead = hitPos - tpDir * 0.8
	local vel = tpDir * 2000

	local expandOn = ST.SUK_HeadExpand ~= false
	local expandSz = math.clamp(tonumber(ST.SUK_HeadExpandSize) or 4.5, 1.5, 12)
	local headBak = nil
	if expandOn then
		pcall(function()
			headBak = {
				Size = head.Size,
				Transparency = head.Transparency,
				CanCollide = head.CanCollide,
				Material = head.Material,
			}
			head.Size = Vector3.new(expandSz, expandSz, expandSz)
			head.Transparency = 1
			head.CanCollide = false
			pcall(function() head.CanQuery = true end)
			head:SetAttribute("CLL_SUK_HEAD_EXP", true)
		end)
	end

	-- HOT PATH
	-- Invis: same contract as working normal shots — ONE Fire from ghost origin
	-- (LI_GetShotOrigin), direction to head. No nearHead-as-origin (server rejects).
	-- Out of invis: keep classic muzzle + nearHead burst.
	_G.CLL_SUK_FIRING = true
	_G.CLL_FreezeUntil = os.clock() + 0.25
	local muzzleMode = ST.SUK_MuzzleVelocity == true
	local fireVel = muzzleMode and 10000 or 2000
	-- muzzle already passed through LI_GetShotOrigin (ghost while invis)
	local fireOrigin = muzzle
	if ST.LocalInvisEnabled then
		-- From the REAL body's tool, even at void distance, plus a near-head
		-- bullet so the server has a valid trajectory for the Hit packets.
		pcall(FireRemote.FireServer, FireRemote, tool, "Fire", {
			velocity = fireVel,
			bullet = bulletModel,
			origin = fireOrigin,
			direction = tpDir,
		})
		pcall(FireRemote.FireServer, FireRemote, tool, "Fire", {
			velocity = 2000,
			bullet = bulletModel,
			origin = nearHead,
			direction = tpDir,
		})
		pcall(function()
			local function spread(d, deg)
				local cf = CFrame.new(Vector3.new(), d)
				local roll = CFrame.fromOrientation(0, 0, math.random() * math.pi * 2)
				local pitch = CFrame.fromOrientation(math.rad((math.random() * 2 - 1) * deg), 0, 0)
				return (cf * roll * pitch).LookVector
			end
			for _ = 0, 7 do
				HelperFire("Fx", "Fire Bullet", tool, {
					velocity = fireVel,
					bullet = bulletModel,
					origin = nearHead,
					direction = spread(tpDir, 7),
				})
			end
			HelperFire("Gun Base", "Shot", tool)
		end)
	else
		RunService.Heartbeat:Wait()
		pcall(FireRemote.FireServer, FireRemote, tool, "Fire", {
			velocity = fireVel,
			bullet = bulletModel,
			origin = fireOrigin,
			direction = tpDir,
		})
		pcall(FireRemote.FireServer, FireRemote, tool, "Fire", {
			velocity = 2000,
			bullet = bulletModel,
			origin = nearHead,
			direction = tpDir,
		})
	end
	local offsets = {
		Vector3.zero,
		tpDir * 0.25,
		-tpDir * 0.2,
		Vector3.new(0.3, 0.15, 0),
		Vector3.new(-0.3, 0.15, 0),
		Vector3.new(0, 0.4, 0),
		Vector3.new(0, -0.15, 0),
		tpDir * 0.1 + Vector3.new(0.12, 0.08, 0),
		-tpDir * 0.1 + Vector3.new(-0.12, 0.08, 0),
	}
	for _, off in ipairs(offsets) do
		local pos = hitPos + off
		-- prefer tool instance (works from backpack too); name fallback
		pcall(FireRemote.FireServer, FireRemote, tool, "Hit", {
			hit = head,
			normal = -tpDir,
			position = pos,
			velocity = muzzleMode and (tpDir * fireVel) or vel,
			bullet_cframe = CFrame.lookAt(pos - tpDir * 0.12, pos),
		})
		pcall(FireRemote.FireServer, FireRemote, tool.Name, "Hit", {
			hit = head,
			normal = -tpDir,
			position = pos,
			velocity = muzzleMode and (tpDir * fireVel) or vel,
			bullet_cframe = CFrame.lookAt(pos - tpDir * 0.12, pos),
		})
	end
	-- visual tracer from ghost muzzle, not from target head
	pcall(function()
		HelperFire("Fx", "Fire Bullet", tool, {
			velocity = 2000,
			bullet = bulletModel,
			origin = fireOrigin,
			direction = tpDir,
		})
	end)
	_G.CLL_SUK_FIRING = false
	pcall(markLocalShot, fireOrigin)
	pcall(markKillCandidate, head.Parent)

	if headBak and head then
		task.delay(0.12, function()
			pcall(function()
				if not head or not head.Parent then return end
				if Hitbox_Config.Enabled and Hitbox_Cache[head.Parent] then
					head:SetAttribute("CLL_SUK_HEAD_EXP", nil)
					return
				end
				head.Size = headBak.Size
				head.Transparency = headBak.Transparency
				head.CanCollide = headBak.CanCollide
				if headBak.Material then head.Material = headBak.Material end
				head:SetAttribute("CLL_SUK_HEAD_EXP", nil)
			end)
		end)
	end

	-- cosmetics AFTER all Hits (does not steal slots from damage burst)
	task.defer(function()
		HelperFire("Gun Base", "Hit", head, hitPos, -tpDir, vel, bulletModel)
		HelperFire("Fx", "Hitmarker", head)
		if not ST.LocalInvisEnabled then
			HelperFire("Fx", "Fire Bullet", tool, {
				velocity = 2000,
				bullet = bulletModel,
				origin = nearHead,
				direction = tpDir,
			})
		end
		HelperFire("Fx", "Ammo", cur, maxA, false)
		HelperFire("Gun Base", "Shot", tool)
		if ST.TracersEnabled and ST.TracerSelfEnabled then
			pcall(CreateTracer, muzzle, hitPos, ST.ColorSelf)
		end
	end)
end



-- SUK tick: exactly ONE shell per cycle, then wait (no burst dump into few targets)
task.spawn(function()
	while not ST.isUnloaded do
		if not ST.isMultiSuk then
			task.wait(0.15)
		elseif ST.reloadInProgress or ST._reloadRunning then
			task.wait(0.05)
		else
			-- interval from RPS only (delay is optional floor when higher than 1/rps)
			local rps = math.clamp(tonumber(ST.SUK_FIRERATE_RPS) or 14, 1, 60)
			local delay = tonumber(ST.SUK_FireDelay) or 0
			local waitT = math.max(1 / rps, 0.01)
			if delay and delay > waitT then waitT = delay end
			-- optional: stick to ONE selected target (does not cycle all)
			if ST.SUK_TPToTarget then
				pcall(function()
					local my = LocalPlayer.Character
					local root = my and my:FindFirstChild("HumanoidRootPart")
					if not root then return end
					local pick, pickRoot = nil, nil
					for plr, on in pairs(SelectedTargets) do
						if on and plr and plr.Parent and plr ~= LocalPlayer then
							local ch = plr.Character
							local hum = ch and ch:FindFirstChildOfClass("Humanoid")
							local hr = ch and ch:FindFirstChild("HumanoidRootPart")
							if hum and hum.Health > 0 and hr then
								pick, pickRoot = plr, hr
								break -- ONE only
							end
						end
					end
					if not pickRoot then return end
					local dist = math.clamp(tonumber(ST.SUK_TPDistance) or 4, 2, 12)
					local look = pickRoot.CFrame.LookVector
					local dest = pickRoot.Position - look * dist + Vector3.new(0, 1.5, 0)
					root.CFrame = CFrame.new(dest, pickRoot.Position)
					root.AssemblyLinearVelocity = Vector3.zero
				end)
			end
			if F.SFK_CanShoot() then pcall(MultiFireAt) end
			task.wait(waitT)
		end
	end
end)


-- SUK reload watchdog: unstick _reloadRunning after 3s so damage never dies forever
task.spawn(function()
	while not ST.isUnloaded do
		task.wait(0.5)
		if ST._reloadRunning or ST.reloadInProgress then
			local t0 = ST._reloadStartedAt
			if typeof(t0) ~= "number" then
				ST._reloadStartedAt = os.clock()
			elseif (os.clock() - t0) > 5.0 then
				-- unstick, but if still empty leave chamber at 0 so MultiFireAt re-triggers reload
				local tool = F.sukGetToolFast and F.sukGetToolFast() or GetSpas()
				local ammo = 0
				if tool then
					ammo = tonumber(tool:GetAttribute("CurrentAmmo")) or select(1, ReadAmmo(tool)) or 0
				end
				ST.reloadInProgress = false
				ST._reloadRunning = false
				ST._reloadStartedAt = nil
				if ammo <= 0 then
					ST._sukChamber = 0
				else
					ST._sukChamber = math.min(tonumber(ST._sukChamber) or ammo, ammo)
				end
			end
		else
			ST._reloadStartedAt = nil
		end
	end
end)
function FireNormalGun(tool)
    if not FireRemote or not tool then return end
    if tool.Parent ~= LocalPlayer.Character then return end
    local fp = tool:FindFirstChild("Firepoint", true)
    if not fp then
        local base = tool:FindFirstChild("Base")
        fp = base and base:FindFirstChild("Firepoint")
    end
    if not fp then return end

    pcall(function()
        tool:SetAttribute("Cooldown", false)
        tool:SetAttribute("ClientCooldownUntil", 0)
        tool:SetAttribute("Debounce", false)
        if tool:GetAttribute("Reloading") then tool:SetAttribute("Reloading", false) end
    end)

    local cur = select(1, ReadAmmo(tool))
    if cur <= 0 then return end

    local origin = LI_GetShotOrigin(fp.WorldPosition)
    local mouse = LocalPlayer:GetMouse()
    local dir
    -- silent aim overrides mouse if on
    if ST.SilentAimEnabled then
        local part = GetClosestAimPartInFOV and GetClosestAimPartInFOV()
        if part then
            dir = (part.Position - origin)
        end
    end
    if typeof(dir) ~= "Vector3" or dir.Magnitude < 0.05 then
        dir = (mouse.Hit.Position - origin)
    end
    if dir.Magnitude < 0.05 then dir = workspace.CurrentCamera.CFrame.LookVector else dir = dir.Unit end

    local bullet = BulletModel
    if not bullet then
        pcall(function()
            bullet = ReplicatedStorage:FindFirstChild("Models")
                and ReplicatedStorage.Models:FindFirstChild("Bullets")
                and ReplicatedStorage.Models.Bullets:FindFirstChild("Default")
        end)
    end

    local payload = {
        velocity = 2000,
        bullet = bullet,
        origin = origin,
        direction = dir,
    }
    pcall(function()
        F.CLL_FireServer(FireRemote, tool, "Fire", payload)
    end)
    markLocalShot(origin)

    -- Hit is required for damage on this game
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LocalPlayer.Character, workspace.CurrentCamera }
    for _, g in ipairs(CLL_GhostExclusions()) do table.insert(params.FilterDescendantsInstances, g) end
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ray = workspace:Raycast(origin, dir * 1000, params)
    local hitInst, hitPos, hitN
    -- Silent + wallbang: always force target part (ignore wall ray)
    if ST.SilentAimEnabled then
        local part = (type(CLL_LiveAimPart) == "function" and CLL_LiveAimPart()) or _G.CLL_AimPart
        if part and part.Parent then
            hitInst, hitPos, hitN = part, part.Position, -dir
        elseif ray and not ST.SilentAimWallbang then
            hitInst, hitPos, hitN = ray.Instance, ray.Position, ray.Normal
        end
    elseif ray then
        hitInst, hitPos, hitN = ray.Instance, ray.Position, ray.Normal
    end
    if hitInst and hitPos then
        local vel = dir * 2000
        local bcf = CFrame.lookAt(hitPos - dir * 0.5, hitPos)
        pcall(function()
            F.CLL_FireServer(FireRemote, tool.Name, "Hit", {
                hit = hitInst,
                normal = hitN or -dir,
                position = hitPos,
                velocity = vel,
                bullet_cframe = bcf,
            })
        end)
        HelperFire("Gun Base", "Hit", hitInst, hitPos, hitN or -dir, vel, bullet)
        HelperFire("Fx", "Hitmarker", hitInst)
        local model = hitInst:FindFirstAncestorOfClass("Model") or hitInst.Parent
        if model then markKillCandidate(model) end
        if ST.TracersEnabled and ST.TracerSelfEnabled then
            CreateTracer(origin, hitPos, ST.ColorSelf)
        end
    elseif ST.TracersEnabled and ST.TracerSelfEnabled then
        CreateTracer(origin, origin + dir * 400, ST.ColorSelf)
    end

    pcall(function()
        local ca = tool:GetAttribute("ClientAmmo")
        if typeof(ca) == "number" then tool:SetAttribute("ClientAmmo", math.max(0, ca - 1)) end
        tool:SetAttribute("Cooldown", false)
        tool:SetAttribute("ClientCooldownUntil", 0)
    end)
    HelperFire("Gun Base", "Shot", tool)
end





--// SKY fully removed in v13.00; overflow/shake fix in v13.00


-- SKY stubs (feature removed)
function F.skyDestroyClone() end
function F.skyPickTarget() return nil end
function F.skyEnsureSpas() return nil end
function F.skyFireDirect() end
function F.stopSky() ST.SkyEnabled = false end
function F.startSky() ST.SkyEnabled = false end

--// ============== AUTO HEAL (quick desync, seamless client) ==============
-- Server sees a short teleport to Heal100Brick and back. On the client the
-- HRP __index is spoofed to a "fake" CFrame that keeps advancing with WASD,
-- so the camera and movement look uninterrupted.
local ahSpoof = { active = false, oldMt = nil, part = nil, fakeCF = nil }
local function CLL_AutoHealSpoof(enable, cf)
	local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if enable then
		if ahSpoof.active then ahSpoof.fakeCF = cf; return end
		local ok, mt = pcall(getrawmetatable, hrp)
		if not ok or type(mt) ~= "table" or type(mt.__index) ~= "function" then return end
		local base = mt.__index
		local proxy = {}
		for k, v in pairs(mt) do proxy[k] = v end
		proxy.__index = function(self, key)
			if ahSpoof.active and rawequal(self, hrp) and ahSpoof.fakeCF then
				if key == "CFrame" then return ahSpoof.fakeCF end
				if key == "Position" then return ahSpoof.fakeCF.Position end
			end
			return base(self, key)
		end
		if pcall(setrawmetatable, hrp, proxy) then
			ahSpoof.active, ahSpoof.oldMt, ahSpoof.part, ahSpoof.fakeCF = true, mt, hrp, cf
		end
	else
		ahSpoof.active = false
		if ahSpoof.part and ahSpoof.oldMt then
			pcall(setrawmetatable, ahSpoof.part, ahSpoof.oldMt)
		end
		ahSpoof.oldMt, ahSpoof.part, ahSpoof.fakeCF = nil, nil, nil
	end
end
local function CLL_FindHealBrick()
	local traps = workspace:FindFirstChild("Traps")
	local buttons = traps and traps:FindFirstChild("buttons")
	local brick = buttons and buttons:FindFirstChild("Heal100Brick")
	if not brick then brick = workspace:FindFirstChild("Heal100Brick", true) end
	return brick
end
task.spawn(function()
	while not ST.isUnloaded do
		if ST.AutoHealQuickEnabled and not ST.LocalInvisEnabled and not ST._autoHealBusy then
			local char, hum, root = getCharacterParts()
			if char and hum and root and hum.Health > 0
				and not char:GetAttribute("Ragdoll") and not hum:GetAttribute("Ragdoll") then
				local pct = (hum.Health / math.max(hum.MaxHealth or 100, 1)) * 100
				if pct <= (tonumber(ST.AutoHealQuickPct) or 40) then
					local brick = CLL_FindHealBrick()
					if brick then
						ST._autoHealBusy = true
						local fakeCF = root.CFrame
						local healCF = CFrame.new(brick.Position + Vector3.new(0, 3.5, 0))
							* (fakeCF - fakeCF.Position)
						CLL_AutoHealSpoof(true, fakeCF)
						pcall(function()
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
							root.CFrame = healCF
						end)
						local dur = math.clamp(tonumber(ST.AutoHealQuickDuration) or 0.35, 0.1, 1)
						local tEnd = os.clock() + dur
						while os.clock() < tEnd and not ST.isUnloaded and ST.AutoHealQuickEnabled
							and not char:GetAttribute("Ragdoll") and not hum:GetAttribute("Ragdoll") do
							local dt = 0.03
							pcall(function()
								local cam = workspace.CurrentCamera
								local look = cam and Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
									or Vector3.new(0, 0, -1)
								if look.Magnitude < 0.05 then look = Vector3.new(0, 0, -1) else look = look.Unit end
								local right = Vector3.new(-look.Z, 0, look.X)
								local mv = Vector3.zero
								if UIS:IsKeyDown(Enum.KeyCode.W) then mv += look end
								if UIS:IsKeyDown(Enum.KeyCode.S) then mv -= look end
								if UIS:IsKeyDown(Enum.KeyCode.A) then mv -= right end
								if UIS:IsKeyDown(Enum.KeyCode.D) then mv += right end
								if mv.Magnitude > 0 then
									fakeCF = CFrame.new(fakeCF.Position + mv.Unit * (18 * dt))
										* (fakeCF - fakeCF.Position)
									ahSpoof.fakeCF = fakeCF
								end
								root.CFrame = healCF
								root.AssemblyLinearVelocity = Vector3.zero
								root.AssemblyAngularVelocity = Vector3.zero
							end)
							task.wait(dt)
						end
						CLL_AutoHealSpoof(false)
						pcall(function()
							root.CFrame = fakeCF
							root.AssemblyLinearVelocity = Vector3.zero
						end)
						ST._autoHealBusy = false
					end
				end
			end
		end
		task.wait(0.05)
	end
end)

--// ============== HEAL LOGIC ==============
function StartHealLoop()
	if healConnection then healConnection:Disconnect(); healConnection = nil end
	if antiVelocityConnection then antiVelocityConnection:Disconnect(); antiVelocityConnection = nil end
	if not ST.HealEnabled then return end
	local _, _, root = getCharacterParts(); if root then savedHealPosition = root.CFrame end
	if SwingRemote and not ST.isBlockActive then SwingRemote:FireServer('Block'); ST.isBlockActive = true end
	
	-- cache heal part so we never GetDescendants on Heartbeat
	local healBrickCached = workspace:FindFirstChild("Heal100Brick", true)
	if not healBrickCached then
		pcall(function()
			local traps = workspace:FindFirstChild("Traps")
			local buttons = traps and traps:FindFirstChild("buttons")
			healBrickCached = buttons and buttons:FindFirstChild("Heal100Brick")
		end)
	end
	healConnection = RunService.Heartbeat:Connect(function()
		if not ST.HealEnabled or ST.isUnloaded then return end
		if ST._spasPickupBusy then return end
		local char, hum, root = getCharacterParts()
		if not char or not hum or not root or hum.Health <= 0 then return end
		local healBrick = healBrickCached
		if not healBrick or not healBrick.Parent then
			healBrick = workspace:FindFirstChild("Heal100Brick", true)
			healBrickCached = healBrick
		end
		if not healBrick then return end
		if not hum.PlatformStand then hum.PlatformStand = true end
		local h = ST.HealFlyHeight or 3.5
		local basePos = healBrick.Position + Vector3.new(0, h, 0)
		root.CFrame = CFrame.new(basePos + Vector3.new(0, math.sin(os.clock() * 2) * 0.4, 0))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then if not savedCollision[p] then savedCollision[p] = p.CanCollide end; p.CanCollide = false end end
	end)
	table.insert(Connections, healConnection)
	antiVelocityConnection = RunService.Stepped:Connect(function()
		if not ST.HealEnabled or ST.isUnloaded then return end
		local _, _, root = getCharacterParts(); if root then root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
	end)
	table.insert(Connections, antiVelocityConnection)
end
function StopHealLoop()
	if healConnection then healConnection:Disconnect(); healConnection = nil end
	if antiVelocityConnection then antiVelocityConnection:Disconnect(); antiVelocityConnection = nil end
	if SwingRemote and ST.isBlockActive then SwingRemote:FireServer('UnBlock'); ST.isBlockActive = false end
	if savedHealPosition then local _, _, root = getCharacterParts(); if root then root.CFrame = savedHealPosition end; savedHealPosition = nil end
	local char, humanoid, root = getCharacterParts()
	if humanoid then
		humanoid.PlatformStand = false
		pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
	end
	pcall(function()
		if root then
			root.Anchored = false
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then part.Anchored = false end
			end
		end
	end)
	task.spawn(function()
		for _ = 1, 12 do
			task.wait(0.05)
			pcall(function()
				local c, h, r = getCharacterParts()
				if h then h.PlatformStand = false end
				if r then r.Anchored = false end
				if c then
					for _, part in ipairs(c:GetDescendants()) do
						if part:IsA("BasePart") then part.Anchored = false end
					end
				end
			end)
		end
	end)
	for p, original in pairs(savedCollision) do if p and p.Parent then p.CanCollide = original end end
	table.clear(savedCollision)
end

--// ============== MOVEMENT & EFFECTS ==============
RunService.Heartbeat:Connect(function()
	if ST.isUnloaded then return end
	-- skip almost all work when no movement/combat helpers are on
	if not ST.VREnabled and not ST.FlyEnabled
		and not ST.AntiSlowEnabled and not ST.AntiCCEnabled and not ST.NoClipEnabled
		and not ST.WalkSpeedEnabled and not ST.InfiniteJumpEnabled then
		return
	end
	local char, humanoid, root = getCharacterParts()
	if not char or not humanoid or not root then return end
	-- ragdoll FIRST (even without VR): never fight game physics/animators
	local isRag = isCharRagdoll and isCharRagdoll(char, humanoid)
	if isRag then
		if vrReleaseForRagdoll then pcall(vrReleaseForRagdoll, char) end
		-- critical: do NOT clear Stunned/Hurt/Endlag while ragdolled — that restarts idle anims on torso/arms/head
		-- do NOT force WalkSpeed / Jump / NoClip / Fly while ragdolled
		return
	end
	if ST.AntiSlowEnabled or ST.AntiCCEnabled then
		-- if physics-ish, never touch stun/hurt (keeps ragdoll, stops idle anim takeover)
		local phys = false
		pcall(function()
			local st = humanoid:GetState()
			phys = st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll
				or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Dead
		end)
		for a, on in pairs(AntiCC_Flags) do
			if on then
				if phys and (a == "Stunned" or a == "Hurt" or a == "Endlag" or a == "Kicking") then
					-- skip
				else
					pcall(function() if char:GetAttribute(a) then char:SetAttribute(a, nil) end end)
				end
			end
		end
		if AntiCC_Flags.Stunned and not phys then
			pcall(function() if humanoid:GetAttribute("Stunned") then humanoid:SetAttribute("Stunned", nil) end end)
		end
	end
	if not ST.VREnabled and not ST.FlyEnabled then
		-- ONLY unanchor our VR-marked parts — NEVER m.Enabled = true here (breaks ragdoll)
		pcall(function()
			if root:GetAttribute("CLL_VR_Anchored") then
				root.Anchored = false
				root:SetAttribute("CLL_VR_Anchored", nil)
			end
			for _, n in ipairs({"Right Arm", "Left Arm", "Head"}) do
				local part = char:FindFirstChild(n)
				if part and part:IsA("BasePart") and part:GetAttribute("CLL_VR_Anchored") then
					part.Anchored = false
					part.Massless = false
					part:SetAttribute("CLL_VR_Anchored", nil)
				end
			end
			for _, inst in ipairs(root:GetChildren()) do
				local isMover = inst:IsA("BodyVelocity") or inst:IsA("BodyGyro") or inst:IsA("BodyPosition")
					or inst:IsA("LinearVelocity") or inst:IsA("AngularVelocity") or inst:IsA("AlignOrientation")
				if isMover then
					local named = (inst.Name or ""):find("CLL")
					if named or inst == flyVelocity or inst == flyGyro then
						inst:Destroy()
					end
				end
			end
			-- if fly leftovers still referenced
			if flyVelocity and not ST.FlyEnabled then pcall(function() flyVelocity:Destroy() end); flyVelocity = nil end
			if flyGyro and not ST.FlyEnabled then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
		end)
	end
	if ST.NoRecoilEnabled then
		pcall(function()
			for _, tr in ipairs(humanoid:GetPlayingAnimationTracks()) do
				local n = tr.Name or ""
				if n:find("Fire") and not n:find("Reload") then tr:AdjustSpeed(0) end
			end
		end)
	end
	if ST.WalkSpeedEnabled and not char:GetAttribute("Sprinting") and humanoid.WalkSpeed ~= ST.WalkSpeedValue then humanoid.WalkSpeed = ST.WalkSpeedValue end
	if ST.AutoRunEnabled and not (char:GetAttribute("CantSprint") or humanoid.PlatformStand) then
		local md = humanoid.MoveDirection
		local keyMove = UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.S)
			or UIS:IsKeyDown(Enum.KeyCode.A) or UIS:IsKeyDown(Enum.KeyCode.D)
		local moving = (md and md.Magnitude > 0.05) or keyMove
		-- A dropkick temporarily suspends sprint even before its attribute lands.
		local blocked = char:GetAttribute("Blocking") or char:GetAttribute("Dropkick")
			or (os.clock() < (ST._dropkickSuspendUntil or 0))
			or char:GetAttribute("Stomp") or char:GetAttribute("Kicking") or char:GetAttribute("Hurt")
			or char:GetAttribute("Downed") or char:GetAttribute("Rolling") or char:GetAttribute("Rolled")
			or humanoid:GetAttribute("Stunned") or char:GetAttribute("Swinging") or char:GetAttribute("WINDUP")
		if moving and not blocked and not char:GetAttribute("Sprinting") then
			pcall(function() MovementRemote:FireServer("Sprint") end)
			char:SetAttribute("Sprinting", true)
		elseif (not moving or blocked) and char:GetAttribute("Sprinting") then
			char:SetAttribute("Sprinting", false)
			pcall(function() MovementRemote:FireServer("Stop Sprinting") end)
		end
	end
	if ST.JumpPowerEnabled then humanoid.UseJumpPower = true; humanoid.JumpPower = ST.JumpPowerValue end
	if ST.NoClipEnabled then for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") then savedCollision[part] = savedCollision[part] or part.CanCollide; part.CanCollide = false end end end
	if ST.FlyEnabled and flyVelocity and flyGyro and root then
		local move = Vector3.zero; local cam = workspace.CurrentCamera
		if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
		if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0, 1, 0) end
		flyVelocity.Velocity = move.Magnitude > 0 and move.Unit * ST.FlySpeed or Vector3.zero
		flyGyro.CFrame = cam.CFrame
	end
	if ST.MaxZoomEnabled then LocalPlayer.CameraMaxZoomDistance = ST.MaxZoomValue end
	if ST.RemoveFogEnabled then game:GetService("Lighting").FogEnd = 100000; game:GetService("Lighting").FogStart = 0 end
	
	if ST.FullbrightEnabled then
		local l = game:GetService("Lighting")
		local br = math.clamp(ST.FullbrightBrightness or 2, 0.5, 10)
		l.Ambient = Color3.fromRGB(255, 255, 255); l.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		l.Brightness = br; l.FogEnd = 100000
		for _, v in pairs(l:GetChildren()) do if v:IsA("Atmosphere") then v.Density = 0 end end
	elseif not ST.FullbrightEnabled and not ST.SkyColorEnabled then
		local l = game:GetService("Lighting")
		l.Ambient = Color3.fromRGB(70, 70, 70); l.OutdoorAmbient = Color3.fromRGB(128, 128, 128); l.Brightness = 1
	end
	
	if ST.SkyColorEnabled then
		local l = game:GetService("Lighting")
		l.Ambient = SkyColor:Lerp(Color3.new(0,0,0), 0.5)
		l.OutdoorAmbient = SkyColor
		local sky = l:FindFirstChild("CLL_Sky")
		if not sky then
			sky = Instance.new("Sky", l)
			sky.Name = "CLL_Sky"
			sky.SkyboxBk = "rbxassetid://0"
			sky.SkyboxDn = "rbxassetid://0"
			sky.SkyboxFt = "rbxassetid://0"
			sky.SkyboxLf = "rbxassetid://0"
			sky.SkyboxRt = "rbxassetid://0"
			sky.SkyboxUp = "rbxassetid://0"
		end
	end
	
	-- time override moved to dedicated loop (ragdoll early-return was killing it)
end)

-- Time Override: continuous, only write when value drifts (no flicker)
do
	local Lighting = game:GetService("Lighting")
	RunService.RenderStepped:Connect(function()
		if ST.isUnloaded or not ST.TimeOverrideEnabled then return end
		local want = ST.TimeOverrideValue or 12
		local cur = Lighting.ClockTime
		-- only set if game/server moved time away (avoids visual strobe)
		if math.abs(cur - want) > 0.02 then
			Lighting.ClockTime = want
		end
	end)
end

-- FOV Lock Logic (Aggressive)
workspace.CurrentCamera:GetPropertyChangedSignal("FieldOfView"):Connect(function()
	if ST.CameraFOVLocked and workspace.CurrentCamera.FieldOfView ~= ST.CameraFOVValue then
		workspace.CurrentCamera.FieldOfView = ST.CameraFOVValue
	end
	if type(_G.CLL_ForceFadePulse) == "function" then task.defer(_G.CLL_ForceFadePulse) end
end)
RunService.RenderStepped:Connect(function()
	if ST.CameraFOVLocked and workspace.CurrentCamera.FieldOfView ~= ST.CameraFOVValue then
		workspace.CurrentCamera.FieldOfView = ST.CameraFOVValue
	end
end)


--// ============== WEATHER (dump: Modules.Fx.Systems.Weather Rain onStart/onStop) ==============
local WeatherActive = false
local WeatherConn = nil
local WeatherModels = {}

function stopWeather()
	WeatherActive = false
	if WeatherConn then WeatherConn:Disconnect(); WeatherConn = nil end
	-- only destroy what WE created
	pcall(function()
		for _, v in ipairs(WeatherModels) do
			if v and v.Parent then
				if v:IsA("Sound") then v:Stop() end
				v:Destroy()
			end
		end
	end)
	table.clear(WeatherModels)
	pcall(function()
		for _, n in ipairs({"Rain", "Rain Wind", "indoor Rain", "CLL_RainWind", "CLL_Rain"}) do
			local s = game:GetService("SoundService"):FindFirstChild(n)
			if s and (s.Name:find("CLL") or WeatherActive == false) then
				-- only stop rain sounds we likely own
				if s.Name:find("Rain") or s.Name:find("Wind") then
					s:Stop()
					-- don't Destroy game's originals if they pre-existed; only CLL-prefixed
					if s.Name:find("CLL") then s:Destroy() end
				end
			end
		end
	end)
	-- soft restore clouds/fog — do NOT destroy Terrain.Clouds or Lighting effects
	pcall(function()
		local clouds = workspace.Terrain:FindFirstChild("Clouds")
		if clouds then
			TweenService:Create(clouds, TweenInfo.new(5), { Cover = 0.2, Density = 0.3 }):Play()
		end
		-- only raise fog if we lowered it for rain
		local L = game:GetService("Lighting")
		if L.FogEnd < 2000 then
			TweenService:Create(L, TweenInfo.new(5), { FogEnd = 10000 }):Play()
		end
	end)
	pcall(function()
		local folder = workspace:FindFirstChild("Weather")
		if folder then
			for _, v in ipairs(folder:GetChildren()) do
				if v.Name:find("CLL") then v:Destroy() end
			end
		end
	end)
end

function startWeatherRain()
	stopWeather()
	WeatherActive = true
	pcall(function()
		local sys = ReplicatedStorage:FindFirstChild("Modules")
			and ReplicatedStorage.Modules:FindFirstChild("Fx")
			and ReplicatedStorage.Modules.Fx:FindFirstChild("Systems")
			and ReplicatedStorage.Modules.Fx.Systems:FindFirstChild("Weather Rain")
		if not sys then return end
		-- try require module API
		local mod
		pcall(function() mod = require(sys) end)
		if type(mod) == "table" and type(mod.onStart) == "function" then
			mod.onStart()
			return
		end
		-- manual: clone Rain Effect + lighting + sounds
		local particles = sys:FindFirstChild("Particles")
		local rainFx = particles and particles:FindFirstChild("Rain Effect")
		local folder = workspace:FindFirstChild("Weather") or Instance.new("Folder", workspace)
		folder.Name = "Weather"
		if rainFx then
			local clone = rainFx:Clone()
			clone.Name = "CLL_Rain"
			clone.Parent = folder
			table.insert(WeatherModels, clone)
		end
		local sounds = sys:FindFirstChild("Sounds")
		if sounds then
			for _, sn in ipairs({"Wind", "Rain", "indoor Rain"}) do
				local src = sounds:FindFirstChild(sn) or sounds:FindFirstChild(sn:gsub("Wind", "Rain Wind"))
				if src and src:IsA("Sound") then
					local s = src:Clone()
					s.Name = sn == "Wind" and "Rain Wind" or sn
					s.Parent = game:GetService("SoundService")
					s.Volume = 0.6
					s:Play()
					table.insert(WeatherModels, s)
				end
			end
		end
		local clouds = workspace.Terrain:FindFirstChild("Clouds")
		if clouds then
			TweenService:Create(clouds, TweenInfo.new(4), {
				Cover = 0.85, Density = 1, Color = Color3.fromRGB(103, 103, 103)
			}):Play()
		end
		TweenService:Create(game:GetService("Lighting"), TweenInfo.new(4), { FogEnd = 555 }):Play()
		-- follow player with rain parts
		WeatherConn = RunService.Heartbeat:Connect(function()
			if not WeatherActive then return end
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not root then return end
			for _, m in ipairs(WeatherModels) do
				if m:IsA("Model") then
					for _, part in ipairs(m:GetChildren()) do
						if part:IsA("BasePart") then
							part.CFrame = CFrame.new(root.Position + Vector3.new(0, 40, 0))
						end
					end
				end
			end
		end)
		table.insert(Connections, WeatherConn)
	end)
end

--// ============== TRUE AIM CROSSHAIR ==============

local trueAimGui = Instance.new("ScreenGui")
trueAimGui.Name = "CLL_TrueAim"
trueAimGui.ResetOnSpawn = false
trueAimGui.IgnoreGuiInset = true
trueAimGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
local aimDot = Instance.new("Frame")
aimDot.Name = "Dot"
aimDot.Size = UDim2.fromOffset(6, 6)
aimDot.AnchorPoint = Vector2.new(0.5, 0.5)
aimDot.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
aimDot.BorderSizePixel = 0
aimDot.Visible = ST.TrueCrosshairEnabled
aimDot.Parent = trueAimGui
Instance.new("UICorner", aimDot).CornerRadius = UDim.new(1, 0)
local aimRing = Instance.new("Frame")
aimRing.Size = UDim2.fromOffset(14, 14)
aimRing.AnchorPoint = Vector2.new(0.5, 0.5)
aimRing.BackgroundTransparency = 1
aimRing.Parent = trueAimGui
local ringStroke = Instance.new("UIStroke", aimRing)
ringStroke.Color = Color3.fromRGB(0, 255, 120)
ringStroke.Thickness = 1.2
ringStroke.Transparency = 0.25
Instance.new("UICorner", aimRing).CornerRadius = UDim.new(1, 0)

RunService.RenderStepped:Connect(function()
	if ST.isUnloaded or not ST.TrueCrosshairEnabled then
		aimDot.Visible = false
		aimRing.Visible = false
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local char = LocalPlayer.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	local fp = tool and (tool:FindFirstChild("Firepoint", true) or (tool:FindFirstChild("Base") and tool.Base:FindFirstChild("Firepoint")))
	local origin = (fp and fp.WorldPosition) or cam.CFrame.Position
	local mouse = _G.CLL_Mouse
	if not mouse then
		aimDot.Visible = false
		aimRing.Visible = false
		return
	end
	local dir = (mouse.Hit.Position - origin)
	if dir.Magnitude < 0.01 then
		aimDot.Visible = false
		aimRing.Visible = false
		return
	end
	dir = dir.Unit
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, cam, tool }
	params.IgnoreWater = true
	local result = workspace:Raycast(origin, dir * 2000, params)
	local worldPos = result and result.Position or (origin + dir * 350)
	local sp, onScreen = cam:WorldToViewportPoint(worldPos)
	if onScreen and sp.Z > 0 then
		aimDot.Visible = true
		aimRing.Visible = true
		local pos = UDim2.fromOffset(sp.X, sp.Y)
		aimDot.Position = pos
		aimRing.Position = pos
		if result and result.Instance and result.Instance:FindFirstAncestorOfClass("Model") then
			local m = result.Instance:FindFirstAncestorOfClass("Model")
			local hum = m and m:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				aimDot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
				ringStroke.Color = Color3.fromRGB(255, 60, 60)
			else
				aimDot.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
				ringStroke.Color = Color3.fromRGB(0, 255, 120)
			end
		else
			aimDot.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
			ringStroke.Color = Color3.fromRGB(0, 255, 120)
		end
	else
		aimDot.Visible = false
		aimRing.Visible = false
	end
end)

--// ============== ESP & HITBOX ==============
function removeESP(player)
	local data = ESP_Cache[player]
	if data then for _, obj in pairs(data) do if typeof(obj) == "Instance" and obj.Destroy then obj:Destroy() end end; ESP_Cache[player] = nil end
end
Players.PlayerRemoving:Connect(removeESP); Players.PlayerAdded:Connect(function(p) p.CharacterRemoving:Connect(function() removeESP(p) end) end)

function createESP(player)
	if ESP_Cache[player] or not ESPGui then return ESP_Cache[player] end
	local data = {}
	data.Box = Instance.new("Frame", ESPGui); data.Box.BackgroundTransparency = 1; data.Box.Visible = false; Instance.new("UIStroke", data.Box).Thickness = 1.5
	data.Name = Instance.new("TextLabel", ESPGui); data.Name.BackgroundTransparency = 1; data.Name.Font = Enum.Font.GothamBold; data.Name.TextSize = 14; data.Name.TextColor3 = Color3.new(1,1,1); data.Name.TextStrokeTransparency = 0; data.Name.TextStrokeColor3 = Color3.new(0,0,0); data.Name.Visible = false
	local nameStroke = Instance.new("UIStroke", data.Name); nameStroke.Color = Color3.new(0,0,0); nameStroke.Thickness = 1.6; nameStroke.Transparency = 0
	data.HealthBg = Instance.new("Frame", ESPGui); data.HealthBg.BackgroundColor3 = Color3.new(0, 0, 0); data.HealthBg.Visible = false
	data.HealthFill = Instance.new("Frame", ESPGui); data.HealthFill.Visible = false
	data.HealthText = Instance.new("TextLabel", ESPGui); data.HealthText.BackgroundTransparency = 1; data.HealthText.Font = Enum.Font.GothamBold; data.HealthText.TextSize = 11; data.HealthText.TextColor3 = Color3.new(1,1,1); data.HealthText.TextStrokeTransparency = 0; data.HealthText.TextStrokeColor3 = Color3.new(0,0,0); data.HealthText.Visible = false
	data.Distance = Instance.new("TextLabel", ESPGui); data.Distance.BackgroundTransparency = 1; data.Distance.Font = Enum.Font.GothamBold; data.Distance.TextSize = 12; data.Distance.TextColor3 = Color3.new(1, 1, 1); data.Distance.Visible = false
	data.Status = Instance.new("TextLabel", ESPGui)
	data.Status.BackgroundTransparency = 1
	data.Status.Font = Enum.Font.GothamMedium
	data.Status.TextSize = 11
	data.Status.TextColor3 = Color3.fromRGB(255, 220, 120)
	data.Status.TextStrokeTransparency = 0.4
	data.Status.TextStrokeColor3 = Color3.new(0,0,0)
	data.Status.Visible = false
	data.RagdollSince = nil
	ESP_Cache[player] = data
	return data
end

RunService.RenderStepped:Connect(function(dt)
	ST._espAcc = (ST._espAcc or 0) + (tonumber(dt) or 0)
	if ST._espAcc < (1 / 65) then return end
	ST._espAcc = 0
	_G.CLL_ESP_Ticks = (_G.CLL_ESP_Ticks or 0) + 1
	if ST.isUnloaded or (not ESP_Config.Enabled and not ST.HighlightChamsEnabled) then
		-- ESP off: clear every leftover GuiObject/Highlight so nothing stays on screen
		for _, data in pairs(ESP_Cache) do
			for _, obj in pairs(data) do
				if typeof(obj) == "Instance" then
					pcall(function()
						if obj:IsA("GuiObject") then obj.Visible = false
						elseif obj:IsA("Highlight") then obj:Destroy() end
					end)
				end
			end
			data.Highlight = nil
		end
		return
	end
	if not ESPGui or ESPGui.Parent == nil then
		ESPGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
		ESPGui.Name = "CLL_ESP"; ESPGui.ResetOnSpawn = false; ESPGui.IgnoreGuiInset = true
		ESPGui.DisplayOrder = 100; ESPGui.Enabled = true
		table.clear(ESP_Cache)
	end
	local cam = workspace.CurrentCamera
	if not cam then return end
	for _, v in ipairs(Players:GetPlayers()) do
		if v ~= LocalPlayer then
			local data = ESP_Cache[v]
			local char, hum, hrp, head = v.Character, v.Character and v.Character:FindFirstChildOfClass("Humanoid"), v.Character and v.Character:FindFirstChild("HumanoidRootPart"), v.Character and v.Character:FindFirstChild("Head")
			local visible = false
			if char and hum and hum.Health > 0 and hrp and head then
				local dist = (cam.CFrame.Position - hrp.Position).Magnitude
				if dist <= ESP_Config.MaxDist then
					local sp, onScreen = cam:WorldToViewportPoint(hrp.Position)
					if onScreen and sp.Z > 0 then
						local ts, tos = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.5, 0))
						local bs, bos = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.5, 0))
						if tos and bos and ts.Z > 0 and bs.Z > 0 then
							visible = true; if not data then data = createESP(v) end
							local color = IsFriend(v) and ESP_Config.FriendColor or ESP_Config.ChamsColor
							local h = math.abs(ts.Y - bs.Y); local w = h * 0.55; local x, y = sp.X - (w / 2), ts.Y
							data.Box.Visible = ESP_Config.Enabled and ESP_Config.Box
							if data.Box.Visible then data.Box.Size = UDim2.fromOffset(math.max(2, w), math.max(2, h)); data.Box.Position = UDim2.fromOffset(x, y); data.Box:FindFirstChildOfClass("UIStroke").Color = color end
							data.Name.Visible = ESP_Config.Enabled and ESP_Config.Name
							if data.Name.Visible then data.Name.Text = (IsFriend(v) and "[F] " or "") .. v.DisplayName; data.Name.TextColor3 = Color3.new(1,1,1); data.Name.Position = UDim2.new(0, sp.X, 0, y - 16); data.Name.Size = UDim2.new(0, 200, 0, 16); data.Name.TextColor3 = color; data.Name.AnchorPoint = Vector2.new(0.5, 0)
								data.Name.TextTransparency = ESP_Config.NameTrans or 0
								local ns = data.Name:FindFirstChildOfClass("UIStroke")
								if ns then ns.Transparency = ESP_Config.NameTrans or 0 end
							end
							data.HealthBg.Visible = ESP_Config.Enabled and ESP_Config.Health; data.HealthFill.Visible = data.HealthBg.Visible
							if data.HealthText then data.HealthText.Visible = data.HealthBg.Visible end
							if data.HealthBg.Visible then
								local hp = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
								data.HealthBg.Size = UDim2.new(0, 3, 0, h); data.HealthBg.Position = UDim2.new(0, x - 6, 0, y)
								data.HealthFill.Size = UDim2.new(0, 3, 0, h * hp); data.HealthFill.Position = UDim2.new(0, x - 6, 0, y + (h - h * hp))
								data.HealthFill.BackgroundColor3 = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), hp)
								local ht = ESP_Config.HealthTrans or 0
								data.HealthBg.BackgroundTransparency = math.clamp(0.35 + ht * 0.65, 0, 1)
								data.HealthFill.BackgroundTransparency = ht
								if data.HealthText then data.HealthText.TextTransparency = ht end
								if data.HealthText then
									data.HealthText.Text = tostring(math.floor(hum.Health + 0.5))
									-- beside HP bar (left of bar), not above
									data.HealthText.AnchorPoint = Vector2.new(1, 0.5)
									data.HealthText.Position = UDim2.new(0, x - 10, 0, y + h * 0.5)
									data.HealthText.Size = UDim2.new(0, 36, 0, 14)
									data.HealthText.TextXAlignment = Enum.TextXAlignment.Right
								end
							end
							data.Distance.Visible = ESP_Config.Enabled and ESP_Config.Distance
							if data.Distance.Visible then
								data.Distance.Text = string.format("[%d m]", math.floor(dist * 0.28))
								data.Distance.Position = UDim2.new(0, sp.X, 0, y + h + 2)
								data.Distance.Size = UDim2.new(0, 100, 0, 14)
								data.Distance.AnchorPoint = Vector2.new(0.5, 0)
								data.Distance.TextTransparency = ESP_Config.DistTrans or 0
							end
							-- tool / reload / ragdoll timer
							if data.Status then
								local bits = {}
								local tool = char:FindFirstChildOfClass("Tool")
								if ESP_Config.ShowTool and tool then
									bits[#bits+1] = tool.Name
								end
								if ESP_Config.ShowReload then
									local reloading = false
									pcall(function()
										reloading = char:GetAttribute("Reloading") == true
											or (tool and (tool:GetAttribute("Reloading") == true or tool:GetAttribute("IsReloading") == true))
										if tool and not reloading then
											local ammo = tool:GetAttribute("Ammo") or tool:GetAttribute("CurrentAmmo")
											local mag = tool:GetAttribute("Mag") or tool:GetAttribute("MaxAmmo")
											if ammo == 0 then reloading = true end
										end
									end)
									if reloading then bits[#bits+1] = "RELOAD" end
								end
								if ESP_Config.Enabled and #bits > 0 then
									data.Status.Visible = true
									data.Status.Text = table.concat(bits, " · "); data.Status.TextTransparency = ESP_Config.StatusTrans or 0
									data.Status.AnchorPoint = Vector2.new(0.5, 0)
									local sy = y + h + (data.Distance.Visible and 16 or 2)
									data.Status.Position = UDim2.new(0, sp.X, 0, sy)
									data.Status.Size = UDim2.new(0, 220, 0, 14)
									data.Status.TextColor3 = Color3.fromRGB(255, 220, 120)
								else
									data.Status.Visible = false
								end
							end
							if ST.HighlightChamsEnabled then
								if not data.Highlight or data.Highlight.Parent ~= char then if data.Highlight then data.Highlight:Destroy() end; data.Highlight = Instance.new("Highlight", char); data.Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end
								local fade = ST._ChamsFade
								if fade == nil then fade = 1 end
								if fade < 1 then fade = math.min(1, fade + 0.035); ST._ChamsFade = fade end
								data.Highlight.Adornee = char; data.Highlight.Enabled = true; data.Highlight.FillColor = color; data.Highlight.OutlineColor = color
								data.Highlight.FillTransparency = 1 - (1 - math.clamp(ESP_Config.ChamsFillTrans, 0, 1)) * fade
								data.Highlight.OutlineTransparency = 1 - (1 - math.clamp(ESP_Config.ChamsOutlineTrans, 0, 1)) * fade
							elseif data.Highlight then data.Highlight.Enabled = false end
						end
					end
				end
			end
			if not visible and data then
				for _, obj in pairs(data) do
					if typeof(obj) == "Instance" then
						if obj:IsA("GuiObject") then obj.Visible = false
						elseif obj:IsA("Highlight") then obj.Enabled = false; pcall(function() obj:Destroy() end) end
					end
				end
				data.Highlight = nil
			end
		end
	end
end)

function restoreHitbox(char, head, hrp)
	local data = Hitbox_Cache[char]
	if not data then return end
	pcall(function()
		if head and head.Parent then
			head.Size = data.HeadSize
			head.Transparency = data.HeadTrans
			head.Material = data.HeadMat
			head.CanCollide = data.HeadCollide
		end
		if hrp and hrp.Parent then
			hrp.Size = data.HRPSize
			hrp.Transparency = data.HRPTrans
			hrp.CanCollide = data.HRPCollide
		end
	end)
	Hitbox_Cache[char] = nil
end

function isHitboxTargetChar(char)
	if not char then return false end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr then
		-- filter OFF → everyone; filter ON → only checked players
		if not ST.HitboxFilterEnabled then return true end
		return HitboxSelectedTargets[plr] == true
	end
	return Hitbox_Config.IncludeNPCs == true
end

function applyHitboxTo(char)
	if not char then return end
	local head = char:FindFirstChild("Head")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not head or not hrp then return end
	-- dead / disabled / not in target list → restore
	if not hum or hum.Health <= 0 or not Hitbox_Config.Enabled or not isHitboxTargetChar(char) then
		restoreHitbox(char, head, hrp)
		return
	end
	-- cache ORIGINAL sizes only once (never re-read after expand)
	if not Hitbox_Cache[char] then
		Hitbox_Cache[char] = {
			HeadSize = head.Size,
			HeadTrans = head.Transparency,
			HeadMat = head.Material,
			HeadCollide = head.CanCollide,
			HRPSize = hrp.Size,
			HRPTrans = hrp.Transparency,
			HRPCollide = hrp.CanCollide,
		}
	end
	local sz = math.clamp(Hitbox_Config.Size or 5, 1, 30)
	-- uniform cube, NOT multiplicative grow
	pcall(function()
		head.Size = Vector3.new(sz, sz, sz)
		hrp.Size = Vector3.new(sz, sz, sz)
		head.Transparency = Hitbox_Config.Transparency or 0.5
		local matName = Hitbox_Config.Material or "ForceField"
		local mat = Enum.Material[matName] or Enum.Material.ForceField
		head.Material = mat
		hrp.Transparency = 1
		head.CanCollide = false
		hrp.CanCollide = false
	end)
end

-- NEVER workspace:GetDescendants() — that freezes ~every 1–2s on big maps
function isLocalInvisGhost(model)
	if not model then return true end
	local clone = rawget(_G, "CLL_InvisClone")
	if clone and model == clone then return true end
	local okAttr, attr = pcall(function() return model:GetAttribute("CLL_LocalGhost") end)
	if okAttr and attr == true then return true end
	local n = tostring(model.Name or "")
	if n == "CLL_InvisGhost" or n == "CLL_LocalInvis" or n:find("CLL_Invis", 1, true) then
		return true
	end
	return false
end
_G.CLL_IsLocalInvisGhost = isLocalInvisGhost
function CLL_GhostExclusions()
	local out = {}
	if LI.clone then out[#out + 1] = LI.clone end
	local humans = workspace:FindFirstChild("Humans")
	if humans then
		for _, m in ipairs(humans:GetChildren()) do
			if isLocalInvisGhost(m) then out[#out + 1] = m end
		end
	end
	return out
end
function CLL_IsGhostPart(inst)
	if not inst then return false end
	local m = inst:FindFirstAncestorOfClass("Model")
	return isLocalInvisGhost(m)
end

function refreshNPCList()
	table.clear(NPC_List)
	local seen = {}
	local function consider(model)
		if not model or seen[model] then return end
		seen[model] = true
		if isLocalInvisGhost(model) then return end
		if Players:GetPlayerFromCharacter(model) then return end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return end
		local head = model:FindFirstChild("Head")
		local hrp = model:FindFirstChild("HumanoidRootPart")
		if head and hrp then
			NPC_List[#NPC_List + 1] = model
		end
	end
	local function walk(parent, depth)
		if not parent or depth > 4 then return end
		local ok, kids = pcall(function() return parent:GetChildren() end)
		if not ok or not kids then return end
		for _, ch in ipairs(kids) do
			if ch:IsA("Model") then
				consider(ch)
				-- nested models (folders of NPCs)
				if depth < 4 then walk(ch, depth + 1) end
			elseif (ch:IsA("Folder") or ch:IsA("Configuration") or ch.ClassName == "Folder") and depth < 4 then
				walk(ch, depth + 1)
			end
		end
	end
	-- preferred folders first (cheap)
	for _, name in ipairs({ "NPCs", "Npcs", "NPC", "Mobs", "Bots", "Humans", "AI", "Characters", "Enemies" }) do
		local f = workspace:FindFirstChild(name)
		if f then walk(f, 0) end
	end
	-- top-level workspace models only (no full tree dump)
	walk(workspace, 0)
	last_npc_scan = os.clock()
end

task.spawn(function()
	while not ST.isUnloaded do
		local needHB = Hitbox_Config.Enabled == true
		local needNPC = (Hitbox_Config.IncludeNPCs or ST.SUK_TargetNPCs or ST.SilentAimNPCs) and true or false
		if not needHB and not needNPC then
			task.wait(0.5)
		else
			if needHB then
				for _, pl in ipairs(Players:GetPlayers()) do
					if pl ~= LocalPlayer and pl.Character then
						pcall(applyHitboxTo, pl.Character)
					end
				end
				for char, _ in pairs(Hitbox_Cache) do
					if not char or not char.Parent then
						Hitbox_Cache[char] = nil
					end
				end
			end
			if needNPC then
				-- rescan every ~2.5s (was 1s + GetDescendants = microfreeze)
				if (os.clock() - (last_npc_scan or 0)) > 2.5 then
					pcall(refreshNPCList)
				end
				if needHB and Hitbox_Config.IncludeNPCs then
					for _, char in ipairs(NPC_List) do
						if char and char.Parent then
							pcall(applyHitboxTo, char)
						end
					end
				end
			end
			task.wait(needHB and 0.2 or 0.4)
		end
	end
end)

-- restore on death / leave
Players.PlayerRemoving:Connect(function(p)
	if p.Character then
		restoreHitbox(p.Character, p.Character:FindFirstChild("Head"), p.Character:FindFirstChild("HumanoidRootPart"))
	end
end)
function hookCharHitbox(p)
	p.CharacterAdded:Connect(function(char)
		-- previous body is gone; clear any stale cache keys
		task.defer(function()
			for c, _ in pairs(Hitbox_Cache) do
				if not c.Parent then Hitbox_Cache[c] = nil end
			end
		end)
		local hum = char:WaitForChild("Humanoid", 5)
		if hum then
			hum.Died:Connect(function()
				if char and char.Parent then
					restoreHitbox(char, char:FindFirstChild("Head"), char:FindFirstChild("HumanoidRootPart"))
				end
			end)
		end
	end)
	if p.Character then
		local charNow = p.Character
		local hum = charNow:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Died:Connect(function()
				if charNow and charNow.Parent then
					restoreHitbox(charNow, charNow:FindFirstChild("Head"), charNow:FindFirstChild("HumanoidRootPart"))
				end
			end)
		end
	end
end
for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then hookCharHitbox(p) end
end
Players.PlayerAdded:Connect(function(p)
	if p ~= LocalPlayer then hookCharHitbox(p) end
end)

local antiRestore, antiConn, antiQueue, antiPending = {}, nil, {}, false
local function antiProtected(o)
	while o do
		if o == LocalPlayer.Character or o == gui then return true end
		if typeof(o.Name) == "string" and o.Name:find("CLL_", 1, true) then return true end
		pcall(function()
			if o:IsA("Player") then return true end
		end)
		o = o.Parent
	end
	return false
end
local function antiClassify(o)
	if not o or not o.Parent or antiProtected(o) then return nil end
	if o:IsA("Decal") or o:IsA("Texture") or o:IsA("Explosion") then return "kill" end
	if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam")
		or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then return "disable" end
	if o:IsA("BasePart") then
		local n = string.lower(tostring(o.Name))
		if n:find("blood") or n:find("gib") or n:find("debris") or n:find("casing")
			or n:find("shell") or n:find("scorch") or n:find("chunk") then return "kill" end
		if o.Parent == workspace and not o.Anchored and o.Size.Magnitude < 8
			and not o:FindFirstChildWhichIsA("JointInstance") then return "kill" end
	end
	return nil
end
local function antiHandle(o)
	local act = antiClassify(o)
	if not act then return end
	pcall(function()
		if act == "disable" then
			if antiRestore[o] == nil then
				antiRestore[o] = { enabled = o.Enabled }
			end
			o.Enabled = false
		else
			o:Destroy()
		end
	end)
end
function F.stopAntiLag()
	if antiConn then antiConn:Disconnect(); antiConn = nil end
	for o, st in pairs(antiRestore) do
		if o.Parent then pcall(function() o.Enabled = st.enabled end) end
	end
	table.clear(antiRestore)
	table.clear(antiQueue)
end
function F.startAntiLag()
	if antiConn then return end
	table.clear(antiRestore)
	local hot = { "Cache", "Debris", "debris", "Effects", "FX", "VFX", "Explosions", "Rubble" }
	for _, n in ipairs(hot) do
		pcall(function()
			local f = workspace:FindFirstChild(n)
			if f then for _, o in ipairs(f:GetDescendants()) do antiHandle(o) end end
		end)
	end
	antiConn = workspace.DescendantAdded:Connect(function(o)
		if ST.isUnloaded or not ST.AntiLagEnabled then return end
		antiQueue[#antiQueue + 1] = o
		if not antiPending then
			antiPending = true
			task.defer(function()
				task.wait(0.08)
				for _, inst in ipairs(antiQueue) do pcall(antiHandle, inst) end
				table.clear(antiQueue)
				antiPending = false
			end)
		end
	end)
end

function CleanDebris()
	if not ST.AntiLagEnabled or ST.isUnloaded then return end
	pcall(function()
		local killName = function(n)
			n = string.lower(tostring(n or ""))
			return n:find("debris") or n:find("shard") or n:find("chunk") or n:find("rubble")
				or n:find("explosion") or n:find("fx") or n:find("vfx") or n:find("impact")
				or n:find("blood") or n:find("scorch") or n:find("smoke") or n:find("spark")
				or n:find("particle") or n:find("effect")
		end
		local function scrubInst(d)
			if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
				pcall(function() d.Enabled = false; d:Destroy() end)
			elseif d:IsA("Decal") or d:IsA("Texture") then
				if killName(d.Name) or killName(d.Parent and d.Parent.Name) then
					pcall(function() d:Destroy() end)
				end
			elseif d:IsA("Explosion") then
				pcall(function() d:Destroy() end)
			elseif d:IsA("BasePart") then
				local n = string.lower(d.Name)
				if killName(n) or (d.Parent == workspace and d.Anchored == false and d.Size.Magnitude < 10 and not d:FindFirstChildOfClass("Motor6D")) then
					-- free debris cubes
					local joint = d:FindFirstChildWhichIsA("JointInstance") or d:FindFirstChildOfClass("WeldConstraint")
					if not joint and d.Parent == workspace then
						pcall(function() d:Destroy() end)
					elseif killName(n) then
						pcall(function() d:Destroy() end)
					end
				end
			end
		end
		for _, folderName in ipairs({"Cache", "Debris", "debris", "Effects", "FX", "VFX", "Ignore", "Ignore_Debris", "ClientDebris", "Explosions", "Rubble", "IgnoreDebris"}) do
			local f = workspace:FindFirstChild(folderName)
			if f then
				if folderName == "Cache" then
					local id = f:FindFirstChild("Ignore_Debris")
					if id then
						for _, c in ipairs(id:GetChildren()) do pcall(function() c:Destroy() end) end
					end
				else
					for _, d in ipairs(f:GetDescendants()) do scrubInst(d) end
					for _, c in ipairs(f:GetChildren()) do pcall(function() c:Destroy() end) end
				end
			end
		end
		-- workspace loose debris
		for _, v in ipairs(workspace:GetChildren()) do
			scrubInst(v)
			if v:IsA("Model") and killName(v.Name) then
				pcall(function() v:Destroy() end)
			end
		end
	end)
end


local _CLL_MatBackup = {}
function F.applyAntiLagMaterials(on)
	-- disabled: plastic materials hurt visuals more than FPS helps
end


function releaseVRCamera()
	-- restore stock camera after PC-VR
	pcall(function()
		UIS.MouseIconEnabled = true
		UIS.MouseBehavior = Enum.MouseBehavior.Default
	end)
	pcall(function()
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
	end)
	local cam = workspace.CurrentCamera
	if not cam then return end
	pcall(function()
		-- leave Scriptable lock from free-look RMB
		if cam.CameraType == Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Custom
		else
			cam.CameraType = Enum.CameraType.Custom
		end
	end)
	local live = LocalPlayer.Character
	local liveHum = live and live:FindFirstChildOfClass("Humanoid")
	if liveHum and liveHum.Health > 0 then
		pcall(function()
			cam.CameraSubject = liveHum
			liveHum.CameraOffset = Vector3.zero
			-- nudge subject so CameraModule rebinds
			cam.CameraSubject = nil
			cam.CameraSubject = liveHum
		end)
	end
	pcall(function()
		if not ST.CameraFOVLocked then
			cam.FieldOfView = 70
		end
	end)
	pcall(function() VR_Cam_Rotation = CFrame.Angles(0, 0, 0) end)
	task.defer(function()
		pcall(function()
			local cam2 = workspace.CurrentCamera
			if cam2 then
				cam2.CameraType = Enum.CameraType.Custom
				local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 then
					cam2.CameraSubject = h
				end
			end
			UIS.MouseBehavior = Enum.MouseBehavior.Default
		end)
	end)
end


function vrDisableShoulders(char)
	vrShoulders = {}
	local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
	if not torso then return end
	-- Neck stays Enabled so head does not detach/fall
	for _, name in ipairs({"Right Shoulder", "Left Shoulder", "RightShoulder", "LeftShoulder"}) do
		local m = torso:FindFirstChild(name)
		if m and m:IsA("Motor6D") then
			vrShoulders[#vrShoulders + 1] = m
			m.Enabled = false
		end
	end
end

-- Native (non-VR) arm pose in WORLD space, from the shoulder Motor6D offsets.
-- VR_INIT on other clients converts VR_*_ARM_CFRAME to HRP-relative space and
-- sets the shoulder joint C1 from it; sending the native rest pose keeps remote
-- arms hanging naturally and following game animations instead of freezing in a
-- splayed / twisted position.
function CLL_NativeVRArmCF(partName)
	local ch = LocalPlayer.Character
	if not ch then return nil end
	local torso = ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso")
	local joint = torso and (
		torso:FindFirstChild(partName == "Right Arm" and "Right Shoulder" or "Left Shoulder")
		or torso:FindFirstChild(partName == "Right Arm" and "RightShoulder" or "LeftShoulder")
	)
	if joint and joint:IsA("Motor6D") then
		local ok, cf = pcall(function()
			return torso.CFrame * joint.C0 * joint.C1:Inverse()
		end)
		if ok and typeof(cf) == "CFrame" then return cf end
	end
	local hrp = ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end
	local side = (partName == "Right Arm") and 1 or -1
	return hrp.CFrame * CFrame.new(side * 1.0, -0.1, 0)
end
isCharRagdoll = function(char, hum)
	if not char then return true end
	hum = hum or char:FindFirstChildOfClass("Humanoid")
	if not hum then return true end
	if hum.Health <= 0 then return true end
	if hum.PlatformStand then return true end
	local function truthy(v)
		return v == true or v == 1 or v == "true" or v == "1"
	end
	-- attributes used by this game + common forks
	for _, key in ipairs({
		"Ragdoll", "Ragdolled", "IsRagdoll", "Downed", "Knocked", "KnockedOut",
		"Fallen", "IsDowned", "IsKnocked", "Ragdolling", "InRagdoll", "Down",
	}) do
		if truthy(char:GetAttribute(key)) then return true end
		if truthy(hum:GetAttribute(key)) then return true end
	end
	-- BoolValues some games use
	for _, key in ipairs({"Ragdoll", "Downed", "Knocked"}) do
		local v = char:FindFirstChild(key) or hum:FindFirstChild(key)
		if v and v:IsA("BoolValue") and v.Value then return true end
	end
	local ok, st = pcall(function() return hum:GetState() end)
	if ok and (st == Enum.HumanoidStateType.Dead or st == Enum.HumanoidStateType.Physics
		or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll) then
		return true
	end
	return false
end

vrReleaseForRagdoll = function(char)
	if not char then return end
	pcall(function()
		char:SetAttribute("DID_VR", false)
		char:SetAttribute("VR", false)
		char:SetAttribute("VR_RIGHT_ARM_CFRAME", nil)
		char:SetAttribute("VR_LEFT_ARM_CFRAME", nil)
		char:SetAttribute("VR_HEAD_CFRAME", nil)
		char:SetAttribute("VR_ROOTPART_CFRAME", nil)
		char:SetAttribute("VR_CAMERA_RECOIL", Vector3.zero)
		for _, n in ipairs({
			"Right Arm", "Left Arm", "Head", "Torso", "UpperTorso", "LowerTorso",
			"RightUpperArm", "LeftUpperArm", "RightLowerArm", "LeftLowerArm",
			"RightHand", "LeftHand",
		}) do
			local part = char:FindFirstChild(n)
			if part and part:IsA("BasePart") then
				if part:GetAttribute("CLL_VR_Anchored") or part.Anchored then
					part.Anchored = false
					part.Massless = false
					part:SetAttribute("CLL_VR_Anchored", nil)
				end
			end
		end
	end)
end

function vrRestoreShoulders()
	local char0 = LocalPlayer.Character
	local rag = isCharRagdoll(char0)
	if not rag then
		for _, m in ipairs(vrShoulders) do
			pcall(function() if m and m.Parent then m.Enabled = true end end)
		end
	end
	vrShoulders = {}
	local char = LocalPlayer.Character
	if not char then return end
	for _, n in ipairs({"Right Arm", "Left Arm", "Head", "RightLowerArm", "LeftLowerArm", "RightUpperArm", "LeftUpperArm"}) do
		local p = char:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			p.Anchored = false
			p.Massless = false
			p:SetAttribute("CLL_VR_Anchored", nil)
		end
	end
end

function vrInitCharacter(char, force)
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	if char:GetAttribute("Ragdoll") or char:GetAttribute("Downed") then return end
	-- spawn grace only for auto paths (manual VR toggle passes force=true)
	if not force then
		local spawnT = char:GetAttribute("CLL_SpawnT")
		if typeof(spawnT) == "number" and (tick() - spawnT) < 1.0 then
			return
		end
	end
	pcall(function()
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local base = (hrp and hrp.CFrame) or CFrame.new()
		-- NEVER write CFrame.new() (0,0,0) — server teleports you to origin
		-- Only the grab state attributes go to the server. Arm CFrames stay local.
		char:SetAttribute("DID_VR", true)
		char:SetAttribute("VR", true)
		-- do not set VR_ROOTPART_CFRAME on init (causes pull)
		char:SetAttribute("VR_RIGHT_ARM_RECOIL", CFrame.new(0, 0, 0)) -- relative identity ok
		char:SetAttribute("VR_LEFT_ARM_RECOIL", CFrame.new(0, 0, 0))
		char:SetAttribute("VR_RIGHT_ARM_OFFSET", CFrame.new(0, 0, 0))
		char:SetAttribute("VR_CAMERA_RECOIL", Vector3.zero)
	end)
	vrDisableShoulders(char)
	-- NEVER set Head CollisionGroup Default (caused resets/deaths)
	-- VR_INIT can yank character on some builds right after spawn — delay it
	task.defer(function()
		if not ST.VREnabled or ST.isUnloaded then return end
		local live = LocalPlayer.Character
		if live ~= char then return end
		local r = live:FindFirstChild("HumanoidRootPart")
		local stay = r and r.CFrame
		if FxRemote then
			pcall(function() FxRemote:FireServer("VR_INIT") end)
		end
		if r and stay then
			for _ = 1, 10 do
				pcall(function()
					r.CFrame = CFrame.new(stay.Position.X, stay.Position.Y, stay.Position.Z) * (r.CFrame - r.CFrame.Position)
					r.AssemblyLinearVelocity = Vector3.zero
					r.AssemblyAngularVelocity = Vector3.zero
				end)
				task.wait(0.03)
			end
		end
	end)
	vrDidInit = true
end

function vrForceUnanchor(char)
	if not char then return end
	pcall(function()
		-- arms/head only — never touch HRP/Torso velocity (stop + left-fling)
		for _, n in ipairs({
			"Right Arm", "Left Arm", "Head",
			"RightUpperArm", "LeftUpperArm", "RightLowerArm", "LeftLowerArm",
		}) do
			local part = char:FindFirstChild(n)
			if part and part:IsA("BasePart") then
				part.Anchored = false
			end
		end
	end)
end

function vrShutdown()
	local char = LocalPlayer.Character
	releaseVRCamera()
	vrRestoreShoulders()
	vrForceUnanchor(char)
	if char then
		pcall(function()
			char:SetAttribute("VR", false)
			char:SetAttribute("DID_VR", false)
			char:SetAttribute("VR_RIGHT_ARM_CFRAME", nil)
			char:SetAttribute("VR_LEFT_ARM_CFRAME", nil)
			char:SetAttribute("VR_HEAD_CFRAME", nil)
			char:SetAttribute("VR_ROOTPART_CFRAME", nil)
			local head = char:FindFirstChild("Head")
			if head then
				pcall(function() head.CollisionGroup = "Default" end)
				head.Anchored = false
			end
			-- force ALL arm/shoulder motors back (list may be empty after respawn)
			local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
			if torso then
				for _, m in ipairs(torso:GetChildren()) do
					if m:IsA("Motor6D") then
						local n = m.Name
						if n:find("Shoulder") or n:find("shoulder") or n == "Neck" then
							m.Enabled = true
						end
					end
				end
			end
			for _, n in ipairs({"Right Arm", "Left Arm", "RightUpperArm", "LeftUpperArm", "RightLowerArm", "LeftLowerArm"}) do
				local part = char:FindFirstChild(n)
				if part and part:IsA("BasePart") then
					part.Anchored = false
					part.CanCollide = false
				end
			end
		end)
	end
	vrDidInit = false
	vrShoulders = {}
end

-- VR look delta is read in CLL_VR via GetMouseDelta while RMB locks the cursor in place.
-- LockCenter is NOT used (that snaps the cursor to the screen center).
local vrRmbWas = false




-- Center toast: VR disabled on death
local invisWBNoticeShown = false
function F.showInvisWallbangNotice()
	-- Once per script load: _G persisted across re-injects and killed it forever.
	if invisWBNoticeShown then return end
	invisWBNoticeShown = true
	pcall(function()
		local parent = (gethui and gethui()) or game:GetService("CoreGui")
		local gui = Instance.new("ScreenGui")
		gui.Name = "CLL_InvisWallbangNotice"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 200
		gui.Parent = parent
		local label = Instance.new("TextLabel")
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.38)
		label.Size = UDim2.fromOffset(460, 44)
		label.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
		label.BackgroundTransparency = 0.25
		label.BorderSizePixel = 0
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 16
		label.TextColor3 = Color3.fromRGB(235, 240, 255)
		label.Text = "Wallbang does not work while Invis is active."
		label.TextTransparency = 1
		label.Parent = gui
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = label
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(90, 140, 255)
		st.Thickness = 1.2
		st.Transparency = 1
		st.Parent = label
		local tiIn = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local tiOut = TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
		TweenService:Create(label, tiIn, { TextTransparency = 0, BackgroundTransparency = 0.2 }):Play()
		TweenService:Create(st, tiIn, { Transparency = 0.35 }):Play()
		task.delay(2.6, function()
			local a = TweenService:Create(label, tiOut, { TextTransparency = 1, BackgroundTransparency = 1 })
			local b = TweenService:Create(st, tiOut, { Transparency = 1 })
			a:Play(); b:Play()
			pcall(function() a.Completed:Wait() end)
			pcall(function() gui:Destroy() end)
		end)
	end)
end

function F.showVRDeathNotice()
	pcall(function()
		local parent = (gethui and gethui()) or game:GetService("CoreGui")
		local gui = Instance.new("ScreenGui")
		gui.Name = "CLL_VRDeathNotice"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 200
		gui.Parent = parent
		local label = Instance.new("TextLabel")
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.38)
		label.Size = UDim2.fromOffset(420, 44)
		label.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
		label.BackgroundTransparency = 0.25
		label.BorderSizePixel = 0
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 16
		label.TextColor3 = Color3.fromRGB(235, 240, 255)
		label.Text = "VR disabled — you died. Toggle VR again when ready."
		label.TextTransparency = 1
		label.Parent = gui
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = label
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(90, 140, 255)
		s.Thickness = 1.2
		s.Transparency = 1
		s.Parent = label
		-- fade in
		local tiIn = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local tiOut = TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
		TweenService:Create(label, tiIn, { TextTransparency = 0, BackgroundTransparency = 0.2 }):Play()
		TweenService:Create(s, tiIn, { Transparency = 0.35 }):Play()
		task.delay(2.2, function()
			local a = TweenService:Create(label, tiOut, { TextTransparency = 1, BackgroundTransparency = 1 })
			local b = TweenService:Create(s, tiOut, { Transparency = 1 })
			a:Play(); b:Play()
			pcall(function()
				a.Completed:Wait()
			end)
			pcall(function() gui:Destroy() end)
		end)
	end)
end


-- Accessories: save original transparency and hide locally on demand
-- (transparency is re-applied every frame while RMB is held).
function F.vrHideHeadAccessories(char, hide)
	if not char then return end
	pcall(function()
		char:SetAttribute("CLL_AccHidden", hide and true or nil)
		for _, a in ipairs(char:GetChildren()) do
			if a:IsA("Accessory") or a:IsA("Hat") then
				for _, d in ipairs(a:GetDescendants()) do
					if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
						if hide then
							if d:GetAttribute("CLL_AccOldTr") == nil then
								d:SetAttribute("CLL_AccOldTr", d.Transparency)
							end
							d.LocalTransparencyModifier = 0.98
							d.Transparency = 0.98
						else
							local old = d:GetAttribute("CLL_AccOldTr")
							if typeof(old) == "number" then d.Transparency = old end
							d:SetAttribute("CLL_AccOldTr", nil)
							d.LocalTransparencyModifier = 0
						end
					elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Fire") or d:IsA("Smoke") then
						if hide then
							if d:GetAttribute("CLL_AccOldEn") == nil then
								d:SetAttribute("CLL_AccOldEn", d.Enabled)
							end
							d.Enabled = false
						else
							local old = d:GetAttribute("CLL_AccOldEn")
							if type(old) == "boolean" then d.Enabled = old end
							d:SetAttribute("CLL_AccOldEn", nil)
						end
					end
				end
			end
		end
	end)
end

-- Bulletproof local fade: enforce the value at the PART level so the game's
-- per-frame LocalTransparencyModifier writes cannot win. Per-instance only.
-- Hands/arms must never be locally faded in VR.
local VR_FADE_KEEP = {
	["Right Arm"] = true, ["Left Arm"] = true,
	["RightUpperArm"] = true, ["LeftUpperArm"] = true,
	["RightLowerArm"] = true, ["LeftLowerArm"] = true,
	["RightHand"] = true, ["LeftHand"] = true,
}
-- Order-independent fade enforcement: the game's TransparencyController writes
-- LocalTransparencyModifier at its own point in the frame. Watching the property
-- itself means our value wins no matter who wrote last. No metatable tricks, so
-- CFrame/movement and hand teleport stay untouched.
local fadeWatch = {}
local fadeLastWrite = {}
local function fadeWatchPart(p)
	if fadeWatch[p] or not p:IsA("BasePart") then return end
	local ok, conn = pcall(function()
		return p:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
			if ST.isUnloaded or not ST.VREnabled or ST.LocalInvisEnabled or not p.Parent then return end
			local want = VR_FADE_KEEP[p.Name] and 0 or 0.9
			if math.abs(p.LocalTransparencyModifier - want) > 0.02 then
				local lt = fadeLastWrite[p] or 0
				if os.clock() - lt < 0.05 then return end
				fadeLastWrite[p] = os.clock()
				task.defer(function()
					if p.Parent and math.abs(p.LocalTransparencyModifier - want) > 0.02 then
						p.LocalTransparencyModifier = want
					end
				end)
			end
		end)
	end)
	if ok and conn then fadeWatch[p] = conn end
end
local function fadeWatchCleanup()
	for p, conn in pairs(fadeWatch) do
		if not p.Parent then
			pcall(function() conn:Disconnect() end)
			fadeWatch[p] = nil
		end
	end
end
-- The game only recomputes LocalTransparencyModifier on camera changes. If it
-- never writes after spawn the body stays opaque, so generate that change
-- ourselves and keep a later writer as a second line of defence.
local lastFadePulse = 0
local function forceFadePulse()
	if ST.isUnloaded or not ST.VREnabled then return end
	local nowT = os.clock()
	if nowT - lastFadePulse < 0.03 then return end
	lastFadePulse = nowT
	local char = LocalPlayer.Character
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") and not VR_FADE_KEEP[p.Name] then
			pcall(function()
				p.LocalTransparencyModifier = 0.88
				p.LocalTransparencyModifier = 0.9
			end)
		end
	end
end
_G.CLL_ForceFadePulse = forceFadePulse

-- NoRecoil / FOV lock write CameraOffset and FieldOfView at different points
-- in the frame; every such write makes the camera re-evaluate local transparency.
-- Re-assert the fade on those changes instead of guessing render order.
local fadeCamConns = {}
local function hookFadeCamera()
	for _, c in ipairs(fadeCamConns) do pcall(function() c:Disconnect() end) end
	fadeCamConns = {}
	local cam = workspace.CurrentCamera
	if cam then
		table.insert(fadeCamConns, cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
			task.defer(forceFadePulse)
		end))
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		table.insert(fadeCamConns, hum:GetPropertyChangedSignal("CameraOffset"):Connect(function()
			task.defer(forceFadePulse)
		end))
	end
end

task.defer(hookFadeCamera)
-- Disabled: per-part metatable proxies on Roblox Instances broke engine CFrame
-- writes (VR movement + hand teleport stopped working). The per-frame fade below
-- is enough; it now also forces arms/hands back to 0.
function F.CLL_EnforceFade(char, on)
	return
end

--// ============== VR ENABLED FORCE (53-style: ONLY VREnabled) ==============
-- GetVRFocus / UserCFrameChanged fakes made CameraModule enter real-VR path and fight Scriptable cam.
do
	local VRS = game:GetService("VRService")
	pcall(function()
		-- NEVER call GetMouse() inside __index — that re-enters the hook → C stack overflow
		local cachedMouse = nil
		local function refreshMouse()
			pcall(function()
				cachedMouse = LocalPlayer:GetMouse()
				_G.CLL_Mouse = cachedMouse
			end)
		end
		refreshMouse()
		pcall(function()
			LocalPlayer.CharacterAdded:Connect(function()
				task.defer(refreshMouse)
			end)
		end)
		-- Index/namecall hooks are LAZY: installed only when a feature needs them.
		-- A pass-through hook still costs +1 C frame per call; gun clients nest deep → overflow
		-- even with every ST flag off. So do not hook until Silent/VR (index) or silent/nospread/fx (namecall).
		_G.CLL_CachedMouse = function() return cachedMouse end
		_G.CLL_VRS = VRS
		-- expose refresh after namecall block defines the real one; stub until then
		if type(_G.CLL_RefreshMetaHooks) ~= "function" then
			_G.CLL_RefreshMetaHooks = function() end
		end
	end)
	task.spawn(function()
		while not ST.isUnloaded do
			task.wait(0.5)
			pcall(function() if F.refreshVRSpoof then F.refreshVRSpoof() end end)
			if ST.VREnabled then
				pcall(function()
					local char = LocalPlayer.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if not char or not hum or hum.Health <= 0 then return end
					if char:GetAttribute("Ragdoll") or char:GetAttribute("Downed") then return end
					char:SetAttribute("DID_VR", true)
					char:SetAttribute("VR", true)
				end)
			end
		end
	end)
end


--// ============== VR SPOOF (VREnabled) ==============
-- Same approach as the versions that ran for hours: at most ONE __index layer,
-- installed once and never removed. Re-installing on every VR toggle stacked
-- layers, and each layer added a frame to every property access -> overflow.
-- Preferred first: per-property methods that need no hook at all.
do
	local VRS = game:GetService("VRService")
	local origMt, spoofMode = nil, nil
	local safeTried = false

	local function readsVR()
		local ok, v = pcall(function() return VRS.VREnabled end)
		return ok and v == true
	end

	local function tryProperty()
		if type(sethiddenproperty) == "function" then
			pcall(sethiddenproperty, VRS, "VREnabled", true)
			if readsVR() then return "sethiddenproperty" end
		end
		if type(setproperty) == "function" then
			pcall(setproperty, VRS, "VREnabled", true)
			if readsVR() then return "setproperty" end
		end
		-- Real: setscriptable opens the property for one normal assignment
		if type(setscriptable) == "function" then
			local prev = nil
			pcall(function() prev = setscriptable(VRS, "VREnabled", true) end)
			pcall(function() VRS.VREnabled = true end)
			if readsVR() then return "setscriptable" end
			if prev ~= nil then pcall(function() setscriptable(VRS, "VREnabled", prev) end) end
		end
		return nil
	end

	local function tryInstanceMeta()
		local okmt, mt = pcall(getrawmetatable, VRS)
		if not okmt or type(mt) ~= "table" or type(mt.__index) ~= "function" then return nil end
		local base = mt.__index
		local proxy = {}
		for k, v in pairs(mt) do proxy[k] = v end
		proxy.__index = function(self, key)
			if key == "VREnabled" then return true end
			return base(self, key)
		end
		local setters = {}
		-- Real documents setrawmetatable; debug.setmetatable is the usual Luau name
		if type(setrawmetatable) == "function" then table.insert(setters, setrawmetatable) end
		if type(debug) == "table" and type(debug.setmetatable) == "function" then table.insert(setters, debug.setmetatable) end
		if type(setmetatable) == "function" then table.insert(setters, setmetatable) end
		for _, setmt in ipairs(setters) do
			if pcall(setmt, VRS, proxy) then
				local ok2, v = pcall(function() return VRS.VREnabled end)
				local ok3, dev = pcall(function() return VRS.VRDeviceName end)
				if ok2 and v == true and ok3 and dev ~= nil then
					origMt = mt
					return "metatable"
				end
				pcall(setmt, VRS, mt)
			end
		end
		return nil
	end

	function F.installVRSpoof()
		-- if already spoofing and game still reads true, keep it
		if spoofMode and readsVR() then
			_G.CLL_VRSpoofMode = spoofMode
			return spoofMode
		end
		-- retry every enable (first boot may race services)
		safeTried = true
		local m = tryProperty()
		if not m then m = tryInstanceMeta() end
		if m then
			spoofMode = m
			_G.CLL_VRSpoofMode = m
			return m
		end
		_G.CLL_VRSpoofMode = nil
		return nil
	end

	function F.uninstallVRSpoof()
		if spoofMode == "sethiddenproperty" and type(sethiddenproperty) == "function" then
			pcall(sethiddenproperty, VRS, "VREnabled", false)
		elseif spoofMode == "setscriptable" and type(setscriptable) == "function" then
			pcall(function() setscriptable(VRS, "VREnabled", true) end)
			pcall(function() VRS.VREnabled = false end)
			pcall(function() setscriptable(VRS, "VREnabled", false) end)
		elseif spoofMode == "metatable" and origMt then
			if type(setrawmetatable) == "function" then
				pcall(setrawmetatable, VRS, origMt)
			elseif type(debug) == "table" and type(debug.setmetatable) == "function" then
				pcall(debug.setmetatable, VRS, origMt)
			end
		end
		origMt, spoofMode = nil, nil
	end

	function F.refreshVRSpoof()
		if ST.VREnabled then
			pcall(F.installVRSpoof)
		end
	end
end


function setVREnabled(on, fromUser)
	on = on and true or false
	if on and ST.VRHybridEnabled then
		if CLL_Notify then CLL_Notify("VR", "Disable VR Hybrid Mode first") end
		if VRToggleSetUI then pcall(VRToggleSetUI, false) end
		return false
	end
	if fromUser then
		VRWantEnabled = on
	end
	if ST.VREnabled == on then
		-- still refresh UI
		if VRToggleSetUI then pcall(VRToggleSetUI, on) end
		if on and LocalPlayer.Character and not vrDidInit then
			pcall(vrInitCharacter, LocalPlayer.Character, true)
		end
		return
	end
	ST.VREnabled = on; pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
	pcall(function()
		if on then
			local mode = F.installVRSpoof and F.installVRSpoof() or nil
			_G.CLL_VRSpoofMode = mode
			if CLL_Notify then
				CLL_Notify("VR", mode and ("spoof: " .. tostring(mode)) or "spoof FAILED — grab may be dead")
			end
		elseif F.refreshVRSpoof then
			F.refreshVRSpoof()
		end
	end)
	

	if VRToggleSetUI then pcall(VRToggleSetUI, on) end
	if on then
		_G.CLL_VR_SPAWN_GRACE = os.clock() + 2.0
		local char = LocalPlayer.Character
		if char then
			-- set DID_VR immediately so native/our grab path sees VR state
			pcall(function()
				char:SetAttribute("DID_VR", true)
				char:SetAttribute("VR", true)
			end)
			pcall(F.vrHideHeadAccessories, char, false)
			local r = char:FindFirstChild("HumanoidRootPart")
			local stay = r and r.CFrame
			task.defer(function()
				if not ST.VREnabled then return end
				local live = LocalPlayer.Character
				local rr = live and live:FindFirstChild("HumanoidRootPart")
				if rr and stay then
					pcall(function()
						rr.CFrame = stay
						rr.AssemblyLinearVelocity = Vector3.zero
						rr.AssemblyAngularVelocity = Vector3.zero
					end)
				end
				if live then
					pcall(vrInitCharacter, live, true)
					pcall(F.vrHideHeadAccessories, live, false)
				end
			end)
		end
	else
		-- CRITICAL: drop VR spoof first — if VRService.VREnabled stays true,
		-- CameraModule keeps the VR look path and cam freezes in one direction.
		pcall(function() if F.uninstallVRSpoof then F.uninstallVRSpoof() end end)
		pcall(F.vrHideHeadAccessories, LocalPlayer.Character, false)
		pcall(vrShutdown)
		vrDidInit = false
		pcall(releaseVRCamera)
		pcall(function()
			local char = LocalPlayer.Character
			if not char then return end
			char:SetAttribute("DID_VR", false)
			char:SetAttribute("VR", false)
			char:SetAttribute("VR_RIGHT_ARM_CFRAME", nil)
			char:SetAttribute("VR_LEFT_ARM_CFRAME", nil)
			char:SetAttribute("VR_HEAD_CFRAME", nil)
			char:SetAttribute("VR_ROOTPART_CFRAME", nil)
			for _, n in ipairs({"Right Arm", "Left Arm", "Head"}) do
				local part = char:FindFirstChild(n)
				if part and part:IsA("BasePart") then
					part.Anchored = false
					pcall(function() part:SetAttribute("CLL_VR_Anchored", nil) end)
				end
			end
		end)
		-- multi-frame camera unstick (Scriptable + subject + mouse)
		task.spawn(function()
			for i = 1, 8 do
				pcall(releaseVRCamera)
				pcall(function()
					UIS.MouseBehavior = Enum.MouseBehavior.Default
					UIS.MouseIconEnabled = true
					LocalPlayer.CameraMode = Enum.CameraMode.Classic
					local cam = workspace.CurrentCamera
					local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
					if cam then
						cam.CameraType = Enum.CameraType.Custom
						if hum and hum.Health > 0 then
							cam.CameraSubject = hum
							hum.CameraOffset = Vector3.zero
						end
					end
					VR_Cam_Rotation = CFrame.Angles(0, 0, 0)
				end)
				task.wait(0.03)
			end
		end)
	end
end



local VRHybridToggleSetUI = nil
local vrHybridConn = nil
function setVRHybridEnabled(on, fromUser)
	on = on and true or false
	if on and ST.VREnabled then
		if CLL_Notify then CLL_Notify("VR Hybrid", "Disable VR Mode first") end
		if VRHybridToggleSetUI then pcall(VRHybridToggleSetUI, false) end
		return false
	end
	if ST.VRHybridEnabled == on then
		if VRHybridToggleSetUI then pcall(VRHybridToggleSetUI, on) end
		return true
	end
	ST.VRHybridEnabled = on
	pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
	if on then
		-- Send the game's own VR_INIT + coherent VR_UPDATE CFrames from the
		-- real parts, while leaving VRService.VREnabled spoof OFF so the client
		-- VR controller never hijacks camera / movement into Scriptable mode.
		pcall(vrInitCharacter, LocalPlayer.Character, true)
		pcall(function() FxRemote:FireServer("VR_INIT") end)
		if vrHybridConn then pcall(function() vrHybridConn:Disconnect() end) end
		local last = 0
		vrHybridConn = RunService.Heartbeat:Connect(function()
			if not ST.VRHybridEnabled or ST.isUnloaded then return end
			local now = os.clock()
			if now - last < 0.033 then return end
			last = now
			local char = LocalPlayer.Character
			if not char then return end
			local ra = char:FindFirstChild("Right Arm")
			local la = char:FindFirstChild("Left Arm")
			local hd = char:FindFirstChild("Head")
			local hr = char:FindFirstChild("HumanoidRootPart")
			if not (ra and la and hd and hr) then return end
			pcall(function()
				FxRemote:FireServer("VR_UPDATE", {
					VR_RIGHT_ARM_CFRAME = CLL_NativeVRArmCF("Right Arm") or (hr.CFrame * CFrame.new(1.05, 0.4, 0)),
					VR_LEFT_ARM_CFRAME = CLL_NativeVRArmCF("Left Arm") or (hr.CFrame * CFrame.new(-1.05, 0.4, 0)),
					VR_HEAD_CFRAME = hd.CFrame,
					VR_ROOTPART_CFRAME = hr.CFrame,
				})
			end)
		end)
	else
		if vrHybridConn then pcall(function() vrHybridConn:Disconnect() end); vrHybridConn = nil end
		pcall(vrRestoreShoulders)
		pcall(function()
			local char = LocalPlayer.Character
			if char then
				char:SetAttribute("VR", false)
				char:SetAttribute("DID_VR", false)
				char:SetAttribute("VR_RIGHT_ARM_CFRAME", nil)
				char:SetAttribute("VR_LEFT_ARM_CFRAME", nil)
				char:SetAttribute("VR_HEAD_CFRAME", nil)
				char:SetAttribute("VR_ROOTPART_CFRAME", nil)
			end
		end)
	end
	if VRHybridToggleSetUI then pcall(VRHybridToggleSetUI, on) end
	return true
end

-- Remote VR grab: hands fly to the cursor target, grab it, then return.
-- Character itself never teleports; arms are local-only.
function F.RemoteVRGrab(side)
	-- Any distance: cursor model first, then nearest player to the 3D cursor point,
	-- then nearest player along the camera look. No viewport / range gate.
	if not SwingRemote or not SwingRemote.Parent then
		pcall(function()
			local r = ReplicatedStorage:FindFirstChild("Remotes")
			SwingRemote = r and (r:FindFirstChild("Swing") or r:FindFirstChild("swing"))
		end)
	end
	if not SwingRemote then return end
	local cam = workspace.CurrentCamera
	local mouse = LocalPlayer:GetMouse()
	local target, best = nil, math.huge
	local function valid(m)
		if not m or m == LocalPlayer.Character then return false end
		local h = m:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 then return false end
		local p = Players:GetPlayerFromCharacter(m)
		if p and (p == LocalPlayer or (IsProtected and IsProtected(p))) then return false end
		return true
	end
	pcall(function()
		local t = mouse and mouse.Target
		if t then
			local m = t:FindFirstAncestorOfClass("Model")
			if valid(m) then target = m end
		end
	end)
	if not target then
		local hit = mouse and mouse.Hit and mouse.Hit.Position
		if hit then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character and not (IsProtected and IsProtected(plr)) then
					local m = plr.Character
					local h = m:FindFirstChildOfClass("Humanoid")
					local hrp = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
					if h and hrp and h.Health > 0 then
						local d = (hrp.Position - hit).Magnitude
						if d < best then best, target = d, m end
					end
				end
			end
		end
	end
	if not target and cam then
		local origin, look = cam.CFrame.Position, cam.CFrame.LookVector
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character and not (IsProtected and IsProtected(plr)) then
				local m = plr.Character
				local h = m:FindFirstChildOfClass("Humanoid")
				local hrp = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
				if h and hrp and h.Health > 0 then
					local rel = hrp.Position - origin
					local dist = rel.Magnitude
					if dist > 0.01 then
						local score = dist * (2 - rel.Unit:Dot(look))
						if score < best then best, target = score, m end
					end
				end
			end
		end
	end
	if not target then
		if type(CLL_Notify) == "function" then pcall(CLL_Notify, "GRAB", "no target") end
		return
	end
	local hrp = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Head")
	if not hrp then return end
	local aim = hrp.Position
	local roll = CFrame.Angles(math.rad(90), 0, 0)
	local right = CFrame.lookAt(aim + Vector3.new(0.45, 0.2, 0), aim) * roll
	local left  = CFrame.lookAt(aim + Vector3.new(-0.45, 0.2, 0), aim) * roll
	_G.CLL_VR_FORCE_HANDS = { right = right, left = left, expires = os.clock() + 0.3 }
	pcall(function()
		local c = LocalPlayer.Character
		for _, pair in ipairs({ { "Right Arm", right }, { "Left Arm", left } }) do
			local limb = c and c:FindFirstChild(pair[1])
			if limb and limb:IsA("BasePart") then
				limb.CanCollide = false
				limb.Anchored = true
				limb.CFrame = pair[2]
			end
		end
	end)


	local arm = (side == "LEFT_ARM") and "LEFT_ARM" or "RIGHT_ARM"
	local other = (arm == "RIGHT_ARM") and "LEFT_ARM" or "RIGHT_ARM"
	for i = 1, 3 do
		pcall(function() SwingRemote:FireServer("Grabmove", arm, target) end)
		pcall(function() SwingRemote:FireServer("Grabmove", other, target) end)
		if i < 3 then task.wait(0.02) end
	end
	if type(CLL_Notify) == "function" then pcall(CLL_Notify, "GRAB", target.Name) end
end


-- old VR grab (12.36): Q/G picks the closest living player within 28 studs into hands
UIS.InputBegan:Connect(function(input, _)
	if ST.isUnloaded or ST.isBinding then return end
	if UIS:GetFocusedTextBox() then return end
	local code = input.KeyCode
	local isQ = (code == Enum.KeyCode.Q or code == Enum.KeyCode.ButtonB)
	local isG = (code == Enum.KeyCode.G or code == Enum.KeyCode.ButtonY)
	local function grabPressed(bind)
		if typeof(bind) ~= "EnumItem" or bind == Enum.KeyCode.Unknown then return false end
		if bind.EnumType == Enum.KeyCode then return code == bind end
		if bind.EnumType == Enum.UserInputType then return input.UserInputType == bind end
		return false
	end
	local grabR, grabL = grabPressed(Keys.VRGrabRight), grabPressed(Keys.VRGrabLeft)
	if grabR or grabL then
		-- VR grab is VR-only: outside VR it leaves the camera in a broken state
		if not ST.VREnabled then return end
		pcall(function() if F.installVRSpoof then F.installVRSpoof() end end)
		pcall(function()
			local c = LocalPlayer.Character
			if c then c:SetAttribute("DID_VR", true); c:SetAttribute("VR", true) end
		end)
		pcall(F.RemoteVRGrab, grabR and "RIGHT_ARM" or "LEFT_ARM")
		return
	end
	if not isQ and not isG then return end
	if not ST.VREnabled then return end
	if ST.VRCarryTest == false then return end
	if os.clock() - (_G.CLL_GrabMirrorAt or 0) < 0.1 then return end
	local char = LocalPlayer.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then return end
	if char:GetAttribute("Downed") or char:GetAttribute("Ragdoll") then return end
	_G.CLL_GrabMirrorAt = os.clock()
	pcall(function()
		char:SetAttribute("GloryKillCooldown", nil)
		char:SetAttribute("Stunned", nil)
		char:SetAttribute("Dropkick", nil)
		hum:SetAttribute("Stunned", nil)
	end)
	pcall(function() if F.installVRSpoof then F.installVRSpoof() end end)
	pcall(function()
		char:SetAttribute("DID_VR", true)
		char:SetAttribute("VR", true)
	end)
	-- Normal VR grab (Q/G): nearby victim only, no hand teleport.
	local victim, bestD = nil, 28
	local origin = root.Position
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and not IsProtected(plr) then
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("Head")
			local oh = plr.Character:FindFirstChildOfClass("Humanoid")
			if hrp and oh and oh.Health > 0 then
				local d = (hrp.Position - origin).Magnitude
				if d <= bestD then bestD, victim = d, plr.Character end
			end
		end
	end
	if not victim then return end
	if not SwingRemote or not SwingRemote.Parent then return end
	pcall(function() SwingRemote:FireServer("Grabmove", "RIGHT_ARM", victim) end)
	pcall(function() SwingRemote:FireServer("Grabmove", "LEFT_ARM", victim) end)
end)

local VRSwingSide = 1
local VRSwingActive = false
local VRSwingPhase = 0
local VRSwingHitSent = false
UIS.InputBegan:Connect(function(input, gp)
	if ST.isUnloaded or not ST.VREnabled then return end
	-- punches ONLY on the bound control — never on RMB unless user bound RMB
	local bind = Keys.VRSwing or Enum.UserInputType.MouseButton1
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		if bind ~= Enum.UserInputType.MouseButton2 then
			return
		end
	end
	local hit = false
	if typeof(bind) == "EnumItem" then
		if bind.EnumType == Enum.UserInputType and input.UserInputType == bind then
			hit = true
		elseif bind.EnumType == Enum.KeyCode and input.KeyCode == bind then
			hit = true
		end
	end
	if not hit then return end
	if VRSwingActive then return end
	VRSwingSide = (VRSwingSide or 1) * -1
	VRSwingActive = true
	VRSwingPhase = 0
end)

RunService:BindToRenderStep("CLL_VR", Enum.RenderPriority.Last.Value, function(dt)
	if ST.isUnloaded then return end

	-- Old behavior: VR off → do nothing. Forcing Motor6D.Enabled every frame
	-- stopped torso/arms/head from ragdolling after inject.
	if not ST.VREnabled then
		if vrDidInit then
			vrDidInit = false
			pcall(vrShutdown)
			pcall(releaseVRCamera)
		end
		return
	end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera

	local dead = (not char) or (not hum) or (not hrp) or isCharRagdoll(char, hum)
	if dead then
		vrDidInit = false
		vrShoulders = {}
		pcall(vrReleaseForRagdoll, char)
		pcall(releaseVRCamera)
		if hum and hum.Health <= 0 then
			-- death: full teardown (spoof + cam) so respawn is not stuck in VR camera path
			local wasOn = ST.VREnabled or VRWantEnabled
			VRWantEnabled = false
			ST.VREnabled = false
			if VRToggleSetUI then pcall(VRToggleSetUI, false) end
			pcall(function() if F.uninstallVRSpoof then F.uninstallVRSpoof() end end)
			pcall(vrShutdown)
			pcall(releaseVRCamera)
			pcall(function()
				UIS.MouseBehavior = Enum.MouseBehavior.Default
				UIS.MouseIconEnabled = true
				LocalPlayer.CameraMode = Enum.CameraMode.Classic
				VR_Cam_Rotation = CFrame.Angles(0, 0, 0)
			end)
			pcall(function()
				game:GetService("ContextActionService"):UnbindAction("CLL_VRCarry")
			end)
			if wasOn then
				pcall(F.showVRDeathNotice)
			end
		end
		return
	end

	local spawnT = char:GetAttribute("CLL_SpawnT")
	if typeof(spawnT) == "number" and (tick() - spawnT) < 2.0 then
		return
	end

	if not vrDidInit or not char:GetAttribute("DID_VR") then
		vrInitCharacter(char)
	end
	local looking = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	local seated = F.CLL_IsSeated and F.CLL_IsSeated() or false
	local camLook = looking and not seated
	-- LockCurrentPosition keeps the cursor where it is and makes GetMouseDelta non-zero.
	-- LockCenter is what yanked the cursor to the middle — do not use it.
	pcall(function()
		UIS.MouseIconEnabled = not camLook
		UIS.MouseBehavior = camLook and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
	end)
	if camLook and not vrRmbWas and cam then
		local cf = cam.CFrame
		VR_Cam_Rotation = cf - cf.Position
	end
	vrRmbWas = camLook
	if camLook then
		local d = UIS:GetMouseDelta()
		if typeof(d) == "Vector2" and (d.X ~= 0 or d.Y ~= 0) then
			VR_Cam_Rotation = CFrame.Angles(0, math.rad(-d.X * 0.35), 0)
				* VR_Cam_Rotation
				* CFrame.Angles(math.rad(-d.Y * 0.35), 0, 0)
		end
	end
	pcall(function()
		hum.CameraOffset = Vector3.zero
		char:SetAttribute("VR_CAMERA_RECOIL", Vector3.zero)
	end)

	local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or hrp
	-- attach head/arms to the ROOT, not the part the game's VR handler moves
	local torsoCF = hrp.CFrame
	local headPart = char:FindFirstChild("Head")
	local headPos = (headPart and headPart.Position) or (hrp.Position + Vector3.new(0, 1.5, 0))

	-- AIM POINT = center of screen (all axes), same for head + both hands
	local aimPos
	if cam then
		local vp = cam.ViewportSize
		local ray = cam:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.5)
		aimPos = ray.Origin + ray.Direction * 120
		-- short raycast for depth when possible
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { char }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 200, rp)
		if hit then aimPos = hit.Position end
	else
		aimPos = headPos + torsoCF.LookVector * 50
	end

	-- Head stays ON the body; RMB only changes its orientation.
	local headCF = hrp.CFrame * CFrame.new(0, 1.5, 0)
	if camLook then
		local rot = VR_Cam_Rotation
		if typeof(rot) ~= "CFrame" then rot = CFrame.new() end
		headCF = CFrame.new(headCF.Position) * (rot - rot.Position)
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = headCF
			aimPos = headCF.Position + headCF.LookVector * 120
		end
	else
		if cam and cam.CameraType == Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Custom
			if hum then cam.CameraSubject = hum end
		end
	end
	-- Head follows the camera position locally (on top of the body).
	if headPart and headPart:IsA("BasePart") then
		if headPart.Anchored then headPart.Anchored = false end
		-- head CFrame is driven by the game's VR handler from attributes; writing
		-- it locally too made the head fight the handler and shake.
	end

	local reach = math.clamp(ST.VRHandExtend or 0, 0, 10)
	local handH = ST.VRHandHeight or 0.2
	local handW = math.clamp(ST.VRHandWidth or 1.05, 0.3, 2.5)

	-- BOTH arms always track screen-center aim (with or without tool)
	-- R6: long axis Y → -90 X so fist faces aim
	local function fistFrom(shoulderPos, target, extra)
		if typeof(shoulderPos) ~= "Vector3" then return CFrame.new() end
		if typeof(target) ~= "Vector3" then target = shoulderPos + (torsoCF.LookVector * 3) end
		local dir = target - shoulderPos
		if dir.Magnitude < 0.05 then
			if typeof(aimPos) == "Vector3" then dir = aimPos - shoulderPos else dir = torsoCF.LookVector end
		end
		if dir.Magnitude < 0.05 then dir = torsoCF.LookVector else dir = dir.Unit end
		-- R6 arm primary axis +Y: -90 X aims fist along look, no wrist-flip
		local cf = CFrame.lookAt(shoulderPos, shoulderPos + dir)
			* CFrame.Angles(math.rad(90), 0, 0)
		if extra then cf = cf * extra end
		return cf
	end
	local shoulderR = (torsoCF * CFrame.new(handW, 0.5 + handH, -0.15 - reach * 0.15)).Position
	local shoulderL = (torsoCF * CFrame.new(-handW, 0.5 + handH, -0.15 - reach * 0.15)).Position
	local rightHand = fistFrom(shoulderR, aimPos, nil)
	local leftHand = fistFrom(shoulderL, aimPos, nil)

	-- weapon: only extra roll on RIGHT arm (still aims center)
	if char:FindFirstChildOfClass("Tool") then
		rightHand = fistFrom(shoulderR, aimPos, CFrame.Angles(0, 0, math.rad(90)))
	end

	-- alias for punch anim
	local hitPos = aimPos

	-- VR target: hands on head + keep body near (teleport only if far so you can still move)
	local vrTargets = (ST.VRTargetEnabled and GetVRTargets and GetVRTargets()) or {}
	local spawnGrace = (type(_G.CLL_VR_SPAWN_GRACE) == "number" and os.clock() < _G.CLL_VR_SPAWN_GRACE)
	if ST.VRTargetEnabled and not spawnGrace and #vrTargets > 0 and vrTargets[1].head then
		local th = vrTargets[1].head
		local above = th.Position + Vector3.new(0, 2.6, 0)
		local dist = (hrp.Position - above).Magnitude
		if dist > 6 then
			pcall(function()
				hrp.CFrame = CFrame.new(above, th.Position)
			end)
		elseif dist > 2.5 then
			pcall(function()
				hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(above, th.Position), 0.35)
			end)
		end
		-- do NOT zero velocity every frame → was turtle walk
		rightHand = fistFrom(th.Position + Vector3.new(0.35, 0.05, 0), th.Position, nil)
		leftHand = fistFrom(th.Position + Vector3.new(-0.35, 0.05, 0), th.Position, nil)
		headCF = CFrame.new(hrp.Position + Vector3.new(0, 1.5, 0), th.Position)
	end

	if ST.VRShakeEnabled then
		vrHandShakeSeed = (vrHandShakeSeed or 0) + dt * 40
		local s = (ST.VRShakeIntensity or 0.5) * 0.5
		rightHand = rightHand * CFrame.new(math.sin(vrHandShakeSeed) * s, math.cos(vrHandShakeSeed * 1.3) * s, 0)
		leftHand = leftHand * CFrame.new(math.sin(vrHandShakeSeed + 2) * s, math.cos(vrHandShakeSeed + 2) * s, 0)
	end

	-- fist punch animation toward cursor
	if VRSwingActive then
		local spd = ST.VRSwingSpeed or 14
		local amp = ST.VRSwingAmp or 1.8
		VRSwingPhase = VRSwingPhase + dt * spd
		local swing = math.sin(math.clamp(VRSwingPhase / math.pi, 0, 1) * math.pi)
		local sideSign = VRSwingSide > 0 and 1 or -1
		local sh = sideSign > 0 and shoulderR or shoulderL
		local toHit = hitPos - sh
		if toHit.Magnitude < 0.05 then toHit = headCF.LookVector else toHit = toHit.Unit end
		local mid = sh - toHit * (0.55 * (1 - swing)) + toHit * ((0.9 + reach * 0.35 + amp) * swing)
		local fist = CFrame.lookAt(mid, mid + toHit) * CFrame.Angles(math.rad(90), 0, 0)
		if sideSign > 0 then rightHand = fist else leftHand = fist end
		if VRSwingPhase >= math.pi * 0.42 and VRSwingPhase < math.pi * 0.55 and not VRSwingHitSent then
			VRSwingHitSent = true
			pcall(function()
				if not SwingRemote then return end
				local victim, hitPart
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { LocalPlayer.Character }
				local res = workspace:Raycast(mid, toHit * 8, params)
				if res and res.Instance then
					local m = res.Instance:FindFirstAncestorOfClass("Model")
					if m and m:FindFirstChildOfClass("Humanoid") and m ~= LocalPlayer.Character then
						victim = m
						hitPart = res.Instance
					end
				end
				if victim then
					local part = hitPart or victim:FindFirstChild("Head") or victim:FindFirstChild("Torso") or victim:FindFirstChild("HumanoidRootPart")
					local fistTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
					pcall(function()
						if SwingRemote then
							F.CLL_FireServer(SwingRemote, fistTool, "Hit", part, 1)
							F.CLL_FireServer(SwingRemote, "Hit", part, 1)
						end
					end)
					if part then HelperFire("Fx", "Hitmarker", part) end
					markKillCandidate(victim)
					lastMeleeAt = os.clock()
				end
			end)
		end
		if VRSwingPhase >= math.pi then
			VRSwingActive = false
			VRSwingPhase = 0
			VRSwingHitSent = false
			-- punch does not grab. Q is the only grab.
		end
	end

	local function driveLimb(name, worldCF)
		local limb = char:FindFirstChild(name)
		if not limb or not limb:IsA("BasePart") then return end
		limb.CanCollide = false
		limb.Anchored = true
		limb:SetAttribute("CLL_VR_Anchored", true)
		limb.CFrame = worldCF
	end
	-- Local attach: anchor arms and write CFrame so they stay on the body.
	-- remote grab override: hands snap to the target, then return
	pcall(function()
		local fh = _G.CLL_VR_FORCE_HANDS
		if fh and os.clock() < (fh.expires or 0) then
			if fh.right then rightHand = fh.right end
			if fh.left then leftHand = fh.left end
		end
	end)
	driveLimb("Right Arm", rightHand)
	driveLimb("Left Arm", leftHand)
	if headPart and headPart:IsA("BasePart") and headPart.Anchored then
		headPart.Anchored = false
	end

	-- Replicate only neutral resting arms: no forward extend, shake, swing or
	-- force-hand poses reach other players, while VR state stays valid on server.
	pcall(function()
		char:SetAttribute("VR_CAMERA_RECOIL", Vector3.zero)
	end)
	local sendR = CLL_NativeVRArmCF("Right Arm") or (hrp.CFrame * CFrame.new(1.05, 0.4, 0))
	local sendL = CLL_NativeVRArmCF("Left Arm") or (hrp.CFrame * CFrame.new(-1.05, 0.4, 0))
	if tick() - (_G.CLL_VRHeadLast or 0) >= 0.05 and FxRemote then
		_G.CLL_VRHeadLast = tick()
		pcall(function()
			FxRemote:FireServer("VR_UPDATE", {
				VR_HEAD_CFRAME = headCF,
				VR_ROOTPART_CFRAME = hrp.CFrame,
				VR_RIGHT_ARM_CFRAME = sendR,
				VR_LEFT_ARM_CFRAME = sendL,
			})
		end)
	end
	if headPart and headPart:IsA("BasePart") then
		headPart.Anchored = false
	end
	if hum then
		pcall(function() hum.CameraOffset = Vector3.zero end)
		-- counter server VR slow: keep at least normal walk
		pcall(function()
			local floor = (ST.WalkSpeedEnabled and ST.WalkSpeedValue) or 16
			hum.WalkSpeed = math.max(hum.WalkSpeed, floor)
		end)
	end

	-- RMB fade also applied here; dedicated CLL_VRFade step is the one that wins.
	if looking and not ST.LocalInvisEnabled then
		pcall(vrApplyFade, char, true)
		pcall(F.vrHideHeadAccessories, char, true)
	end
end)

-- VR RMB body fade.
-- PlayerModule TransparencyController writes LocalTransparencyModifier every frame.
-- BindToRenderStep(Last) runs BEFORE RenderStepped:Connect, so a single early
-- RenderStepped loses if the game reconnects on CharacterAdded after us.
-- Fix: PreRender (if present) + Bind Last+1000 + rebind after every spawn.
local vrFadeOn = false
local vrFadeConn = nil
local function vrApplyFade(char, on)
	if not char then return end
	local mod = on and 0.9 or 0
	for _, p in ipairs(char:GetDescendants()) do
		-- Decal/Texture have no LocalTransparencyModifier on some clients;
		-- an unguarded write threw and aborted the whole fade.
		pcall(function()
			if p:IsA("BasePart") then
				fadeWatchPart(p)
				p.LocalTransparencyModifier = VR_FADE_KEEP[p.Name] and 0 or mod
			elseif p:IsA("Decal") or p:IsA("Texture") then
				p.Transparency = mod
			end
		end)
	end
	-- named limbs first (some games only touch these)
	for _, n in ipairs({
		"Head", "Torso", "UpperTorso", "LowerTorso",
		"Left Arm", "Right Arm", "Left Leg", "Right Leg",
		"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
		"LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg",
		"LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot",
		"HumanoidRootPart",
	}) do
		local p = char:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			fadeWatchPart(p)
			p.LocalTransparencyModifier = VR_FADE_KEEP[p.Name] and 0 or mod
		end
	end
end
local function vrFadeStep()
	if ST.isUnloaded then return end
	fadeWatchCleanup()
	local char = LocalPlayer.Character
	-- Always while VR is on: if it only ran on RMB it could be missed.
	local hold = ST.VREnabled and char
	if hold then
		if not ST.LocalInvisEnabled then
			vrApplyFade(char, true)
			pcall(F.CLL_EnforceFade, char, true)
		end
		pcall(F.vrHideHeadAccessories, char, true)
		vrFadeOn = true
	elseif vrFadeOn then
		vrApplyFade(char, false)
		pcall(F.CLL_EnforceFade, char, false)
		pcall(F.vrHideHeadAccessories, char, false)
		vrFadeOn = false
	end
end
local function vrInstallFade()
	pcall(function()
		RunService:UnbindFromRenderStep("CLL_VRFade")
		RunService:UnbindFromRenderStep("CLL_VRFadeLate")
	end)
	if vrFadeConn then
		pcall(function() vrFadeConn:Disconnect() end)
		vrFadeConn = nil
	end
	-- highest bind priority among our steps
	pcall(function()
		RunService:BindToRenderStep(
			"CLL_VRFade",
			(Enum.RenderPriority.Last.Value or 2000) + 1000,
			vrFadeStep
		)
	end)
	-- PreRender is the last pre-frame signal on modern clients
	local ev = RunService:FindFirstChild("PreRender") and RunService.PreRender or RunService.RenderStepped
	vrFadeConn = ev:Connect(vrFadeStep)
	pcall(function()
		RunService:BindToRenderStep("CLL_VRFadeLate", (Enum.RenderPriority.Last.Value or 2000) + 2000, vrFadeStep)
	end)
	task.defer(forceFadePulse)
end
vrInstallFade()
-- fallback: some clients reset modifiers after PreRender
task.spawn(function()
	local pulseT = 0
	while not ST.isUnloaded do
		task.wait(0.02)
		if ST.VREnabled then
			pcall(vrFadeStep)
			pulseT += 1
			if pulseT >= 25 then pulseT = 0; pcall(forceFadePulse) end
		end
	end
end)
UIS.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then task.defer(forceFadePulse) end
end)
LocalPlayer.CharacterAdded:Connect(function()
	-- game PlayerModule re-hooks transparency after spawn — rebind after it
	task.defer(hookFadeCamera)
	task.defer(vrInstallFade)
	task.delay(0.5, vrInstallFade)
end)

LocalPlayer.CharacterAdded:Connect(function(c)
	vrDidInit = false
	VR_Cam_Rotation = CFrame.Angles(0, 0, 0)
	pcall(function()
		if c then
			c:SetAttribute("CLL_SpawnT", tick())
			c:SetAttribute("DID_VR", false)
			c:SetAttribute("VR", false)
			c:SetAttribute("VR_RIGHT_ARM_CFRAME", nil)
			c:SetAttribute("VR_LEFT_ARM_CFRAME", nil)
			c:SetAttribute("VR_HEAD_CFRAME", nil)
			c:SetAttribute("VR_ROOTPART_CFRAME", nil)
		end
	end)
	-- Always leave VR camera path on a fresh character (spoof may linger after death)
	if not ST.VREnabled then
		pcall(function() if F.uninstallVRSpoof then F.uninstallVRSpoof() end end)
	end
	pcall(function()
		vrRestoreShoulders()
		if c then
			for _, n in ipairs({"Right Arm", "Left Arm", "Head"}) do
				local part = c:FindFirstChild(n)
				if part and part:IsA("BasePart") then
					part.Anchored = false
				end
			end
		end
	end)
	-- multi-frame camera unstick after respawn
	task.spawn(function()
		for i = 1, 10 do
			if ST.isUnloaded then return end
			-- if user already turned VR back on, stop fighting the cam
			if ST.VREnabled then return end
			pcall(releaseVRCamera)
			pcall(function()
				UIS.MouseBehavior = Enum.MouseBehavior.Default
				UIS.MouseIconEnabled = true
				LocalPlayer.CameraMode = Enum.CameraMode.Classic
				local cam = workspace.CurrentCamera
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				if cam then
					cam.CameraType = Enum.CameraType.Custom
					if hum and hum.Health > 0 then
						cam.CameraSubject = hum
						hum.CameraOffset = Vector3.zero
					end
				end
			end)
			task.wait(0.05)
		end
	end)
	-- no auto re-enable VR after respawn (user toggles manually)
end)

--// ============== REAL AIM CROSSHAIR ==============

local realCrossGui = Instance.new("ScreenGui")
realCrossGui.Name = "CLL_RealCrosshair"
realCrossGui.ResetOnSpawn = false
realCrossGui.IgnoreGuiInset = true
realCrossGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
local realDot = Instance.new("Frame")
realDot.Name = "Dot"
realDot.AnchorPoint = Vector2.new(0.5, 0.5)
realDot.Size = UDim2.fromOffset(6, 6)
realDot.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
realDot.BorderSizePixel = 0
realDot.Visible = false
realDot.Parent = realCrossGui
Instance.new("UICorner", realDot).CornerRadius = UDim.new(1, 0)
local realRing = Instance.new("Frame")
realRing.Name = "Ring"
realRing.AnchorPoint = Vector2.new(0.5, 0.5)
realRing.Size = UDim2.fromOffset(14, 14)
realRing.BackgroundTransparency = 1
realRing.Visible = false
realRing.Parent = realCrossGui
local realStroke = Instance.new("UIStroke", realRing)
realStroke.Color = Color3.fromRGB(0, 255, 120)
realStroke.Thickness = 1.5
Instance.new("UICorner", realRing).CornerRadius = UDim.new(1, 0)

RunService.RenderStepped:Connect(function()
	if ST.isUnloaded or not ST.RealCrosshairEnabled then
		realDot.Visible = false
		realRing.Visible = false
		return
	end
	local cam = workspace.CurrentCamera
	local char = LocalPlayer.Character
	if not cam or not char then
		realDot.Visible = false
		realRing.Visible = false
		return
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool or tool.Parent ~= char then
		realDot.Visible = false
		realRing.Visible = false
		return
	end
	local fp = tool:FindFirstChild("Firepoint", true)
	if not fp then
		local base = tool:FindFirstChild("Base")
		fp = base and base:FindFirstChild("Firepoint")
	end
	if not fp then
		realDot.Visible = false
		realRing.Visible = false
		return
	end
	local origin = fp.WorldPosition
	local mouse = _G.CLL_Mouse
	if not mouse then
		realDot.Visible = false
		realRing.Visible = false
		return
	end
	local hitPos = mouse.Hit.Position
	local dir = (hitPos - origin)
	if dir.Magnitude < 0.05 then
		realDot.Visible = false
		realRing.Visible = false
		return
	end
	dir = dir.Unit
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, workspace:FindFirstChild("Cache") }
	local ray = workspace:Raycast(origin, dir * 2000, params)
	local worldPos = ray and ray.Position or (origin + dir * 200)
	local sp, onScreen = cam:WorldToViewportPoint(worldPos)
	if onScreen and sp.Z > 0 then
		realDot.Position = UDim2.fromOffset(sp.X, sp.Y)
		realRing.Position = UDim2.fromOffset(sp.X, sp.Y)
		realDot.Visible = true
		realRing.Visible = true
	else
		realDot.Visible = false
		realRing.Visible = false
	end
end)

--// ============== HOOKS ==============
function GetClosestPlayerInFOV()
	if not ST.SilentAimEnabled then return nil end
	if not silentAimLocalGun or not silentAimLocalGun() then return nil end
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local screenCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local closest, closestDist = nil, math.huge
	local fovMul = (ST.SilentAimFOV or 90) / math.max(cam.FieldOfView, 1)
	local maxR = (cam.ViewportSize.Y / 2) * fovMul
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and not IsWhitelisted(plr) and not (ST.SilentAimIgnoreFriends and IsFriend(plr)) then
			local head = plr.Character:FindFirstChild("Head")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if head and hum and hum.Health > 0 then
				local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
				if onScreen then
					local distFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
					if distFromCenter < maxR and distFromCenter < closestDist then
						closest, closestDist = head, distFromCenter
					end
				end
			end
		end
	end
	return closest
end

function pickSilentAimPart(char)
	if not char then return nil end
	local h = tonumber(ST.SilentAimHeadPct) or 80
	local t = tonumber(ST.SilentAimTorsoPct) or 15
	local l = tonumber(ST.SilentAimLegsPct) or 5
	local sum = h + t + l
	if sum <= 0 then h, t, l, sum = 100, 0, 0, 100 end
	local r = math.random() * sum
	local part = nil
	if r <= h then
		part = char:FindFirstChild("Head")
	elseif r <= h + t then
		part = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
	else
		part = char:FindFirstChild("LeftFoot") or char:FindFirstChild("RightFoot")
			or char:FindFirstChild("Left Leg") or char:FindFirstChild("Right Leg")
			or char:FindFirstChild("HumanoidRootPart")
	end
	return part or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

function GetMouseScreenPos()
	local ok, pos = pcall(function() return UIS:GetMouseLocation() end)
	if ok and typeof(pos) == "Vector2" then return pos end
	local m = LocalPlayer:GetMouse()
	return Vector2.new(m.X, m.Y + 36) -- inset compensation approx
end

function silentAimHasLOS(fromPos, toPos, targetChar)
	if ST.SilentAimWallbang then return true end
	local ok, hit = pcall(function()
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local excl = { LocalPlayer.Character }
		if targetChar then table.insert(excl, targetChar) end
		-- ignore other players / NPCs so limbs and accessories don't kill LOS
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl.Character then table.insert(excl, pl.Character) end
		end
		local humans = workspace:FindFirstChild("Humans")
		if humans then table.insert(excl, humans) end
		rp.FilterDescendantsInstances = excl
		rp.IgnoreWater = true
		local delta = toPos - fromPos
		if delta.Magnitude < 0.05 then return nil end
		return workspace:Raycast(fromPos, delta, rp)
	end)
	if not ok then return true end
	if not hit then return true end
	-- still allow if the hit is the target (or a descendant)
	if targetChar and hit.Instance and hit.Instance:IsDescendantOf(targetChar) then
		return true
	end
	return false
end

-- Only these pickups count as guns (Combat / Uber Combat / empty hands = no silent aim)
local FIREARM_KEYS = {
	ar = true, ["ar-15"] = true, ar15 = true,
	ak = true, ak47 = true, ["ak-47"] = true,
	p250 = true,
	["spas 12"] = true, spas12 = true, ["spas-12"] = true, spas = true,
	deagle = true, ["desert eagle"] = true,
}
function isFirearm(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local n = string.lower(tostring(tool.Name or ""))
	n = n:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if n == "" then return false end
	-- melee / fists — hard deny
	if n:find("combat", 1, true) or n:find("uber", 1, true) or n:find("fist", 1, true)
		or n:find("punch", 1, true) or n:find("melee", 1, true) then
		return false
	end
	if FIREARM_KEYS[n] then return true end
	-- tolerant match for server renames
	if n:find("spas", 1, true) then return true end
	if n:find("remington", 1, true) or n:find("shotgun", 1, true) then return true end
	if n:find("deagle", 1, true) or n:find("desert", 1, true) then return true end
	if n:find("p250", 1, true) then return true end
	if n:find("ak-47", 1, true) or n:find("ak47", 1, true) or n == "ak" then return true end
	if n:find("ar-15", 1, true) or n:find("ar15", 1, true) or n == "ar" then return true end
	-- last resort: tool has Firepoint (gun)
	if tool:FindFirstChild("Firepoint", true) then return true end
	return false
end

function silentAimLocalGun()
	local char = LocalPlayer.Character
	if not char then return false end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then return false end
	return isFirearm(tool)
end

function GetClosestAimPartInFOV()
	if not ST.SilentAimEnabled then return nil end
	if not silentAimLocalGun() then return nil end
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local mousePos = GetMouseScreenPos()
	local fovR = (cam.ViewportSize.Y / 2) * ((ST.SilentAimFOV or 90) / math.max(cam.FieldOfView, 1))
	local origin = cam.CFrame.Position
	local closestChar, closestDist = nil, math.huge

	local function considerChar(char)
		if not char or not char.Parent then return end
		if isLocalInvisGhost(char) then return end
		if char == LocalPlayer.Character then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return end
		-- local player must hold a gun (silentAimLocalGun); targets do not need a gun
		-- aim priority uses Head screen-pos (closest to crosshair / FOV center = mouse)
		local ref = char:FindFirstChild("Head")
			or char:FindFirstChild("HumanoidRootPart")
		if not ref then return end
		local screenPos, onScreen = cam:WorldToViewportPoint(ref.Position)
		if screenPos.Z <= 0 then return end
		if not ST.SilentAimWallbang and not onScreen then return end
		local dScreen = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
		if dScreen >= fovR then return end
		if not silentAimHasLOS(origin, ref.Position, char) then return end
		-- primary: closer to crosshair; secondary: closer in world (stable pick when tied)
		local dWorld = (ref.Position - origin).Magnitude
		local better = false
		if dScreen < closestDist - 0.05 then
			better = true
		elseif math.abs(dScreen - closestDist) <= 0.05 and closestChar then
			local prev = closestChar:FindFirstChild("Head") or closestChar:FindFirstChild("HumanoidRootPart")
			local prevW = prev and (prev.Position - origin).Magnitude or math.huge
			if dWorld < prevW then better = true end
		elseif not closestChar then
			better = true
		end
		if better then
			closestChar, closestDist = char, dScreen
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local skipFriend = ST.SilentAimIgnoreFriends ~= false
				and (FriendsList[plr.UserId] or (IsFriend and IsFriend(plr)))
			if not skipFriend then
				considerChar(plr.Character)
			end
		end
	end

	if ST.SilentAimNPCs then
		if #NPC_List == 0 or (os.clock() - (last_npc_scan or 0)) > 2.5 then
			pcall(refreshNPCList)
		end
		for _, char in ipairs(NPC_List) do
			considerChar(char)
		end
	end

	if not closestChar then return nil end
	-- optional intentional miss
	if ST.SilentAimMissEnabled then
		local mp = math.clamp(tonumber(ST.SilentAimMissPct) or 15, 0, 100)
		if math.random() * 100 < mp then
			return nil -- fall back to real mouse aim = miss
		end
	end
	return pickSilentAimPart(closestChar)
end




local lastFireTime = 0
local SHAKE_FX = {
	["Camera Shake"] = true,
	["Camera Shake Alt"] = true,
	["Shake"] = true,
	["Earthquake"] = true,
	["Fov"] = true,
	["Crosshair Shove"] = true,
	["Color Correction"] = true,
	["Flash"] = true,
	["Screen Flash"] = true,
	["Blind"] = true,
}
function shouldBlockFx(name)
	if not name then return false end
	local l = string.lower(tostring(name))
	-- camera shake / fov / shove / punch: NoRecoil OR AntiCamShake (old-style: no shot shake)
	if ST.AntiCamShakeEnabled or ST.NoRecoilEnabled then
		if SHAKE_FX[name] then
			-- flash names are not shake — don't fold them here
			if name == "Flash" or name == "Screen Flash" or name == "Blind" or name == "Color Correction" then
				-- fall through to flash section
			else
				return true
			end
		end
		if l:find("shake") or l:find("recoil") or l:find("shove") or l:find("punch") or l:find("kickback") then return true end
		if ST.NoRecoilEnabled and (l:find("fov") or name == "Fov" or l:find("crosshair")) then return true end
		if ST.AntiCamShakeEnabled and (l:find("fov") or name == "Fov") then return true end
	end
	-- Kill HIGHLIGHT (xray/kill feed glow) — controlled by AntiFlashBlockKill
	-- ON = block kill highlight; OFF = allow kill highlight
	local isKillHL = l:find("kill") or l:find("death") or l:find("headshot")
		or l:find("xray") or l:find("highlight") or l:find("eliminat") or l:find("playerkill")
	if isKillHL then
		if ST.AntiFlashEnabled and ST.AntiFlashBlockKill then
			return true
		end
		return false -- never treat kill HL as flashbang
	end
	-- real flashbang / white screen — controlled by AntiFlashBlockBang
	if ST.AntiFlashEnabled and ST.AntiFlashBlockBang then
		if name == "Flash" or name == "Screen Flash" or name == "Blind" or name == "Color Correction" then
			return true
		end
		if l:find("flash") or l:find("blind") or l:find("blackoverlay") or l:find("black overlay")
			or l:find("color correction") or (l:find("bang") and not l:find("shake")) then
			return true
		end
		if l:find("pulse") and not l:find("shake") then return true end
	end
	return false
end


-- ============== KILL HIGHLIGHT ==============
local KillHL_Tracked = {} -- [Model] = { t = clock, pos = Vector3 }
local KillHL_LastPos = {} -- [Model] = Vector3
-- concurrent kill FX cap (max 3 targets at once) — drops oldest if full
local KillHL_Active = {} -- [Model] = releaseClock
local KillHL_MaxActive = 3
function F.KillHL_PruneActive()
	local now = os.clock()
	for m, untilT in pairs(KillHL_Active) do
		if type(untilT) ~= "number" or now >= untilT or not m or m.Parent == nil then
			KillHL_Active[m] = nil
		end
	end
end
function F.KillHL_TryAcquire(char)
	F.KillHL_PruneActive()
	if KillHL_Active[char] then return true end
	local n = 0
	for _ in pairs(KillHL_Active) do n += 1 end
	if n < KillHL_MaxActive then
		return true
	end
	-- free oldest slot
	local oldest, oldestT = nil, math.huge
	for m, untilT in pairs(KillHL_Active) do
		if type(untilT) == "number" and untilT < oldestT then
			oldest, oldestT = m, untilT
		end
	end
	if oldest then
		KillHL_Active[oldest] = nil
		return true
	end
	return false
end
function F.KillHL_ReleaseLater(char, life)
	local hold = math.clamp(tonumber(life) or 1.2, 0.3, 4)
	KillHL_Active[char] = os.clock() + hold
	task.delay(hold + 0.05, function()
		if KillHL_Active[char] and os.clock() >= (KillHL_Active[char] or 0) then
			KillHL_Active[char] = nil
		end
	end)
end
-- Only living (Humanoid + body) — never props / walls / map models
function F.resolveLivingModel(inst)
	if not inst or typeof(inst) ~= "Instance" then return nil end
	-- Player character via API first
	if inst:IsA("Model") then
		local plr = Players:GetPlayerFromCharacter(inst)
		if plr and plr ~= LocalPlayer then
			local hum = inst:FindFirstChildOfClass("Humanoid")
			if hum then return inst, hum end
		end
		if plr == LocalPlayer then return nil end
	end
	local model = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
	while model do
		if model == LocalPlayer.Character then return nil end
		local plr = Players:GetPlayerFromCharacter(model)
		if plr == LocalPlayer then return nil end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum then
			-- Humanoid is enough (ragdoll / custom rigs may lack Head name)
			return model, hum
		end
		if plr and plr ~= LocalPlayer then
			-- character without humanoid yet — still treat as living target shell
			return model, nil
		end
		local parent = model.Parent
		if not parent then break end
		model = parent:FindFirstAncestorOfClass("Model")
	end
	return nil
end

markKillCandidate = function(char)
	local model, hum = F.resolveLivingModel(char)
	if not model then return end
	if not hum then hum = model:FindFirstChildOfClass("Humanoid") end
	-- corpse / already dead: never spawn kill FX from a hit packet
	if hum and hum.Health <= 0 then return end
	if model:GetAttribute("CLL_HL_Done") then return end
	local pos = nil
	pcall(function()
		local h = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
			or model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
		pos = (h and h.Position) or model:GetPivot().Position
	end)
	if pos then KillHL_LastPos[model] = pos end
	-- track living hit only; death FX comes from Died / HealthChanged / poll
	KillHL_Tracked[model] = { t = os.clock(), pos = pos }
end

-- Floating damage numbers (world BillboardGui, bounce + fade)
local _dmgNumGui = nil
function F.ensureDmgGui()
	if _dmgNumGui and _dmgNumGui.Parent then return _dmgNumGui end
	local g = Instance.new("ScreenGui")
	g.Name = "CLL_DamageNumbers"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 80
	pcall(function()
		g.Parent = (gethui and gethui()) or game:GetService("CoreGui") or LocalPlayer:FindFirstChild("PlayerGui")
	end)
	_dmgNumGui = g
	return g
end

function spawnDamageNumber(worldPos, amount, isHead)
	if not ST.DamageNumbersEnabled then return end
	if type(amount) ~= "number" or amount <= 0 then return end
	amount = math.floor(amount + 0.5)
	pcall(function()
		local cam = workspace.CurrentCamera
		if not cam or typeof(worldPos) ~= "Vector3" then return end
		local maxD = tonumber(ST.DamageNumbersMaxDist) or 450
		if (cam.CFrame.Position - worldPos).Magnitude > maxD then return end
		local scale = math.clamp(tonumber(ST.DamageNumbersScale) or 1, 0.5, 2.5)
		local life = math.clamp(tonumber(ST.DamageNumbersDuration) or 0.95, 0.3, 2.5)
		local bounce = math.clamp(tonumber(ST.DamageNumbersBounce) or 1.15, 0.5, 2.5)
		local col = isHead and (ST.DamageNumbersHeadColor or Color3.fromRGB(255, 210, 70))
			or (ST.DamageNumbersColor or Color3.fromRGB(255, 95, 110))
		local part = Instance.new("Part")
		part.Name = "CLL_DmgAnchor"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(0.1, 0.1, 0.1)
		part.CFrame = CFrame.new(worldPos + Vector3.new((math.random() - 0.5) * 0.6, 0.2, (math.random() - 0.5) * 0.6))
		part.Parent = workspace
		local bb = Instance.new("BillboardGui")
		bb.Name = "CLL_DmgNum"
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(math.floor(90 * scale), math.floor(42 * scale))
		bb.StudsOffset = Vector3.new(0, 0, 0)
		bb.Adornee = part
		bb.Parent = part
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = math.floor(22 * scale)
		lbl.TextColor3 = col
		lbl.TextStrokeTransparency = ST.DamageNumbersOutline ~= false and 0.35 or 1
		lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
		lbl.Text = tostring(amount)
		lbl.Parent = bb
		local t0 = os.clock()
		local startY = 0.15
		local peak = 1.1 * bounce
		task.spawn(function()
			while part.Parent and os.clock() - t0 < life do
				local a = (os.clock() - t0) / life
				-- bounce ease: rise fast, settle, fade
				local y
				if a < 0.22 then
					local u = a / 0.22
					y = startY + peak * (u * u * (3 - 2 * u))
				else
					local u = (a - 0.22) / 0.78
					y = startY + peak + u * 1.35
				end
				bb.StudsOffset = Vector3.new((math.random() - 0.5) * 0.02, y, 0)
				lbl.TextTransparency = math.clamp((a - 0.45) / 0.55, 0, 1)
				lbl.TextStrokeTransparency = ST.DamageNumbersOutline ~= false
					and (0.35 + 0.65 * math.clamp((a - 0.45) / 0.55, 0, 1)) or 1
				local s = scale * (1.12 - a * 0.25)
				lbl.TextSize = math.floor(22 * s)
				task.wait()
			end
			pcall(function() part:Destroy() end)
		end)
	end)
end
_G.CLL_SpawnDamageNumber = spawnDamageNumber

-- SFX + bounce damage numbers when HP drops after our shot / melee
task.spawn(function()
	local tracked = {}
	local function watch(hum, model)
		if not hum or tracked[hum] then return end
		tracked[hum] = true
		local last = hum.Health
		local function onDrop(hp)
			local drop = last - hp
			last = hp
			if drop <= 0.4 then return end
			local now = os.clock()
			-- hit sound only: soft throttle (not tied to damage numbers)
			if ST.HitSoundEnabled then
				local recentHit = (now - (lastLocalShotAt or 0)) < 2.5
					or (now - (lastMeleeAt or 0)) < 2.5
					or ST.isMultiSuk == true
				if recentHit and (not ST._lastHitSnd or (now - ST._lastHitSnd) > 0.05) then
					ST._lastHitSnd = now
					pcall(playCustomHitSound)
				end
			end
			-- damage numbers: no personal CD — show immediately on any HP drop
			if not ST.DamageNumbersEnabled then return end
			local pos = nil
			local isHead = false
			pcall(function()
				local head = model and model:FindFirstChild("Head")
				local root = model and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso"))
				pos = (head and head.Position) or (root and root.Position)
				if head and typeof(_G.CLL_AimPart) == "Instance" and _G.CLL_AimPart == head then
					isHead = true
				end
				if drop >= 40 then isHead = true end
			end)
			if pos then
				pcall(spawnDamageNumber, pos, drop, isHead)
			end
		end
		hum.HealthChanged:Connect(onDrop)
	end
	local function scan()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local h = plr.Character:FindFirstChildOfClass("Humanoid")
				if h then watch(h, plr.Character) end
			end
		end
		local folder = workspace:FindFirstChild("Humans")
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if m:IsA("Model") then
					local h = m:FindFirstChildOfClass("Humanoid")
					if h then watch(h, m) end
				end
			end
		end
	end
	local function hookPlr(plr)
		if plr == LocalPlayer then return end
		plr.CharacterAdded:Connect(function(ch)
			task.defer(function()
				local h = ch:FindFirstChildOfClass("Humanoid") or ch:WaitForChild("Humanoid", 3)
				if h then watch(h, ch) end
			end)
		end)
		if plr.Character then
			local h = plr.Character:FindFirstChildOfClass("Humanoid")
			if h then watch(h, plr.Character) end
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		pcall(hookPlr, plr)
	end
	Players.PlayerAdded:Connect(function(plr) pcall(hookPlr, plr) end)
	while not ST.isUnloaded do
		pcall(scan)
		task.wait(1.5)
	end
end)



function F.CLL_CleanupKillFX()
	pcall(function()
		for _, inst in ipairs(workspace:GetChildren()) do
			local n = tostring(inst.Name or "")
			if n:find("CLL_Kill", 1, true) then
				pcall(function() inst:Destroy() end)
			end
		end
	end)
end

playKillHighlight = function(char, forcedPos)
	if not ST.KillHighlightEnabled or not char then return end
	if not char:IsA("Model") then
		local m = F.resolveLivingModel(char)
		if not m then return end
		char = m
	else
		local living = F.resolveLivingModel(char)
		if living then
			char = living
		elseif char == LocalPlayer.Character then
			return
		elseif not KillHL_LastPos[char] and not KillHL_Tracked[char]
			and not char:FindFirstChildOfClass("Humanoid")
			and not Players:GetPlayerFromCharacter(char) then
			-- pure prop model — skip
			return
		end
	end
	-- never FX a still-living target (hit ≠ death)
	local stillAlive = false
	pcall(function()
		local h = char:FindFirstChildOfClass("Humanoid")
		if h and h.Health > 0 and char.Parent then stillAlive = true end
	end)
	if stillAlive then return end
	if not F.KillHL_TryAcquire(char) then return end
	-- NOTE: do not early-return on CLL_HL_Done here (old stable path).
	pcall(function()
		char:SetAttribute("CLL_HL_Done", true)
		local style = tostring(ST.KillEffectStyle or "All")
		local function flag(name, styleName)
			if ST[name] ~= nil then return ST[name] == true end
			return style == "All" or style == styleName
		end
		-- opt-in only: ST toggles decide; style preset is a convenience, not a forced dump
		local wantHL = flag("KillFxHighlight", "Highlight")
		local wantPillar = (ST.KillFxPillar == true) or (ST.KillBeamEnabled == true)
		local wantBurst = ST.KillFxBurst == true
		local wantShock = ST.KillFxShock == true
		local wantShards = ST.KillFxShards == true
		local wantHalo = ST.KillFxHalo == true
		local wantFlash = ST.KillFxFlash == true
		-- if user left style on Highlight and never touched extras, keep HL only
		if style == "Highlight" and ST.KillFxPillar ~= true and ST.KillBeamEnabled ~= true then
			wantPillar = false
		end

		local oldHl = char:FindFirstChild("CLL_KillHL")
		if oldHl then oldHl:Destroy() end
		local tag = tostring(char.Name or "x"):gsub("%W", "_")
		for _, n in ipairs({
			"CLL_KillBeam_" .. tag, "CLL_KillBurst_" .. tag, "CLL_KillWave_" .. tag,
			"CLL_KillShards_" .. tag, "CLL_KillHalo_" .. tag, "CLL_KillFX_" .. tag,
		}) do
			local o = workspace:FindFirstChild(n)
			if o then o:Destroy() end
		end

		local col = ST.KillHighlightColor or Color3.fromRGB(40, 160, 255)
		local colHi = Color3.new(math.min(1, col.R * 1.25 + 0.15), math.min(1, col.G * 1.25 + 0.15), math.min(1, col.B * 1.25 + 0.15))
		local colLo = Color3.new(col.R * 0.45, col.G * 0.45, col.B * 0.55)
		local hold = math.clamp(ST.KillHighlightDuration or 0.55, 0.05, 5)
		local fade = math.clamp(ST.KillHighlightFade or 0.65, 0.05, 5)
		F.KillHL_ReleaseLater(char, hold + fade + 0.4)
		local life = hold + fade
		local glow = math.clamp(tonumber(ST.KillFxGlow) or 4, 0, 12)
		local sc = math.clamp(tonumber(ST.KillFxScale) or 1, 0.4, 1.8)
		local lightRange = math.clamp(tonumber(ST.KillFxLightRange) or 18, 4, 60)
		local hlFill = math.clamp(tonumber(ST.KillFxHL_Fill) or 0.55, 0.05, 0.95)
		local hlOut = math.clamp(tonumber(ST.KillFxHL_Outline) or 0.05, 0, 0.9)
		local pillarH = math.clamp(tonumber(ST.KillFxPillar_Height) or 90, 20, 120)
		local pillarW = math.clamp(tonumber(ST.KillFxPillar_Width) or 1, 0.3, 3)
		local pillarL = math.clamp(tonumber(ST.KillFxPillar_Light) or 1, 0, 3)
		local burstN = math.clamp(tonumber(ST.KillFxBurst_Count) or 1, 0.3, 3)
		local burstSp = math.clamp(tonumber(ST.KillFxBurst_Speed) or 1, 0.3, 3)
		local burstSm = math.clamp(tonumber(ST.KillFxBurst_Smoke) or 1, 0, 3)
		local shockR = math.clamp(tonumber(ST.KillFxShock_Radius) or 1, 0.4, 3)
		local shockLife = math.clamp(tonumber(ST.KillFxShock_Life) or 0.55, 0.15, 1.5)
		local shardN = math.clamp(math.floor(tonumber(ST.KillFxShards_Count) or 10), 3, 24)
		local shardLen = math.clamp(tonumber(ST.KillFxShards_Length) or 12, 4, 16)
		local shardW = math.clamp(tonumber(ST.KillFxShards_Width) or 0.35, 0.05, 1.2)
		local haloSz = math.clamp(tonumber(ST.KillFxHalo_Size) or 1, 0.4, 3)
		local haloG = math.clamp(tonumber(ST.KillFxHalo_Glow) or 1, 0, 3)
		local flashStr = math.clamp(tonumber(ST.KillFxFlash_Strength) or 0.28, 0.05, 0.85)
		local flashLife = math.clamp(tonumber(ST.KillFxFlash_Life) or 0.28, 0.08, 1)
		local basePos = forcedPos or KillHL_LastPos[char]
		pcall(function()
			if basePos then return end
			local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
			if head then basePos = head.Position
			elseif char.Parent then basePos = char:GetPivot().Position end
		end)
		if typeof(forcedPos) == "Vector3" then basePos = forcedPos end
		-- Highlight does not need a world point. World FX below does.
		if wantHL and char.Parent then
			local oldEarly = char:FindFirstChild("CLL_KillHL")
			if oldEarly then oldEarly:Destroy() end
			local hl = Instance.new("Highlight")
			hl.Name = "CLL_KillHL"
			hl.Adornee = char
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.FillColor = col
			hl.OutlineColor = colHi
			hl.FillTransparency = hlFill
			hl.OutlineTransparency = hlOut
			hl.Parent = char
			task.spawn(function()
				local t0 = os.clock()
				local total = hold + fade
				while hl.Parent and os.clock() - t0 < total do
					local a = (os.clock() - t0) / total
					local punch = a < 0.12 and (a / 0.12) or 1
					local out = a > (hold / total) and ((a - hold / total) / math.max(0.05, fade / total)) or 0
					local e = out * out * (3 - 2 * out)
					hl.FillTransparency = math.clamp(hlFill - 0.15 * punch + e * (1 - hlFill), 0, 1)
					hl.OutlineTransparency = math.clamp(hlOut + e * (1 - hlOut), 0, 1)
					hl.FillColor = col:Lerp(colHi, punch * (1 - e))
					task.wait()
				end
				pcall(function() hl:Destroy() end)
			end)
		end
		if typeof(basePos) ~= "Vector3" then return end
		KillHL_LastPos[char] = basePos

		-- shared root (all world FX parent here)
		local root = Instance.new("Part")
		root.Name = "CLL_KillFX_" .. tag
		root.Anchored = true
		root.CanCollide = false
		root.CanQuery = false
		root.CanTouch = false
		root.Transparency = 1
		root.Size = Vector3.new(0.2, 0.2, 0.2)
		root.CFrame = CFrame.new(basePos)
		root:SetAttribute("CLL_FX_At", os.clock())
		root.Parent = workspace
		local att = Instance.new("Attachment")
		att.Parent = root
		local coreLight = Instance.new("PointLight")
		coreLight.Color = col
		coreLight.Brightness = glow * 0.85
		coreLight.Range = lightRange + glow * 1.5
		coreLight.Shadows = false
		coreLight.Parent = root
		task.spawn(function()
			local t0 = os.clock()
			local dur = math.min(life, 0.9)
			while root.Parent and os.clock() - t0 < dur do
				local a = (os.clock() - t0) / dur
				coreLight.Brightness = glow * 0.85 * (1 - a) * (1 - a)
				task.wait()
			end
		end)
		task.delay(math.min(life, 1.4) + 0.15, function() pcall(function() root:Destroy() end) end)

		-- silhouette is spawned before the position gate
		if false and wantHL and char.Parent then
			local hl = Instance.new("Highlight")
			hl.Name = "CLL_KillHL"
			hl.Adornee = char
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.FillColor = col
			hl.OutlineColor = colHi
			hl.FillTransparency = hlFill
			hl.OutlineTransparency = hlOut
			hl.Parent = char
			task.spawn(function()
				local t0 = os.clock()
				local total = hold + fade
				while hl.Parent and os.clock() - t0 < total do
					local a = (os.clock() - t0) / total
					-- quick punch in, soft out
					local punch = a < 0.12 and (a / 0.12) or 1
					local out = a > (hold / total) and ((a - hold / total) / math.max(0.05, fade / total)) or 0
					local e = out * out * (3 - 2 * out)
					hl.FillTransparency = math.clamp(hlFill - 0.15 * punch + e * (1 - hlFill), 0, 1)
					hl.OutlineTransparency = math.clamp(hlOut + e * (1 - hlOut), 0, 1)
					hl.FillColor = col:Lerp(colHi, punch * (1 - e))
					task.wait()
				end
				pcall(function() hl:Destroy() end)
			end)
		end

		-- Sky pillar: dual beams (hot core + soft sheath) + rising dust
		if wantPillar then
			pcall(function()
				local aBot = Instance.new("Attachment")
				aBot.Position = Vector3.new(0, -1, 0)
				aBot.Parent = root
				local aTop = Instance.new("Attachment")
				aTop.Position = Vector3.new(0, pillarH * sc, 0)
				aTop.Parent = root
				local function mkBeam(w0, w1, t0, t1, le)
					local b = Instance.new("Beam")
					b.Attachment0 = aTop
					b.Attachment1 = aBot
					b.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, colHi),
						ColorSequenceKeypoint.new(0.45, col),
						ColorSequenceKeypoint.new(1, colLo),
					})
					b.Width0 = w0
					b.Width1 = w1
					b.FaceCamera = true
					b.LightEmission = le
					b.LightInfluence = 0
					b.Segments = 16
					b.Texture = "rbxassetid://4462862710"
					b.TextureMode = Enum.TextureMode.Stretch
					b.TextureLength = 14
					b.TextureSpeed = 0.35
					b.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, t0),
						NumberSequenceKeypoint.new(0.5, t1),
						NumberSequenceKeypoint.new(1, 1),
					})
					b.Parent = root
					return b
				end
				local core = mkBeam(1.1 * sc * pillarW, 0.08, 0.05, 0.25, 1)
				local soft = mkBeam(3.4 * sc * pillarW, 0.2, 0.45, 0.7, 0.7)
				-- rising embers along pillar
				local rise = Instance.new("ParticleEmitter")
				rise.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				rise.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colHi), ColorSequenceKeypoint.new(1, col) })
				rise.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35 * sc), NumberSequenceKeypoint.new(1, 0.05) })
				rise.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
				rise.Lifetime = NumberRange.new(0.5, 0.9)
				rise.Speed = NumberRange.new(6 * sc, 14 * sc)
				rise.SpreadAngle = Vector2.new(12, 12)
				rise.Acceleration = Vector3.new(0, 18, 0)
				rise.LightEmission = 1
				rise.LightInfluence = 0
				rise.Rate = 0
				rise.EmissionDirection = Enum.NormalId.Top
				rise.Parent = att
				rise:Emit(math.floor(22 * sc * pillarL))
				task.spawn(function()
					local t0 = os.clock()
					while root.Parent and os.clock() - t0 < life do
						local tr = math.clamp((os.clock() - t0) / life, 0, 1)
						local e = tr * tr
						core.Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.05 + e * 0.95),
							NumberSequenceKeypoint.new(1, 1),
						})
						soft.Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.45 + e * 0.55),
							NumberSequenceKeypoint.new(1, 1),
						})
						core.Width0 = 1.1 * sc * pillarW * (1 - e * 0.7)
						soft.Width0 = 3.4 * sc * pillarW * (1 - e * 0.55)
						task.wait(0.03)
					end
				end)
			end)
		end

		-- Burst: core flash + spark spray + soft smoke (multi-layer)
		if wantBurst then
			pcall(function()
				-- 1) instant core pop (no travel)
				local core = Instance.new("ParticleEmitter")
				core.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				core.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.25, colHi),
					ColorSequenceKeypoint.new(1, col),
				})
				core.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.1),
					NumberSequenceKeypoint.new(0.15, 2.8 * sc),
					NumberSequenceKeypoint.new(1, 0.2),
				})
				core.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.3, 0.25),
					NumberSequenceKeypoint.new(1, 1),
				})
				core.Lifetime = NumberRange.new(0.18, 0.32)
				core.Speed = NumberRange.new(0, 0.5)
				core.SpreadAngle = Vector2.new(180, 180)
				core.LightEmission = 1
				core.LightInfluence = 0
				core.Rate = 0
				core.Parent = att
				core:Emit(math.floor(10 * sc * burstN))
				-- 2) fast sparks with drag
				local sparks = Instance.new("ParticleEmitter")
				sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				sparks.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, colHi),
					ColorSequenceKeypoint.new(0.5, col),
					ColorSequenceKeypoint.new(1, colLo),
				})
				sparks.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.55 * sc),
					NumberSequenceKeypoint.new(0.4, 0.25 * sc),
					NumberSequenceKeypoint.new(1, 0.02),
				})
				sparks.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.05),
					NumberSequenceKeypoint.new(0.7, 0.35),
					NumberSequenceKeypoint.new(1, 1),
				})
				sparks.Lifetime = NumberRange.new(0.35, 0.7)
				sparks.Speed = NumberRange.new(14 * sc * burstSp, 32 * sc * burstSp)
				sparks.SpreadAngle = Vector2.new(180, 180)
				sparks.Drag = 3.5
				sparks.Acceleration = Vector3.new(0, -20, 0)
				sparks.LightEmission = 1
				sparks.LightInfluence = 0
				sparks.RotSpeed = NumberRange.new(-90, 90)
				sparks.Rate = 0
				sparks.Parent = att
				sparks:Emit(math.floor(36 * sc * burstN))
				-- 3) soft residual smoke
				local smoke = Instance.new("ParticleEmitter")
				smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
				smoke.Color = ColorSequence.new(colLo)
				smoke.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.8 * sc),
					NumberSequenceKeypoint.new(1, 3.2 * sc),
				})
				smoke.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.55),
					NumberSequenceKeypoint.new(0.4, 0.7),
					NumberSequenceKeypoint.new(1, 1),
				})
				smoke.Lifetime = NumberRange.new(0.55, 1.1)
				smoke.Speed = NumberRange.new(1.5, 4)
				smoke.SpreadAngle = Vector2.new(180, 180)
				smoke.Acceleration = Vector3.new(0, 2, 0)
				smoke.LightEmission = 0.35
				smoke.LightInfluence = 0.2
				smoke.Rate = 0
				smoke.Parent = att
				smoke:Emit(math.floor(12 * sc * burstSm))
			end)
		end

		-- Shockwave: particle rings ONLY (no solid Part — that painted the whole floor)
		if wantShock then
			pcall(function()
				local rMul = math.clamp(sc * shockR, 0.4, 1.6)
				local maxSz = math.clamp(7 * rMul, 2, 11)
				local ring = Instance.new("ParticleEmitter")
				ring.Texture = "rbxassetid://1266170131"
				ring.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.25, colHi),
					ColorSequenceKeypoint.new(1, col),
				})
				ring.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.4 * rMul),
					NumberSequenceKeypoint.new(0.4, maxSz * 0.55),
					NumberSequenceKeypoint.new(1, maxSz),
				})
				ring.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.12),
					NumberSequenceKeypoint.new(0.4, 0.4),
					NumberSequenceKeypoint.new(1, 1),
				})
				ring.Lifetime = NumberRange.new(math.max(0.2, shockLife * 0.85), math.clamp(shockLife, 0.2, 0.9))
				ring.Speed = NumberRange.new(0, 0)
				ring.SpreadAngle = Vector2.new(0, 0)
				ring.LightEmission = 1
				ring.LightInfluence = 0
				ring.Orientation = Enum.ParticleOrientation.FacingCamera
				ring.ZOffset = 0.5
				ring.Rate = 0
				ring.Parent = att
				ring:Emit(1)
				-- second tighter ring for depth
				local ring2 = ring:Clone()
				ring2.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.2 * rMul),
					NumberSequenceKeypoint.new(0.5, maxSz * 0.35),
					NumberSequenceKeypoint.new(1, maxSz * 0.7),
				})
				ring2.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.25),
					NumberSequenceKeypoint.new(1, 1),
				})
				ring2.Lifetime = NumberRange.new(0.25, math.clamp(shockLife * 0.7, 0.25, 0.7))
				ring2.Parent = att
				ring2:Emit(1)
			end)
		end

		-- Shards: thin energy spokes (beams), not neon sticks
		if wantShards then
			pcall(function()
				local folder = Instance.new("Folder")
				folder.Name = "CLL_KillShards_" .. tag
				folder.Parent = workspace
				local n = math.clamp(math.floor(shardN * sc), 3, 24)
				for i = 1, n do
					local ang = (i / n) * math.pi * 2 + (math.random() - 0.5) * 0.15
					local elev = (math.random() - 0.3) * 0.5
					local dir = Vector3.new(math.cos(ang), elev, math.sin(ang)).Unit
					local tip = Instance.new("Part")
					tip.Anchored = true
					tip.CanCollide = false
					tip.CanQuery = false
					tip.Transparency = 1
					tip.Size = Vector3.new(0.1, 0.1, 0.1)
					tip.CFrame = CFrame.new(basePos + dir * 0.5)
					tip.Parent = folder
					local a0 = Instance.new("Attachment")
					a0.Parent = root
					local a1 = Instance.new("Attachment")
					a1.Parent = tip
					local beam = Instance.new("Beam")
					beam.Attachment0 = a0
					beam.Attachment1 = a1
					beam.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, colHi),
						ColorSequenceKeypoint.new(1, col),
					})
					beam.Width0 = shardW * sc
					beam.Width1 = 0.02
					beam.FaceCamera = true
					beam.LightEmission = 1
					beam.LightInfluence = 0
					beam.Transparency = NumberSequence.new(0.1)
					beam.Parent = tip
					task.spawn(function()
						local t0, dur = os.clock(), 0.55 + math.random() * 0.2
						while tip.Parent and os.clock() - t0 < dur do
							local a = (os.clock() - t0) / dur
							local e = 1 - (1 - a) * (1 - a)
							tip.CFrame = CFrame.new(basePos + dir * (0.5 + e * shardLen * sc))
							beam.Transparency = NumberSequence.new(0.1 + a * 0.9)
							beam.Width0 = shardW * sc * (1 - a * 0.85)
							task.wait()
						end
						pcall(function() tip:Destroy() end)
					end)
				end
				task.delay(1.1, function() pcall(function() folder:Destroy() end) end)
			end)
		end

		-- Halo: soft expanding particle torus + light pulse
		if wantHalo then
			pcall(function()
				local halo = Instance.new("ParticleEmitter")
				halo.Texture = "rbxassetid://1266170131"
				halo.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, colHi),
					ColorSequenceKeypoint.new(0.5, col),
					ColorSequenceKeypoint.new(1, colLo),
				})
				local hMul = math.clamp(sc * haloSz, 0.4, 1.8)
				local hMax = math.clamp(5.5 * hMul, 2, 9)
				halo.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.2 * hMul),
					NumberSequenceKeypoint.new(0.4, hMax * 0.7),
					NumberSequenceKeypoint.new(1, hMax),
				})
				halo.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.15),
					NumberSequenceKeypoint.new(0.5, 0.45),
					NumberSequenceKeypoint.new(1, 1),
				})
				halo.Lifetime = NumberRange.new(0.55, 0.75)
				halo.Speed = NumberRange.new(0, 0)
				halo.LightEmission = 1
				halo.LightInfluence = 0
				halo.Orientation = Enum.ParticleOrientation.FacingCamera
				halo.Rate = 0
				halo.Parent = att
				halo:Emit(2)
				-- secondary thin ring of sparks orbiting outward
				local orbit = Instance.new("ParticleEmitter")
				orbit.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				orbit.Color = ColorSequence.new(colHi)
				orbit.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.35 * sc),
					NumberSequenceKeypoint.new(1, 0.05),
				})
				orbit.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.1),
					NumberSequenceKeypoint.new(1, 1),
				})
				orbit.Lifetime = NumberRange.new(0.4, 0.65)
				orbit.Speed = NumberRange.new(8 * sc, 14 * sc)
				orbit.SpreadAngle = Vector2.new(15, 180)
				orbit.Drag = 2
				orbit.LightEmission = 1
				orbit.LightInfluence = 0
				orbit.Rate = 0
				orbit.Parent = att
				orbit:Emit(math.floor(20 * sc * haloG))
			end)
		end

		-- Screen flash: soft radial wash (center transparent, edges tinted)
		if wantFlash then
			pcall(function()
				local parent = (gethui and gethui()) or LocalPlayer:FindFirstChild("PlayerGui")
				if not parent then return end
				local g = Instance.new("ScreenGui")
				g.Name = "CLL_KillFlash"
				g.IgnoreGuiInset = true
				g.DisplayOrder = 50
				g.ResetOnSpawn = false
				g.Parent = parent
				local f = Instance.new("Frame")
				f.BackgroundColor3 = col
				local peakT = math.clamp(1 - flashStr, 0.1, 0.95)
				f.BackgroundTransparency = peakT
				f.Size = UDim2.fromScale(1, 1)
				f.BorderSizePixel = 0
				f.Parent = g
				local grad = Instance.new("UIGradient")
				grad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.9),
					NumberSequenceKeypoint.new(0.55, 0.4),
					NumberSequenceKeypoint.new(1, 0),
				})
				grad.Rotation = 90
				grad.Parent = f
				task.spawn(function()
					local t0 = os.clock()
					while g.Parent and os.clock() - t0 < flashLife do
						local a = (os.clock() - t0) / flashLife
						f.BackgroundTransparency = peakT + a * (1 - peakT)
						task.wait()
					end
					pcall(function() g:Destroy() end)
				end)
			end)
		end
	end)
end



function F.KillCursorWings()
	if not ST.KillCursorWingsEnabled then return end
	local m = LocalPlayer:GetMouse()
	if not m then return end
	local x, y = m.X, m.Y + 36
	local col = Theme.Accent or Color3.fromRGB(55, 120, 255)
	local roots = {}
	for _, side in ipairs({ -1, 1 }) do
		local root = new("Frame", {
			Size = UDim2.fromOffset(24, 18), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x + side * 30, y), BackgroundTransparency = 1, Parent = gui,
		})
		for i = 1, 2 do
			local line = new("Frame", {
				Size = UDim2.fromOffset(14, 3), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(12, i == 1 and 4 or 14),
				Rotation = side * (i == 1 and 40 or -40),
				BackgroundColor3 = col, BorderSizePixel = 0, Parent = root,
			})
			line.BackgroundTransparency = 0
			pcall(function()
				TweenService:Create(line, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
			end)
		end
		roots[#roots + 1] = { r = root, s = side }
	end
	for _, e in ipairs(roots) do
		pcall(function()
			TweenService:Create(e.r, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(x + e.s * 95, y),
			}):Play()
		end)
	end
	task.delay(0.55, function()
		for _, e in ipairs(roots) do pcall(function() e.r:Destroy() end) end
	end)
end

onVictimDied = function(char)
	-- stable path from v12.36–12.54: flag + immediate play (no Done gate inside play)
	if not char or char == LocalPlayer.Character then return end
	if char:GetAttribute("CLL_HL_Done") then return end
	KillHL_Tracked[char] = nil
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then return end
	local pos = KillHL_LastPos[char]
	pcall(function()
		if pos then return end
		local h = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if h then pos = h.Position end
	end)
	char:SetAttribute("CLL_HL_Done", true)
	pcall(F.KillCursorWings)
	pcall(playKillHighlight, char, pos)
	-- light retry if world FX root missing (new multi-FX path only)
	task.delay(0.12, function()
		if char:GetAttribute("CLL_HL_Retry") then return end
		local tag = tostring(char.Name or "x"):gsub("%W", "_")
		if workspace:FindFirstChild("CLL_KillFX_" .. tag) or char:FindFirstChild("CLL_KillHL") then return end
		char:SetAttribute("CLL_HL_Retry", true)
		pcall(playKillHighlight, char, pos or KillHL_LastPos[char])
	end)
end

task.spawn(function()
	local function hookChar(char)
		if not char or char == LocalPlayer.Character or char:GetAttribute("CLL_KH_Hook") then return end
		local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 3)
		if not hum then return end
		char:SetAttribute("CLL_KH_Hook", true)
		if hum.Health <= 0 then
			char:SetAttribute("CLL_HL_Done", true)
			return
		end
		hum.Died:Connect(function()
			onVictimDied(char)
		end)
		hum.HealthChanged:Connect(function(hp)
			if hp <= 0 then onVictimDied(char) end
		end)
	end
	local function hookPlr(plr)
		if plr == LocalPlayer then return end
		if plr.Character then hookChar(plr.Character) end
		plr.CharacterAdded:Connect(function(char)
			char:SetAttribute("CLL_KH_Hook", nil)
			char:SetAttribute("CLL_HL_Done", nil)
			hookChar(char)
		end)
	end
	for _, pl in ipairs(Players:GetPlayers()) do hookPlr(pl) end
	Players.PlayerAdded:Connect(hookPlr)
	task.spawn(function()
		while not ST.isUnloaded do
			task.wait(4)
			-- only scan Humans folder + player chars (no full workspace)
			local folder = workspace:FindFirstChild("Humans")
			if folder then
				for _, m in ipairs(folder:GetChildren()) do
					if m:IsA("Model") then pcall(hookChar, m) end
				end
			end
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl.Character then pcall(hookChar, pl.Character) end
			end
		end
	end)
	-- Poll: our recent hit targets that died → always show kill FX
	task.spawn(function()
		while not ST.isUnloaded do
			task.wait(0.12)
			local now = os.clock()
			for char, info in pairs(KillHL_Tracked) do
				local t = type(info) == "table" and info.t or info
				local pos = type(info) == "table" and info.pos or KillHL_LastPos[char]
				if type(t) ~= "number" or (now - t) > 6 then
					KillHL_Tracked[char] = nil
				else
					local dead = false
					pcall(function()
						local hum = char:FindFirstChildOfClass("Humanoid")
						if not hum or hum.Health <= 0 then dead = true end
						if not char.Parent then dead = true end
					end)
					if dead then
						KillHL_Tracked[char] = nil
						if not char:GetAttribute("CLL_HL_Done") then
							pcall(onVictimDied, char)
						end
						-- do NOT clear CLL_HL_Done to re-fire (that caused spam + stack pressure)
					elseif pos then
						KillHL_LastPos[char] = pos
						pcall(function()
							local h = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
							if h then KillHL_LastPos[char] = h.Position end
						end)
					end
				end
			end
		end
	end)
end)

-- janitor: never leave giant kill parts on the map
task.spawn(function()
	while not ST.isUnloaded do
		task.wait(2.5)
		pcall(function()
			for _, inst in ipairs(workspace:GetChildren()) do
				local n = tostring(inst.Name or "")
				if n:find("CLL_Kill", 1, true) then
					local age = inst:GetAttribute("CLL_FX_At")
					if type(age) ~= "number" then
						inst:SetAttribute("CLL_FX_At", os.clock())
					elseif (os.clock() - age) > 2.8 then
						pcall(function() inst:Destroy() end)
					end
				end
			end
		end)
	end
end)

local CLL_PendingGunName = nil
local CLL_PendingKillSound = false
local CLL_PendingHitSound = false
local CLL_PendingKillChar = nil

function playCustomSound(soundId, parent, vol)
	-- custom sounds fully stripped (user request)
	return
end

-- wallbang target: closest living head along look / silent aim, ignore walls


-- ======= FireServer hookfunction only (NOT global __namecall / __index) =======
-- FastCast.SimulateCast recurses Raycast (ActiveCast:198 <-> :610).
-- hookmetamethod(game, "__namecall"/"__index") adds a C frame on every Raycast
-- and every property read, which overflows that recursion. Early return does not
-- remove the frame. Silent rewrites the Fire packet here instead of Mouse.Hit.
local fsHooked = false
local fsOld = nil

function F.needNamecallHook()
	-- SUK needs the FireServer hook armed too: that is where the shot freeze
	-- is triggered (see installNamecallHook).
	return ST.isMultiSuk or ST.SilentAimEnabled or ST.NoSpreadEnabled
		or ST.HitSoundEnabled or ST.VREnabled or ST.VRHybridEnabled
end

function F.needIndexHook()
	-- never. Global __index is the same C-frame tax as __namecall inside SimulateCast.
	return false
end

local SHOTGUN_NAMES = { ["spas 12"] = true, ["spas12"] = true, ["spas-12"] = true, ["remington"] = true }
local function normToolName(t)
	return string.lower(tostring(t and t.Name or "")):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
end
function F.isShotgunTool(tool)
	if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then return false end
	return SHOTGUN_NAMES[normToolName(tool)] == true
end

-- Only shotguns. Direction = muzzle → Mouse.Hit (engine cursor), not a parallel camera ray.
_G.CLL_ShotgunCursorDir = function(origin)
	if typeof(origin) ~= "Vector3" then return nil end
	local ok, dir = pcall(function()
		local mouse = LocalPlayer:GetMouse()
		local hitPos = mouse and mouse.Hit and mouse.Hit.Position
		if typeof(hitPos) ~= "Vector3" then return nil end
		local cam = workspace.CurrentCamera
		if cam and (hitPos - cam.CFrame.Position).Magnitude < 8 then
			hitPos = cam.CFrame.Position + cam.CFrame.LookVector * 500
		end
		local d = hitPos - origin
		if d.Magnitude < 0.05 then return nil end
		return d.Unit
	end)
	if ok and typeof(dir) == "Vector3" then return dir end
	return nil
end

function F.nospreadShotgunNow()
	local char = LocalPlayer.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	return tool and F.isShotgunTool(tool) or false
end

function F.installNamecallHook()
	if fsHooked then return end
	if type(hookfunction) ~= "function" then
		warn("[CLL] hookfunction missing — global __namecall stays off (FastCast C stack)")
		return
	end
	local sample = FireRemote
	if not sample then
		pcall(function()
			local r = ReplicatedStorage:FindFirstChild("Remotes")
			sample = r and r:FindFirstChild("Fire")
			if sample then FireRemote = sample end
		end)
	end
	if not sample or typeof(sample.FireServer) ~= "function" then return end

	local old
	local busy = false
	old = hookfunction(sample.FireServer, function(self, ...)
		if busy then
			return old(self, ...)
		end
		local sn = self and self.Name
		-- checkcaller below returns early for our own SUK packets, so arm the
		-- shot freeze BEFORE that gate. Fire/Hit remotes from the executor keep
		-- the HRP still for a short window; no SUK edits needed.
		if ST.LocalInvisEnabled
			and (self == FireRemote or sn == "Fire") then
			local a2 = select(2, ...)
			if a2 == "Fire" or a2 == "Hit" then
				_G.CLL_FreezeUntil = os.clock() + 0.2
			end
		end
		local relevant = (self == FireRemote) or (self == SwingRemote) or (self == FxRemote)
			or (sn == "Fire") or (sn == "Swing") or (sn == "Fx")
		if not relevant then
			return old(self, ...)
		end
		if type(checkcaller) == "function" then
			local okc, mine = pcall(checkcaller)
			if okc and mine then
				return old(self, ...)
			end
		end
		busy = true
		local args = { ... }

		-- The game's own VR LocalScript fires VR_UPDATE with raw arm CFrames while
		-- VREnabled reads true. Replace both arm CFrames with neutral resting poses
		-- so other players never see forward extend / shake / exact hand tracking,
		-- while VR state (VR_INIT, head, rootpart) remains fully valid on server.
		if (self == FxRemote or sn == "Fx") and args[1] == "VR_UPDATE"
			and type(args[2]) == "table" and (ST.VREnabled or ST.VRHybridEnabled) then
			local ch = LocalPlayer.Character
			local hr0 = ch and ch:FindFirstChild("HumanoidRootPart")
			if hr0 then
				local p = {}
				for k, v in pairs(args[2]) do p[k] = v end
				p.VR_RIGHT_ARM_CFRAME = CLL_NativeVRArmCF("Right Arm") or (hr0.CFrame * CFrame.new(1.05, 0.4, 0))
				p.VR_LEFT_ARM_CFRAME = CLL_NativeVRArmCF("Left Arm") or (hr0.CFrame * CFrame.new(-1.05, 0.4, 0))
				args[2] = p
			end
		end

		if self == FxRemote and typeof(args[1]) == "string" and shouldBlockFx(args[1]) then
			busy = false
			return
		end
		if args[1] == "Fx" and shouldBlockFx(args[2]) then
			busy = false
			return
		end

		local isGunFire = (args[2] == "Fire" and typeof(args[3]) == "table")
			and (self == FireRemote or sn == "Fire" or _G.CLL_HasFirearm)
		if isGunFire then
			local payload = args[3]
			-- SUK head-TP must stay as sent. Silent was overwriting dir → cursor.
			local sukPacket = ST.isMultiSuk or _G.CLL_SUK_FIRING == true
			if not sukPacket then
				-- Invis: the real tool sits in the void / on the floor, so the vanilla
				-- origin is rejected. Re-origin at the ghost exactly like SUK head-TP.
				if not sukPacket and ST.LocalInvisEnabled and typeof(payload) == "table" then
					local o = payload.origin
					if typeof(o) ~= "Vector3" then o = _G.CLL_Muzzle or _G.CLL_CamPos end
					local co = LI_GetShotOrigin(o)
					if typeof(co) == "Vector3" then
						payload.origin = co
						-- keep the same aim point: from the ghost to the crosshair
						local target = _G.CLL_AimPos
						if typeof(target) ~= "Vector3" then
							local m = LocalPlayer:GetMouse()
							target = m and m.Hit and m.Hit.Position
						end
						if typeof(target) == "Vector3" then
							local d = target - co
							if d.Magnitude > 0.01 then payload.direction = d.Unit end
						end
					end
				end
				if ST.SilentAimEnabled and typeof(_G.CLL_AimPos) == "Vector3" and typeof(payload) == "table" then
					local origin = payload.origin
					if typeof(origin) ~= "Vector3" then origin = _G.CLL_Muzzle or _G.CLL_CamPos end
					-- Vanilla Fire payload is {velocity, bullet, origin, direction}.
					-- Extra keys (position/Position/Direction) can make a strict
					-- server validator drop the whole shot -> ammo gone, no fire.
					if typeof(origin) == "Vector3" then
						local d = _G.CLL_AimPos - origin
						if d.Magnitude > 0.01 then
							local unit = d.Unit
							payload.direction = unit
							payload.origin = origin
							_G.CLL_NoSpreadDir = unit
							_G.CLL_NoSpreadUntil = os.clock() + 0.05
						end
					end
				end
				if ST.NoSpreadEnabled and typeof(payload.direction) == "Vector3" and payload.direction.Magnitude > 1e-4 then
					local unit = payload.direction.Unit
					payload.direction = unit
					_G.CLL_NoSpreadDir = unit
					_G.CLL_NoSpreadUntil = os.clock() + 0.03
				end
			end
			local origin = payload.origin
			if typeof(origin) == "Vector3" then
				_G.CLL_PendingLocalShotOrigin = origin
			end
		end

		if args[2] == "Hit" then
			-- Never register / forward a hit on our own invis ghost.
			local hp = args[3]
			if type(hp) == "table" and CLL_IsGhostPart(hp.hit) then
				busy = false
				return
			end
			-- Do NOT rewrite the hit part here. The server compares the reported
			-- hit with the real bullet path; a fake head over a wall hit is
			-- rejected. The local cast itself is aimed in the BulletHandler hook.
			local q = _G.CLL_HitQueue
			if type(q) ~= "table" then q = {}; _G.CLL_HitQueue = q end
			q[#q + 1] = args[3]
			while #q > 24 do table.remove(q, 1) end
			if ST.HitSoundEnabled then
				CLL_PendingHitSound = true
			end
		end

		if self == SwingRemote or sn == "Swing" then
			local a1, a2, a3 = args[1], args[2], args[3]
			local part
			if a2 == "Hit" and typeof(a3) == "Instance" then part = a3
			elseif a1 == "Hit" and typeof(a2) == "Instance" then part = a2
			end
			if part then
				local q = _G.CLL_MeleeQueue
				if type(q) ~= "table" then q = {}; _G.CLL_MeleeQueue = q end
				q[#q + 1] = part
				while #q > 24 do table.remove(q, 1) end
			end
		end

		local r1, r2, r3, r4, r5, r6, r7, r8 = old(self, table.unpack(args))
		busy = false
		return r1, r2, r3, r4, r5, r6, r7, r8
	end)
	fsOld = old
	fsHooked = true
end

function F.uninstallNamecallHook()
	if not fsHooked then return end
	if fsOld and FireRemote and type(hookfunction) == "function" then
		pcall(function() hookfunction(FireRemote.FireServer, fsOld) end)
	end
	fsOld = nil
	fsHooked = false
end

function F.installIndexHook()
	-- intentionally empty: no global __index
end

function F.uninstallIndexHook()
end

function CLL_RefreshMetaHooks()
	if F.needNamecallHook() then
		pcall(F.installNamecallHook)
	else
		pcall(F.uninstallNamecallHook)
	end
end
_G.CLL_RefreshMetaHooks = CLL_RefreshMetaHooks
-- start with NO hooks (all relevant ST flags default false)
pcall(CLL_RefreshMetaHooks)

-- ======= LOCAL CAST REWRITE (BulletHandler.bullet) =======
-- Exactly one Lua call per pellet, BEFORE FastCast starts. Nothing is added to
-- the Raycast / SimulateCast recursion, so the C stack is untouched.
-- This is what makes silent/no-spread real: the game's own cast goes to the
-- aim point, so its own "Hit" packet is a genuine hit (damage), not a fake one.
do
	local okmod, modem = pcall(function()
		local modules = ReplicatedStorage:FindFirstChild("Modules")
		local bh = modules and modules:FindFirstChild("BulletHandler")
		return bh and require(bh) or nil
	end)
	if okmod and modem and type(modem.bullet) == "function" and type(hookfunction) == "function" then
		local oldBullet
		pcall(function()
		oldBullet = hookfunction(modem.bullet, function(self, data)
			if ST.isUnloaded then return oldBullet(self, data) end
			local savedOrigin = nil
			-- pcall: our logic must never be able to stop the shot itself
			pcall(function()
			if self and self.Gun ~= nil and typeof(data) == "table"
				and typeof(data.origin) == "Vector3" and typeof(data.direction) == "Vector3" then
				-- Every local cast (normal LMB, SUK, Dump Tube) plays the custom
				-- gun sound when enabled; not just the SUK path.
				pcall(playCustomGunSound, self.Gun)
				if ST.LocalInvisEnabled and LI.clone and self.Behaviour then
					pcall(function()
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						local ex = { LocalPlayer.Character, workspace.Cache }
						for _, g in ipairs(CLL_GhostExclusions()) do ex[#ex + 1] = g end
						rp.FilterDescendantsInstances = ex
						rp.IgnoreWater = true
						self.Behaviour.RaycastParams = rp
					end)
				end
				local origin = data.origin
				local dir = data.direction
				if dir.Magnitude > 1e-4 then
					local want = nil
					-- no SUK gate here (13.06 behaviour): this only affects local
					-- pellet casts, and SUK's deferred cosmetic cast is a local
					-- cast too - aiming it is what produced a genuine Hit
					if ST.SilentAimEnabled and typeof(_G.CLL_AimPos) == "Vector3" then
						-- same effect the v13.00 __index spoof had on Mouse.Hit,
						-- but applied once per pellet instead of per property read.
						-- FastCast accelerates the bullet down (workspace gravity),
						-- so aim the drop above the chosen part or a long shot
						-- lands on the neck/torso instead of the head.
						want = _G.CLL_AimPos
						local speed = tonumber(data.velocity) or 2000
						local t = (want - origin).Magnitude / math.max(speed, 1)
						-- lead the target: without it the shot goes where the
						-- player WAS and misses anyone who is moving
						local part = _G.CLL_AimPart
						if typeof(part) == "Instance" and part.Parent then
							local pv = part.AssemblyLinearVelocity
							if typeof(pv) == "Vector3" and pv.Magnitude > 0.5 then
								local lead = pv * t
								if lead.Magnitude > 6 then lead = lead.Unit * 6 end
								want = want + lead
							end
						end
						-- FastCast accelerates the bullet down (workspace gravity)
						want = want + Vector3.new(0, 0.5 * workspace.Gravity * t * t, 0)
					elseif ST.NoSpreadEnabled then
						-- Every pellet of the volley is cast in the same frame, so
						-- deriving each one from the CURSOR (not from pellet #1,
						-- which is a random cone direction) makes the whole volley
						-- land on the crosshair point. Drop is compensated.
						pcall(function()
							local m = LocalPlayer:GetMouse()
							local hp = m and m.Hit and m.Hit.Position
							if typeof(hp) ~= "Vector3" then return end
							local speed = tonumber(data.velocity) or 2000
							local t = (hp - origin).Magnitude / math.max(speed, 1)
							want = hp + Vector3.new(0, 0.5 * workspace.Gravity * t * t, 0)
						end)
					end
					if want then
						local d = want - origin
						if d.Magnitude > 0.05 then dir = d.Unit end
					end
					if ST.NoSpreadEnabled then
						_G.CLL_NoSpreadDir = dir
						_G.CLL_NoSpreadUntil = os.clock() + 0.03
					end
				end
				if ST.SilentAimEnabled and ST.SilentAimWallbang
					and typeof(_G.CLL_AimPos) == "Vector3"
					and typeof(_G.CLL_AimPart) == "Instance" and _G.CLL_AimPart.Parent then
					-- wallbang: start the real cast just in front of the target,
					-- so the wall between muzzle and target is never raycast.
					local aim = _G.CLL_AimPos
					local dd = aim - origin
					if dd.Magnitude > 1 then
						-- only when something really blocks the muzzle line.
						-- In the open the bullet keeps its normal visible flight
						-- instead of "teleporting" to the head.
						local blocked = false
						pcall(function()
							local rp = RaycastParams.new()
							rp.FilterType = Enum.RaycastFilterType.Exclude
							rp.FilterDescendantsInstances = { LocalPlayer.Character, workspace.Cache, _G.CLL_AimPart.Parent }
							rp.IgnoreWater = true
							blocked = workspace:Raycast(origin, dd, rp) ~= nil
						end)
						if blocked then
							-- restore after the cast: the gun modules reuse the same
							-- table for the Fire packet right after this call
							savedOrigin = origin
							data.origin = aim - dd.Unit * (math.max(0.5, tonumber(ST.SilentAimWallbangOffset) or 2.6))
						end
					end
				end
				-- Invis-only wallbang: same shift to head, forced because the wall
				-- test from the ghost origin is unreliable. Never runs normally.
				if ST.LocalInvisEnabled and ST.SilentAimEnabled and ST.SilentAimWallbang
					and typeof(_G.CLL_AimPos) == "Vector3"
					and typeof(_G.CLL_AimPart) == "Instance" and _G.CLL_AimPart.Parent then
					pcall(function()
						local aim = _G.CLL_AimPos
						local dd = aim - origin
						if dd.Magnitude > 1 then
							savedOrigin = origin
							data.origin = aim - dd.Unit * math.max(0.5, tonumber(ST.SilentAimWallbangOffset) or 2.6)
							local nOrigin = data.origin
							local nt = (aim - nOrigin).Magnitude
								/ math.max(tonumber(data.velocity) or 2000, 1)
							local nWant = aim + Vector3.new(0, 0.5 * workspace.Gravity * nt * nt, 0)
							local nd = nWant - nOrigin
							if nd.Magnitude > 1e-4 then dir = nd.Unit end
						end
					end)
				end
				data.direction = dir
				data.Direction = dir
				if self.Behaviour and (ST.SilentAimEnabled or ST.NoSpreadEnabled) then
					pcall(function() self.Behaviour.SpreadAngle = Vector2.zero end)
				end
			end
			end)
			_G.CLL_CastCount = (_G.CLL_CastCount or 0) + 1
			local ret = oldBullet(self, data)
			-- u0.bullet in the dump REBUILDS self.Behaviour.RaycastParams AFTER our
			-- earlier override and then calls Cast:Fire(..., self.Behaviour). Rewrite
			-- the exclusion right after oldBullet so the live cast ignores the ghost.
			if ST.LocalInvisEnabled then
				pcall(function()
					if self and self.Behaviour then
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						local ex = { LocalPlayer.Character, workspace.Cache, workspace.CurrentCamera }
						for _, g in ipairs(CLL_GhostExclusions()) do ex[#ex + 1] = g end
						rp.FilterDescendantsInstances = ex
						rp.IgnoreWater = true
						rp.CollisionGroup = "RAYCAST"
						self.Behaviour.RaycastParams = rp
					end
				end)
			end
			-- FastCast snapshots Behaviour.RaycastParams inside Cast:Fire, which
			-- oldBullet calls after setting its own params. Overwrite right there.
			pcall(function()
				local cast = self and self.Cast
				if cast and type(cast.Fire) == "function" and not cast._cllGhostHook then
					local origFire = cast.Fire
					cast.Fire = function(...)
						if ST.LocalInvisEnabled and self.Behaviour then
							pcall(function()
								local rp = RaycastParams.new()
								rp.FilterType = Enum.RaycastFilterType.Exclude
								local ex = { LocalPlayer.Character, workspace.Cache, workspace.CurrentCamera }
								for _, g in ipairs(CLL_GhostExclusions()) do ex[#ex + 1] = g end
								rp.FilterDescendantsInstances = ex
								rp.IgnoreWater = true
								rp.CollisionGroup = "RAYCAST"
								self.Behaviour.RaycastParams = rp
							end)
						end
						return origFire(...)
					end
					cast._cllGhostHook = true
				end
			end)
			if savedOrigin ~= nil then data.origin = savedOrigin end
			return ret
		end)
		end)
		rawset(_G, "CLL_BulletHookInstalled", oldBullet ~= nil)
	end
end

-- ======= FX DISPATCH FILTER (no global BindableEvent hook) =======
-- v13.00 hooked __namecall/__index. v13.01 hooked BindableEvent.Fire, which is
-- one shared C method for every BindableEvent in the game. This wraps the
-- Helper.Event dispatcher callbacks instead (plain Lua closures): one extra
-- frame per Fx event, never inside Raycast/SimulateCast.
do
	local hooked = {}
	local origFns = {}
	local installed = false
	local function hookOne(fn)
		if type(fn) ~= "function" or hooked[fn] then return false end
		hooked[fn] = true
		local old
		local ok = pcall(function()
			old = hookfunction(fn, function(...)
				local a1, a2, a3 = ...
				local varargs = { ... }
				if not ST.isUnloaded and (ST.AntiCamShakeEnabled or ST.NoRecoilEnabled)
					and a1 == "Fx" and shouldBlockFx(a2) then
					-- Camera-only Fx (Camera Shake / Fov / Shove) carry no Instance,
					-- so they are safe to swallow. Events that reference another player's
					-- model/tool must pass through: dropping those broke their Gun Base
					-- with "attempt to index nil with GetAttribute".
					local foreign = false
					pcall(function()
						local args = varargs
						for i = 3, #args do
							if typeof(args[i]) == "Instance" then
								local m = args[i]:FindFirstAncestorOfClass("Model")
								if m and m ~= LocalPlayer.Character then foreign = true end
							end
						end
					end)
					if not foreign then return end
				end
				if not ST.isUnloaded and ST.LocalInvisEnabled and not ST.isMultiSuk and not _G.CLL_SUK_FIRING and a1 == "Fx" and a2 == "Fire Bullet" then
					pcall(function()
						local payload
						for i = 3, #varargs do
							if type(varargs[i]) == "table" and typeof(varargs[i].origin) == "Vector3" then
								payload = varargs[i]
								break
							end
						end
						if payload then
							local co = LI_GetShotOrigin(payload.origin)
							if typeof(co) == "Vector3" then
								payload.origin = co
								local target = (ST.SilentAimEnabled and typeof(_G.CLL_AimPos) == "Vector3")
									and _G.CLL_AimPos or nil
								if typeof(target) ~= "Vector3" then
									local m = LocalPlayer:GetMouse()
									target = m and m.Hit and m.Hit.Position
								end
								if typeof(target) == "Vector3" then
									local d = target - co
									if d.Magnitude > 0.01 then payload.direction = d.Unit end
								end
							end
						end
					end)
				end
				return old(...)
			end)
		end)
		if ok then origFns[fn] = old else hooked[fn] = nil end
		return ok
	end
	F.refreshFxFilter = function()
		for fn, old in pairs(origFns) do
			pcall(function() hookfunction(fn, old) end)
		end
		table.clear(hooked)
		table.clear(origFns)
		installed = false
		return F.installFxFilter()
	end
	F.installFxFilter = function()
		if installed then return true end
		if type(getconnections) ~= "function" or type(hookfunction) ~= "function" then return false end
		local ps = LocalPlayer:FindFirstChild("PlayerScripts")
		local Helper = ps and ps:FindFirstChild("Helper")
		if not Helper then return false end
		local ok, conns = pcall(getconnections, Helper.Event)
		if not ok or type(conns) ~= "table" then return false end
		-- Argument-based filter: safe on every Helper dispatcher, so no need to
		-- guess which connection is the Fx one.
		local any, cnt = false, 0
		for _, c in ipairs(conns) do
			local fn = c and (c.Function or c["function"])
			if hookOne(fn) then any = true; cnt += 1 end
		end
		_G.CLL_FxFilterHooked = cnt
		installed = true
		return true
	end
	task.spawn(function()
		for _ = 1, 20 do
			if ST.isUnloaded or F.installFxFilter() then break end
			task.wait(0.5)
		end
	end)
end

-- camera / muzzle caches OUTSIDE hooks (for __index UnitRay + silent rewrite)
task.spawn(function()
	while not ST.isUnloaded do
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam then
				_G.CLL_Cam = cam
				_G.CLL_CamPos = cam.CFrame.Position
				_G.CLL_CamLook = cam.CFrame.LookVector
			end
			_G.CLL_FireRemote = FireRemote
			local char = LocalPlayer.Character
			local tool = char and char:FindFirstChildOfClass("Tool")
			local fp = tool and tool:FindFirstChild("Firepoint", true)
			if fp then _G.CLL_Muzzle = fp.WorldPosition end
		end)
		task.wait(0.03)
	end
end)

-- drain hit/melee queues outside namecall
task.spawn(function()
	while not ST.isUnloaded do
		task.wait(0.03)
		if CLL_PendingHitSound then
			CLL_PendingHitSound = false
			if ST.HitSoundEnabled then pcall(playCustomHitSound) end
		end
		local o = _G.CLL_PendingLocalShotOrigin
		if typeof(o) == "Vector3" then
			_G.CLL_PendingLocalShotOrigin = nil
			pcall(markLocalShot, o)
		end
		local hq = _G.CLL_HitQueue
		if type(hq) == "table" and #hq > 0 then
			local batch = hq
			_G.CLL_HitQueue = {}
			for i = 1, #batch do
				local inst = batch[i]
				pcall(function()
					if not inst then return end
					local model = nil
					local function modelOf(obj)
						if typeof(obj) ~= "Instance" then return nil end
						if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then return obj end
						local m = obj:FindFirstAncestorOfClass("Model")
						if m and m:FindFirstChildOfClass("Humanoid") then return m end
						if obj.Parent and obj.Parent:IsA("Model") and obj.Parent:FindFirstChildOfClass("Humanoid") then
							return obj.Parent
						end
						return nil
					end
					if typeof(inst) == "Instance" then
						model = modelOf(inst)
					elseif type(inst) == "table" then
						model = modelOf(inst.hit or inst.Hit or inst.part or inst.Part or inst.instance or inst.Instance)
					end
					if model and markKillCandidate then
						markKillCandidate(model)
						lastLocalShotAt = os.clock()
					end
				end)
			end
		end
		local mq = _G.CLL_MeleeQueue
		if type(mq) == "table" and #mq > 0 then
			local batch = mq
			_G.CLL_MeleeQueue = {}
			for i = 1, #batch do
				local part = batch[i]
				pcall(function()
					if typeof(part) ~= "Instance" then return end
					local model = part:IsA("Model") and part or part:FindFirstAncestorOfClass("Model")
					if model and model:FindFirstChildOfClass("Humanoid") and markKillCandidate then
						markKillCandidate(model)
						lastMeleeAt = os.clock()
					end
				end)
			end
		end
	end
end)

-- silent aim position outside __namecall
-- NO scan when empty hands / Combat / Uber Combat (that was the freeze)
task.spawn(function()
	while not ST.isUnloaded do
		if not ST.SilentAimEnabled then
			_G.CLL_HasFirearm = false
			_G.CLL_AimPart = nil
			_G.CLL_AimPos = nil
			_G.CLL_AimChar = nil
			task.wait(0.15)
		elseif not silentAimLocalGun() then
			_G.CLL_HasFirearm = false
			_G.CLL_AimPart = nil
			_G.CLL_AimPos = nil
			_G.CLL_AimChar = nil
			task.wait(0.1)
		else
			_G.CLL_HasFirearm = true
			local ok, part = pcall(GetClosestAimPartInFOV)
			if ok and part and part.Parent then
				_G.CLL_AimPart = part
				_G.CLL_AimPos = part.Position
				_G.CLL_AimChar = part.Parent
				_G.CLL_AimAt = os.clock()
			else
				-- keep last lock ~0.12s so shots mid-strafe still land
				if type(_G.CLL_AimAt) == "number" and (os.clock() - _G.CLL_AimAt) < 0.22 and typeof(_G.CLL_AimPos) == "Vector3" then
					-- retain
				else
					_G.CLL_AimPart = nil
					_G.CLL_AimPos = nil
					_G.CLL_AimChar = nil
				end
			end
			-- refresh muzzle each tick for accurate silent direction
			pcall(function()
				local char = LocalPlayer.Character
				local tool = char and char:FindFirstChildOfClass("Tool")
				local fp = tool and tool:FindFirstChild("Firepoint", true)
				if fp then _G.CLL_Muzzle = fp.WorldPosition end
			end)
			task.wait(0.02)
		end
	end
end)

-- kill highlight pending: only track / play if already dead (never FX on living hits)
RunService.Heartbeat:Connect(function()
	if ST.isUnloaded then return end
	if CLL_PendingKillChar then
		local model = CLL_PendingKillChar
		CLL_PendingKillChar = nil
		local dead = false
		pcall(function()
			local hum = model and model:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then dead = true end
		end)
		if dead then
			pcall(onVictimDied, model)
		elseif markKillCandidate then
			pcall(markKillCandidate, model)
		end
	end
end)

-- hard anti-camera-shake — NEVER touch camera while seated (free vehicle look)
local lastCamCF = nil
function F.CLL_IsSeated()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return false end
	local seated = false
	pcall(function()
		if hum.Sit then seated = true end
		if hum.SeatPart then seated = true end
		if hum:GetState() == Enum.HumanoidStateType.Seated then seated = true end
	end)
	return seated
end
_G.CLL_IsSeated = CLL_IsSeated

-- Dump: VehicleCamera arms when CameraSubject is VehicleSeat (Custom/Follow).
-- Force subject back to Humanoid while seated → ClassicCamera, no body-yaw follow.
-- No Scriptable lock, no custom mouse cam.
RunService:BindToRenderStep("CLL_FreeSeatCam", (Enum.RenderPriority.Last.Value or 2000) + 600, function()
	if ST.isUnloaded or ST.LocalInvisEnabled then return end
	if not F.CLL_IsSeated() then return end
	local cam = workspace.CurrentCamera
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (cam and hum) then return end
	local sub = cam.CameraSubject
	if sub and (sub:IsA("VehicleSeat") or sub:IsA("Seat")) then
		pcall(function() cam.CameraSubject = hum end)
	end
	-- VehicleCamera can re-bind the subject after us; force it every frame, late.
	pcall(function() cam.CameraSubject = hum end)
	if cam.CameraType ~= Enum.CameraType.Custom then
		pcall(function() cam.CameraType = Enum.CameraType.Custom end)
	end
end)


-- Normal (non-VR) vehicle camera: game re-binds CameraSubject/CameraType in its
-- own camera step. Watch the properties so we win regardless of frame order.
do
	local watchConn, watchTypeConn = nil, nil
	local function applyFreeSeat()
		if ST.isUnloaded or ST.LocalInvisEnabled or not F.CLL_IsSeated() then return end
		local cam = workspace.CurrentCamera
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if not cam or not hum then return end
		if cam.CameraSubject ~= hum then pcall(function() cam.CameraSubject = hum end) end
		if cam.CameraType ~= Enum.CameraType.Custom then pcall(function() cam.CameraType = Enum.CameraType.Custom end) end
	end
	local function bindWatch()
		if watchConn then watchConn:Disconnect() end
		if watchTypeConn then watchTypeConn:Disconnect() end
		local cam = workspace.CurrentCamera
		if not cam then return end
		watchConn = cam:GetPropertyChangedSignal("CameraSubject"):Connect(function() task.defer(applyFreeSeat) end)
		watchTypeConn = cam:GetPropertyChangedSignal("CameraType"):Connect(function() task.defer(applyFreeSeat) end)
	end
	bindWatch()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindWatch)
	LocalPlayer.CharacterAdded:Connect(function() task.defer(bindWatch) end)
end

-- vehicle cam: free. AntiShake skips when seated / Follow.
RunService:BindToRenderStep("CLL_AntiShake", Enum.RenderPriority.Camera.Value + 10, function()
	if ST.isUnloaded then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	if F.CLL_IsSeated() or cam.CameraType == Enum.CameraType.Follow then
		return
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if ST.AntiCamShakeEnabled or ST.NoRecoilEnabled then
		if char then
			pcall(function()
				char:SetAttribute("VR_CAMERA_RECOIL", Vector3.zero)
				char:SetAttribute("CameraShake", Vector3.zero)
				char:SetAttribute("CameraPunch", Vector3.zero)
				char:SetAttribute("Recoil", Vector3.zero)
			end)
			if hum then
				pcall(function()
					hum.CameraOffset = Vector3.zero
				end)
			end
		end
		if ST.CameraFOVLocked then
			pcall(function()
				local want = ST.CameraFOVValue or 70
				if math.abs((cam.FieldOfView or 70) - want) > 0.25 then
					cam.FieldOfView = want
				end
			end)
		end
	elseif ST.CameraFOVLocked then
		pcall(function()
			local want = ST.CameraFOVValue or 70
			if math.abs((cam.FieldOfView or 70) - want) > 0.25 then
				cam.FieldOfView = want
			end
		end)
	end
	-- AntiFlash: throttle
	if ST.AntiFlashEnabled then
		_G.CLL_AF_ACC2 = (_G.CLL_AF_ACC2 or 0) + 1
		if _G.CLL_AF_ACC2 >= 6 then
			_G.CLL_AF_ACC2 = 0
			pcall(function()
				local pg = LocalPlayer:FindFirstChild("PlayerGui")
				if not pg then return end
				local vfx = pg:FindFirstChild("VFXRuntimeScreenFX")
				if vfx then
					local flash = vfx:FindFirstChild("Flash")
					if flash and flash:IsA("GuiObject") then
						flash.Visible = false
						flash.BackgroundTransparency = 1
					end
				end
			end)
		end
	end
	if ST.NoBlurEnabled then
		_G.CLL_NB_ACC = (_G.CLL_NB_ACC or 0) + 1
		if _G.CLL_NB_ACC >= 4 then
			_G.CLL_NB_ACC = 0
			pcall(F.CLL_StripBlur)
		end
	end
end)

function F.CLL_StripBlur()
	local Lighting = game:GetService("Lighting")
	for _, fx in ipairs(Lighting:GetChildren()) do
		pcall(function()
			if fx:IsA("BlurEffect") then
				fx.Enabled = false
				fx.Size = 0
			elseif fx:IsA("DepthOfFieldEffect") then
				fx.Enabled = false
				fx.FarIntensity = 0
				fx.NearIntensity = 0
				fx.FocusDistance = 0
				fx.InFocusRadius = 0
			elseif fx:IsA("SunRaysEffect") then
				-- leave sun rays; only blur/DoF
			end
		end)
	end
	-- some games parent blur under Camera
	local cam = workspace.CurrentCamera
	if cam then
		for _, fx in ipairs(cam:GetChildren()) do
			pcall(function()
				if fx:IsA("BlurEffect") then
					fx.Enabled = false
					fx.Size = 0
				elseif fx:IsA("DepthOfFieldEffect") then
					fx.Enabled = false
					fx.FarIntensity = 0
					fx.NearIntensity = 0
				end
			end)
		end
	end
end

-- catch blur instances added while feature is on
pcall(function()
	local Lighting = game:GetService("Lighting")
	table.insert(Connections, Lighting.ChildAdded:Connect(function(fx)
		if not ST.NoBlurEnabled or ST.isUnloaded then return end
		task.defer(function()
			pcall(function()
				if fx:IsA("BlurEffect") then fx.Enabled = false; fx.Size = 0 end
				if fx:IsA("DepthOfFieldEffect") then
					fx.Enabled = false
					fx.FarIntensity = 0
					fx.NearIntensity = 0
				end
			end)
		end)
	end))
end)



-- NoSpread / NoRecoil / AntiCamShake are now served by:
--   * BulletHandler.bullet hook  -> pellet direction (real local cast)
--   * Fx dispatch filter        -> Camera Shake / Shake Alt / Fov / Shove
-- No BindableEvent.Fire hook: it is one shared C method for every BindableEvent
-- in the game, and that is exactly the kind of global wrapper that turns the
-- FastCast Raycast recursion into a C stack overflow.

-- custom kill/hit/gun sounds removed


--// ============== UI FRAMEWORK ==============
local ThemeDark = {
	Bg = Color3.fromRGB(10, 10, 12), Panel = Color3.fromRGB(16, 16, 20), Row = Color3.fromRGB(24, 24, 30),
	Stroke = Color3.fromRGB(38, 40, 50), Text = Color3.fromRGB(240, 242, 248), Dim = Color3.fromRGB(110, 114, 130),
	Off = Color3.fromRGB(32, 32, 40), OnTrack = Color3.fromRGB(55, 120, 255), Knob = Color3.fromRGB(255, 255, 255),
	TabOn = Color3.fromRGB(28, 32, 44), Accent = Color3.fromRGB(55, 120, 255),
}
local ThemeLight = {
	Bg = Color3.fromRGB(245, 246, 250), Panel = Color3.fromRGB(255, 255, 255), Row = Color3.fromRGB(236, 238, 244),
	Stroke = Color3.fromRGB(210, 214, 224), Text = Color3.fromRGB(22, 24, 32), Dim = Color3.fromRGB(100, 106, 120),
	Off = Color3.fromRGB(220, 224, 232), OnTrack = Color3.fromRGB(55, 120, 255), Knob = Color3.fromRGB(255, 255, 255),
	TabOn = Color3.fromRGB(228, 232, 242), Accent = Color3.fromRGB(55, 120, 255),
}
local Theme = {}
for k, v in pairs(ThemeDark) do Theme[k] = v end
ST.ThemeLight = false

local CosmeticColorCustom = Color3.fromRGB(55, 120, 255)
local CosmeticUseCustom = true
local watermarkMain, watermarkBinds, watermarkWorld = nil, nil, nil

local UIRefs = { window = nil, logoLabel = nil, sidebar = nil, header = nil }
local ThemeSubscribers = {}
function subscribeTheme(fn) ThemeSubscribers[#ThemeSubscribers + 1] = fn end

function F.accentFromHSV()
	local h = tonumber(ST.AccentH) or 220
	local s = tonumber(ST.AccentS) or 0.78
	local v = tonumber(ST.AccentV) or 1
	local col = Color3.fromHSV(math.clamp(h, 0, 360) / 360, math.clamp(s, 0, 1), math.clamp(v, 0, 1))
	Theme.Accent = col
	Theme.OnTrack = col
	ST.MenuGridColor = col
	CosmeticColorCustom = col
	fireTheme()
	pcall(function() if rebuildMenuGrid and ST.MenuGridEnabled then rebuildMenuGrid() end end)
	return col
end

function fireTheme()
	Theme.OnTrack = Theme.Accent
	for i = 1, #ThemeSubscribers do pcall(ThemeSubscribers[i]) end
	pcall(function() if applyMenuFrameStrokeGradients then applyMenuFrameStrokeGradients() end end)
end


function F.repaintThemeTree(root)
	if not root then return end
	pcall(function()
		local function walk(o)
			if not o then return end
			if o:GetAttribute("NoTheme") then return end
			local role = o:GetAttribute("CLL_ThemeRole")
			if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
				if role == "dim" or (not role and o.TextSize and o.TextSize <= 12) then
					o.TextColor3 = Theme.Dim
				else
					-- force readable body text
					local tc = o.TextColor3
					local lum = tc.R * 0.3 + tc.G * 0.59 + tc.B * 0.11
					if ST.ThemeLight then
						if lum > 0.55 then o.TextColor3 = Theme.Text end
					else
						if lum < 0.45 then o.TextColor3 = Theme.Text end
					end
				end
			end
			if o:IsA("UIStroke") then
				-- don't wipe frame stroke gradients
				if not ST.MenuFrameStrokeGradEnabled and not o:FindFirstChild("CLL_StrokeGrad") then
					pcall(function() o.Color = Theme.Stroke end)
				end
			end
			if o:IsA("Frame") or o:IsA("CanvasGroup") then
				if role == "bg" or o == UIRefs.window then
					o.BackgroundColor3 = Theme.Bg
				elseif role == "panel" then
					o.BackgroundColor3 = Theme.Panel
				elseif role == "row" then
					o.BackgroundColor3 = Theme.Row
				elseif o.BackgroundTransparency < 0.85 then
					local bg = o.BackgroundColor3
					local lum = bg.R * 0.3 + bg.G * 0.59 + bg.B * 0.11
					if ST.ThemeLight and lum < 0.22 then
						o.BackgroundColor3 = Theme.Panel
					elseif (not ST.ThemeLight) and lum > 0.82 then
						o.BackgroundColor3 = Theme.Panel
					end
				end
			end
			for _, ch in ipairs(o:GetChildren()) do walk(ch) end
		end
		walk(root)
	end)
end

function applyThemeMode(light, animate)
	-- light theme removed
	ST.ThemeLight = false
	if light then return end
	local srcT = light and ThemeLight or ThemeDark
	-- keep accent from current
	local accent = Theme.Accent
	if animate then
		local from = {}
		for k, v in pairs(Theme) do
			if typeof(v) == "Color3" then from[k] = v end
		end
		local t0 = os.clock()
		local dur = 0.35
		local conn
		conn = RunService.RenderStepped:Connect(function()
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			a = a * a * (3 - 2 * a) -- smoothstep
			for k, goal in pairs(srcT) do
				if typeof(goal) == "Color3" and from[k] then
					Theme[k] = from[k]:Lerp(goal, a)
				elseif typeof(goal) == "Color3" then
					Theme[k] = goal
				end
			end
			Theme.Accent = accent
			Theme.OnTrack = accent
			fireTheme()
			-- repaint common roots
			pcall(function()
				if UIRefs.window then UIRefs.window.BackgroundColor3 = Theme.Bg; F.repaintThemeTree(UIRefs.window) end; if gui then F.repaintThemeTree(gui) end
			end)
			if a >= 1 then
				conn:Disconnect()
				for k, goal in pairs(srcT) do Theme[k] = goal end
				Theme.Accent = accent
				Theme.OnTrack = accent
				fireTheme()
			end
		end)
	else
		for k, goal in pairs(srcT) do Theme[k] = goal end
		Theme.Accent = accent
		Theme.OnTrack = accent
		fireTheme()
		pcall(function()
			if UIRefs.window then UIRefs.window.BackgroundColor3 = Theme.Bg; F.repaintThemeTree(UIRefs.window) end; if gui then F.repaintThemeTree(gui) end
		end)
	end
end

local DESIGN_W, DESIGN_H = 920, 560
new = function(c, p, ch) local o = Instance.new(c); for k, v in pairs(p or {}) do o[k] = v end; for _, x in ipairs(ch or {}) do x.Parent = o end; return o end
corner = function(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
round = function() return new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) end
stroke = function(c, t) return new("UIStroke", { Color = c or Theme.Stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
label = function(p)
	p.BackgroundTransparency = 1
	p.Font = p.Font or Enum.Font.Gotham
	p.TextColor3 = p.TextColor3 or Theme.Text
	p.TextSize = p.TextSize or 15
	p.TextXAlignment = p.TextXAlignment or Enum.TextXAlignment.Left
	local langKey = p.LangKey
	p.LangKey = nil
	local isDim = (p.TextColor3 == Theme.Dim)
	local o = new("TextLabel", p)
	if type(langKey) == "string" and langKey ~= "" then
		o:SetAttribute("CLL_LangKey", langKey)
	end
	if isDim then
		o:SetAttribute("CLL_ThemeRole", "dim")
	else
		o:SetAttribute("CLL_ThemeRole", "text")
	end
	return o
end
function tween(o, t, p)
	if typeof(o) ~= "Instance" then return end
	pcall(function() TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), p):Play() end)
end
function spaced(t) return (t:upper():gsub("(.)", "%1 "):gsub(" $", "")) end

local ICON_IDLE = Color3.fromRGB(155, 165, 190) -- единый цвет/яркость всех иконок
local CLL_IconB64 = {
	combat = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKCwTQ7TffAAAHHUlEQVR42u1cz2saTxTfBmEPEStbFtnGgiQLuQRzCqFSaGsCoSk9FS/iweLBnGxuXkSQ0Jun5uJRsJA/QCI0JJGSxhAiCdtTCoYYtBtisqaGFLakdL8Hv1Z3dmZ0fykBPyd3d+bN583OjzfvvZUghhhiCJPAsuvrjYYgFApu96C5aIDbXalI/6NSYdlB81GNQkHqwPr6oPmohiB0KtBomNXOA7MESxLQkEktjZilQL8wVGDQsBgrzm53Oufnp6efPAGf7OyUSoXC3h7P1+uDVhoKmg4ENjaq1bs7CYO7O57P50Mhp3PQfDtgty8u7u5KKnF4GAxarYPmTpBkJHJ6qpZ8C6VSPG6zDYz86Gg8XqtpJd82M2IxkhwAfY/n6Egv+RY4rs/mHkWlUkaRb2F1laL6RJ+mi0Wj6Tffg5b5oNpCCQRSqdFR9HNBKJe3t/f3Ly5OTn7/rtcJgqJIkmEmJmZm5uZcLlw///q1tPTpk6m9v7AgiqgeFMVczudzOEaQu7vFwjB+fzaLk7GwYCL95WVU07VaIkHTvcpxOkMhnkepsLzc594XxWSyd/ItUFQs1mj08S0EAnD66bR68i2w7NoaXIVAwGD6NtvtLayhaNSiyxwkyXAY1jG3t9q7BQKK4jhlI2dnk5NGSJ+cPDtTSi8WDdwXVldhq/b4uFHyx8dhHZRKGSTe7YbRN9YIs9lgKng8BogmSaXoszPjer+F8XHlQDo6wm2ZPSIWU05dY8Y+iMlJ5XSOx3UKtdna/rUWwmEz6BMEQUSjYFu1mk5TOx4HRa6tdRc5Nub3ZzLHx03nliBwXCYTDDJMt3oWSzoNtheJ6KBvtZZKcnGNRjcvJ8t++HB9LUEgCOl0t9o0DQ6j01O7XbMCwSBIIhbDK5xMog21JlZW8Ot7MgnW8Ps1K3B4KBfF87jGez0ncBxul6Vp8Ji6u6uRvtMJNh0KoUu/eNH7+ZjnvV60pEQCLK/RrAiF5GJEEe3NoWmYOYBTAU1KOQ80mnb5vFxMNosqCbeV8CgW0V6hXE5ednNzRL0LlKLAIwd6Mq2sqKUvSZKUTKLk+Xzg+9Jg2E1NyZ2EgoBax1lWC31JEkWXCy7R4bi66ix5dzc1heKJfDVPn8ot/XL58hJeEr+0okGS797Bn1xelsud1xbL/LxqBUBLcGvrzx9YOYZ580abAgQRiYyNwe7//bu9Lb8zPa1aAXDPPDiAl1tY0H7wsNufP4c/2d+XXyvd9RAFmnHd1rh79kxe8OQELmBuTit9giCIV6/g9y8uwFbacxERd+6M68KAmsLqF9BOHB/DpTIMrhY07iyP6yqBGijycKpaCAJcKkXh67Xjzg/aRPBjGRUmBcOpaqFN7s3Nw4fNX//mgD73SL/RXhH/KfD1K74K6v3oC9mhandb2b5/Vyjw/n21iquCOoehtrfegGoTf+qrVpeWFAqUSq9f7+2h+3NiAn4ftT/0hm/f4PfRx8+bm1zu5UtUvQ5sbsrn/du38HJ+v55VKBiESwXNuZ0dFE/kTlypyK9nZ+Hlvnz5+VNr/9frnz/Dn8zMyK9LJdUKcJz82uuF2+Q/fnz8qFWBbPb8HHbfYgH390JBtXDQnL66cjjgJV2ubgd5FFA+CoaRb484cxoJu71alTfn86HKKj0JvWBlBSUPnFeaDjQEsbEhF5PLoUparerjlhyHJpXNysvm8xroE0QgIBcjiriDOCrmBQfuUO90gkMS5w3BgKbBZhMJdGmvt3cV8G4V0BsiSZpzW8AclFoN75LqzbQuFnFSlM6Ew0ON9AlicRFsHO1JaDbezT8hiskkPslG6c5HbXY9wG4HU2lw86AJlk2n4WeE6+tEAuWHaNcGQ6+lkq6sokgEpJFOdze8GSYYzGQ4ruVePz7OZPx++AG+EySpDLvqDHGQpNLjGY3qEolBOAy2VanojsUpQxz9DDFp9Tl1YHRUmdjUryAfxxmSy+XxKCdkf8KshuVxwfKzzA90r64a1j8UBbN1zE01wNlKGkDT8GSPcFjfKLVYolF4sofh6ZiodJu1Ne1fZ9C0Mqza7BjD020IAp3w1GjEYupfN02jIpompp2hU854Xk0+NE0nEqiQoIkpZwTRLekvm/X7GQZtaoyMOBw+Xy5nZNKf4WmX9Xq5vLV1cHBycn7eTrucmHA4Zme9Xpfr0SN03T6kXRIEatPRD/w5wVBQFCyHSx9Sqb6lHjfhdhv3Ho6ODMnNUguSjMXwUZ1eUKvF4wbkZWmFzRaPgyk5veP0NBIZyLcDclitwSCY19Idu7uLizoygYyH0xkK5fM83+0joGp1YyMQMG69MfgDQYp6/PjpU4+HZcEw7dZWpcJxm5vVqnZvdh8UaGP4LeVQgXsC0xS4uem8Mu/7SdMUkMed23HdewOW7fxTgHv6vwaFgiA0Guvr9/A/DYYY4t7gP8LTQwRDwyLTAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTI3VDEwOjExOjA0KzAwOjAwAXcY7AAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0yN1QxMDoxMTowNCswMDowMHAqoFAAAAAASUVORK5CYII=",
	movement = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKCjTvLzYyAAAEoElEQVR42u1aTUgbQRgdzcogQgiBNKSIiC5oKOyhVughpQWR/uipIOJN8ODFi5cKItIiBWlBkF56EPSm9OBFU4IIbRGkh7SQS5pCVETQkFZxVdrVRKcHaU12ombeLG2w844T8r6f+eabN7NDiIKCgoKCgoKCgoKCwh/oejhsmqxIPH9eXm5neP262H+fwjQTiadPDcMR9w1jY0PE+NFRR4edw+uNRsVCYIwxy+rpoVQ6gOVlUcOm6fPZWWprLUs8BMYiEdEQXPaBFy8qK8UoKL12bX7+5CR3bHe3ouLuXfH06Xom8+GD1AwUX/25ePbMzqNpU1MIk2W1t0sFEA5jZmtr7Uw+H5aMdNrtlghA11MpxGw06vXauTo6jo4QrpkZTSvWX24N7Ozs7yOTeP26xzM/nz+WSFB65444V2NjOh2NSszCwgKSN8bu3bMzURqPYyUZDEoE4Pcnk4jZlZWaGjtXSwvWUBcXpfaEUCiTQcwuLfHV292NzefkpEQAhExOYmb5fVnTlpYQpkwmFJIIgNLFRcTswQG/EtDOlkz6/RIhBINY9cbjfPW2tmLzubBwmZeu83/6/n1n5+HDsjLRwH2+8vL37xnLHVtdDQRu3RJPYn19KvXpEzwHFRVv3iB5K6RQ0c6WSuk6HAAhbnc6jZh1UqGurV3UUF3kQhwefvvW3s4fWS6DkwrV45FUqMPD2ALkFSqlc3MIk6RCpXRtDTNbMgq1qWl7GzFbSKF2dmJ7/HkK1XW5+4RsbZmmUwr161e/v7lZnEtaob57h+SthBRqXd36OmJWKdQ8SCpUbF8uIYVaVYWthCuqUDs7sfmcmZEqo8HB42PEbKE7VEzeMZYr74raB3Lx8WMweOOGeOC3b3/5Eo/nj2WzbW1IEjXt7VuJOXBOodbXYwWZTJ4VpLDOJGRv78mTbBYJ/OXL/IZqmru7SAo9Ho9HIgBCDg+Pj5H/UerKK9myMnGhTgghJyf5Ql0QbvfmJlZCgUA+U13djx8I08rK2Q26cAY0LRy2O1IMstm2tq2t/LEHD0Sv8k8Rifz8Cee/vx8TFGNjvKBwoo0KwjCwvhGL8RvZ48eY+7OzsPuUxmKIScviP+AFAmLf4n5jc7O6Gg4AvW7s7uZTgYk5y5IQc/fvY9UfifDV39ODpWJiAna/uhprnhsbfM9qasJWUjQqcaDBvp0x9uiRncntxo6UpilxpBwawtwfGbEzadrYGMKUyfT3w+4bBnatEovx1ypOrqQiQWkigZi0rIYGO5euYxdbyaTExZbo043f6O3lUzE9jaWiqwt2v6sL6xjT03zHGBjAUjE6CrvvnPIk5OZNLBWfP8PN08nLD68XkyHb2xLviJxUnq9eIUyM9fXB7geDWMcoGeWJvLoqIeU5MYHlrESUZyiEPhm7csoTPcNJKc/ZWSxnvPJEz3BSyrOvD3P/CipP9JOIhPJE3o0yVlh5BgL/QHkSguW/RJQnIdi70ULKs7cXcV9KeZ5C/OxbSHk2NPytp8ccdF1s23dOeVrW8LADj78JMYzl5eJXQiHlOTIiOoex2Pi41GdsBQUFBQUFBQUFBYX/EL8AsjweWe7q7S8AAAAldEVYdGRhdGU6Y3JlYXRlADIwMjYtMTItMjdUMTA6MTA6NTIrMDA6MDDFhUiMAAAAJXRFWHRkYXRlOm1vZGlmeQAyMDI2LTEyLTI3VDEwOjEwOjUyKzAwOjAwtNjwMAAAAABJRU5ErkJggg==",
	visual = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKFjbnVgpDAAAEVUlEQVR42u2bzUrrQBiGv5ZAEaGCKCoUN62Im25cKUVUkFIRwYKIICJ4A16GezfFK1DwBxfFgh5UlLqQij9YFBUFRYVaQRclUqVn4eI4M5nJTDKTes6ZZ5c0eb95k0wybyYF0Gg0Go1Go9FwEImk06+vFYxiMZuNRmXqra0507MhGr27q1C4u4tEqq1ny9pahUE6LaqXzcrVsyEYNE1WwddXUcVikaVXLgcCfDp+vs16etiCHx+iBgyD/Wt/v1QDw8Ps3y8uRA3s7bF/HxkRVWQQDNI73FenE79vRCJ2msGgNAOxWLlMv/rTaWf3jGg0m6X3rM/Pzk5pBlIpVPz4mLeL8WMYp6dolbk5nv24+kBvL7q8uvr+LtvAx8fyMrpmYECSdCiEn14lT0qIRvE6oZAU4elp/Kpn3wKdYhj4s2FiQoKs37+zg8qurKhoPgDA0hJaaXPTz3mbZ9DU9PyMyo6OqjIwOopWen5uavqZohIPlu0pGh9Hl8/OCgVVBgqFoyN0zdiYS0nDwEfs09Oqmg8AMDGBVisWXd4wlN3aKJC37HCYvYfNJZRMossXF/f3Kg3c3+PDQrwFQgYCAXxMuL2tsvkAABsb6PLkpIuLqKMDHWyVy7GYagOdnZ+f32uWSu3trO2ZZyAeRwdtT08nJ6oNXF4+PHxfrqnp6nIshufW+XnVzQcAmJ9Hq25tORQic/DQkBcGEgm0Kn8+xhgaQoVMU2JGYhAI4PEpkaBvzegDeA4+PHx788LA+/vBAbqmr8+BDJmDZ2a8aD4AwMwMWvnmprZWWATPwabZ0eGVgfb2Uul7bUf52IscTEMkH1P7gBc5mAaZj7u7BSW8ysE0yEFkY6OQgFc5mIbLfOxlDqbhKh97mYNp4FH24aG+3vHOKnMwDfIgDg5y77yygu66syPh9YYgfv/mJtqKpSXOXb3OwTQc52OvczANvnxscWl4nYNp8OVjwkA1cjANR/kYz8Gi0OeNreeFRbDLxwBADmWdYDXPy5oX5mdqytYAe/6WF3KeV44umY99+ArTlDFsfnurq0PXFIsCT1IBXcJApeK+DACAD1NWpev5E1Y22kC1URZTZF3zdvz1Z0AbqDbaQLX59wy8vFS7SSzI1hEG5Exj5/M+DPGP0qx4erI1cHsro9Djo1e6hIFMRkahxUV8zcKCGl0C/N28E6zmElTpEhhGJuO2UC5Hhm9Vuhbgk3viWH8eoErXgnzeTZmrK691CeJx+neidpgm/oWRel0LZmedFkqlqqFLEAjkck7K7O6y32mo0rWgoeH8XLTM+Xlrq51ua6sT3YYGweZ/WRA7WrmcffO/dHd3VehanvBUiu9Nabk8O8t/klXpWjI+fnVlVyafj8d/iq4lyWQuZ33ESqVMxvlHOMnkr19udX08GwEYRltbLDY21tLS3FxfD/DyUijc3mYy6+vX1+J/P8F1E4lwOBT6o7uwsL/vTlej0Wg0Go3m/+A3AtWG1d0sSaIAAAAldEVYdGRhdGU6Y3JlYXRlADIwMjYtMTItMjdUMTA6MjI6NTQrMDA6MDA7QsuKAAAAJXRFWHRkYXRlOm1vZGlmeQAyMDI2LTEyLTI3VDEwOjIyOjU0KzAwOjAwSh9zNgAAAABJRU5ErkJggg==",
	radar = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKCyjiNVs8AAAH+UlEQVR42u1bX2jTXBSPNRBYJUr9ghbrKFIYomSyMUQoKOgozpc58GGwh0Ifhj74IkM2xjbRiRYZDhEnFByIexWFQRHGhEqFUf9Uq06I1JHRjY5sZA6JZiPfQz/Z7rk3WdLebB/Y39ttTk5+5/4959xThqmiiiqqqOJvxg6ayjweQTh8+Nix+vqDB32+/ftZlmFqan7+XF1dWpqbk+VMZmpqdnZhYXX1f2cAx4lia2skEgzu3Wstubj4/fvExPPnr17R7LoK4PU2Nj5+XCwaDqEoY2PhMMtuK3mWbWnJ5dbWnJL/A11PpWIxjtumnm9vz+fLpb4RqtrV5fNtMf1wuJKex5HNhsNbRv6ff5JJetTXkUz6/VtAv7lZlt2gbxiGIcttbU75ONpGvd6bNy9ftpJYXS0Uvn5Npz9+zOeXl1WVYX7+rKnZvZvnA4GjR5uajh8XBOud58aN27dXVlzpe56fnLSa9/l8PB4O79plpcPna2gYGJAkq3HIZHjeBfqBQDZr9klFefIkGHSiLRSKxxXFTF82e+gQZfqCYEZf0xKJ8haf359IaBpZ68yMIGxB7//+PTZW2XDz/NCQrpNNqKujRJ/nyfSLxeZmj6dS7SwbDqsqSf/nz1TWwq5dmQxJ/egovUHmuNFR8nK23hJs4fp1XLGuDw7SdcM47upV0nq4d69CxW1tpGUbiZi/4fEEgxcu3L+fSkmSohiGrheLkpRKPXp04UIgYGV2JEIyIRqtgL7fj5+6mmauUhA6OjKZlRWz7VFVU6lYzNxxi0ZxE+bnQ6GyDcB9Hl036/1gcHjYbFOEZgwNmZGKRPA9KZUqc7qGw/jH798nSbJsNLq0ZIf8HyiKWRzQ04NLt7SUQd/nwzfPx49JHw2FpqedkP+Dt29FkdQZ+I4kSWXEC11d+NB7vbhca+v8fDn0DcMwZJnUt14vHih1dTmkz3HwcNF1PORg2YsXyyX/Bxcv4jO8qQluBKrqMPCMxeCHRkbwD3V3k90AJ9D17m6o1+MZG4Ny7e0O6LNsKoW+rmn4sd7aakZqdvbJk46OEydKvr/PJ4odHaOj5pmL5maom+ehdC5HmsAmCIdhzyYSUEYUyXM/n+/r27OHpFUQolFyJEDa6/v6UJm1tcZG2wYkEujLigIdZo57+xYnoiiXL282V3t7SXHA+DiU27MHLuVnz2wbAD8Rj0MJfI0YRrFor49EEfc+VRWXGxxEZQoFm/TxAwwOcDCIz+eJCfthTW3tu3fo25qGSwWD6ESWJJvq43FUOf7i0BDe+86iMkFAuyCdJklNTVmvQyJYFp6rAwOoBH5GKArpTLWGKK47irJMfj8UWpfJZGzuQn4/ugJ0vaEBlcDnf2+vU/olE9JpTVPV8XFzf9PvTyQkaXr61i3yzkZAczNKbmYGjYrwM4I8N0XxwQNJUlVVnZ4eGHA+QmUD+kBPn6LPAwE4gfD4gONu3UJda03r69uiLPSjRyi9nh70eTQKNzfoKXIcOXeaTLphApZVgPMxl0Pb9fVo+8WLxUX0l+FhctATiVy7Rt8ADJ8+of125Aj6HJ7AHR3oc1G0F5c5haal07ZWUqGAvghHBBoIlcIpSBOybCM+hm4EnOGbPS8vOrML3GfC0uuGAQR2OHuuqq7klv/D8vLu3RUaoOtoYLPZc9qA38N2IbinwCmytGT9fGbGTfqQHcGAtTW0vXMn2l5eRtuBANrGZylN/Pq1qQHQRuhlzs2hbbgLjYzgH6EHOP4EAyBBePPy4QPaPnsWbX/5cveuewbYmELQRnjZ8/Il2j55EvqJ/f3u1UHgjiNmQDaLtmHq6fVrdBUcOADvLX/9OnPm4UN3DMhkNhU5dQo9OqA77fHAC49ikeSkuXOQ4QkYDNBd1vWjR1GJ8+eh2itXtsYAVYV7HgEcB5O6/f2ohCBAd+3HDzwf4YYB09O2DsnNg/rhYai6WKytdd8APL1DxNmz6Gu6DrfSYBC/DXj3Dr30c8MAmxUteNYBv9a4dAlXr6obDzX69DXNdkQ3Po6+OjsL93o8+WIYqL9O3wCbeSGGYZjGRljU0dcHZcjJ3XVPiDZ90v2EKbzeXA59vVjEvXyYgDGMjTlO2gbIsqM4o70dKhgbw8sKOjt//0alFMUtA2IxB/RJC3llpakJSnk8MIu/nuOkS9/xFRPpki+fJyk5dYqc46RrgONLPobx+fDblESCdBKKYjqtKDDHSZN+WdesDNPSAhXpOsnrIYOmAVa1GRbA07ibFXq4Y0AyWRZ9hmGYUAjf662KPdwwwFYyyxydnbhKe6NAywDnlaQAIyMkE2KxzRxbOvSvX6+QPsP4fKSSM11PJKx3Zhr0s1kqReE8//kzSX0+39RkXvRHgz61JGVd3cwM6RMrK3fumH2kUvqSZCN8tA9BIJtgGLLc20sa6MroUy58LY0CeSIZhmEUCvE4zOBVNnmolx4zjHkBbAm6PjVFJyJzqfibYRhm3z7SprpxOlUekd27R6HY1QqdnVYlZpOTlRgwP9/a6ir5EkIhUqlNCZVEZMlkRU6DE7DsuXPwMrCE9aoTZ+QlaQv/BFSCz9fVhdf9lBORbcvfsErguFhMlterejZGZOSSehRra7lcS8s2/5uP58NhUkQGc0sQivLsWWOjg0K+rcbGWh90wmSzg4OnT9Oqm6D6d1wUojgyUlfH80tLDLO4uLj47dubN+/fS9LCgpu3aFVUUUUVVfxd+BeDecdtERQMMgAAACV0RVh0ZGF0ZTpjcmVhdGUAMjAyNi0xMi0yN1QxMDoxMTo0MCswMDowMHFyMgUAAAAldEVYdGRhdGU6bW9kaWZ5ADIwMjYtMTItMjdUMTA6MTE6NDArMDA6MDAAL4q5AAAAAElFTkSuQmCC",
	sweep = "iVBORw0KGgoAAAANSUhEUgAAAFAAAABQCAYAAACOEfKtAAACXklEQVR42u2aTW4TQRCFX/X02AEnKAErXIAb5BxInItzcAPWrDhHxAnIxqyAzGNTDaVWjxlLlpMZv08q9Ywtz8/zq6r2tAEhhBBCCCGEEEIIIYQQIkIykeyOfVw7F/H8XpO/9NvMeIxjpzMQz1y8EhnAhb8uASeIF92XgoibY4i4dAfW4kURVwA2EnBa3SvRhYC78KUEbIsXBSyiRTGzv39NMkvAdt2rhSv7OWz3ALYScL943Uhkf/8VyatwjLN1YNojWA5jHR2AW5J26PwwLbDutYQr0XvkMP51IYCbQ12YFyReq761HJhGGksH4C2Ah0NcmBdU9+o0/Z+g5TNxqnND8srMdmchoIvXNepZq8alhgtT2DcAa3fhbmo9zAtoGrlR08p+K31bc8LYuW9J3k9N4zxj93WhKYw1h33pm0ZEvAZwOdWFecZNI/vv2T6M/R4BU6Np1A8ZShpvAewW6UCveyuPdRhrAbuGgHXNq8ci4BsA32YvYHggENNoDeAixLpyYCt1a/e1nFfmxCsAWz/3fJsIyWRmw57O24/UwDzivNQQrXlqAGszG6ZMqJ+tgH4Dd+6w7y7QpccLd9+q8YuiNcerXVY/pUa1/Y7kg5l9LV/asZYATpW2IPmR/xh4OuK5PpHsyzXNSbw7v4FHj1MzkPzl2x/CtOnZp7CFRgEAQzWekseyADWrFUxfv82ePk/NF5IbvyabxbpwLNgk3wN4feJrLc3iB4DPZvZzVk3kmU7c5/fPhOrx/JNcAoBBzhNCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQYlb8AVTSXUllWvRBAAAAAElFTkSuQmCC",
	fps = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKCzdvPVbJAAAEn0lEQVR42u2bzUsbQRjGx3TKYoXFBkVSthC0ZZEWD4KHgNBeitSmUigiggehp1xKteRSxDaH4F9gECn00JvQgLd+HDy0zckWAlZFNsTSoBCNoRrKlk18ewhpNTE7uzM7O23Z3zG7M/s878zOvvMRhDw8PDw8PDw8qGnhVTHGFy8i5PdjfHBQLheL5fI/YCAQuHTp7t3r169eDQQ6O09f290tFjc2Pnz4+DGX293lFTZqgsFodGWlUKhUgEih8Pbto0dXrojW/Fv606fZLFl2I5oWjQYCgsXHYsUijfg/rTE/L6gtgsGFBRbpJ0kme3tdFS9Js7Nska/n6OjxY0lyRbzPNzBA1+dJ7OwMDmLM3UA8XirxkA8AYBjPnnEV392dSvESXyOVUhRO8oPBr195ywcA0LRgkIP8cJhf16mnVAqHHZY/NKTrbskHAND1oSFHo++u/Gor3L7tkHxVda/znLbgyLugKOm0CPkAAJrmwIjEf+A0Y2WFUf7MjEj5AADxuM9HLb+vr1AQbaBUGhiglC9Jnz+Llg8AkM1SZkgPHoiWXmN0lEK+ouzsiBZeo1hsPqA2fUGmpwVP907Q3j41ZbOI3//9O8+YatrwsCz7/aGQta+MrtevchDg2//T6T8fKEXRNCtlYjFbTZbL8ZQvyyefNjxspVQ229Zm2cDIiJX1HfboV5FlK+UqlfFxywb4pQ/10a++b9bKWk4rZJlX8twYfYQQCoWslTYMi+sW4bB70beX7d6/b8nA4qJ70ZdlO8n60pIF+a2tmczfGH0AgEymtZVoQFGc/4Q5EX0AgB8/uruJBiYnnRIdifT0yDLGqupE9Kvcu0c0EI2yi9f1WMx8xLAf/SrxONFAMskun7QkQj/PTiaJBtin8KSshTb6AACpFNHA5iab/HTavPOwrXJ8+0Y0kM+zGYhEeEUfACCfJxpgkw+gqubxZ62/vsaWRgNEj6acP2+2I4yxYbDV31KnmH7NpQkXLtBfpaHBwM+fbBWaT/1Y59mN6hoMHB6yPeLOHbOrrCvOBwfEW1iH0fX15sOoJLF+Zb58IbYA6zmG3t4nT5pdm5zs6+PeAi9fsg50zVIJJ3Z5XrwgtsCnT2wxQkiSlpfrkzlJisWWl9m3sldXibfcvMkapSrpdCSiqhh3dvb0PHy4vu5MrbduEQ10de3vO/Mw59nf7+oidqG9ve1t1obmxfb23h7RwPGxhZxbEMnk8THRAELv3okW2ozXrxt/O/PMXD5vcy3YFXK5y5cbfz0zmXvzRrRYRlXXronZ2jbDMAYHLRvw+VZXRQuu5/17W1t91tbs3SQUstXfMOZzrIwWTbOdhoyP89vksIthTEzYfufb2tbWRAuvYbP/11BVwxAtHQBA1/v7KeQjhNDSkmjxAADPn1PKR6i9fWtLtPxMpqOD2gBCoZD7h81OQ5qEnjO/nMtVKjduMJzYYaJcnpl59YqxEowTCVHRTyQcOYosSWKOnaVSjh0HF3Hw7+x9NWpYl8Xtyz9rX42xFdzrSNwOgM/N8f82G0Yiwe2vEBhPTGxu8jNhGJo2NubCnyA8PDw8PDw8PP4TfgF70sbJ/VX8NQAAACV0RVh0ZGF0ZTpjcmVhdGUAMjAyNi0xMi0yN1QxMDoxMTo1NSswMDowMO/gHTwAAAAldEVYdGRhdGU6bW9kaWZ5ADIwMjYtMTItMjdUMTA6MTE6NTUrMDA6MDCevaWAAAAAAElFTkSuQmCC",
	ping = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKCxTNWie7AAAIb0lEQVR42u1bX0hTXxy/2Y2LOJYNRiyXjNxL5O9mii+1/kDZSCKiCCr2IPWUD9LLCiVICysGWRKjHgQHUUGE0YNhJZRYPtSwVloTZsM/qEyva2Ex29Z+D7Gf+37POXf3uqsGv33evrvf8z3f7znf8znne+4dx+WQQw455PB/xiotjeXlGY2bN5eVbd26caPZbDBwnCBw3Px8PB4OT06OjXm9b9+Ojk5P//690mETEITKyuZmr3dmJpkBMzOfP7tc5eUr7fF/KCioqOjoCIUyOY4hSW1tNhvPr6jzPF9dPTCQSKh1PoVYrLf39GlBWKGRP3EiGFys6+mIRJxOg2GZ3bfZshl5Ej6fzbZszlutXV3aub6Ari6TaRncr6qamloK95PJZHJs7MgRtf6o2gcKCq5cqauT04jHJyaGhp4+/fp1fHxyMh4Phzlu3bq1awWhpKS0tLKyvHzDBnnmuXTJ5frxY0nGXq9/+VIu74NBl6u0VKeTs6HTlZc3NgYCbCuJxNu3ev0SuG82+3ysTkMht9tiUWPNanW5JIllz+czmzV232hkuR+NNjUZjYuxaTK1tUWjrBA0nYVNm0ZGaN38+nX/fnYd6fUtLbEYzfbIyKZNGrmv19NHPxTasSMvL1vrPG+zRSJLOAs6nddLM+/xFBRoNEKcIHg8tD56euQpQREuXyYNx2LNzdoewwShqYm2Hm7dytLwkSO0ZWu3s1vk5Vksx4653b29ExN/eEaSAoH+/hs3amrMZrmw7XZaCFVVWbhvMo2Nke7X1LD0jUaHw+udm2PRYyQif/qsqSFDmJqyWhcdAHnmYY++xdLayiJFHEZLC8spu53kpK6uRbpvt5Odnz9P0xSEurpwWInzKUgSayaam0ntRZ1UDQZyw/d4aJ1arX6/GudT6O8XRdIaz5OMNDCwCMZzOsmpp7mfzel0aurwYdJiQQEuUBOJEydUui8IeHOJxciJ5PkzZxbrfAqNjSQzVVZiIggGVRaep0/jjlpayI7q6+nHADWIxerrsd28vPv3sZ6qOeD53l7YPBolt/XDh1lOjY/fu+dwlJcbjTzPcQaDKDocjx9PTLD0Sa7X6zGjqVoHNhse2bY2rCOK9NwPBBoaCgtpVg2G2lp6JUDj+qYmqJNIVFQoDuDJE9hYknC1Kgj9/aQjklRXlylXL1yg1QHBIE7QwsLxcajT0aE4ANyFy4U1yDWSTIZCysZIFGmnz9parOd2Y/sKF7LNho3jCbZayVH0+4uLlQ5QcTG5c4TDuKazWLBOZaUi8y4XbDY4iDVaWrDpSES5+39CIC8jW1uxFr44a25WYJrn8eg0NkINco+QJNqeKo+KCjyL0SguTS9ehBo+n4IkMpmg4WgUO0fm/4ULat3nOI6rq8N2HA6oUVoK2TASUVDsV1VBoyMjsCoi94hAgDYuonj7diAQicRifv+DB7QZEgRMql4vLFHz84eHocaePRkDwGegx4/hc7MZJ5DTSbp27RrciKLRO3fIMBsaoKW5ObyQnz+HGhcvZgygvR02aWiAz2tq4PNQCGeuINDvTru6cAgk1x87BjXOnoXP797F/hK3CpgyBwagvHUrlN+8mZ6Gv7S20oseu72pCf7y7du7d/AXnCKfPkFZwRrAHLRlC3yOd2C88ESRXZdFo7t2QW2HA2r09mJr8Lnfn3EG8KuG2Vko40Pdx49Qrq9nU50g4DPl8DCUS0qgPDkp7x0lgNWr5QNYtw7KOIG2beNkgM+dQ0M4RCh//y7vHeV6PZlECqvUPY/F5K5O4vE1a7TtL+urQYyfP7W2KA8iAJwyeFLxc5yVOKUgcM7j1vPz6nqnBJBIQBkvWtwFJrYXL+QCeP9evvX4uHyA2DtKANhBbAKPIT4k3L6NLaTbvnpVvjVetJk4kRJAICA/Rpg2DxzAz2/eZAXg8eDW+/ZBuacHyphWyQQlAgiHofzPP1B+9QrKu3fjCvj6dVYA585B2WDYvx/+4vNBubQUynhfoASATezeDeV37+A7xKIizO07d7ICwJp798Ja+/v37m6ogWswfPSgBIAnURTz89Pl0VG8neNOjh9nBXDqFJTLyqD88ePUVLqs0+GvWj58yBhAIAAXUnExzMPfv3GOw7w0mfbuZQWwfXtRUbr86xd87vHE4+nyxo3r16fLs7P4aEkBWWbgM7jRmH5cwxUbPm5DnDyZrmuxpN9pk3evuF4YHobZwAAu6vGq4Lhdu1KXWuT7gr4+uQBevoTaC29lJOnQIdzP4CBsTV7vUHHgAGwWi5Evsa1Wt7u72+3GN0HklSC2hUdZFNvbu7vb2zdvJvvArRW+JxAEfLFIFo0s0N6pQRw9qtRWYyOuJmgHdcphbn7++XP4S3W10k7ZDJQCZiI2tm+H8rNn7D0eoaICftSBC3sW8JUMDeEwZCI2Hj6EyUdPIOpx2u//8iVdJktpOuz2zJ+OFRbirZGFZ8/SpU+f8DFEFjbbwmLEWxsb8gzEYiIWBKGnJ9Vmbk71iz5R7Ojw+30+p1Pp6/5MDMRmIhZ0OqdzcDAYfPRIwYVW9sjMQOqZaFkBF50cOjtX2lcKlDCQeibKDM2KeiUMlIJyJlpGKGMgtUy0bFDKQOqZKBM0SqF9+9Q5xPMHD2o9iFlBOQP9lUykhoG0ZiJNUkgNA6XwVzGROgb665hILQNpy0QapJBaBkpBGybSIIDMVRgLyquzJQTJQOzPMk+eXBomygr4Hoj8NGcBRUX420Z4T7QiwAz08KGcdmfnX8dEmIHk/wVz9CjUjkRW2n8OfnhA+7YuHfjOSZKy7T9rFnr9Ol3q78fvWCDwnRN+zboCsFoXPhAfG8v83ZBa/WWAKPb1RaORSGensu/MRbGvT5KU6+eQQw455JADG/8Cv1470VH7L5gAAAAldEVYdGRhdGU6Y3JlYXRlADIwMjYtMTItMjdUMTA6MTE6MjArMDA6MDC3HTuCAAAAJXRFWHRkYXRlOm1vZGlmeQAyMDI2LTEyLTI3VDEwOjExOjIwKzAwOjAwxkCDPgAAAABJRU5ErkJggg==",
	effects = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKDCc9y9BqAAACwUlEQVR42u2bMdKsIBCEOQGBsaGxuVfwvp6AKnNzM2MDT+Af+HyKojDYMGwVfQBgvlaY3RYhsrKysrKyPqmqum5Z5rnv6zqFcYiq62la/2maqgozTsQS+n49qet8l78s53GWJVoJ86xP7Lf8g35kF4riOrGU9OXr9KO60DTXaduWuvw7/WgulOUwXCcdx7KkLN9MP4ILUrbtOJomHYamKYqv9AO6sO3Xtont+7mNfiAXXKgd9J7PBdo4wBL0fd+m53NBKco4QBf0fd8+8dM4pg0gigtuz+2ueX4eSUpaCSAXuo4yad+/jUV3wb/X+q+qQr58VBd8ey1Ndd339jdhWbrOhRfNBb9ey6iiaBrz1OPYtqaOqK6VMp3SFBfe3ikPleX9LB4Gcyux7fvDYCrN3YX3d8pDbXudomnMy993L3OBbi4EaCukvE5i6oL0U9fXhUCNnX4umJ7Re8/j40Kw1lo/F+7PqLnnoboQsK0+nwt3Ss8dJ8WFwD9stnPBtO+/d5yuLkT8ge9Kn+JC1L9Y9OW7tBw2FxKm7+JC4vRtLiiVPP13F5hEo//uAsvyqfSTcsGPfjIu+NNPwoVv9Hcp9bP01/Vn9v0n/cCpm+ln+pm+C/1IeXEo+qjcmYk+Kndmoi8EJndmo4/JnRnpI3JnRvqI3JmRPiJ3ZqKPyp2Z6KNyZyb6uNyZhb4QuNyZhb4QyNyZgb4Q2Nw5On0h0LlzZPr7LMjcOSr9s+i5cxL0dVFy56ToH3LNnROkv8ktd06U/iZ77pws/U223NkqWm+CpS+ELXd2EK03wdLf9Jw7O+nr88/2L9suWm+Cpg8QpTdJjv4m3200AfpHCXQXEqF/lEBzISH6RwlMH2cjS2D5PB5bAssFBWwJbFdEcCUwXtJBlcB4TQpVAttFNVwJbFcFcSUwXdZElvCpT8/KysrKygqgP2uSHDwH/QumAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTI3VDEwOjEyOjM5KzAwOjAwBRjFzAAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0yN1QxMDoxMjozOSswMDowMHRFfXAAAAAASUVORK5CYII=",
	keybinds = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKDByMwDlOAAACNElEQVR42u2asWrCQBjHzyA4CCdYEFKk3AN0KjgoHVxtwQcIGRx9CGcH36FbyQO4+BwpHS0EF0HIElJQKE2X2qTm9BJs813a/2+7+5Lw/+fyJfeRjzEAAAAAAAAAAOB/UpFNGsbVlWUNBkJwzjmtwCAIAs+bzx8f1+uMpwjhOGEYaYbvz2aZbqZt6yd+z3Y7Ginlb7fUMk9bsO0T8kcjveXLLCSSmPPNplYjyNOcvL5eX3vefmTEgcmkDPIZq9enU8NITZum71M/HlkJQyFSK2DbzSb1vc2+BpaVMjAcUsvKw2CQMhAvShmQPELUW4Z8xGq/XqNRRC0qH5VP5cZ5l6EHBqjJYeDl5f6+0bi46PWenijiClRfP9dtt/fHttvLZdHxQ3Ib6HaTR9/dFR0/28D3jQbnRcePGcicA29vydFuV3T8GJkN3N4mRzc3RceVqJZsuUwmmesWHT87B6LIdTudarVa7ffll//tuNwA9kLUwAA1MEANDFDz4/VARcHlpWVpXw+oKEE9oEL7ekCF9vWACu3rARWa1wMqtK0Hul11JqAe2AtHPaAJf8dAEFBLyUOs9u8YiH8dlwHJj+7FglpUHubz1JQQ+napHOL7pplagdVK4kpTHh7i5qdEs4cQz8/1OrU4NbtdqyVJYsY8bzzOvo2lkz8en3hjlrzhiTG9m57CUCmfMcY4n830a70JQ8eR9XNU5CZM07aHQ33aLhcLx1mt3t9ptQAAAAAAAAAAADrxAbbAuHwxQqn+AAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTI3VDEwOjEyOjI4KzAwOjAwb8XO5gAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0yN1QxMDoxMjoyOCswMDowMB6YdloAAAAASUVORK5CYII=",
	vr = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKDA8IfniQAAAEBUlEQVR42u2az0syQRjHJzEMlE02CASLvYSX8OLJLnUKtPLmIfHg0WN/QESnDuLVY+AhPYR4CKJj9BeEEZ0MRKJA2FIx0ITmPcTizo/dnfVdZ+1953Nznpl9nq+z+91xHAAEAoFAIBAIBALB/8qCWdDjWV/PZBIJRZEkSeJbWL/f77daV1cXF29vU15CUarVwQC6jKoWClN9edms+8VrDIe5nO3yh0O3y0YlZLM2ys/l5qt8MwmUh1iSOh2fb8oHZ4Z8fm5utlp4q4fseHw8j+UD4PefnXk8lt1CIVV1+3YxYjBQFMsZyGZl2e3v2ngOMhlLAamU22WakUhYCiAnaZ5guIV4LxnsQVZH2CiEbhdpzgJWsbUtzTlCgNtMIeD5eW9veXllZWvr4cE4vrSEx3/aF3QsLq6tHRxUq6ORg4qs3oaNRjis9Q2Hm03WuL4dJxqt11nfxn8tIB7X904mWeNoO8np6XjMRQC60PB60YV3r4cuBCWJPo7E6z064iIAf5XUavpovY5GfT7mxACA62sOAnZ20P7oTZROo9F43I6AjY2Pj5kLqFTQ/sHgy4sWe33Fb5Ry2Y4AAC4vZy7g5SUYREdUKlqsXEYjsvz6ak9AIjFzARAmk+iInR0tgjtNOm2cGEIIVRX/nRsOcxBQq6EjNCfCHQgAvbvT83Q6+LU4CBgOvV50zI8TkQ7U61kJUFUXBBg5kbEDGQnodPBbKBLhIoDmRGYOxJQYAADA/r5dAV62C6NsbweD3e7kc7d7dzcev7/r+8jy7q79Kx8eTlOP7RmgOZGZA7HOQDRqvSPokADSicwciFUAy5rUIQGkE6GgDsSS2OM5OWHJ7JAA0olQUAdiSXxy8vXFVQDuRCioA1klluXbW9a8jgkg10T6giZrIJbEgcDTE3cBpBNNwB3IOnEkwvZ7zFEBuBNNoLmJVd5SibsAIyciHYglsd9/f89ZgJETkQ5ESxyJ4C2xGHcBdCciHYiW+OkpEMDbikXOAmhORHMgWmIIi0W8jcWNHBVAcyKaA9EFQBiL4a3kPtOMBZBOZLSeoeW5v/f70dbJPhInAbgT0R0IQnw/SdsvKpXQ7JN9JE4C8JsolWLrpznVeIy6Ed3BZiqg2dRv5jYadvuxjp+ZAAgbjXhcliUpmST3qln6sY6nCxD/kbmNEOA2hIB+3+2SzCCr+/cEkEeK5gmGA083N24XacbVlWUXRZmf04o4qhoKWc5Au82g0iXOz8lDsJRDf4ry+Igvc+eB0Wh1leEhBqDVyucd/fPfofLzeRsO+csPvgIwX4dfBwPb5QMAgCQVCu4fwRwMqlWzc3wL5iJCoWw2lXLv+P3NTbXabn9/880tEAgEAoFAIBAIfgd/ADzTKERebMauAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTI3VDEwOjEyOjE1KzAwOjAwgJ2oxQAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0yN1QxMDoxMjoxNSswMDowMPHAEHkAAAAASUVORK5CYII=",
	spectate = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKDASfrKEYAAAEiUlEQVR42u2bvUvzQBzHz1LoIMQSEAwWySaidCnOCr48dOnmUjoU3LsUl1KcxKH/g7hIRwWXophBOjhIF+dCi61VKlHbRo0i5hlE1Fxe7i29+Dz5bmnv5fe5S+7ld78DIFCgQIEC/c8acfozFJqaSqeTSVkWBEEYrmH9fr/fbB4e7u1dXxMWIcvlsqYZnKWqpRJR42Uy/I3/lK5ns9jm6zpvs38iZDIY5mez/jLfCcHiIxaEbjcSIfxwPNTj49xcs2n+NQQnLBb9aD4Ao6Pb26GQazJJUlXer4udNE2WXXsgkxFF3m1t3wfptCtAKsXbTCclk64AcCf5SQiv0LCXDHiCrYOGUcPgbaSzRkwWuw9LPlcAwFthLwq9ujo9rVTOz29v7+4AEMVYLB5fXl5dlaQhENHOlo3G5mY0alWyKGaz9Tpt+Z4CDAb5vNs6qlikW6p4CNDtJhIofRyPd7s+BFAU9DdckhTFZwDdLt4HKkmkveAJgKrG4zjmAwBAIjEY+AagWMQ1HwAA8nmfANTrJOYDEIk0GvQADGbirS2yfC8vu7v0tUPCbZFOh3wHF42229x74Pj47o4078PD6Slt/dQAJyc0uSsV7gAXFzS5z8+5A7TbNLlvb2nrp95SjozgpWdd36/f0FAD0LnB6J1o1ADj4zS5YzHuAPPzNLnxF4HMAWBnH46Wl2nrh4Q7tbfb1jtgFIlip8N9KTE5mcuR5k2lPPBT4C9wGw3SAxESH4UHAIaRz5OYXyyS1OUJwGCA5o/4rniczL3iCcCv39Qbxq93q3z0Atq0lEj40rFlGIahqm7+iUgknydzpwwFwDAMo17PZq2XaNHo5iaJH8IZwJMjpuvr4+OTk4uLdvvDvT4+Pj+fTC4sTE7Sl23eDwRnZLwVAPAWgzOy5+daTVHOzprNjzMxN4miJE1M/PmztDQ760FcDN6g1umUStPTYaJmCIdnZgqFXo/bPHB/v7ZGZvp3RSLr6zjbGmYABwfswkJisf39oQJoGvkuzE653OvrkAB0fXERIfQLU6HQygpKqCE1wOvrygpr4z+1uOgeq0oNkMuxb/2vXsjlPAbY37euWJYLhWq11XIfFHu9Vqta3diw2/4cHHgI0OlYuQLJYqztYqJl+f7eM4D1dTg9TYy1dUz02ppHAL0ePPHTxlhbBRSHw04TGwVAoWBOyyLG2gqhVPIAQNdnZn6mFAQ2IeJwPO709NMTc4BazbzucWonPJXLP4fmcLhaRQVAHtMV5e3t+7MkWX3SZEqlpqa+P7+9KQpqXgig37dOeHT085lljDUcE312Zp0Stg4Z4ObG3GqszAcAPiaB7wkgA9hlNd8lYhtjbS7N7vwY4QKE3eG/ebPINsbaXJrd1vTwEKEtrGdWczpWIxBO+aoKr6CgHri8RKDkpJ0dpEtx1n3Avwd0Hfm1tVrh8AbAvAwHI/AFwLwIBwC8UOMJoGnY5gMAgCCUSl8HcbwANK1cdppzXKJ9JCmTSaVkWRDGxswVELSJg8xu816v3282K5Vy+fLy/Z1tXYECBQoU6N/RX0IhhK8/jEnXAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTI3VDEwOjEyOjA0KzAwOjAw6kCj7wAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0yN1QxMDoxMjowNCswMDowMJsdG1MAAAAASUVORK5CYII=",
	settings = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAQAAABIkb+zAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAAAmJLR0QA/4ePzL8AAAAJcEhZcwAACxMAAAsTAQCanBgAAAAHdElNRQfqDBsKDiifQq95AAAB4UlEQVR42u3asaqCUBwG8HMlCBpO0BZCNLgFPkSPEQ4+R3uvkGstvoFbU4Xv0BY4FIGI4SAYnTtcgqirnbza/8j9fqtE3yk9nP+HjAEAAAD8X1+f+BJNGwwmk/HYNNvtTud43O/X6/n8cLheqZcvhXPXTRLxIIoch3PqbBIs6zn8TZraNnW+l/HTVBRIU8uizljAtovjK74Ezl/HF0KIJFH0WVgsZOILIYTrahp12if9fhjKLiBJRqMaIhiG58WxbIi6hKHvm2aJ+KYZBNThb4LAMN5egO9Tx77neXk5c48SYdjr1XBflnQ+d7u/X8l9+lst6tD3Lpe8K7kL2G6pQ9/b7d7+iGGo9BCX3Id8X34vr0sce16JPejvhsP8U+ijKNJ1gojFNM11ZRewXCp4lGCMc7n/IE0VPcy9ngZ+4is91DR8oGGseKhJEuXjM8YY544TRc/hXVfZe/+Rpun6bLbZBEGWZdnptFpNp8NhNTtPqV4IPQ8l9DyU0PPQQs/zaeiFKoNeiB56IWrohehU1guh56GHnkcFDR9oGEPPo4Y6e553feR9ofwfAv0SHfRLlNAv0UK/JAu9UGXQC9FDL0QNvRAdsveF8qBfood+SQUNH2gYQ7+kBpX6JQAAAIAm+gY0n1S5zU+GUgAAACV0RVh0ZGF0ZTpjcmVhdGUAMjAyNi0xMi0yN1QxMDoxNDo0MCswMDowMJdb+UEAAAAldEVYdGRhdGU6bW9kaWZ5ADIwMjYtMTItMjdUMTA6MTQ6NDArMDA6MDDmBkH9AAAAAElFTkSuQmCC",
	modulesettings = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAMAAADVRocKAAAAAXNSR0IB2cksfwAAAAlwSFlzAAALEwAACxMBAJqcGAAAASNQTFRFAAAA////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////Rb17eAAAAGF0Uk5TAAIrerzq8fvRmDwOMrH0/85ZByS1NwRu6PaOR9b4ZxmjLhKMriBK3GPD5rNznDpSVe873xWm+hCBQNrjF6+/HM2PiuSlXCegfmDzfO0zvYWVIsGqC7jMQ57P/cpxNWolLKI1f40AAAQ0SURBVHic7Zr5TxNBFMf3icjVlLKEprYcdl1DhGpjRAqCQYwKisYY/dF/zsRfNCaaEBXPqHhxxAQVTCPhkkMgyF0WFNZtlNLuzryZ7Q6RH/j+QNqZ7vvszr6Z9+YNIG2zYBcgEAB/tZFh/FneBoDLsPvvo5YD8FMwoBAWs1Ouy4QpgQA5E1ZMTbkwzzVOPABvJiwSmt2wxDFOHIAymMgm96zuH3QOUGBtgd5bBN+cAbwe+IH+IHZwCh8nFABQPo7fgKHAkAvzJwwgF0zz+ICmDiH+RLcg+6O5HObjcnvGqONEBRzty+M0H9dqeY89wKHRfTbMx1W0TnZZIsDrhwGb9o1xyh8njRMBAMeg37b5uFZ8mtWfrIAqgGha9g1/UqIbLEAExpCJy5TbszCMAmqh14H5uEJLqf6UAqiHTw7NxxWGVxRA3nqWAPvGpAh1EwENHWLsG4TI1jMkAdRpQfaNUXpNAISHhNmXpAOJN50AyDFRAxTXsb7NKZcABH878X+ztIyYGdD4UaB9STr+wgzw6EIBq5oZUDEmFBD7ZQbkM68xVkHoH5AUXd3znX0383YBatFsR+KLUj6AJxu2AXUj5mjSAu0CAbHmVktbcBTNCWwBGnqGCa1l4VeE1nQAMT/JvkEYR57BBuBULy3Fvbz+VgSg/gG1K/RdAMCHpABykJp/8ANOPqIDpOb3jgEBDcvBIq5uSg83oOYxYl+SznY5BVQ/RQHnOp0CZHwbdr6D0sENKMTTYGXGKWCe0s573f8HbPsQRZ6ggCBtc7Zz3PTEMxTQ9MEpoGqJ5ulxKdm08M+/2NW2IYAL72g9/AB1EClGlFOTCxsBp+QLtavlDbXLBqAuw5pS/FWwkp667KSgv/1pi/EMxdZF+3KbuMTLSF10U2oh+0vpKQsRkEUp/G3Kp0S3lr1IwTSjnKGtmgGZzOpToGSjH4z0XdV1nRbqEwptPl8CcJhdnbMj/1cz4MpLoYDG+2bAHpfISn9uzT0zAK4+Fwjwz1j2yZLrF8OPbMg9u7T5MWlcruGhxY5KPyc+JgFk96wg+zVdWyt88pu9DniA55V/MimCpLiOXN3rvGDhruxMjlAm3wxOOK25NMHtlO8W52ftf3Hl6JOmFuvsKjyT/pvwT1kSPdL0DeSnVxjx6XM8lV9DDfuxfRlNa8dJKQBlAbL/si/2kmuutBVODszZ8Vh3oPguuYe+hB7aO8C7OLVAJ/UwClmjvefv5HDZX1FClNvHAYbHVvWxx0k7PYMFUEaUKfCyKluBQA96asoKY3k+9KhLb2xnnGcy4yTcaKUXPNWKW6xqKEcglr3L5DehHGljnylzRfpgFWl5CgdvclzLmUqEXeZNgjo9wnUlb65Stpxy5K5dGsW2bmkAjKyjJDGzcz3DMfS3aQEkb+xsVO6WNlRf2UO+fxiwCUhPuwCm/gDcRCVwT6jBOwAAAABJRU5ErkJggg==",
}

-- base64 -> строка байт
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64Lookup = {}
for i = 1, 64 do B64Lookup[B64:byte(i)] = i - 1 end
local function CLL_b64decode(data)
	local out = {}
	for i = 1, #data, 4 do
		local a, b, c, d = data:byte(i, i + 3)
		local n = (B64Lookup[a] or 0) * 262144 + (B64Lookup[b] or 0) * 4096 + (B64Lookup[c] or 0) * 64 + (B64Lookup[d] or 0)
		local b1, b2, b3 = math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256
		if c == 61 then
			out[#out + 1] = string.char(b1)
		elseif d == 61 then
			out[#out + 1] = string.char(b1, b2)
		else
			out[#out + 1] = string.char(b1, b2, b3)
		end
	end
	return table.concat(out)
end

-- PNG-иконки через getcustomasset (если инжектор поддерживает), иначе рисуем фреймами
local CLL_IconAssets = {}
do
	local wf = writefile
	local gca = getcustomasset or getsynasset
	if wf and gca then
		for name, data in pairs(CLL_IconB64) do
			local okI, asset = pcall(function()
				local path = "cll_icon_" .. name .. ".png"
				wf(path, CLL_b64decode(data))
				return gca(path)
			end)
			if okI and asset then CLL_IconAssets[name] = asset end
		end
	end
end



local gui = new("ScreenGui", { Name = "CLL", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true })
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

-- FOV Circle
local fovCircle = new("Frame", {
	Size = UDim2.fromOffset(200, 200), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1, Visible = false, Parent = gui
}, { round(), stroke(Color3.fromRGB(255, 255, 255), 1) })

function updateFOVCircle()
	if ST.SilentAimEnabled and ST.SilentAimShowFOV ~= false then
		fovCircle.Visible = true
		local cam = workspace.CurrentCamera
		if not cam then return end
		local fovRadius = (cam.ViewportSize.Y / 2) * ((ST.SilentAimFOV or 90) / math.max(cam.FieldOfView, 1))
		fovCircle.Size = UDim2.fromOffset(math.max(20, fovRadius * 2), math.max(20, fovRadius * 2))
		local mp = GetMouseScreenPos and GetMouseScreenPos() or Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
		fovCircle.Position = UDim2.fromOffset(mp.X, mp.Y)
	else
		fovCircle.Visible = false
	end
end

-- keep FOV ring glued to cursor while silent is on
task.spawn(function()
	while not ST.isUnloaded do
		if ST.SilentAimEnabled and ST.SilentAimShowFOV ~= false then
			pcall(updateFOVCircle)
			task.wait(0.03)
		else
			task.wait(0.15)
		end
	end
end)
subscribeTheme(function() local s = fovCircle:FindFirstChildOfClass("UIStroke"); if s then s.Color = Theme.Accent end end)

function cosmeticColor() return CosmeticUseCustom and CosmeticColorCustom or Theme.Accent end


-- Anti-displace/stripShakers REMOVED (v29-style: only CLL_AntiShake + namecall Fx block)

-- Firerate: no debounce bypass / no synthetic packets. While LMB is held,
-- re-equip the gun so the game's own fire cooldown resets and the normal
-- LMB handler fires again. Only P250, Deagle, Spas-12 and Remington;
-- cycle interval is user-adjustable via ST.FirerateInterval.
local FIRE_RATE_TOOLS = { "p250", "deagle", "desert eagle", "spas 12", "spas12", "spas-12", "remington" }
local function isFirerateTool(t)
	if not t or not t:IsA("Tool") then return false end
	local n = string.lower(tostring(t.Name or "")):gsub("%s+", " ")
	for _, k in ipairs(FIRE_RATE_TOOLS) do
		if n == k or n:find(k, 1, true) then return true end
	end
	return false
end
task.spawn(function()
	while not ST.isUnloaded do
		local held = ST.FirerateEnabled and not ST.isMultiSuk
			and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		if held and hum and char then
			local tool = char:FindFirstChildOfClass("Tool")
			local ammo = tool and select(1, ReadAmmo(tool)) or 0
			local reloading = char:GetAttribute("Reloading") == true
				or (tool and (tool:GetAttribute("Reloading") == true
					or tool:GetAttribute("IsReloading") == true))
			if tool and isFirerateTool(tool) and ammo > 0 and not reloading then
				-- Atomic: unequip and equip inside the SAME tick so no frame ever
				-- sees the weapon unequipped while LMB is held. Remember this exact
				-- tool so the watchdog can only recover our own cycle.
				ST._firerateLastTool = tool
				pcall(function()
					hum:UnequipTools()
					hum:EquipTool(tool)
					tool:Activate()
				end)
			elseif not tool then
				-- Only recover the specific tool WE unequipped; never pull a gun
				-- out of the backpack while the user deliberately holds grenades.
				local last = ST._firerateLastTool
				if last and last.Parent == bp then
					pcall(function() hum:EquipTool(last) end)
				end
			end
			task.wait(math.clamp(tonumber(ST.FirerateInterval) or 0.05, 0.01, 0.3))
		else
			local last = ST._firerateLastTool
			ST._firerateLastTool = nil
			if char and hum and not char:FindFirstChildOfClass("Tool")
				and bp and last and last.Parent == bp then
				pcall(function() hum:EquipTool(last) end)
			end
			task.wait(0.05)
		end
	end
end)

-- Sprint keepalive while reloading: the game only calls u109() on
-- Shift InputBegan / Helper "Sprint", but the server clears Sprinting when a
-- reload starts. If Shift is still held and we are moving, re-issue the game's
-- own "Sprint" helper so reload never drops the player to walking.
task.spawn(function()
	while not ST.isUnloaded do
		if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift) then
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if char and hum and char:GetAttribute("Reloading")
				and not char:GetAttribute("Sprinting")
				and not char:GetAttribute("CantSprint")
				and not hum.PlatformStand and not hum.Sit then
				local md = hum.MoveDirection
				if md and md.Magnitude > 0.05 then
					pcall(function() HelperFire("Sprint") end)
					if not char:GetAttribute("Sprinting") then
						pcall(function() MovementRemote:FireServer("Sprint") end)
						pcall(function() char:SetAttribute("Sprinting", true) end)
					end
				end
			end
		end
		task.wait(0.05)
	end
end)

-- Window (No Auto Center, No Position Reset)
-- CanvasGroup clips the animated grid (and all children) to the rounded corners
local window = new("CanvasGroup", { Name = "CLL_Window", Size = UDim2.fromOffset(DESIGN_W, DESIGN_H), Position = UDim2.fromOffset(100, 100), BackgroundColor3 = Theme.Bg, GroupTransparency = 0, Parent = gui }, { corner(18), stroke() })
UIRefs.window = window

-- Solid menu background color + soft glow orb (behind grid)
local menuBgFill = Instance.new("Frame")
menuBgFill.Name = "CLL_MenuBgFill"
menuBgFill.BorderSizePixel = 0
menuBgFill.Size = UDim2.fromScale(1, 1)
menuBgFill.BackgroundColor3 = ST.MenuBgColor or Theme.Bg
menuBgFill.BackgroundTransparency = ST.MenuBgColorEnabled and 0 or 1
menuBgFill.ZIndex = 0
menuBgFill.Parent = window
local menuBgCorner = Instance.new("UICorner")
menuBgCorner.CornerRadius = UDim.new(0, math.clamp(tonumber(ST.MenuCornerRadius) or 18, 0, 32))
menuBgCorner.Parent = menuBgFill
UIRefs.menuBgFill = menuBgFill
UIRefs.menuBgCorner = menuBgCorner
pcall(function()
	for _, c in ipairs(window:GetChildren()) do
		if c:IsA("UICorner") then
			UIRefs.windowCorner = c
			c.CornerRadius = UDim.new(0, math.clamp(tonumber(ST.MenuCornerRadius) or 18, 0, 32))
			break
		end
	end
end)
function F.applyMenuCornerRadius(r)
	r = math.clamp(tonumber(r) or 18, 0, 32)
	ST.MenuCornerRadius = r
	pcall(function()
		local function applyTo(inst, rr)
			if not inst then return end
			for _, c in ipairs(inst:GetChildren()) do
				if c:IsA("UICorner") then c.CornerRadius = UDim.new(0, rr) end
			end
		end
		applyTo(UIRefs.window, r)
		applyTo(UIRefs.menuBgFill, r)
		applyTo(UIRefs.sidebar, r)
		-- Apply to panels, function rows, toggles and sliders too. Small icon
		-- frames are skipped so the 22px icon kit keeps its own shape.
		local root = UIRefs.window
		if root then
			for _, o in ipairs(root:GetDescendants()) do
				if o:IsA("GuiObject") then
					local sz = o.AbsoluteSize
					local psz = o.Parent and o.Parent.AbsoluteSize or Vector2.new(0, 0)
					-- skip children of the small 22px icon kit; everything else
					-- (including slider tracks/knobs) follows the corner setting
					local inIcon = psz.X > 0 and psz.X <= 30 and psz.Y > 0 and psz.Y <= 30
					if o:GetAttribute("CLL_ToggleKnob") then
						applyTo(o, math.min(r, 9))
					elseif o.BackgroundColor3 == Theme.Knob then
						o.Size = UDim2.fromOffset(10, 10)
						applyTo(o, 5)
					elseif sz.X > 0 and sz.Y > 0 and not inIcon then
						local rr = math.min(r, math.floor(math.min(sz.X, sz.Y) / 2))
						applyTo(o, rr)
					end
				end
			end
		end
	end)
end
task.defer(function() pcall(F.applyMenuCornerRadius, ST.MenuCornerRadius or 18) end)

local menuOrbFolder = Instance.new("Frame")
menuOrbFolder.Name = "CLL_MenuOrb"
menuOrbFolder.BackgroundTransparency = 1
menuOrbFolder.Size = UDim2.fromScale(1, 1)
menuOrbFolder.ZIndex = 0
menuOrbFolder.ClipsDescendants = true
menuOrbFolder.Parent = window
UIRefs.menuOrbFolder = menuOrbFolder
local menuOrbConn = nil

function F.panelTintColor(base)
	base = base or Theme.Panel
	local accent = Theme.Accent or Color3.fromRGB(55, 120, 255)
	if not ST.MenuPanelAccentEnabled then return base end
	local s = math.clamp(tonumber(ST.MenuPanelAccentStrength) or 0.14, 0, 0.6)
	return base:Lerp(accent, s)
end

function F.ensurePanelGradient(obj, baseCol)
	if not obj then return end
	local old = obj:FindFirstChild("CLL_PanelGrad")
	if old then old:Destroy() end
	if not ST.MenuPanelGradientEnabled then return end
	local c1 = ST.MenuPanelGradColor1
	local c2 = ST.MenuPanelGradColor2
	if typeof(c1) ~= "Color3" then c1 = baseCol or Theme.Panel end
	if typeof(c2) ~= "Color3" then
		local accent = Theme.Accent or Color3.fromRGB(55, 120, 255)
		c2 = c1:Lerp(accent, 0.35)
	end
	local g = Instance.new("UIGradient")
	g.Name = "CLL_PanelGrad"
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(1, c2),
	})
	g.Rotation = tonumber(ST.MenuPanelGradientRotation) or 90
	g.Parent = obj
end

-- Liquid UIStroke gradients (animated offset, multi-stop)
local _strokeGradList = {}
local _iconGradList = {}
local _strokeGradConn = nil

function F.strokeLiquidColors()
	local c1 = ST.MenuFrameStrokeGradColor1
	local c2 = ST.MenuFrameStrokeGradColor2
	if typeof(c1) ~= "Color3" then c1 = Theme.Accent or Color3.fromRGB(55, 120, 255) end
	if typeof(c2) ~= "Color3" then c2 = Color3.fromRGB(180, 80, 255) end
	-- bright mid for "liquid chrome" look
	local mid = c1:Lerp(c2, 0.5)
	mid = Color3.new(
		math.min(1, mid.R * 1.25 + 0.08),
		math.min(1, mid.G * 1.25 + 0.08),
		math.min(1, mid.B * 1.25 + 0.08)
	)
	return c1, mid, c2
end

function F.ensureStrokeGradient(stroke)
	if not stroke or not stroke:IsA("UIStroke") then return end
	local old = stroke:FindFirstChild("CLL_StrokeGrad")
	-- Disabled must be handled FIRST: an existing gradient used to short-circuit
	-- the check, so turning the setting off never actually removed it.
	if not ST.MenuFrameStrokeGradEnabled then
		if old then old:Destroy() end
		_strokeGradList[stroke] = nil
		pcall(function()
			if stroke.Name == "CLL_TabIndStroke" then
				stroke.Color = Theme.Accent
				stroke.Transparency = 0.15
			else
				stroke.Color = Theme.Stroke
				stroke.Transparency = 0
			end
		end)
		return
	end
	-- Keep the existing gradient (re-creating it on every repaint made it flicker)
	-- but refresh palette/strength so colour settings actually take effect.
	if old and old:IsA("UIGradient") then
		_strokeGradList[stroke] = old
		pcall(function()
			local c1, mid, c2 = F.strokeLiquidColors()
			old.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, c1),
				ColorSequenceKeypoint.new(0.25, mid),
				ColorSequenceKeypoint.new(0.5, c2),
				ColorSequenceKeypoint.new(0.75, mid),
				ColorSequenceKeypoint.new(1, c1),
			})
			old.Rotation = tonumber(ST.MenuFrameStrokeGradRotation) or 45
			stroke.Color = Color3.new(1, 1, 1)
			stroke.Transparency = math.clamp(1 - (tonumber(ST.MenuFrameStrokeGradStrength) or 0.85), 0, 0.55)
		end)
		return
	end
	local c1, mid, c2 = F.strokeLiquidColors()
	local str = math.clamp(tonumber(ST.MenuFrameStrokeGradStrength) or 0.85, 0.15, 1)
	local g = Instance.new("UIGradient")
	g.Name = "CLL_StrokeGrad"
	-- seamless liquid band (loops when Offset.X animates)
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.25, mid),
		ColorSequenceKeypoint.new(0.5, c2),
		ColorSequenceKeypoint.new(0.75, mid),
		ColorSequenceKeypoint.new(1, c1),
	})
	g.Rotation = tonumber(ST.MenuFrameStrokeGradRotation) or 45
	g.Offset = Vector2.new(0, 0)
	g.Parent = stroke
	pcall(function()
		stroke.Color = Color3.new(1, 1, 1)
		stroke.Transparency = math.clamp(1 - str, 0, 0.55)
		-- panels get slightly thicker borders so liquid is visible
		local th = stroke.Thickness or 1
		if th < 1.35 then stroke.Thickness = 1.4 end
	end)
	_strokeGradList[stroke] = g
end

function F.ensureStrokeLiquidAnim()
	if _strokeGradConn then return end
	_strokeGradConn = RunService.RenderStepped:Connect(function()
		if ST.isUnloaded or not ST.MenuFrameStrokeGradEnabled then
			return
		end
		local spd = math.clamp(tonumber(ST.MenuFrameStrokeLiquidSpeed) or 0.55, 0, 3)
		if spd <= 0 then return end
		local t = os.clock() * spd
		local off = math.sin(t * math.pi) * 0.9 -- smooth seamless loop (no sawtooth jump)
		local baseRot = tonumber(ST.MenuFrameStrokeGradRotation) or 45
		-- gentle rotation breathe
		local rot = baseRot + math.sin(t * 0.7) * 12
		for stroke, g in pairs(_strokeGradList) do
			if not stroke or not stroke.Parent or not g or not g.Parent then
				_strokeGradList[stroke] = nil
			else
				pcall(function()
					g.Offset = Vector2.new(off, 0)
					g.Rotation = rot
				end)
			end
		end
		local iconSpd = spd * 0.3
		local it = os.clock() * iconSpd
		local ioff = math.sin(it * math.pi) * 0.9
		local irot = (tonumber(ST.MenuFrameStrokeGradRotation) or 45) + math.sin(it * 0.7) * 12
		for g, _ in pairs(_iconGradList) do
			if not g or not g.Parent then
				_iconGradList[g] = nil
			else
				pcall(function()
					g.Offset = Vector2.new(ioff, 0)
					g.Rotation = irot
				end)
			end
		end
	end)
end

function applyMenuFrameStrokeGradients()
	if not window then return end
	table.clear(_strokeGradList)
	table.clear(_iconGradList)
	local sb = (UIRefs and UIRefs.sidebar) or (window:FindFirstChild("Sidebar"))
	for _, d in ipairs(window:GetDescendants()) do
		if d:IsA("UIStroke") then
			local par = d.Parent
			local skip = false
			-- never liquid-stroke sidebar (tabs/icons/profile) — only content + window chrome
			if sb and (d:IsDescendantOf(sb) or par == sb) then
				skip = true
			end
			if d.Name == "CLL_ToggleStroke" or d.Name == "CLL_TabIndStroke" then
				skip = true
			end
			-- text outlines
			if par and (par:IsA("TextLabel") or par:IsA("TextButton") or par:IsA("TextBox")) then
				if d.Color.R < 0.12 and d.Color.G < 0.12 and d.Color.B < 0.12 then
					skip = true
				end
			end
			-- never liquid-stroke buttons, inputs, function/keybind/config lists
			if par and (par:IsA("TextButton") or par:IsA("TextBox")) then skip = true end
			pcall(function()
				for _, pn in ipairs({ "Effects", "Keybinds", "Settings" }) do
					local pg = pages and pages[pn]
					if pg and (d:IsDescendantOf(pg) or par == pg) then skip = true end
				end
			end)
			-- tiny icon rings (22px kit)
			if par and par:IsA("Frame") then
				local sz = par.AbsoluteSize
				if sz.X > 0 and sz.X <= 28 and sz.Y <= 28 then
					skip = true
				end
			end
			if d:GetAttribute("CLL_IconStroke") then skip = false end
			if not skip then
				F.ensureStrokeGradient(d)
			else
				-- restore solid stroke if we previously liquidized it
				local old = d:FindFirstChild("CLL_StrokeGrad")
				if old then old:Destroy() end
			end
		end
	end
	for _, d in ipairs(window:GetDescendants()) do
		if (d:IsA("ImageLabel") and d:GetAttribute("CLL_TabIcon")) or d:GetAttribute("CLL_IconFill") then
			pcall(function()
				local g = d:FindFirstChild("CLL_IconGrad")
				if not ST.MenuFrameStrokeGradEnabled then
					if g then g:Destroy() end
					d:SetAttribute("CLL_GradientOn", nil)
					-- unified idle tone for every icon leaving gradient mode
					if d:IsA("ImageLabel") then d.ImageColor3 = ICON_IDLE end
					if not d:IsA("ImageLabel") and d.Parent then
						pcall(function() d.Parent:SetAttribute("CLL_GradientOn", nil) end)
					end
				else
					if not g then
						g = Instance.new("UIGradient")
						g.Name = "CLL_IconGrad"
						g.Parent = d
					end
					local c1, mid, c2 = F.strokeLiquidColors()
					g.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, c1),
						ColorSequenceKeypoint.new(0.25, mid),
						ColorSequenceKeypoint.new(0.5, c2),
						ColorSequenceKeypoint.new(0.75, mid),
						ColorSequenceKeypoint.new(1, c1),
					})
					g.Rotation = tonumber(ST.MenuFrameStrokeGradRotation) or 45
					_iconGradList[g] = g
					d:SetAttribute("CLL_GradientOn", true)
					if not d:IsA("ImageLabel") and d.Parent then
						pcall(function() d.Parent:SetAttribute("CLL_GradientOn", true) end)
					end
					local base = d:GetAttribute("CLL_IconSelected") and Color3.new(1, 1, 1) or Color3.new(0.82, 0.82, 0.82)
					if d:IsA("ImageLabel") then d.ImageColor3 = base else d.BackgroundColor3 = base end
				end
			end)
		end
	end
	if ST.MenuFrameStrokeGradEnabled then
		F.ensureStrokeLiquidAnim()
	end
end
_G.CLL_ApplyMenuFrameStrokeGradients = applyMenuFrameStrokeGradients

function applyMenuPanelTransparency()
	pcall(function()
		local sbT = math.clamp(tonumber(ST.MenuSidebarTransparency) or 0, 0, 0.95)
		local ctT = math.clamp(tonumber(ST.MenuContentTransparency) or 1, 0, 1)
		local hdT = math.clamp(tonumber(ST.MenuHeaderTransparency) or 1, 0, 1)
		local sb = (UIRefs and UIRefs.sidebar) or (window and window:FindFirstChild("Sidebar"))
		if sb and sb:IsA("GuiObject") then
			local col = F.panelTintColor(Theme.Panel)
			sb.BackgroundColor3 = col
			sb.BackgroundTransparency = sbT
			sb.ZIndex = 5
			F.ensurePanelGradient(sb, col)
		end
		local hd = (UIRefs and UIRefs.header) or (window and window:FindFirstChild("Header"))
		if hd and hd:IsA("GuiObject") then
			local col = F.panelTintColor(Theme.Bg)
			hd.BackgroundColor3 = col
			hd.BackgroundTransparency = hdT
			hd.ZIndex = 5
			F.ensurePanelGradient(hd, col)
		end
		local cf = (UIRefs and UIRefs.contentFrame) or (window and window:FindFirstChild("Content"))
		if cf and cf:IsA("GuiObject") then
			local col = F.panelTintColor(Theme.Bg)
			cf.BackgroundColor3 = col
			cf.BackgroundTransparency = ctT
			cf.ZIndex = 2
			F.ensurePanelGradient(cf, col)
		end
		if window then
			window.BackgroundColor3 = Theme.Bg
		end
		if window then
			for _, d in ipairs(window:GetDescendants()) do
				if d:IsA("GuiObject") then
					local role = d:GetAttribute("CLL_ThemeRole")
					local want = (role == "panel" or role == "row")
					if not want and (d:IsA("Frame") or d:IsA("ScrollingFrame") or d:IsA("CanvasGroup")) then
						if d.BackgroundTransparency < 0.92 and d:FindFirstChildOfClass("UICorner") then
							local bg = d.BackgroundColor3
							if (bg.R + bg.G + bg.B) > 0.05 then
								local sz = d.AbsoluteSize
								if sz.X >= 80 and sz.Y >= 28 then
									want = true
								end
							end
						end
					end
					if want then
						local base = (role == "row") and Theme.Row or Theme.Panel
						local col = F.panelTintColor(base)
						d.BackgroundColor3 = col
						F.ensurePanelGradient(d, col)
					end
				end
			end
		end
		pcall(applyMenuFrameStrokeGradients)
	end)
end
_G.CLL_ApplyMenuPanelTransparency = applyMenuPanelTransparency

function refreshMenuBackground()
	pcall(function()
		if not window or not window.Parent then return end
		-- solid / gradient background (no orbs)
		if menuBgFill and menuBgFill.Parent then
			local c1 = ST.MenuBgColor or Theme.Bg
			menuBgFill.BackgroundColor3 = c1
			-- show fill when solid color OR gradient is on
			local show = ST.MenuBgColorEnabled or ST.MenuGradientEnabled
			menuBgFill.BackgroundTransparency = show and 0 or 1
			local oldG = menuBgFill:FindFirstChild("CLL_BgGrad")
			if oldG then oldG:Destroy() end
			if ST.MenuGradientEnabled then
				local g = Instance.new("UIGradient")
				g.Name = "CLL_BgGrad"
				local c2 = ST.MenuGradientColor2 or Color3.fromRGB(40, 20, 70)
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, c1),
					ColorSequenceKeypoint.new(1, c2),
				})
				g.Rotation = tonumber(ST.MenuGradientRotation) or 45
				g.Parent = menuBgFill
			end
		end
		-- destroy any leftover orb visuals permanently
		if menuOrbFolder then
			for _, c in ipairs(menuOrbFolder:GetChildren()) do
				pcall(function() c:Destroy() end)
			end
			if menuOrbConn then
				pcall(function() menuOrbConn:Disconnect() end)
				menuOrbConn = nil
			end
			menuOrbFolder.Visible = false
		end
		pcall(applyMenuPanelTransparency)
		if not F._SkipGridRebuild and rebuildMenuGrid and ST.MenuGridEnabled then
			pcall(rebuildMenuGrid)
		elseif menuGridFolder then
			pcall(function() menuGridFolder:Destroy() end)
			menuGridFolder = nil
		end
	end)
end

_G.CLL_RefreshMenuBackground = refreshMenuBackground
task.defer(function()
	task.wait(0.05)
	pcall(refreshMenuBackground)
end)

-- bottom-right resize handle + layout sync
pcall(function()
	local DEFAULT_W, DEFAULT_H = DESIGN_W, DESIGN_H
	local function applyLayoutSize(nw, nh)
		window.Size = UDim2.fromOffset(nw, nh)
	local sb = (UIRefs and UIRefs.sidebar) or (window:FindFirstChild("Sidebar")) or sidebar
	if sb then
		sb.Size = UDim2.fromOffset(150, nh - 140)
		local names = { "Combat", "Movement", "Visual", "Effects", "Target", "Keybinds", "VR", "Spectate", "Settings" }
		local h = math.clamp(math.floor((nh - 140 - 16) / #names - 4), 18, 34)
		for i, name in ipairs(names) do
			local btn = sb:FindFirstChild(name)
			if btn and btn:IsA("GuiObject") then
				btn.Size = UDim2.new(1, -16, 0, h)
				btn.Position = UDim2.fromOffset(8, 8 + (i - 1) * (h + 4))
			end
		end
	end
		local cf = (UIRefs and UIRefs.contentFrame) or contentFrame
		if cf then
			cf.Size = UDim2.new(1, -162, 1, -56)
		end
		local drawer = window:FindFirstChild("FeatureDrawer")
		if drawer then
			drawer.Size = UDim2.fromOffset(300, math.max(200, nh - 66))
		end
		local profilePage = (pages and pages.Profile) or (UIRefs and UIRefs.profilePage)
		if profilePage then
			local panel = profilePage:FindFirstChild("ProfilePanel")
			if panel then
				panel.Size = UDim2.new(1, -40, 1, -40)
				panel.Position = UDim2.fromOffset(20, 20)
				-- keep stats area filling remaining height so content scrolls when short
				for _, ch in ipairs(panel:GetChildren()) do
					if ch:IsA("ScrollingFrame") then
						ch.Size = UDim2.new(1, -40, 0, math.max(60, panel.AbsoluteSize.Y - 210))
					end
				end
			end
		end
	end

	local old = window:FindFirstChild("CLL_ResizeHandle")
	if old then old:Destroy() end
	local oldR = window:FindFirstChild("CLL_ResizeReset")
	if oldR then oldR:Destroy() end

	local handle = Instance.new("TextButton")
	handle.Name = "CLL_ResizeHandle"
	handle.Text = ""
	handle.AutoButtonColor = false
	handle.Size = UDim2.fromOffset(18, 18)
	handle.Position = UDim2.new(1, -18, 1, -18)
	handle.BackgroundColor3 = Theme.Accent
	handle.BackgroundTransparency = 0.25
	handle.ZIndex = 50
	handle.Parent = window
	Instance.new("UICorner", handle).CornerRadius = UDim.new(0, 4)
	pcall(function()
		subscribeTheme(function()
			if handle and handle.Parent then handle.BackgroundColor3 = Theme.Accent end
		end)
	end)

	local resetBtn = Instance.new("TextButton")
	resetBtn.Name = "CLL_ResizeReset"
	resetBtn.Text = "RST"
	resetBtn.Font = Enum.Font.GothamBold
	resetBtn.TextSize = 10
	resetBtn.TextColor3 = Color3.fromRGB(240, 242, 248)
	resetBtn.AutoButtonColor = false
	resetBtn.Size = UDim2.fromOffset(28, 18)
	resetBtn.Position = UDim2.new(1, -48, 1, -18)
	resetBtn.BackgroundColor3 = Theme.Row
	resetBtn.BackgroundTransparency = 0.15
	resetBtn.ZIndex = 50
	resetBtn.Parent = window
	Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 4)
	resetBtn.MouseButton1Click:Connect(function()
		applyLayoutSize(DEFAULT_W, DEFAULT_H)
	end)

	local dragging, startMouse, startSize = false, nil, nil
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startMouse = Vector2.new(input.Position.X, input.Position.Y)
			startSize = Vector2.new(window.AbsoluteSize.X, window.AbsoluteSize.Y)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startMouse
			local nw = math.clamp(math.floor(startSize.X + delta.X), 700, 1400)
			local nh = math.clamp(math.floor(startSize.Y + delta.Y), 460, 900)
			applyLayoutSize(nw, nh)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end)



window.Visible = false
local uiScale = new("UIScale", { Parent = window })
local baseScale = 1; local animFactor = new("NumberValue", { Value = 1, Parent = gui })
function applyScale() uiScale.Scale = math.max(baseScale * animFactor.Value, 0.001) end
animFactor.Changed:Connect(applyScale)
function fit() local cam = workspace.CurrentCamera; if not cam then return end; local vs = cam.ViewportSize; baseScale = math.clamp(math.min((vs.X - 24) / DESIGN_W, (vs.Y - 24) / DESIGN_H), 0.4, 1); applyScale() end
fit(); workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

local header = new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Parent = window })
local logoLabel = label({ Text = "CLL", Font = Enum.Font.Michroma, TextSize = 26, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.fromOffset(100, 48), Position = UDim2.fromOffset(23, 8), TextYAlignment = Enum.TextYAlignment.Center, Parent = header })
logoLabel.TextColor3 = Color3.fromRGB(255, 255, 255) -- Always white
local verLabel = label({ Text = "v16.32", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(50, 48), Position = UDim2.fromOffset(85, 8), TextYAlignment = Enum.TextYAlignment.Center, Parent = header })
local timeLabel = label({ Text = "Session: 00:00", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(150, 48), Position = UDim2.fromOffset(178, 8), TextYAlignment = Enum.TextYAlignment.Center, Parent = header })
task.spawn(function()
	while not ST.isUnloaded do
		local e = os.clock() - SessionStartTime
		timeLabel.Text = string.format("Session: %02d:%02d", math.floor(e/60), math.floor(e%60))
		task.wait(1)
	end
end)

local headerToastHolder = new("Frame", {
	Size = UDim2.new(0, 300, 1, -8),
	Position = UDim2.new(1, -310, 0, 12),
	BackgroundTransparency = 1,
	Parent = header,
}, {
	new("UIListLayout", {
		Padding = UDim.new(0, 5),
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})
UIRefs.headerToasts = headerToastHolder
local _toastSeq = 0

function showHeaderToast(title, body, kind, dur)
	-- prevent stacking: drop oldest if too many, replace same title
	pcall(function()
		local holder = headerToastHolder or UIRefs.headerToasts
		if not holder then return end
		local kids = holder:GetChildren()
		local same = {}
		for _, c in ipairs(kids) do
			if c:IsA("Frame") then
				local tl = c:FindFirstChild("Title") or c:FindFirstChildWhichIsA("TextLabel")
				if tl and tostring(tl.Text) == tostring(title or "") then
					same[#same + 1] = c
				end
			end
		end
		for _, c in ipairs(same) do pcall(function() c:Destroy() end) end
		local frames = {}
		for _, c in ipairs(holder:GetChildren()) do
			if c:IsA("Frame") then frames[#frames + 1] = c end
		end
		while #frames > 1 do
			pcall(function() frames[1]:Destroy() end)
			table.remove(frames, 1)
		end
	end)
	if ST.isUnloaded then return end
	kind = kind or "info"
	dur = tonumber(dur) or 2.6
	title = tostring(title or "")
	body = tostring(body or "")
	local col = Theme.Accent or Color3.fromRGB(100, 160, 255)
	if kind == "success" then col = Color3.fromRGB(80, 210, 140)
	elseif kind == "error" then col = Color3.fromRGB(255, 95, 110)
	elseif kind == "warn" then col = Color3.fromRGB(255, 190, 80)
	end
	_toastSeq += 1
	local card = Instance.new("Frame")
	card.Name = "CLL_Toast"
	card.LayoutOrder = _toastSeq
	card.Size = UDim2.fromOffset(240, 44)
	card.BackgroundColor3 = Theme.Panel or Color3.fromRGB(22, 22, 30)
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.Parent = headerToastHolder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke")
	stroke.Color = col
	stroke.Thickness = 1.2
	stroke.Transparency = 1
	stroke.Parent = card
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, -10)
	bar.Position = UDim2.fromOffset(6, 5)
	bar.BackgroundColor3 = col
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 12
	tLbl.TextColor3 = Color3.fromRGB(240, 242, 250)
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Text = title
	tLbl.TextTransparency = 1
	tLbl.Size = UDim2.new(1, -20, 0, 16)
	tLbl.Position = UDim2.fromOffset(14, 6)
	tLbl.Parent = card
	local bLbl = Instance.new("TextLabel")
	bLbl.BackgroundTransparency = 1
	bLbl.Font = Enum.Font.Gotham
	bLbl.TextSize = 11
	bLbl.TextColor3 = Theme.Dim or Color3.fromRGB(160, 165, 180)
	bLbl.TextXAlignment = Enum.TextXAlignment.Left
	bLbl.Text = body
	bLbl.TextTransparency = 1
	bLbl.TextTruncate = Enum.TextTruncate.AtEnd
	bLbl.Size = UDim2.new(1, -20, 0, 14)
	bLbl.Position = UDim2.fromOffset(14, 24)
	bLbl.Parent = card
	local tiIn = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	TweenService:Create(card, tiIn, { BackgroundTransparency = ST.WatermarkTransparency or 0.3, Size = UDim2.fromOffset(268, 44) }):Play()
	TweenService:Create(stroke, tiIn, { Transparency = 0.25 }):Play()
	TweenService:Create(bar, tiIn, { BackgroundTransparency = 0 }):Play()
	TweenService:Create(tLbl, tiIn, { TextTransparency = 0 }):Play()
	TweenService:Create(bLbl, tiIn, { TextTransparency = 0.15 }):Play()
	task.delay(math.max(0.8, dur), function()
		if not card or not card.Parent then return end
		local tiOut = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(card, tiOut, { BackgroundTransparency = 1, Size = UDim2.fromOffset(220, 36) }):Play()
		TweenService:Create(stroke, tiOut, { Transparency = 1 }):Play()
		TweenService:Create(bar, tiOut, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(tLbl, tiOut, { TextTransparency = 1 }):Play()
		local t2 = TweenService:Create(bLbl, tiOut, { TextTransparency = 1 })
		t2:Play()
		t2.Completed:Wait()
		pcall(function() card:Destroy() end)
	end)
end
_G.CLL_HeaderToast = showHeaderToast

-- Icons & Tabs
function makeIcon(parent, build)
	local holder = new("Frame", { Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = parent })
	pcall(function() holder:SetAttribute("CLL_DrawnIcon", true) end)
	local fills, strokes = {}, {}; local kit = {}
	-- icon idle: readable gray (not Theme.Dim near-black)
	local iconIdle = Color3.fromRGB(155, 165, 190)
	function kit.bar(w, h, x, y, rot, par) local f = new("Frame", { Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Rotation = rot or 0, BackgroundColor3 = iconIdle, BorderSizePixel = 0, Parent = par or holder }, { corner(1) }); pcall(function() f:SetAttribute("CLL_IconFill", true) end); table.insert(fills, f); return f end
	function kit.disc(d, x, y, par) local f = new("Frame", { Size = UDim2.fromOffset(d, d), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), BackgroundColor3 = iconIdle, BorderSizePixel = 0, Parent = par or holder }, { round() }); pcall(function() f:SetAttribute("CLL_IconFill", true) end); table.insert(fills, f); return f end
	function kit.ring(w, h, x, y, t, par) local f = new("Frame", { Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), BackgroundTransparency = 1, Parent = par or holder }, { round() }); local s = stroke(iconIdle, t or 1.5); s.Parent = f; pcall(function() s:SetAttribute("CLL_IconStroke", true) end); table.insert(strokes, s); return f end
	function kit.group(par) return new("Frame", { Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(11, 11), BackgroundTransparency = 1, Parent = par or holder }) end
	build(kit)
	local function setColor(c, sel)
		-- never paint icons near-black
		if typeof(c) == "Color3" then
			local lum = c.R * 0.3 + c.G * 0.59 + c.B * 0.11
			if lum < 0.28 then c = iconIdle end
		else
			c = iconIdle
		end
		local gradOn = parent:GetAttribute("CLL_GradientOn") == true
		local base = gradOn and (sel and Color3.new(1, 1, 1) or Color3.new(0.82, 0.82, 0.82)) or c
		for _, f in ipairs(fills) do
			f.BackgroundColor3 = base
			pcall(function() f:SetAttribute("CLL_IconSelected", sel == true) end)
		end
		for _, s in ipairs(strokes) do
			s.Color = base; s.Transparency = 0
			pcall(function() s:SetAttribute("CLL_IconSelected", sel == true) end)
		end
	end
	return setColor
end
local IconBuilders = {
	Combat = function(k) k.ring(14, 14, 11, 11, 1.5); k.bar(2, 5, 11, 2.5); k.bar(2, 5, 11, 19.5); k.bar(5, 2, 2.5, 11); k.bar(5, 2, 19.5, 11); k.disc(3, 11, 11) end,
	Movement = function(k) for _, x0 in ipairs({ 6.5, 13.5 }) do k.bar(8.5, 2, x0, 8, 45); k.bar(8.5, 2, x0, 14, -45) end end,
	Visual = function(k) local eye = k.ring(20, 12, 11, 11, 1.5); k.disc(5, 11, 11); return eye end,
	Effects = function(k) k.bar(8, 2.5, 11, 11, 0); k.bar(8, 2.5, 11, 11, 90); k.bar(6, 2, 11, 11, 45); k.bar(6, 2, 11, 11, -45); k.disc(2.5, 11, 11); for _, pos in ipairs({{5, 5}, {17, 5}, {5, 17}, {17, 17}}) do k.bar(4, 2, pos[1], pos[2], 0); k.bar(4, 2, pos[1], pos[2], 90); k.disc(1.5, pos[1], pos[2]) end end,
	Target = function(k) k.ring(19, 19, 11, 11, 1.5); k.ring(9, 9, 11, 11, 1); k.disc(3, 11, 11); k.bar(9, 1.5, 15.5, 11, 0); k.disc(3, 16.5, 6.5) end,
	Keybinds = function(k) k.ring(18, 18, 11, 11, 2); k.bar(2, 10, 9, 11, 20); k.bar(2, 10, 13, 11, -20); k.bar(5, 1.5, 11, 12, 0) end,
	Settings = function(k) local g = k.group(); for _, r in ipairs({{ 5, 8, { 3, 2 }, { 16, 8 } }, { 11, 15, { 6.5, 9 }, nil }, { 17, 11, { 4.5, 5 }, { 17.5, 5 } }}) do local y, kx, l, rt = r[1], r[2], r[3], r[4]; if l then k.bar(l[2], 2, l[1], y, 0, g) end; if rt then k.bar(rt[2], 2, rt[1], y, 0, g) end; k.disc(5, kx, y, g) end; return g end,
	VR = function(k) k.ring(16, 10, 11, 11, 1.5); k.disc(6, 7, 11); k.disc(6, 15, 11); k.bar(2, 4, 11, 5, 0) end,
	Spectate = function(k)
		-- filled person: tightly overlapping discs form one smooth body + head
		k.disc(10, 8, 16)
		k.disc(10, 11, 16)
		k.disc(10, 14, 16)
		k.disc(6.5, 11, 6)
	end,
	Profile = function(k) k.ring(18, 18, 11, 11, 2); k.bar(2, 10, 9, 11, 20); k.bar(2, 10, 13, 11, -20); k.bar(5, 1.5, 11, 12, 0) end,
}

local TAB_ORDER = { "Combat", "Movement", "Visual", "Effects", "Target", "Keybinds", "VR", "Spectate", "Settings" }
local TAB_SLIDE_INDEX = {}
for i, n in ipairs(TAB_ORDER) do TAB_SLIDE_INDEX[n] = i end
TAB_SLIDE_INDEX["Profile"] = #TAB_ORDER + 1
local sidebar = new("Frame", { Name = "Sidebar", Size = UDim2.fromOffset(150, DESIGN_H - 140), Position = UDim2.fromOffset(12, 60), BackgroundColor3 = Theme.Panel, ZIndex = 5, Parent = window }, { corner(16), stroke() })
UIRefs.sidebar = sidebar
local pages, tabs = {}, {}
local currentTab
local tabIndicator = new("Frame", {
	Name = "TabIndicator",
	Size = UDim2.new(1, -16, 0, 34),
	Position = UDim2.fromOffset(8, 8),
	BackgroundColor3 = Theme.TabOn,
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	ZIndex = 1,
	Parent = sidebar,
}, { corner(10) })
local tabIndicatorStroke = nil
pcall(function()
	tabIndicatorStroke = Instance.new("UIStroke")
	tabIndicatorStroke.Name = "CLL_TabIndStroke"
	tabIndicatorStroke.Color = Theme.Accent
	tabIndicatorStroke.Thickness = 2
	tabIndicatorStroke.Transparency = 0.15
	tabIndicatorStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	tabIndicatorStroke.Parent = tabIndicator
end)
if subscribeTheme then
	subscribeTheme(function()
		pcall(function()
			if tabIndicator then tabIndicator.BackgroundColor3 = Theme.TabOn end
			if tabIndicatorStroke then
				local g = tabIndicatorStroke:FindFirstChild("CLL_StrokeGrad")
				if g then g:Destroy() end
				tabIndicatorStroke.Color = Theme.Accent
				tabIndicatorStroke.Transparency = 0.15
			end
		end)
	end)
end
function F.tabBtnLocalY(btn)
	if not btn then return 8 end
	local pos = btn.Position
	if typeof(pos) == "UDim2" and pos.Y.Scale ~= 0 then
		local parentH = (sidebar and sidebar.Size.Y.Offset) or 0
		if parentH < 8 then parentH = (DESIGN_H or 520) - 140 end
		return pos.Y.Scale * parentH + pos.Y.Offset
	end
	return (typeof(pos) == "UDim2" and pos.Y.Offset) or 8
end
function F.tabBtnLocalH(btn)
	if not btn then return 34 end
	local sz = btn.Size
	if typeof(sz) == "UDim2" then
		if sz.Y.Scale ~= 0 then
			local parentH = (sidebar and sidebar.Size.Y.Offset) or ((DESIGN_H or 520) - 140)
			return sz.Y.Scale * parentH + sz.Y.Offset
		end
		return sz.Y.Offset
	end
	return 34
end
local contentFrame = new("Frame", {
	Name = "Content",
	Size = UDim2.new(1, -162, 1, -56),
	Position = UDim2.fromOffset(162, 56),
	BackgroundColor3 = Theme.Bg,
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 3,
	Parent = window,
})
UIRefs.contentFrame = contentFrame
pcall(function() contentFrame.ZIndex = 2 end)

-- page transition token + pixel-snapped runners.
-- Fractional positions make 1px strokes render straddled across two pixel
-- rows (half opacity -> borders "disappear"); rounding every frame keeps
-- every border crisp at all times.
local tabAnimToken = 0
local _pageSlideAnim = nil
local _tabIndAnim = nil
local function glideTabIndicator(targetY, targetH)
	if _tabIndAnim then
		pcall(function() _tabIndAnim:Disconnect() end)
		_tabIndAnim = nil
	end
	if not tabIndicator then return end
	local startY = tabIndicator.Position.Y.Offset
	local startH = tabIndicator.Size.Y.Offset
	local t0 = os.clock()
	local dur = 0.26
	_tabIndAnim = RunService.RenderStepped:Connect(function()
		pcall(function()
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			local e = 1 - (1 - a) * (1 - a) * (1 - a) * (1 - a) * (1 - a) -- quint out
			local y = math.floor((startY + (targetY - startY) * e) + 0.5)
			local h = math.floor((startH + (targetH - startH) * e) + 0.5)
			tabIndicator.Position = UDim2.new(0, 8, 0, y)
			tabIndicator.Size = UDim2.new(1, -16, 0, h)
			if a >= 1 then
				_tabIndAnim:Disconnect()
				_tabIndAnim = nil
			end
		end)
	end)
end
local function stopTabIndicatorAnim()
	if _tabIndAnim then
		pcall(function() _tabIndAnim:Disconnect() end)
		_tabIndAnim = nil
	end
end

function selectTab(name)
	pcall(function() if closeDrawer then closeDrawer() end end)
	if not pages[name] then return end
	local prev = currentTab
	if prev == name then
		-- still refresh highlights
	else
		currentTab = name
	end
	currentTab = name

	-- sidebar highlight + sliding indicator (Profile Scale Y via tabBtnLocalY)
	for n, tab in pairs(tabs) do
		local on = (n == name)
		if tab and typeof(tab.btn) == "Instance" then
			pcall(function()
				if n == "Profile" then
					TweenService:Create(tab.btn, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						BackgroundTransparency = on and 0.05 or 0.2,
					}):Play()
					-- highlight the card itself: its own stroke lights up accent
					local cst = tab.btn:FindFirstChildOfClass("UIStroke")
					if cst then
						TweenService:Create(cst, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
							Color = on and Theme.Accent or Theme.Stroke,
							Thickness = on and 2 or 1,
						}):Play()
					end
				else
					TweenService:Create(tab.btn, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						BackgroundTransparency = on and 0.15 or 1,
						BackgroundColor3 = Theme.TabOn,
					}):Play()
				end
			end)
			if on and tabIndicator and tab.btn then
				if n == "Profile" then
					-- the card carries its own highlight; stop the glide and fade out
					pcall(stopTabIndicatorAnim)
					pcall(function()
						TweenService:Create(tabIndicator, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
							BackgroundTransparency = 1,
						}):Play()
					end)
					if tabIndicatorStroke then
						pcall(function()
							TweenService:Create(tabIndicatorStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
								Transparency = 1,
							}):Play()
						end)
					end
				else
					pcall(function()
						local targetY = F.tabBtnLocalY(tab.btn)
						local targetH = F.tabBtnLocalH(tab.btn)
						-- pixel-snapped glide: borders never blur mid-motion
						glideTabIndicator(targetY, targetH)
						tabIndicator.BackgroundColor3 = Theme.TabOn
						tabIndicator.BackgroundTransparency = 0.15
						if tabIndicatorStroke then
							pcall(function()
								local g = tabIndicatorStroke:FindFirstChild("CLL_StrokeGrad")
								if g then g:Destroy() end
								tabIndicatorStroke.Color = Theme.Accent
								tabIndicatorStroke.Transparency = 0.15
							end)
						end
					end)
				end
			end
		end
		-- icons: Accent when on, soft gray when off (never pure Dim)
		if tab and tab.setColor then
			pcall(tab.setColor, on and Theme.Accent or Color3.fromRGB(155, 165, 190), on)
		end
		if tab and typeof(tab.lbl) == "Instance" then
			pcall(function()
				TweenService:Create(tab.lbl, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					TextColor3 = on and Theme.Text or Color3.fromRGB(155, 165, 190),
				}):Play()
			end)
		end
	end

	-- page transition: seamless strip, pixel-snapped. Both pages move whole
	-- pixels per frame (same distance / duration / easing) so panel strokes
	-- never blur mid-motion.
	tabAnimToken += 1
	local token = tabAnimToken
	local incoming = pages[name]
	local outgoing = (prev and prev ~= name) and pages[prev] or nil

	if _pageSlideAnim then
		pcall(function() _pageSlideAnim:Disconnect() end)
		_pageSlideAnim = nil
	end

	if typeof(incoming) == "Instance" then
		pcall(function()
			if outgoing and typeof(outgoing) == "Instance" then
				local dir = 1
				local ia, ib = TAB_SLIDE_INDEX[prev], TAB_SLIDE_INDEX[name]
				if ia and ib and ia ~= ib then dir = (ib > ia) and 1 or -1 end
				local w = ((window and window.Size.X.Offset) or (DESIGN_W or 920)) - 162
				if w < 8 then w = (DESIGN_W or 920) - 162 end
				local wasVisible = incoming.Visible == true
				incoming.Visible = true
				incoming.ZIndex = 4
				outgoing.Visible = true
				outgoing.ZIndex = 3
				-- continue from wherever pages actually are (no teleporting)
				local startIn = wasVisible and incoming.Position.X.Offset or (dir * w)
				local startOut = outgoing.Position.X.Offset
				if not wasVisible then incoming.Position = UDim2.fromOffset(startIn, 0) end
				local t0 = os.clock()
				local dur = 0.3
				_pageSlideAnim = RunService.RenderStepped:Connect(function()
					pcall(function()
						local a = math.clamp((os.clock() - t0) / dur, 0, 1)
						local e = 1 - (1 - a) * (1 - a) * (1 - a) * (1 - a) * (1 - a)
						incoming.Position = UDim2.fromOffset(math.floor((startIn - startIn * e) + 0.5), 0)
						outgoing.Position = UDim2.fromOffset(math.floor((startOut + (-dir * w - startOut) * e) + 0.5), 0)
						if a >= 1 then
							_pageSlideAnim:Disconnect()
							_pageSlideAnim = nil
							if token == tabAnimToken and outgoing ~= pages[currentTab] then
								outgoing.Visible = false
								outgoing.Position = UDim2.fromOffset(0, 0)
								outgoing.ZIndex = 3
							end
						end
					end)
				end)
			else
				-- first open / re-click: settle in place at a pixel-exact spot
				incoming.Visible = true
				incoming.ZIndex = 3
				incoming.Position = UDim2.fromOffset(0, 0)
			end
		end)
	end

	-- hide any other pages (safety)
	for n, pg in pairs(pages) do
		if typeof(pg) == "Instance" and n ~= name and n ~= prev then
			pg.Visible = false
			pcall(function()
				pg.Position = UDim2.fromOffset(0, 0)
			end)
		end
	end
end

for idx, name in ipairs(TAB_ORDER) do
	local btn = new("TextButton", { Name = name, Text = "", AutoButtonColor = false, Size = UDim2.new(1, -16, 0, 34), Position = UDim2.fromOffset(8, 8 + (idx - 1) * 38), BackgroundColor3 = Theme.TabOn, BackgroundTransparency = 1, ZIndex = 2, Parent = sidebar }, { corner(10) })
	local iconFrame = new("Frame", { Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), BackgroundTransparency = 1, Parent = btn })
	local iconMap = { Combat = "combat", Movement = "movement", Visual = "visual", Target = "radar", Effects = "effects", Keybinds = "keybinds", VR = "vr", Spectate = "spectate", Settings = "settings" }
	local iconAsset = CLL_IconAssets[iconMap[name]]
	local setColor
	if iconAsset then
		local sz = (name == "Target") and 26 or 22
		local img = new("ImageLabel", { Image = iconAsset, Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(10, 17), BackgroundTransparency = 1, ImageColor3 = ICON_IDLE, Parent = btn })
		pcall(function() img:SetAttribute("CLL_TabIcon", true) end)
		setColor = function(c, sel)
			if img:GetAttribute("CLL_GradientOn") then
				img.ImageColor3 = sel and Color3.new(1, 1, 1) or ICON_IDLE
			else
				img.ImageColor3 = c
			end
			pcall(function() img:SetAttribute("CLL_IconSelected", sel == true) end)
		end
	else
		setColor = makeIcon(iconFrame, IconBuilders[name] or IconBuilders.Settings)
	end
	local labelX = (name == "Target" and iconAsset) and 44 or 40
	local tabKey = "tab_" .. name
	local lbl = label({ Text = F.Lt(tabKey, name), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Theme.Dim, Size = UDim2.new(1, -48, 1, 0), Position = UDim2.fromOffset(labelX, 0), Parent = btn, LangKey = tabKey })
	tabs[name] = { btn = btn, setColor = setColor, lbl = lbl }
	pages[name] = new("Frame", { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = contentFrame })
	local tabName = name
	subscribeTheme(function()
		local on = currentTab == tabName
		setColor(on and Theme.Accent or ICON_IDLE, on)
	end)
	btn.MouseButton1Click:Connect(function() selectTab(name) end)
end

-- Profile
pages.Profile = new("Frame", { Name = "Profile", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = contentFrame })
do
	local card = new("TextButton", { Name = "ProfileCard", Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(150, 56), Position = UDim2.new(0, 12, 1, -68), BackgroundColor3 = Theme.Row, ZIndex = 5, Parent = window }, { corner(12), stroke() })
	local avatar = new("ImageLabel", { Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = Theme.Off, Parent = card }, { round(), stroke() })
	task.spawn(function() local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100); if ok then avatar.Image = img end end)
	local nick = label({ Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamMedium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -56, 0, 18), Position = UDim2.fromOffset(52, 10), Parent = card })
	label({ Text = "@" .. LocalPlayer.Name, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -56, 0, 16), Position = UDim2.fromOffset(52, 28), Parent = card })
	tabs.Profile = { btn = card, setColor = function() end, lbl = nick }
	card.MouseButton1Click:Connect(function() selectTab("Profile") end)
end

local PAD = 20
function divider(parent, y) return new("Frame", { Size = UDim2.new(1, -PAD * 2, 0, 1), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = parent }) end

local pulseState = {}
function CLL_PulseBtn(btn)
	if not btn then return end
	pcall(function()
		local st = pulseState[btn] or {}
		pulseState[btn] = st
		local base = st.base
		if not base or typeof(base) ~= "Color3" then
			base = btn.BackgroundColor3
			st.base = base
		end
		local baseTxt = st.baseTxt or btn.TextColor3
		st.baseTxt = baseTxt
		if st.up then st.up:Cancel() end
		if st.down then st.down:Cancel() end
		btn.BackgroundColor3 = base
		btn.TextColor3 = baseTxt
		st.up = TweenService:Create(btn, TweenInfo.new(0.12), {
			BackgroundColor3 = Theme.Accent, TextColor3 = Color3.new(1, 1, 1)
		})
		st.up:Play()
		st.down = TweenService:Create(btn, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = base, TextColor3 = baseTxt
		})
		task.delay(0.14, function()
			if st.down then st.down:Play() end
		end)
	end)
end

function toggle(parent, cy, text, cb, initial, getState, desc)
	-- title + switch on one row; optional dim desc under title
	if text ~= "" then label({ Text = text, Size = UDim2.new(1, -90, 0, 20), Position = UDim2.fromOffset(PAD, cy), Parent = parent }) end
	if type(desc) == "string" and desc ~= "" then
		label({
			Text = desc,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Theme.Dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			Size = UDim2.new(1, -PAD * 2 - 50, 0, 28),
			Position = UDim2.fromOffset(PAD, cy + 20),
			Parent = parent,
		})
	end
	local state = (getState and getState() or initial) and true or false
	local sw = new("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(42, 24),
		Position = UDim2.new(1, -PAD - 42, 0, cy), BackgroundColor3 = Theme.Off, Parent = parent
	}, { corner(12), stroke() })
	local knob = new("Frame", {
		Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Theme.Bg, Parent = sw
	}, { corner(9) })
	knob:SetAttribute("CLL_ToggleKnob", true)
	local strokeObj = sw:FindFirstChildOfClass("UIStroke")
	if strokeObj then
		strokeObj.Name = "CLL_ToggleStroke"
		strokeObj.Color = Theme.Stroke
		strokeObj.Thickness = 1
	end
	local function paint(hover)
		local onCol = Theme.OnTrack
		local offCol = hover and Theme.Row or Theme.Off
		local goalTrack = state and onCol or offCol
		local goalKnob = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
		pcall(function()
			TweenService:Create(sw, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				BackgroundColor3 = goalTrack
			}):Play()
			knob.Size = UDim2.fromOffset(18, 18)
			if knob:GetAttribute("CLL_ToggleKnob") == nil then knob:SetAttribute("CLL_ToggleKnob", true) end
			TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = goalKnob, BackgroundColor3 = state and Theme.Knob or Theme.Bg
			}):Play()
			if strokeObj then
				strokeObj.Color = Theme.Stroke
				strokeObj.Thickness = 1
			end
		end)
	end
	local function render()
		paint(false)
	end
	sw.MouseEnter:Connect(function() paint(true) end)
	sw.MouseLeave:Connect(function() paint(false) end)
	sw.MouseButton1Click:Connect(function()
		state = not state
		paint(true)
		pcall(function()
			if strokeObj then
				local c = strokeObj.Color
				TweenService:Create(strokeObj, TweenInfo.new(0.12), { Color = Theme.Accent, Thickness = 2.2 }):Play()
				task.delay(0.14, function()
					TweenService:Create(strokeObj, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = c, Thickness = 1 }):Play()
				end)
			end
		end)
		if cb then cb(state) end
	end)
	render(); subscribeTheme(render)
	local function set(val, fire)
		val = val and true or false
		if state == val then render(); return end
		state = val
		render()
		if fire and cb then cb(state) end
	end
	if getState then
		table.insert(UI_SyncHooks, function()
			pcall(function() set(getState() == true, false) end)
		end)
	end
	return set
end

function slider(parent, cy, text, min, max, default, step, cb, getValue, desc)
	-- layout: title+value at cy, optional dim desc below, track under that
	label({ Text = text, Size = UDim2.new(1, -90, 0, 16), Position = UDim2.fromOffset(PAD, cy), Parent = parent })
	local valueLbl = label({ Text = tostring(default), TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(50, 16), Position = UDim2.new(1, -PAD - 50, 0, cy), Parent = parent })
	local trackY = cy + 22
	if type(desc) == "string" and desc ~= "" then
		label({
			Text = desc,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Theme.Dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Size = UDim2.new(1, -PAD * 2, 0, 14),
			Position = UDim2.fromOffset(PAD, cy + 16),
			Parent = parent,
		})
		trackY = cy + 34
	end
	local track = new("Frame", { Size = UDim2.new(1, -PAD * 2, 0, 5), Position = UDim2.fromOffset(PAD, trackY), BackgroundColor3 = Theme.Off, BorderSizePixel = 0, Parent = parent }, { corner(3) })
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track }, { corner(3) })
	local knob = new("Frame", { Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Theme.Knob, Parent = track }, { corner(5) })
	pcall(function() fill:SetAttribute("CLL_SliderFill", true); knob:SetAttribute("CLL_SliderKnob", true) end)
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromScale(0, 0.5), AnchorPoint = Vector2.new(0, 0.5), Parent = track })
	local lastV = nil
	local function apply(a, fire)
		a = math.clamp(a, 0, 1); fill.Size = UDim2.fromScale(a, 1); knob.Position = UDim2.fromScale(a, 0.5)
		local v = min + (max - min) * a
		if step and step > 0 then v = math.floor(v / step + 0.5) * step end
		if step >= 1 then v = math.floor(v + 0.5) end
		valueLbl.Text = (step < 1) and string.format("%.3g", v) or tostring(v)
		if fire and v ~= lastV then lastV = v; if cb then cb(v) end end
	end
	local function setFromValue(v, fire)
		v = tonumber(v) or default
		v = math.clamp(v, min, max)
		local a = (v - min) / math.max(max - min, 1e-6)
		lastV = nil
		apply(a, fire and true or false)
		lastV = v
	end
	local dragging = false
	local function fromInput(i) apply((i.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), true) end
	hit.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; fromInput(i) end end)
	UIS.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then fromInput(i) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
	subscribeTheme(function() fill.BackgroundColor3 = Theme.Accent end)
	lastV = default; apply((default - min) / math.max(max - min, 1e-6), false)
	if getValue then
		table.insert(UI_SliderHooks, function()
			pcall(function() setFromValue(getValue(), false) end)
		end)
	end
	return setFromValue
end

function makeMiniToggle(parent, initial, cb)
	local state = initial == true
	local sw = new("TextButton", {
		Text = "", AutoButtonColor = false, Active = true, Size = UDim2.fromOffset(42, 24),
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
		BackgroundColor3 = Theme.Off, ZIndex = 5, Parent = parent
	}, { corner(12), stroke() })
	local knob = new("Frame", {
		Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Theme.Bg, ZIndex = 6, Parent = sw
	}, { corner(9) })
	local strokeObj = sw:FindFirstChildOfClass("UIStroke")
	if strokeObj then
		strokeObj.Name = "CLL_ToggleStroke"
		strokeObj.Color = Theme.Stroke
		strokeObj.Thickness = 1
	end
	local function paint(hover)
		local goalTrack = state and Theme.OnTrack or (hover and Theme.Row or Theme.Off)
		local goalKnob = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
		pcall(function()
			TweenService:Create(sw, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				BackgroundColor3 = goalTrack
			}):Play()
			knob.Size = UDim2.fromOffset(18, 18)
			if knob:GetAttribute("CLL_ToggleKnob") == nil then knob:SetAttribute("CLL_ToggleKnob", true) end
			TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = goalKnob, BackgroundColor3 = state and Theme.Knob or Theme.Bg
			}):Play()
			if strokeObj then
				strokeObj.Color = Theme.Stroke
				strokeObj.Thickness = 1
			end
		end)
	end
	local function render() paint(false) end
	sw.MouseEnter:Connect(function() paint(true) end)
	sw.MouseLeave:Connect(function() paint(false) end)
	sw.MouseButton1Click:Connect(function()
		state = not state
		paint(true)
		pcall(function()
			if strokeObj then
				local c = strokeObj.Color
				TweenService:Create(strokeObj, TweenInfo.new(0.12), { Color = Theme.Accent, Thickness = 2.2 }):Play()
				task.delay(0.14, function()
					TweenService:Create(strokeObj, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = c, Thickness = 1 }):Play()
				end)
			end
		end)
		if cb then cb(state) end
	end)
	render()
	subscribeTheme(render)
	return function(v)
		local nv = v and true or false
		if state == nv then render(); return end
		state = nv
		render()
	end
end


function detailSlider(parent, order, text, min, max, default, step, cb)
	local wrap = new("Frame", { Size = UDim2.new(1, -16, 0, 52), BackgroundTransparency = 1, LayoutOrder = order, Parent = parent })
	label({ Text = text, TextSize = 13, TextColor3 = Theme.Dim, Size = UDim2.new(1, -50, 0, 18), Position = UDim2.fromOffset(0, 0), Parent = wrap })
	local valueLbl = label({ Text = tostring(default), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(48, 18), Position = UDim2.new(1, -48, 0, 0), Parent = wrap })
	local track = new("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromOffset(0, 28), BackgroundColor3 = Theme.Off, BorderSizePixel = 0, Parent = wrap }, { corner(4) })
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track }, { corner(4) })
	local knob = new("Frame", { Size = UDim2.fromOffset(9, 9), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Theme.Knob, Parent = track }, { corner(5) })
	pcall(function() fill:SetAttribute("CLL_SliderFill", true); knob:SetAttribute("CLL_SliderKnob", true) end)
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromScale(0, 0.5), AnchorPoint = Vector2.new(0, 0.5), Parent = track })
	local function apply(a, fire)
		a = math.clamp(a, 0, 1); fill.Size = UDim2.fromScale(a, 1); knob.Position = UDim2.fromScale(a, 0.5)
		local v = min + (max - min) * a
		if step and step > 0 then v = math.floor(v / step + 0.5) * step end
		if step >= 1 then v = math.floor(v + 0.5) end
		valueLbl.Text = (step and step < 1) and string.format("%.3f", v) or tostring(v)
		if fire then cb(v) end
	end
	local dragging = false
	local function fromInput(i) apply((i.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), true) end
	hit.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; fromInput(i) end end)
	UIS.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then fromInput(i) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
	subscribeTheme(function() fill.BackgroundColor3 = Theme.Accent end)
	apply((default - min) / math.max(max - min, 1e-6), false)
end

function detailColor(parent, order, title, getColor, setColor)
	local wrap = new("Frame", {
		Size = UDim2.new(1, -16, 0, 118),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = parent,
	})
	label({
		Text = title,
		TextSize = 13,
		TextColor3 = Theme.Dim,
		Size = UDim2.new(1, -40, 0, 18),
		Position = UDim2.fromOffset(0, 0),
		Parent = wrap,
	})
	local preview = new("Frame", {
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.new(1, -22, 0, 0),
		BackgroundColor3 = getColor(),
		BorderSizePixel = 0,
		Parent = wrap,
	}, { corner(4), stroke() })

	local function channel(row, name, getter, setter)
		local y = 26 + row * 28
		label({
			Text = name,
			TextSize = 12,
			TextColor3 = Theme.Text,
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.fromOffset(0, y),
			Parent = wrap,
		})
		local track = new("Frame", {
			Size = UDim2.new(1, -28, 0, 10),
			Position = UDim2.fromOffset(20, y + 3),
			BackgroundColor3 = Theme.Off,
			BorderSizePixel = 0,
			Parent = wrap,
		}, { corner(5) })
		local fill = new("Frame", {
			Size = UDim2.fromScale(math.clamp(getter(), 0, 1), 1),
			BackgroundColor3 = Theme.Accent,
			BorderSizePixel = 0,
			Parent = track,
		}, { corner(5) })
		pcall(function() fill:SetAttribute("CLL_SliderFill", true) end)
		local hit = new("TextButton", {
			Text = "",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 10),
			Position = UDim2.fromOffset(0, -5),
			Parent = track,
		})
		local dragging = false
		local function apply(a)
			a = math.clamp(a, 0, 1)
			fill.Size = UDim2.fromScale(a, 1)
			setter(a)
			local c = getColor()
			preview.BackgroundColor3 = c
			setColor(c)
		end
		hit.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				apply((i.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1))
			end
		end)
		UIS.InputChanged:Connect(function(i)
			if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
				apply((i.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1))
			end
		end)
		UIS.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
		end)
	end

	local col = getColor()
	local r, g, b = col.R, col.G, col.B
	channel(0, "R", function() return r end, function(v) r = v; setColor(Color3.new(r, g, b)); preview.BackgroundColor3 = Color3.new(r, g, b) end)
	channel(1, "G", function() return g end, function(v) g = v; setColor(Color3.new(r, g, b)); preview.BackgroundColor3 = Color3.new(r, g, b) end)
	channel(2, "B", function() return b end, function(v) b = v; setColor(Color3.new(r, g, b)); preview.BackgroundColor3 = Color3.new(r, g, b) end)
end


function detailTextBox(parent, order, text, getValue, setValue, placeholder)
	local wrap = new("Frame", { Size = UDim2.new(1, -16, 0, 48), BackgroundTransparency = 1, LayoutOrder = order, Parent = parent })
	label({ Text = text, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 0), Parent = wrap })
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, 0, 0, 26)
	box.Position = UDim2.fromOffset(0, 18)
	box.BackgroundColor3 = Theme.Row
	box.TextColor3 = Theme.Text
	box.PlaceholderText = placeholder or "rbxassetid://..."
	box.Text = tostring((getValue and getValue()) or "")
	box.TextSize = 12
	box.Font = Enum.Font.Gotham
	box.ClearTextOnFocus = false
	box.Parent = wrap
	pcall(function()
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	end)
	box.FocusLost:Connect(function()
		if setValue then pcall(setValue, box.Text) end
	end)
end

function detailToggle(parent, order, text, initial, cb, desc)
	local h = (type(desc) == "string" and desc ~= "") and 44 or 28
	local wrap = new("Frame", { Size = UDim2.new(1, -16, 0, h), BackgroundTransparency = 1, LayoutOrder = order, Parent = parent })
	label({ Text = text, TextSize = 13, Size = UDim2.new(1, -50, 0, 18), Position = UDim2.fromOffset(0, 0), Parent = wrap })
	if type(desc) == "string" and desc ~= "" then
		label({ Text = desc, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, TextWrapped = true, Size = UDim2.new(1, -50, 0, 20), Position = UDim2.fromOffset(0, 18), Parent = wrap })
	end
	makeMiniToggle(wrap, initial, cb)
end

local activeDrawer, activeDimmer = nil, nil
function detailDropdown(parent, order, text, options, getValue, setValue)
	-- options: { "Highlight", "SkyPillar", "Burst", "Shockwave", "All" }
	local wrap = new("Frame", { Size = UDim2.new(1, -16, 0, 52), BackgroundTransparency = 1, LayoutOrder = order, Parent = parent })
	label({ Text = text, TextSize = 13, TextColor3 = Theme.Dim, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 0), Parent = wrap })
	local cur = tostring((getValue and getValue()) or (options[1] or "All"))
	local btn = new("TextButton", {
		Text = cur, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text,
		AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 22),
		BackgroundColor3 = Theme.Row, Parent = wrap
	}, { corner(8), stroke() })
	local open = false
	local listFrame = nil
	local function close()
		open = false
		if listFrame then pcall(function() listFrame:Destroy() end); listFrame = nil end
	end
	btn.MouseButton1Click:Connect(function()
		if open then close(); return end
		open = true
		listFrame = new("Frame", {
			Size = UDim2.new(1, 0, 0, math.min(28 * #options, 140)),
			Position = UDim2.fromOffset(0, 52),
			BackgroundColor3 = Theme.Panel, ZIndex = 40, Parent = wrap
		}, { corner(8), stroke(), new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }) })
		for i, opt in ipairs(options) do
			local b = new("TextButton", {
				Text = opt, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.Text,
				AutoButtonColor = false, Size = UDim2.new(1, -4, 0, 26), LayoutOrder = i,
				BackgroundColor3 = (opt == cur) and Theme.Accent or Theme.Row, ZIndex = 41, Parent = listFrame
			}, { corner(6) })
			b.MouseButton1Click:Connect(function()
				cur = opt
				btn.Text = opt
				pcall(setValue, opt)
				close()
			end)
		end
	end)
end


function closeDrawer()
	local d, dim = activeDrawer, activeDimmer
	activeDrawer, activeDimmer = nil, nil
	if not d and not dim then return end
	if dim then local tdim = TweenService:Create(dim, TweenInfo.new(0.16), { BackgroundTransparency = 1 }); tdim:Play(); tdim.Completed:Connect(function() if dim then dim:Destroy() end end) end
	if d then local tw = TweenService:Create(d, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.new(1, 24, 0, 70) }); tw:Play(); tw.Completed:Connect(function() if d then d:Destroy() end end) end
end

function openFeatureDrawer(feat)
	closeDrawer()
	if not feat.buildDetail then return end
	local dimmer = new("TextButton", { Name = "Dimmer", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 80, Parent = window })
	local drawer = new("Frame", { Name = "FeatureDrawer", Size = UDim2.fromOffset(300, DESIGN_H - 66), Position = UDim2.new(1, 24, 0, 56), BackgroundColor3 = Theme.Panel, ZIndex = 90, Parent = window }, { corner(16), stroke() })
	drawer:SetAttribute("CLL_ThemeRole", "panel")
	activeDrawer, activeDimmer = drawer, dimmer
	if CLL_IconAssets.modulesettings then
		local di = new("ImageLabel", { Name = "CLL_DrawerSettingsIcon", Image = CLL_IconAssets.modulesettings, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(18, 17), BackgroundTransparency = 1, ImageColor3 = ICON_IDLE, ZIndex = 91, Parent = drawer })
		pcall(function() di:SetAttribute("CLL_TabIcon", true) end)
		label({ Text = feat.name, Font = Enum.Font.GothamBold, TextSize = 15, Size = UDim2.new(1, -76, 0, 24), Position = UDim2.fromOffset(44, 14), ZIndex = 91, Parent = drawer })
	else
		label({ Text = feat.name, Font = Enum.Font.GothamBold, TextSize = 15, Size = UDim2.new(1, -50, 0, 24), Position = UDim2.fromOffset(16, 14), ZIndex = 91, Parent = drawer })
	end
	local closeBtn = new("TextButton", { Text = "X", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Theme.Dim, BackgroundTransparency = 1, Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -40, 0, 10), ZIndex = 91, Parent = drawer })
	closeBtn.MouseButton1Click:Connect(closeDrawer)
	dimmer.MouseButton1Click:Connect(closeDrawer)
	new("Frame", { Size = UDim2.new(1, -32, 0, 1), Position = UDim2.fromOffset(16, 48), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, ZIndex = 91, Parent = drawer })
	local body = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -64), Position = UDim2.fromOffset(8, 56), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 91, Parent = drawer }, {
		new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
	})
	feat.buildDetail(body)
	dimmer.Name = "Dimmer"
	TweenService:Create(dimmer, TweenInfo.new(0.18), { BackgroundTransparency = 0.45 }):Play()
	TweenService:Create(drawer, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(1, -312, 0, 70) }):Play()
end

local FEAT_STATE = {
	["Invis"] = function() return ST.LocalInvisEnabled == true end,
	["Walk Speed"] = function() return ST.WalkSpeedEnabled end,
	["Jump Power"] = function() return ST.JumpPowerEnabled end,
	["Fly"] = function() return ST.FlyEnabled end,
	["Spin"] = function() return ST.SpinEnabled end,
	["No Clip"] = function() return ST.NoClipEnabled end,
	["Infinite Jump"] = function() return ST.InfiniteJumpEnabled end,
	["Anti-CC"] = function() return ST.AntiCCEnabled end,
	["ESP"] = function() return ESP_Config.Enabled end,
	["Highlight Chams"] = function() return ST.HighlightChamsEnabled end,
	["Aim Visualizer"] = function() return ST.TrueCrosshairEnabled end,
	["Bullet Tracers"] = function() return ST.TracersEnabled end,
	["Kill Highlight"] = function() return ST.KillHighlightEnabled end,
	["Anti Flash"] = function() return ST.AntiFlashEnabled end,
	["No Blur"] = function() return ST.NoBlurEnabled end,
	["China Hat"] = function() return ST.ChinaHatEnabled end,
	["Custom Wings"] = function() return ST.WingsEnabled end,
	["Anti-Lag"] = function() return ST.AntiLagEnabled end,
	["Remove Fog"] = function() return ST.RemoveFogEnabled end,
	["Fullbright"] = function() return ST.FullbrightEnabled end,
	["Time Override"] = function() return ST.TimeOverrideEnabled end,
	["Camera FOV Lock"] = function() return ST.CameraFOVLocked end,
	["Max Zoom"] = function() return ST.MaxZoomEnabled end,
	["Sky Color"] = function() return ST.SkyColorEnabled end,
	["Silent Aim"] = function() return ST.SilentAimEnabled end,
	["Hitbox Expander"] = function() return Hitbox_Config.Enabled end,
	["No Recoil"] = function() return ST.NoRecoilEnabled end,
	["No Spread (Spas/Remington)"] = function() return ST.NoSpreadEnabled end,
	["Invis"] = function() return ST.LocalInvisEnabled end,
	["Custom Kill Sound"] = function() return ST.CustomKillSoundEnabled end,
	["Hit Sound"] = function() return ST.HitSoundEnabled end,
	["Custom Gun Sounds"] = function() return ST.CustomGunSoundsEnabled end,
}

function buildFeaturePage(page, sectionTitle, features)
	local panel = new("Frame", { Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Panel, Parent = page }, { corner(14), stroke() })
	panel:SetAttribute("CLL_ThemeRole", "panel")
	label({ Text = sectionTitle, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.new(1, -24, 0, 18), Position = UDim2.fromOffset(16, 12), Parent = panel })
	label({ Text = "RMB - settings", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(120, 18), Position = UDim2.new(1, -132, 0, 12), Parent = panel })
	local list = new("ScrollingFrame", { Size = UDim2.new(1, -12, 1, -42), Position = UDim2.fromOffset(6, 36), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = panel }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })
	for i, feat in ipairs(features) do
		local descText = (feat.descKey and F.Lt(feat.descKey, feat.desc)) or feat.desc
		if not descText or descText == "" then
			descText = feat.desc
		end
		-- always show a short description when we have a name
		if (not descText or descText == "") and feat.name then
			descText = nil -- optional
		end
		local rowH = descText and 54 or 40
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, rowH), BackgroundColor3 = Theme.Row, BackgroundTransparency = 0.35, LayoutOrder = i, Parent = list }, { corner(8) })
		row:SetAttribute("CLL_ThemeRole", "row")
		local accentLine = new("Frame", { Size = UDim2.fromOffset(3, 18), Position = UDim2.fromOffset(8, (rowH - 18) / 2), BackgroundColor3 = Theme.Accent, BackgroundTransparency = feat.buildDetail and 0.3 or 1, BorderSizePixel = 0, Parent = row }, { corner(2) })
		subscribeTheme(function() accentLine.BackgroundColor3 = Theme.Accent end)
		local titleStr = (feat.nameKey and F.Lt(feat.nameKey, feat.name)) or feat.name
		label({ Text = titleStr, Font = Enum.Font.GothamMedium, TextSize = 13, Size = UDim2.new(1, -100, 0, 18), Position = UDim2.fromOffset(18, descText and 6 or 11), Parent = row, LangKey = feat.nameKey })
		if descText then
			label({ Text = descText, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -100, 0, 16), Position = UDim2.fromOffset(18, 28), Parent = row, LangKey = feat.descKey })
		end
		if feat.buildDetail then
			if CLL_IconAssets.modulesettings then
				local gi = new("ImageLabel", { Name = "CLL_RowSettingsIcon", Image = CLL_IconAssets.modulesettings, Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -64, 0.5, 0), BackgroundTransparency = 1, ImageColor3 = ICON_IDLE, Parent = row })
				pcall(function() gi:SetAttribute("CLL_TabIcon", true) end)
			else
				label({ Text = "⚙", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = ICON_IDLE, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromOffset(28, rowH), Position = UDim2.new(1, -78, 0, 0), Parent = row })
			end
		end
		local hit = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, -52, 1, 0), ZIndex = 3, Parent = row })
		-- full row height so toggle sits centered (not stuck to top)
		local swHolder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(48, rowH), Position = UDim2.new(1, -48, 0, 0), ZIndex = 5, Parent = row })
		local initOn = feat.getState and (feat.getState() == true) or (feat.initial == true)
		local setT = makeMiniToggle(swHolder, initOn, function(v) feat.onToggle(v) end)
		UI_SyncHooks = UI_SyncHooks or {}
		table.insert(UI_SyncHooks, function()
			local getter = feat.getState or (FEAT_STATE and FEAT_STATE[feat.name])
			if not getter then return end
			local ok, on = pcall(getter)
			if ok then pcall(function() setT(on == true) end) end
		end)
		hit.MouseEnter:Connect(function() tween(row, 0.12, { BackgroundTransparency = 0.1 }) end)
		hit.MouseLeave:Connect(function() tween(row, 0.12, { BackgroundTransparency = 0.35 }) end)
		hit.MouseButton1Click:Connect(function() if feat.buildDetail then openFeatureDrawer(feat) end end)
		hit.MouseButton2Click:Connect(function() if feat.buildDetail then openFeatureDrawer(feat) end end)
	end
end

-- Pages







-- ============== DROPKICK BOOST ==============
-- One boost per kick: character forward only (HumanoidRootPart look on XZ, not camera).
local _dkBoostUntil = 0
local _dkSeen = {}
local _dkActiveBV = nil

function F.applyDropkickBoost()
	if not ST.DropkickBoostEnabled then return end
	local now = os.clock()
	-- one-shot per kick
	if now < (_dkBoostUntil or 0) then return end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return end
	local force = math.clamp(tonumber(ST.DropkickBoostForce) or 42, 5, 160)
	local dur = math.clamp(tonumber(ST.DropkickBoostDuration) or 0.22, 0.05, 0.8)
	_dkBoostUntil = now + math.max(0.85, dur + 0.55)
	-- character facing only (not camera), forward on XZ
	local look = root.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.05 then
		look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	end
	if look.Magnitude < 0.05 then look = Vector3.new(0, 0, -1) else look = look.Unit end
	local dir = look -- forward only, frozen for this kick
	pcall(function()
		if _dkActiveBV then
			pcall(function() _dkActiveBV:Destroy() end)
			_dkActiveBV = nil
		end
		-- impulse + short BodyVelocity so game friction doesn't eat it
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 2), v.Z) + dir * force
		local bv = Instance.new("BodyVelocity")
		bv.Name = "CLL_DropkickBoost"
		bv.MaxForce = Vector3.new(1e5, 0, 1e5)
		bv.P = 1250
		bv.Velocity = Vector3.new(dir.X * force, 0, dir.Z * force)
		bv.Parent = root
		_dkActiveBV = bv
		task.delay(dur, function()
			if bv then pcall(function() bv:Destroy() end) end
			if _dkActiveBV == bv then _dkActiveBV = nil end
		end)
	end)
end

-- Cursor dropkick: send the damage remote at whatever sits under the cursor,
-- with NO local animation (works while VR state is active).
function F.DropkickCursorFire()
	-- Full packet sequence from the dump. The server validates against the
	-- Dropkick start state, so the attribute is set for the short window only.
	if not SwingRemote or not SwingRemote.Parent then
		pcall(function()
			local r = ReplicatedStorage:FindFirstChild("Remotes")
			SwingRemote = r and (r:FindFirstChild("Swing") or r:FindFirstChild("swing"))
		end)
	end
	if not SwingRemote then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	-- proper conditions; Dropkick / DropkickCooldown are NOT gated so bursts
	-- can stack and be spammed.
	if char:GetAttribute("Hurt") or char:GetAttribute("Downed")
		or char:GetAttribute("CantDropkick") or hum.PlatformStand
		or hum:GetAttribute("Stunned") or char:GetAttribute("Stunned") then return end
	-- Sprint makes the server reject "Dropkick Start": stop it and hold Auto Run
	-- off briefly. No blocking wait so rapid presses stack freely.
	ST._dropkickSuspendUntil = os.clock() + 0.5
	if ST.AutoRunEnabled and char:GetAttribute("Sprinting") then
		char:SetAttribute("Sprinting", false)
		pcall(function() if MovementRemote then MovementRemote:FireServer("Stop Sprinting") end end)
	end
	local mouse = LocalPlayer:GetMouse()
	local part, model = nil, nil
	pcall(function()
		local t = mouse and mouse.Target
		if t then part = t; model = t:FindFirstAncestorOfClass("Model") or t.Parent end
	end)
	if model and model ~= char then
		local plr = Players:GetPlayerFromCharacter(model)
		if plr and IsProtected and IsProtected(plr) then return end
		if model:FindFirstChildOfClass("Humanoid") then
			if not part or not part:IsA("BasePart") then
				part = model:FindFirstChild("HumanoidRootPart")
					or model:FindFirstChild("Torso") or model:FindFirstChild("Head")
			end
		else
			part = nil
		end
	else
		part = nil
	end
	-- Task stacking: every press runs its own burst so cooldown/state from an
	-- older burst cannot cancel a newer one.
	ST._dropkickGen = (ST._dropkickGen or 0) + 1
	local gen = ST._dropkickGen
	-- Stack bursts in one tick: server sets DropkickCooldown on the first Start,
	-- so overlapping Starts/Hits must all land before that cooldown applies.
	for i = 1, 4 do
		task.spawn(function()
			pcall(function()
				char:SetAttribute("DropkickCooldown", nil)
				char:SetAttribute("Dropkick", true)
			end)
			pcall(function() SwingRemote:FireServer("Dropkick", "Dropkick Start") end)
			for _ = 1, 4 do
				pcall(function() SwingRemote:FireServer("Dropkick", "Dropkick Hit", part) end)
			end
			pcall(function() SwingRemote:FireServer("Dropkick", "Dropkick Bump") end)
		end)
	end
	task.delay(0.22, function()
		if ST._dropkickGen ~= gen then return end
		pcall(function() char:SetAttribute("Dropkick", nil) end)
		pcall(function() SwingRemote:FireServer("Dropkick", "Dropkick Revert") end)
	end)
end

function F.SpectatePlayer(plr)
	local cam = workspace.CurrentCamera
	if not cam or not plr or not plr.Character then return end
	local hum = plr.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	_G.CLL_SpectateTarget = plr
	pcall(function()
		cam.CameraSubject = hum
		cam.CameraType = Enum.CameraType.Custom
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = true
	end)
end
function F.StopSpectate()
	_G.CLL_SpectateTarget = nil
	local cam = workspace.CurrentCamera
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if cam and hum then pcall(function() cam.CameraSubject = hum end) end
end
do
	RunService:BindToRenderStep("CLL_SpectateCam", (Enum.RenderPriority.Last.Value or 2000) + 400, function()
		if ST.isUnloaded then return end
		local p = _G.CLL_SpectateTarget
		if not p or not p.Character then return end
		local cam = workspace.CurrentCamera
		local hum = p.Character:FindFirstChildOfClass("Humanoid")
		if cam and hum then
			if cam.CameraSubject ~= hum then pcall(function() cam.CameraSubject = hum end) end
			if cam.CameraType ~= Enum.CameraType.Custom then pcall(function() cam.CameraType = Enum.CameraType.Custom end) end
			if UIS.MouseBehavior ~= Enum.MouseBehavior.Default then pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end) end
		end
	end)
end
function F.TeleportToPlayer(plr)
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local target = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if not root or not target or plr == LocalPlayer then return end
	pcall(function() root.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0)) * (root.CFrame - root.CFrame.Position) end)
end

-- Native dropkick gates, taken from the game's own Keybinds.Attacks input:
-- Freefall, grounded-not, no cooldown/hurt/downed/CantDropkick, no stun/PlatformStand/Sit.
function CLL_CanNativeDropkick(char, hum)
	if not char or not hum or hum.Health <= 0 then return false end
	return hum:GetState() == Enum.HumanoidStateType.Freefall
		and not hum.PlatformStand and not hum.Sit
		and not char:GetAttribute("DropkickCooldown")
		and not char:GetAttribute("Hurt")
		and not char:GetAttribute("Dropkick")
		and not hum:GetAttribute("Stunned")
		and not char:GetAttribute("Stunned")
		and not char:GetAttribute("Downed")
		and not char:GetAttribute("CantDropkick")
end
local function nativeDropkick(char, hum)
	local keybinds = char and char:FindFirstChild("Keybinds")
	local attacks = keybinds and keybinds:FindFirstChild("Attacks")
	local mod = attacks and attacks:FindFirstChild("Dropkick")
	if not (mod and mod:IsA("ModuleScript")) then return false end
	local ok, api = pcall(require, mod)
	if not ok or type(api) ~= "table" or type(api.start) ~= "function" then return false end
	pcall(function()
		local anims = keybinds:FindFirstChild("Animations")
		if anims then
			for _, o in ipairs(anims:GetDescendants()) do
				if o:IsA("Animation") and o.Name == "Dropkick Start" then
					local tr = hum:LoadAnimation(o)
					tr:Play(0.45, 5, 0.6)
					break
				end
			end
		end
	end)
	pcall(api.start, char)
	return true
end

-- Infinite throwables: drive the game's own Reload remote with the
-- exact New Shell/Insert Shell sequence (X CLAN method).
local THROW_NAMES = {
	["c4"] = true, ["frag grenade"] = true, ["frag"] = true, ["grenade"] = true,
	["flashbang"] = true, ["smoke grenade"] = true, ["molotov"] = true,
}
local function isThrowTool(t)
	if not t or not t:IsA("Tool") then return false end
	return THROW_NAMES[normToolName(t)] == true
end
local function getThrowTools()
	local out = {}
	local function scan(c)
		if not c then return end
		for _, t in ipairs(c:GetChildren()) do if isThrowTool(t) then out[#out + 1] = t end end
	end
	scan(LocalPlayer.Character)
	scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
	return out
end
local function refillThrow(t)
	if not t or not ReloadRemote or ST._throwRefillBusy then return end
	local ca = tonumber(t:GetAttribute("ClientAmmo"))
	local sa = tonumber(t:GetAttribute("CurrentAmmo"))
	local cur = (ca and sa) and math.min(ca, sa) or (ca or sa or 0)
	local mx = tonumber(t:GetAttribute("MaxAmmo")) or 2
	local need = math.max(0, math.floor(mx - cur))
	if need <= 0 then return end
	ST._throwRefillBusy = true
	task.spawn(function()
		pcall(function()
			-- Exact old dump sequence, no waits -> as fast as RemoteFunction RTT allows.
			ReloadRemote:InvokeServer(t, "Start Reload")
			for _ = 1, need do
				ReloadRemote:InvokeServer(t, "New Shell")
				ReloadRemote:InvokeServer(t, "Insert Shell")
			end
			ReloadRemote:InvokeServer(t, "Stop Reload")
		end)
		task.wait(0.12)
		ST._throwRefillBusy = false
	end)
end

local THROW_ANIMS = {
	["c4"]            = { folder = "C4",            anim = "C4 Throw" },
	["frag grenade"]  = { folder = "Frag Grenade",  anim = "Frag Grenade Throw" },
	["frag"]          = { folder = "Frag Grenade",  anim = "Frag Grenade Throw" },
	["grenade"]       = { folder = "Frag Grenade",  anim = "Frag Grenade Throw" },
	["flashbang"]     = { folder = "Flashbang",     anim = "Flashbang Throw" },
}
local function CLL_BoostAnims(speed, keywords)
	pcall(function()
		local char = LocalPlayer.Character
		if not char then return end
		local seen = {}
		local hum = char:FindFirstChildOfClass("Humanoid")
		local ha = hum and hum:FindFirstChildOfClass("Animator")
		if ha then seen[ha] = true end
		for _, a in ipairs(char:GetDescendants()) do
			if a:IsA("Animator") and not seen[a] then seen[a] = true end
		end
		for a in pairs(seen) do
			for _, tr in ipairs(a:GetPlayingAnimationTracks()) do
				local n = string.lower(tostring(tr.Name or ""))
				for _, kw in ipairs(keywords) do
					if n:find(kw, 1, true) then tr:AdjustSpeed(speed) break end
				end
			end
		end
	end)
end
local function CLL_PlayThrowAnim(info, speed)
	if not info then return end
	pcall(function()
		local ca = ReplicatedStorage:FindFirstChild("ClientAnimations")
		local folder = ca and ca:FindFirstChild(info.folder)
		local anim = folder and folder:FindFirstChild(info.anim)
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if anim and animator then
			local tr = animator:LoadAnimation(anim)
			tr:Play(0, 1, speed or 4)
		end
	end)
end
function F.ThrowPacket(tool)
	if not tool or not tool:IsA("Tool") or not FireRemote then return false end
	local name = normToolName(tool)
	local info = THROW_ANIMS[name]
	if not info then return false end
	local mouse = LocalPlayer:GetMouse()
	local hitPos = mouse and mouse.Hit and mouse.Hit.Position
	if not (typeof(hitPos) == "Vector3") then return false end
	local modelPart = tool:FindFirstChild("Model")
	local attach = (modelPart and modelPart:FindFirstChild("BodyAttach", true))
		or tool:FindFirstChild("BodyAttach", true)
	local origin = attach and attach.Position
	if typeof(origin) ~= "Vector3" then
		local arm = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Right Arm")
		origin = arm and arm.Position
	end
	if typeof(origin) ~= "Vector3" then return false end
	if name == "c4" then
		-- C4: game spawns the projectile ONLY on the C4 Throw animation marker.
		pcall(function() F.CLL_FireServer(FireRemote, tool, "Throw Start") end)
		CLL_PlayThrowAnim(info, 4)
		CLL_BoostAnims(8, { "throw", "reload", "shell" })
	else
		-- Grenades / Flashbang: own packet, direction is a WORLD POSITION,
		-- not a unit vector, and there is no velocity / bullet field.
		pcall(function()
			F.CLL_FireServer(FireRemote, tool, "Throw", {
				direction = hitPos,
				origin = origin,
			})
		end)
		CLL_PlayThrowAnim(info, 4)
		CLL_BoostAnims(8, { "throw", "reload", "shell" })
	end
	return true
end

-- LMB with a throwable in hands throws via its own path, no cooldown wait.
UIS.InputBegan:Connect(function(input, gp)
	if gp or ST.isUnloaded then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	if UIS:GetFocusedTextBox() then return end
	local held = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
	if held and isThrowTool(held) then
		pcall(function() F.ThrowPacket(held) end)
	end
end)

function F.KickCursorFire()
	if not SwingRemote or not SwingRemote.Parent then
		pcall(function()
			local r = ReplicatedStorage:FindFirstChild("Remotes")
			SwingRemote = r and (r:FindFirstChild("Swing") or r:FindFirstChild("swing"))
		end)
	end
	if not SwingRemote then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	-- Native kick decision: in air -> dropkick, moving backwards -> back kick, else kick.
	local canDrop = (type(CLL_CanNativeDropkick) == "function" and CLL_CanNativeDropkick(char, hum))
		or (hum:GetState() == Enum.HumanoidStateType.Freefall
			and not char:GetAttribute("DropkickCooldown")
			and not char:GetAttribute("Hurt")
			and not char:GetAttribute("Dropkick")
			and not hum:GetAttribute("Stunned")
			and not char:GetAttribute("Stunned")
			and not char:GetAttribute("Downed")
			and not char:GetAttribute("CantDropkick"))
	if canDrop then
		ST._dropkickSuspendUntil = os.clock() + 0.5
		if ST.AutoRunEnabled and char:GetAttribute("Sprinting") then
			char:SetAttribute("Sprinting", false)
			pcall(function() if MovementRemote then MovementRemote:FireServer("Stop Sprinting") end end)
		end
		pcall(function() nativeDropkick(char, hum) end)
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if root then
		local md = hum.MoveDirection
		if md.Magnitude > 0.05 and root.CFrame.LookVector:Dot(md) <= -0.65 then
			pcall(function() SwingRemote:FireServer("Back Kick") end)
			return
		end
	end
	pcall(function() SwingRemote:FireServer("Kick") end)
end

function F.BackKickCursorFire()
	if not SwingRemote or not SwingRemote.Parent then
		pcall(function()
			local r = ReplicatedStorage:FindFirstChild("Remotes")
			SwingRemote = r and (r:FindFirstChild("Swing") or r:FindFirstChild("swing"))
		end)
	end
	if not SwingRemote then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	pcall(function() SwingRemote:FireServer("Back Kick") end)
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then pcall(function() SwingRemote:FireServer(tool, "Backkick") end) end
end

function F.dropkickNameLooks(s)
	s = string.lower(tostring(s or ""))
	return s:find("dropkick", 1, true) ~= nil
		or s:find("drop_kick", 1, true) ~= nil
		or s:find("drop kick", 1, true) ~= nil
end

function F.dropkickTrackIsStart(track)
	local n = ""
	pcall(function()
		n = tostring(track and track.Name or "")
		local a = track and track.Animation
		if a then n = n .. " " .. tostring(a.Name or "") .. " " .. tostring(a.AnimationId or "") end
	end)
	local nl = string.lower(n)
	if not F.dropkickNameLooks(nl) then return false end
	-- prefer Start; if name is just "Dropkick" treat as start once
	if nl:find("end", 1, true) or nl:find("hit", 1, true) or nl:find("bump", 1, true) or nl:find("recover", 1, true) or nl:find("idle", 1, true) then
		return false
	end
	return true -- Start / bare Dropkick / unknown dropkick anim
end

-- AnimationPlayed + Animator poll + sounds + attribute edge
task.spawn(function()
	local function hookHum(hum)
		if not hum or _dkSeen[hum] then return end
		_dkSeen[hum] = true
		pcall(function()
			hum.AnimationPlayed:Connect(function(track)
				if not ST.DropkickBoostEnabled then return end
				if F.dropkickTrackIsStart(track) then
					F.applyDropkickBoost()
				end
			end)
		end)
		-- also poll playing tracks (some games don't fire AnimationPlayed reliably)
		task.spawn(function()
			local last = 0
			while hum and hum.Parent and not ST.isUnloaded do
				task.wait(0.03)
				if not ST.DropkickBoostEnabled then continue end
				local ok, tracks = pcall(function()
					local animator = hum:FindFirstChildOfClass("Animator") or hum
					if animator and animator.GetPlayingAnimationTracks then
						return animator:GetPlayingAnimationTracks()
					end
					return nil
				end)
				if ok and type(tracks) == "table" then
					for _, tr in ipairs(tracks) do
						if F.dropkickTrackIsStart(tr) then
							local t0 = 0
							pcall(function() t0 = tr.TimePosition or 0 end)
							-- only near the beginning of the track
							if t0 < 0.2 then
								F.applyDropkickBoost()
							end
						end
					end
				end
			end
		end)
	end
	local function hookChar(char)
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then hookHum(hum) end
		char.ChildAdded:Connect(function(c)
			if c:IsA("Humanoid") then hookHum(c) end
		end)
		-- Dropkick sound on character = reliable start signal
		pcall(function()
			char.DescendantAdded:Connect(function(d)
				if not ST.DropkickBoostEnabled then return end
				if d:IsA("Sound") and F.dropkickNameLooks(d.Name) then
					d.Played:Connect(function()
						if ST.DropkickBoostEnabled then F.applyDropkickBoost() end
					end)
					if d.IsPlaying then F.applyDropkickBoost() end
				end
			end)
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("Sound") and F.dropkickNameLooks(d.Name) then
					d.Played:Connect(function()
						if ST.DropkickBoostEnabled then F.applyDropkickBoost() end
					end)
				end
			end
		end)
	end
	if LocalPlayer.Character then hookChar(LocalPlayer.Character) end
	LocalPlayer.CharacterAdded:Connect(hookChar)
end)

-- Attribute edge detect (false→true only once per kick)
task.spawn(function()
	local was = false
	while not ST.isUnloaded do
		task.wait(0.1)
		if not ST.DropkickBoostEnabled then
			was = false
			continue
		end
		local char = LocalPlayer.Character
		if not char then was = false; continue end
		local kicking = char:GetAttribute("Kicking") or char:GetAttribute("Dropkick") or char:GetAttribute("IsDropkick")
		local on = (kicking == true or kicking == 1 or kicking == "Dropkick")
		if on and not was then
			F.applyDropkickBoost()
		end
		was = on and true or false
	end
end)

-- ============== LOCAL INVIS (orbit OR Desync Protect + physics ghost) ==============

local LI = {
	on = false,
	groundCF = nil,
	clone = nil,
	conn = nil,
	yaw = 0,
	pitch = 0,
	camPart = nil,
}

-- Fire packet is sent from the SAVED GROUND
-- stand while the body is teleported far away. A Firepoint inside the void
-- makes the server-side ray start 20k+ studs from the target -> no damage.
function F.SFK_CanShoot()
	local char = LocalPlayer.Character
	if not char then return true end
	if char:GetAttribute("Grabbed") or char:GetAttribute("Grabbing") then return false end
	return true
end

function LI_GetShotOrigin(fallback)
	-- SFK must NOT originate at the walking ghost. Use the real-body stand:
	-- freeze pin (while firing) → groundCF at enable → raw HRP → fallback.
	if not ST.LocalInvisEnabled then
		return fallback
	end
	local cloneOrigin = nil
	pcall(function()
		local g = LI.clone
		if g then
			local found = g:FindFirstChild("Firepoint", true)
			if not found then
				for _, o in ipairs(g:GetDescendants()) do
					if o.Name == "Firepoint" then found = o break end
				end
			end
			if found then
				local p = found:IsA("Attachment") and found.WorldPosition or found.Position
				if typeof(p) == "Vector3" then cloneOrigin = p end
			end
			-- fallback: Right Arm * view-model GripAttachment (game uses this for origin)
			if not cloneOrigin then
				local arm = g:FindFirstChild("Right Arm")
				local grip = nil
				for _, o in ipairs(g:GetDescendants()) do
					if o.Name == "GripAttachment" then grip = o break end
				end
				if arm and grip then cloneOrigin = (arm.CFrame * grip.CFrame).Position end
			end
			if not cloneOrigin then
				local hr = g:FindFirstChild("HumanoidRootPart")
				if hr then cloneOrigin = hr.Position + Vector3.new(0, 1.4, 0) end
			end
		end
	end)
	if cloneOrigin then return cloneOrigin end
	if LI.freezeCF and typeof(LI.freezeCF) == "CFrame" then
		return LI.freezeCF.Position + Vector3.new(0, 1.4, 0)
	end
	if LI.groundCF and typeof(LI.groundCF) == "CFrame" then
		return LI.groundCF.Position + Vector3.new(0, 1.4, 0)
	end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		local pos
		LI._readRaw = true
		pcall(function() pos = hrp.Position end)
		LI._readRaw = false
		if typeof(pos) == "Vector3" then
			return pos + Vector3.new(0, 1.4, 0)
		end
	end
	return fallback
end
function LI_GetShotLook()
	if LI.clone then
		local hrp = LI.clone:FindFirstChild("HumanoidRootPart")
		if hrp then
			local lv = hrp.CFrame.LookVector
			local flat = Vector3.new(lv.X, 0, lv.Z)
			if flat.Magnitude > 0.05 then return flat.Unit end
		end
	end
	local cam = workspace.CurrentCamera
	if cam then
		local lv = cam.CFrame.LookVector
		local flat = Vector3.new(lv.X, 0, lv.Z)
		if flat.Magnitude > 0.05 then return flat.Unit end
	end
	return Vector3.new(0, 0, -1)
end

function F.LI_DestroyClone()
	if LI.camPart then pcall(function() LI.camPart:Destroy() end); LI.camPart = nil end
	if LI.clone then pcall(function() LI.clone:Destroy() end); LI.clone = nil end
	_G.CLL_InvisClone = nil
end

function LocalInvisCleanup()
	if LI.conn then pcall(function() LI.conn:Disconnect() end); LI.conn = nil end
	pcall(function() RunService:UnbindFromRenderStep("CLL_InvisCam") end)
	pcall(function() if F.DesyncUnhook then F.DesyncUnhook() end end)
	F.LI_DestroyClone()
	for _, n in ipairs({"invischair", "CLL_LocalInvisSeat", "InvisBoxMethod2", "CLL_InvisGhost"}) do
		local s = workspace:FindFirstChild(n)
		if s then pcall(function() s:Destroy() end) end
	end
	LI.desyncAnchor = nil
	LI.desyncAngle = nil
	LI.desyncSaved = nil
	LI.desyncLastJump = nil
	LI.desyncLastT = nil
	LI.freezeCF = nil
	LI.voidCF = nil
	LI.voidOffsetY = nil
	LI.voidJitterAt = nil
	_G.CLL_FreezeUntil = 0
end

function F.LI_SetLocalHidden(char, hidden)
	if not char then return end
	for _, part in pairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			pcall(function()
				-- Tools carry the weapon model + ammo display: never hide them,
				-- otherwise the counter and the gun itself disappear on invis.
				if part:FindFirstAncestorOfClass("Tool") then
					part.LocalTransparencyModifier = 0
				else
					part.LocalTransparencyModifier = hidden and 1 or 0
				end
			end)
		end
	end
end

function F.LI_MakeGhostClone(char, atCF)
	F.LI_DestroyClone()
	local ok, ghost = pcall(function()
		char.Archivable = true
		local g = char:Clone()
		char.Archivable = false
		g.Name = "CLL_InvisGhost"
		pcall(function() g:SetAttribute("CLL_LocalGhost", true) end)
		for _, d in ipairs(g:GetDescendants()) do
			if d:IsA("BaseScript") or d:IsA("LocalScript") or d:IsA("Script") then
				pcall(function() d:Destroy() end)
			elseif d:IsA("ForceField") or d:IsA("Sound") then
				pcall(function() d:Destroy() end)
			end
		end
		local hum = g:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			pcall(function()
				hum.MaxHealth = 1e9
				hum.Health = 1e9
				hum.WalkSpeed = ST.LocalInvisWalkSpeed or 16
				hum.JumpPower = 50
				hum.JumpHeight = 7.2
				hum.AutoRotate = true
				hum.PlatformStand = false
				hum.Sit = false
			end)
		end
		-- Walk on world, but NEVER eat bullets/raycasts (CanQuery/CanTouch off).
		for _, p in ipairs(g:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = false
				pcall(function()
					p.CanQuery = false
					p.CanTouch = false
					p.Massless = false
					p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.0, 1, 1)
					-- only feet/HRP collide with map; limbs must not block rays
					local n = p.Name
					if n == "HumanoidRootPart" or n == "Torso" or n == "UpperTorso" or n == "LowerTorso"
						or n == "Left Leg" or n == "Right Leg" or n == "LeftFoot" or n == "RightFoot"
						or n == "LeftLowerLeg" or n == "RightLowerLeg" then
						p.CanCollide = true
					else
						p.CanCollide = false
					end
					if n == "HumanoidRootPart" then
						p.Transparency = 1
					else
						p.Transparency = 0.2
					end
				end)
			elseif p:IsA("Decal") or p:IsA("Texture") then
				pcall(function() p.Transparency = 0.45 end)
			end
		end
		local hrp = g:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = atCF
			hrp.Anchored = false
			hrp.CanCollide = true
			pcall(function() hrp.CanQuery = false; hrp.CanTouch = false end)
		end
		-- invisible cam attachment part (CameraSubject as BasePart is stable)
		local cp = Instance.new("Part")
		cp.Name = "CLL_CamPart"
		cp.Size = Vector3.new(0.2, 0.2, 0.2)
		cp.Transparency = 1
		cp.CanCollide = false
		cp.Massless = true
		cp.Anchored = false
		cp.Parent = g
		local head = g:FindFirstChild("Head")
		if head then
			cp.CFrame = head.CFrame
			local w = Instance.new("WeldConstraint")
			w.Part0 = head
			w.Part1 = cp
			w.Parent = cp
		elseif hrp then
			cp.CFrame = hrp.CFrame * CFrame.new(0, 1.5, 0)
			local w = Instance.new("WeldConstraint")
			w.Part0 = hrp
			w.Part1 = cp
			w.Parent = cp
		end
		LI.camPart = cp
		-- keep the cloned weapon in the hand instead of dropping it on the floor
		pcall(function()
			local arm = g:FindFirstChild("Right Arm")
			local grip = arm and arm:FindFirstChild("ToolGrip")
			for _, t in ipairs(g:GetChildren()) do
				if t:IsA("Tool") then
					for _, part in ipairs(t:GetDescendants()) do
						if part:IsA("BasePart") then
							pcall(function()
								part.CanCollide = false
								part.CanQuery = false
								part.CanTouch = false
								part.Massless = true
							end)
						end
					end
					local attach = t:FindFirstChild("BodyAttach", true) or t:FindFirstChild("Base", true)
					if grip and attach then
						grip.Part0 = arm
						grip.Part1 = attach
						grip.Enabled = true
					else
						local first = t:FindFirstChildWhichIsA("BasePart")
						if first and hrp then
							local w = Instance.new("WeldConstraint")
							w.Part0 = hrp
							w.Part1 = first
							w.Parent = t
						end
					end
			end
		end
	end)
		-- v14.95 weapon: welded to the clone hand, non-colliding, not anchored.
		pcall(function()
			local arm = g:FindFirstChild("Right Arm")
			local grip = arm and arm:FindFirstChild("ToolGrip")
			for _, t in ipairs(g:GetChildren()) do
				if t:IsA("Tool") then
					for _, part in ipairs(t:GetDescendants()) do
						if part:IsA("BasePart") then
							pcall(function()
								part.Anchored = false
								part.CanCollide = false
								part.CanQuery = false
								part.CanTouch = false
								part.Massless = true
								part.LocalTransparencyModifier = 1
							end)
						end
					end
					local attach = t:FindFirstChild("BodyAttach", true) or t:FindFirstChild("Base", true)
					if grip and attach then
						grip.Part0 = arm
						grip.Part1 = attach
						grip.Enabled = true
					else
						local first = t:FindFirstChildWhichIsA("BasePart")
						if first and hrp then
							local w = Instance.new("WeldConstraint")
							w.Part0 = hrp
							w.Part1 = first
							w.Parent = t
						end
					end
				end
			end
		end)
		-- Fx auto-equips and animates every new model in Workspace.Humans
		g.Parent = workspace:FindFirstChild("Humans") or workspace
		-- continuous: anything added under ghost must not eat rays
		pcall(function()
			g.DescendantAdded:Connect(function(d)
				if d:IsA("BasePart") then
					pcall(function()
						d.CanQuery = false
						d.CanTouch = false
					end)
				end
			end)
		end)
		return g
	end)
	if ok and ghost then
		LI.clone = ghost
		_G.CLL_InvisClone = ghost
		-- one more pass after parent
		pcall(function()
			for _, p in ipairs(ghost:GetDescendants()) do
				if p:IsA("BasePart") then
					p.CanQuery = false
					p.CanTouch = false
				end
			end
		end)
		return ghost
	end
	return nil
end


-- Desync Protect (Extension): local scripts read RealCF; replicated HRP sits at RealCF+offset.
-- v13.14: metatable on the HRP ONLY (setrawmetatable) instead of hookmetamethod(game).
-- The global __index wrapper was the inject-time C stack overflow: it adds a frame
-- to every property read in the whole game. This only wraps one instance.
function F.DesyncUnhook()
	if LI._oldIndex then
		pcall(function() hookmetamethod(game, "__index", LI._oldIndex) end)
	end
	if LI._hooked and LI.hookPart and LI._oldMt then
		pcall(function() setrawmetatable(LI.hookPart, LI._oldMt) end)
	end
	LI._hooked = false
	LI._oldMt = nil
	LI.hookPart = nil
	LI._oldIndex = nil
end

function F.DesyncEnsureHook()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	if LI._hooked and LI.hookPart == hrp then return true end
	if LI._hooked then F.DesyncUnhook() end
	if type(setrawmetatable) ~= "function" then return false end
	local okmt, mt = pcall(getrawmetatable, hrp)
	if not okmt or type(mt) ~= "table" or type(mt.__index) ~= "function" then return false end
	local base = mt.__index
	local baseNew = mt.__newindex
	local proxy = {}
	for k, v in pairs(mt) do proxy[k] = v end
	proxy.__index = function(self, key)
		if LI.realCF and ST.LocalInvisEnabled
			and rawequal(self, LI.hookPart) then
			if key == "CFrame" then return LI.realCF end
			if key == "Position" then return LI.realCF.Position end
		end
		return base(self, key)
	end
	-- Swallow CFrame writes from the controller. Those were reading the spoofed
	-- ground CFrame and writing it back, so the real HRP never stayed in the void.
	proxy.__newindex = function(self, key, value)
		if LI.realCF and ST.LocalInvisEnabled
			and rawequal(self, LI.hookPart)
			and (key == "CFrame" or key == "Position" or key == "AssemblyLinearVelocity" or key == "AssemblyAngularVelocity") then
			if not LI._voidWrite then
				if key == "CFrame" and typeof(value) == "CFrame" then
					LI.realCF = value
				end
				return
			end
		end
		if type(baseNew) == "function" then
			return baseNew(self, key, value)
		end
	end
	LI.hookPart = hrp
	local ok = pcall(setrawmetatable, hrp, proxy)
	if not ok then
		LI.hookPart = nil
		return false
	end
	-- make sure the rest of the instance still behaves
	local okChk, cls = pcall(function() return hrp.ClassName end)
	if not okChk or cls ~= "Part" then
		pcall(setrawmetatable, hrp, mt)
		LI.hookPart = nil
		return false
	end
	LI._oldMt = mt
	LI._hooked = true
	return true
end

function F.DesyncVoidCF()
	local base = (LI.groundCF and LI.groundCF.Position) or Vector3.zero
	local down = math.clamp(tonumber(ST.LocalInvisDesyncDown) or 0, 0, 50000)
	local side = math.clamp(tonumber(ST.LocalInvisDesyncOffset) or 12, -500, 500)
	return CFrame.new(base.X + side, base.Y - down, base.Z)
end

function F.DesyncPin(root)
	if not root then return end
	pcall(function()
		LI._voidWrite = true
		if root.Anchored then root.Anchored = false end
		local now = os.clock()
		if not LI.desyncSaved then
			LI.desyncSaved = (LI.groundCF and LI.groundCF.Position) or root.Position
		end
		if not LI.desyncAnchor then
			local pinDist = math.clamp(tonumber(ST.InvisPinDistance) or 120000, 100000, 4000000)
			LI.desyncAnchor = LI.desyncSaved + Vector3.new(pinDist, 0, 0)
			LI.desyncAngle = 0
			LI.desyncLastJump = now
			LI.desyncLastT = now
		end
		-- Void ~120k studs away. Orbit mode moves the server-visible body along
		-- a small horizontal circle around that anchor to confuse enemy lead /
		-- prediction; the client still sees the ghost via LI.realCF.
		local rot = (LI.groundCF and (LI.groundCF - LI.groundCF.Position)) or CFrame.Angles(0, 0, 0)
		if ST.InvisOrbitEnabled ~= false then
			local r = math.clamp(tonumber(ST.InvisOrbitRadius) or 8, 1, 60)
			local spd = math.clamp(tonumber(ST.InvisOrbitSpeed) or 20, 1, 200)
			local dt = math.max(0, now - (LI.desyncLastT or now))
			LI.desyncLastT = now
			LI.desyncAngle = (LI.desyncAngle or 0) + (spd / r) * dt
			local off = Vector3.new(math.cos(LI.desyncAngle) * r, 0, math.sin(LI.desyncAngle) * r)
			LI.voidCF = CFrame.new(LI.desyncAnchor + off) * rot
		else
			LI.voidCF = CFrame.new(LI.desyncAnchor) * rot
		end
		root.CFrame = LI.voidCF
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		LI._voidWrite = false
	end)
end

local function liMirrorBodyActions()
	-- intentionally idle: the ghost must not play/rotate animation tracks
end

function SetLocalInvis(on)
	on = on and true or false
	ST.LocalInvisEnabled = on
	ST._invisEnterGen = (ST._invisEnterGen or 0) + 1

	if not on then
		local char, hum, root = getCharacterParts()
		local stay = LI.groundCF
		if LI.clone then
			local cRoot = LI.clone:FindFirstChild("HumanoidRootPart")
			if cRoot then stay = cRoot.CFrame end
		end
		-- unbind cam FIRST (prevents subject fight / stack)
		pcall(function() RunService:UnbindFromRenderStep("CLL_InvisCam") end)
		LocalInvisCleanup()
		F.LI_SetLocalHidden(char, false)
	pcall(function()
		for p, c in pairs(LI.invisCollision or {}) do
			if p and p.Parent then p.CanCollide = c end
		end
	end)
	LI.invisCollision = nil
	pcall(function()
		for p, can in pairs(LI.realToolParts or {}) do
			if p and p.Parent then p.CanCollide = can; p.Massless = false end
		end
	end)
	LI.realToolParts = nil
		if root and stay then
			pcall(function()
				root.Anchored = false
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.CFrame = stay
			end)
		end
		-- Never stop the player on exit. If Shift is still held, keep/re-issue Sprint.
	pcall(function()
		local shift = UIS:IsKeyDown(Enum.KeyCode.LeftShift)
			or UIS:IsKeyDown(Enum.KeyCode.RightShift)
		if shift then
			char:SetAttribute("Sprinting", true)
			pcall(function() if MovementRemote then MovementRemote:FireServer("Sprint") end end)
			if hum then hum.WalkSpeed = 25 end
		elseif hum then
			hum.WalkSpeed = (ST.WalkSpeedEnabled and tonumber(ST.WalkSpeedValue)) or 16
		end
		if hum then
			hum.JumpPower = (ST.JumpPowerEnabled and tonumber(ST.JumpPowerValue)) or 50
			hum.UseJumpPower = true
		end
	end)
		task.defer(function()
			pcall(function()
				local cam = workspace.CurrentCamera
				if cam then
					cam.CameraType = Enum.CameraType.Custom
					if hum then cam.CameraSubject = hum end
				end
			end)
		end)
		LI.groundCF = nil
		LI.realCF = nil
		LI.method = nil
		LI.on = false
		LI._heldTool = nil
		if LI._toolHoldConn then pcall(function() LI._toolHoldConn:Disconnect() end); LI._toolHoldConn = nil end
		if LI._toolDropConn then pcall(function() LI._toolDropConn:Disconnect() end); LI._toolDropConn = nil end
			pcall(function()
			local t = F.getShotgunTool and F.getShotgunTool() or GetSpas()
			if t then
				local real = tonumber(t:GetAttribute("CurrentAmmo"))
				if real and real >= 0 then
					t:SetAttribute("ClientAmmo", real)
					ST._sukChamber = real
				end
			end
		end)
	if CLL_Notify then CLL_Notify("Invis", "OFF") end
		return
	end

	if LI.on then
		-- already active: keep the flag consistent and do nothing else
		ST.LocalInvisEnabled = true
		return
	end
	local char, hum, root = getCharacterParts()
	if not char or not root or not hum then
		-- First press right after inject/respawn can land before HRP exists:
		-- retry briefly instead of silently aborting the whole enable.
		task.wait(0.15)
		char, hum, root = getCharacterParts()
		if not char or not root or not hum then
			ST.LocalInvisEnabled = false
			if CLL_Notify then CLL_Notify("Invis", "No character") end
			return
		end
	end

	-- Step 1: remove the held Tool BEFORE entering invis.
	ST._invisEnterGen = (ST._invisEnterGen or 0) + 1
	local enterGen = ST._invisEnterGen
	local preInvisTool = char:FindFirstChildOfClass("Tool")
	if preInvisTool then
		pcall(function() hum:UnequipTools() end)
	end
	pcall(F.showInvisWallbangNotice)
	LocalInvisCleanup()
	pcall(function()
		local c = getCharacterParts()
		if c then c:SetAttribute("Carried", nil) end
	end)
	LI.on = true
	-- Carried is always set while invis is active.
	pcall(function() char:SetAttribute("Carried", true) end)
	LI.groundCF = root.CFrame
	local cam0 = workspace.CurrentCamera
	if cam0 then
		local look = cam0.CFrame.LookVector
		LI.yaw = math.atan2(-look.X, -look.Z)
		LI.pitch = 0
	end

	local ghost = F.LI_MakeGhostClone(char, LI.groundCF)
	F.LI_SetLocalHidden(char, true)
	pcall(function()
		LI.invisCollision = {}
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and not p:FindFirstAncestorOfClass("Tool") then
				LI.invisCollision[p] = p.CanCollide
				p.CanCollide = false
			end
		end
	end)
	-- remember equipped tool BEFORE pin (void pin often unequips)
	LI._heldTool = nil
	pcall(function()
		for _, tt in ipairs(char:GetChildren()) do
			if tt:IsA("Tool") then
				LI._heldTool = tt
				break
			end
		end
	end)
	-- Do not touch tool physics (Massless/CanCollide hacks help the server drop the gun).
	LI.realToolParts = nil
	pcall(function()
		for _, tt in ipairs(char:GetChildren()) do
			if tt:IsA("Tool") then
				LI._heldTool = LI._heldTool or tt
			end
		end
	end)

	LI.method = "teleport"
	LI.realCF = LI.groundCF
	local hooked = F.DesyncEnsureHook()
	if not hooked and CLL_Notify then
		CLL_Notify("Invis", "Teleport hook missing - void pin still on")
	end
	pcall(function() hum.WalkSpeed = 0; hum.JumpPower = 0 end)
	F.DesyncPin(root)
	-- Do NOT auto-equip Spas or any gun the player was not holding.
	-- Only remember what was already in hands; no GetSpas, no Heartbeat re-equip spam.
	-- (Re-equip does not stop server drops anyway; it only forced Spas into hands.)
	-- SUK still resolves tool via GetSpas/backpack when SUK is actually on.
	-- Soft recover ONLY if the same held tool is dropped into Workspace (world).
	-- Never pull Spas from backpack. Never force equip other guns.
	if LI._toolDropConn then pcall(function() LI._toolDropConn:Disconnect() end) end
	LI._toolDropConn = workspace.ChildAdded:Connect(function(obj)
		if not ST.LocalInvisEnabled or ST.isUnloaded then return end
		local tool = LI._heldTool
		if not tool or obj ~= tool then return end
		if not tool:IsA("Tool") then return end
		task.defer(function()
			if not ST.LocalInvisEnabled then return end
			local ch = LocalPlayer.Character
			if not ch or tool.Parent ~= workspace then return end
			pcall(function() tool.Parent = ch end)
		end)
	end)

	-- Normal Roblox camera on ghost Humanoid (Custom + CameraSubject).
	-- No LockCenter / Scriptable — RMB, zoom, shiftlock work like the real char.
	pcall(function()
		RunService:BindToRenderStep("CLL_InvisCam", Enum.RenderPriority.Camera.Value + 25, function()
			if not ST.LocalInvisEnabled or ST.isUnloaded then return end
			local g = LI.clone
			local gHum = g and g:FindFirstChildOfClass("Humanoid")
			local cam = workspace.CurrentCamera
			if not (cam and gHum) then return end
			if cam.CameraType ~= Enum.CameraType.Custom then
				cam.CameraType = Enum.CameraType.Custom
			end
			if cam.CameraSubject ~= gHum then
				cam.CameraSubject = gHum
			end
			if LI.method == "teleport" then
				local live = LocalPlayer.Character
				F.DesyncPin(live and live:FindFirstChild("HumanoidRootPart"))
			end
		end)
	end)

	LI.conn = RunService.Heartbeat:Connect(function(dt)
		if not ST.LocalInvisEnabled or ST.isUnloaded then return end
		pcall(liMirrorBodyActions)

		local ch = LocalPlayer.Character
		local r = ch and ch:FindFirstChild("HumanoidRootPart")
		local gNow = LI.clone and LI.clone:FindFirstChild("HumanoidRootPart")
		if gNow then LI.realCF = gNow.CFrame end
		local rh = ch and ch:FindFirstChildOfClass("Humanoid")
		if rh then
			pcall(function() rh.WalkSpeed = 0; rh.JumpPower = 0 end)
			local st = rh:GetState()
			if st == Enum.HumanoidStateType.FallingDown
				or st == Enum.HumanoidStateType.Physics
				or st == Enum.HumanoidStateType.Ragdoll then
				pcall(function() rh:ChangeState(Enum.HumanoidStateType.Running) end)
			end
		end
		pcall(F.DesyncEnsureHook)
		F.DesyncPin(r)
		F.LI_SetLocalHidden(ch, true)
		-- The game can reset CanQuery on cloned parts: keep the ghost un-raycastable.
		pcall(function()
			local g = LI.clone
			if g then
				for _, p in ipairs(g:GetDescendants()) do
					if p:IsA("BasePart") and (p.CanQuery or p.CanTouch) then
						p.CanQuery = false
						p.CanTouch = false
					end
				end
			end
		end)
		-- game resets LocalTransparencyModifier every frame — re-apply locally
		pcall(F.LI_SetLocalHidden, ch, true)
		-- ghost: Humanoid:Move + velocity (physics-ish walk/sprint)
		local g = LI.clone
		local gRoot = g and g:FindFirstChild("HumanoidRootPart")
		local gHum = g and g:FindFirstChildOfClass("Humanoid")
		if not gRoot or not gHum then return end

		-- move relative to camera (same as default character controls)
		local cam = workspace.CurrentCamera
		local look = Vector3.new(0, 0, -1)
		if cam then
			look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
			if look.Magnitude < 0.05 then look = Vector3.new(0, 0, -1) else look = look.Unit end
		end
		local right = Vector3.new(-look.Z, 0, look.X)
		local move = Vector3.zero
		pcall(function()
			if UIS:IsKeyDown(Enum.KeyCode.W) then move = move + look end
			if UIS:IsKeyDown(Enum.KeyCode.S) then move = move - look end
			if UIS:IsKeyDown(Enum.KeyCode.A) then move = move - right end
			if UIS:IsKeyDown(Enum.KeyCode.D) then move = move + right end
		end)
		local sprint = false
		pcall(function()
			sprint = UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
		end)
		local walk = tonumber(ST.LocalInvisWalkSpeed) or 16
		local spr = tonumber(ST.LocalInvisSprintSpeed) or 25
		local speed = sprint and spr or walk

		pcall(function()
			gHum.WalkSpeed = speed
			gHum.AutoRotate = true
			gHum.PlatformStand = false
			if move.Magnitude > 0 then
				gHum:Move(move.Unit, false)
			else
				gHum:Move(Vector3.zero, false)
			end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then
				gHum.Jump = true
			end
		end)
		-- DO NOT force CFrame face every frame — lets limbs/physics move naturally
		-- only prevent falling through void if somehow launched
		pcall(function()
			local baseY = (LI.groundCF and LI.groundCF.Position.Y) or gRoot.Position.Y
			if gRoot.Position.Y < baseY - 50 then
				gRoot.CFrame = CFrame.new(gRoot.Position.X, baseY, gRoot.Position.Z)
				gRoot.AssemblyLinearVelocity = Vector3.zero
			end
		end)
	end)

	-- Step 3: invis is active. EquipTool yields, so it runs in its own
	-- coroutine; afterwards re-arm Fx / meta hooks disturbed by onEquip.
	task.spawn(function()
		task.wait(0.08)
		if ST._invisEnterGen ~= enterGen or not ST.LocalInvisEnabled or ST.isUnloaded then return end
		local c2, h2 = getCharacterParts()
		if c2 and h2 and preInvisTool and preInvisTool.Parent then
			pcall(function() h2:EquipTool(preInvisTool) end)
		end
		task.wait(0.1)
		if ST.isUnloaded then return end
		pcall(function() if F.refreshFxFilter then F.refreshFxFilter() end end)
		pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
	end)
	if CLL_Notify then CLL_Notify("Invis", "ON") end
end


function buildCombat()
	buildFeaturePage(
pages.Combat, "ATTACK", {
		{ name = "Silent Aim", nameKey = "t_silent", descKey = "d_silent", initial = false, getState = function() return ST.SilentAimEnabled end, onToggle = function(v) ST.SilentAimEnabled = v; updateFOVCircle(); pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end) end, buildDetail = function(d)
			detailSlider(d, 1, "FOV", 10, 360, ST.SilentAimFOV or 90, 1, function(v) ST.SilentAimFOV = v; updateFOVCircle() end)
			detailToggle(d, 2, "Show FOV circle", ST.SilentAimShowFOV ~= false, function(v) ST.SilentAimShowFOV = v; updateFOVCircle() end)
			detailToggle(d, 3, "Target NPCs", ST.SilentAimNPCs == true, function(v)
				ST.SilentAimNPCs = v
				if v then pcall(refreshNPCList) end
			end)
			detailToggle(d, 4, "Ignore friends", ST.SilentAimIgnoreFriends ~= false, function(v)
				ST.SilentAimIgnoreFriends = v
			end)
			detailToggle(d, 5, "Wallbang", ST.SilentAimWallbang == true, function(v)
				ST.SilentAimWallbang = v
			end)
			detailToggle(d, 6, "Miss chance", ST.SilentAimMissEnabled == true, function(v)
				ST.SilentAimMissEnabled = v
			end)
			detailSlider(d, 7, "Miss %", 0, 80, ST.SilentAimMissPct or 15, 1, function(v) ST.SilentAimMissPct = v end)
			detailSlider(d, 8, "Head %", 0, 100, ST.SilentAimHeadPct or 80, 1, function(v) ST.SilentAimHeadPct = v end)
			detailSlider(d, 9, "Torso %", 0, 100, ST.SilentAimTorsoPct or 15, 1, function(v) ST.SilentAimTorsoPct = v end)
			detailSlider(d, 10, "Legs %", 0, 100, ST.SilentAimLegsPct or 5, 1, function(v) ST.SilentAimLegsPct = v end)
			local hint = new("TextLabel", {
				Text = "LMB: real shot into FOV target. Wallbang = through walls. NPCs = include NPC list.",
				Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim,
				TextWrapped = true, BackgroundTransparency = 1,
				Size = UDim2.new(1, -16, 0, 40), LayoutOrder = 20, Parent = d,
			})
		end },
		{ name = "Hitbox Expander", initial = false, getState = function() return Hitbox_Config.Enabled end, onToggle = function(v)
			Hitbox_Config.Enabled = v
			if not v then
				for char, _ in pairs(Hitbox_Cache) do
					pcall(restoreHitbox, char, char:FindFirstChild("Head"), char:FindFirstChild("HumanoidRootPart"))
				end
			end
		end, buildDetail = function(d)
			detailSlider(d, 1, "Size", 1, 30, Hitbox_Config.Size or 5, 0.5, function(v) Hitbox_Config.Size = v end)
			detailSlider(d, 2, "Transparency", 0, 1, Hitbox_Config.Transparency or 0.5, 0.05, function(v) Hitbox_Config.Transparency = v end)
			detailToggle(d, 3, "Include NPCs", Hitbox_Config.IncludeNPCs == true, function(v) Hitbox_Config.IncludeNPCs = v end)
			detailToggle(d, 4, "Target filter (only selected)", ST.HitboxFilterEnabled == true, function(v)
				ST.HitboxFilterEnabled = v
				-- re-apply so list takes effect immediately
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character then
						if Hitbox_Config.Enabled then
							applyHitboxTo(p.Character)
						end
					end
				end
			end)
			-- multi-select list used when Target filter is ON
			local search = new("TextBox", {
				PlaceholderText = "search players…", PlaceholderColor3 = Theme.Dim,
				Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.Text,
				ClearTextOnFocus = false, Size = UDim2.new(1, -16, 0, 28),
				BackgroundColor3 = Theme.Row, LayoutOrder = 4, Parent = d
			}, { corner(6), stroke() })
			local list = new("ScrollingFrame", {
				Size = UDim2.new(1, -16, 0, 180),
				BackgroundColor3 = Theme.Panel,
				BackgroundTransparency = 0.2,
				BorderSizePixel = 0,
				ScrollBarThickness = 5,
				ScrollBarImageColor3 = Theme.Accent,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ClipsDescendants = true,
				LayoutOrder = 5,
				Parent = d,
			}, {
				corner(8), stroke(),
				new("UIListLayout", {
					Padding = UDim.new(0, 3),
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				new("UIPadding", {
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 4),
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 8),
				}),
			})
			local rows = {}
			local function refreshHB()
				for _, r in pairs(rows) do if r.frame then r.frame:Destroy() end end
				table.clear(rows)
				local q = string.lower(search.Text or "")
				local arr = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and not IsWhitelisted(p) then
						local n, dn = string.lower(p.Name), string.lower(p.DisplayName)
						if q == "" or string.find(n, q, 1, true) or string.find(dn, q, 1, true) then
							table.insert(arr, p)
						end
					end
				end
				table.sort(arr, function(a, b) return a.DisplayName < b.DisplayName end)
				for i, p in ipairs(arr) do
					local on = HitboxSelectedTargets[p] == true
					local row = new("Frame", {
						Size = UDim2.new(1, -4, 0, 28), BackgroundColor3 = Theme.Row,
						BackgroundTransparency = 0.25, LayoutOrder = i, Parent = list
					}, { corner(6) })
					label({
						Text = p.DisplayName, Font = Enum.Font.GothamMedium, TextSize = 12,
						TextColor3 = Theme.Text, Size = UDim2.new(1, -40, 1, 0),
						Position = UDim2.fromOffset(8, 0), Parent = row
					})
					local btn = new("TextButton", {
						Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(20, 20),
						Position = UDim2.new(1, -28, 0.5, -10),
						BackgroundColor3 = on and Theme.Accent or Theme.Off, Parent = row
					}, { corner(5), stroke() })
					btn.MouseButton1Click:Connect(function()
						HitboxSelectedTargets[p] = not HitboxSelectedTargets[p]
						btn.BackgroundColor3 = HitboxSelectedTargets[p] and Theme.Accent or Theme.Off
						-- force re-evaluate
						if p.Character then
							if HitboxSelectedTargets[p] and Hitbox_Config.Enabled then
								applyHitboxTo(p.Character)
							else
								restoreHitbox(p.Character, p.Character:FindFirstChild("Head"), p.Character:FindFirstChild("HumanoidRootPart"))
							end
						end
					end)
					rows[p] = { frame = row, btn = btn }
				end
			end
			search:GetPropertyChangedSignal("Text"):Connect(refreshHB)
			local btns = new("Frame", {
				Size = UDim2.new(1, -16, 0, 28), BackgroundTransparency = 1, LayoutOrder = 6, Parent = d
			})
			local function mk(txt, x, fn)
				local b = new("TextButton", {
					Text = txt, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Theme.Text,
					AutoButtonColor = false, Size = UDim2.new(0.32, -2, 1, 0), Position = UDim2.new(x, 0, 0, 0),
					BackgroundColor3 = Theme.Row, Parent = btns
				}, { corner(6), stroke() })
				b.MouseButton1Click:Connect(fn)
			end
			mk("All", 0, function()
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer then HitboxSelectedTargets[p] = true end
				end
				refreshHB()
			end)
			mk("None", 0.34, function()
				table.clear(HitboxSelectedTargets)
				for char, _ in pairs(Hitbox_Cache) do
					pcall(restoreHitbox, char, char:FindFirstChild("Head"), char:FindFirstChild("HumanoidRootPart"))
				end
				refreshHB()
			end)
			mk("Refresh", 0.68, refreshHB)
			Players.PlayerAdded:Connect(function() task.defer(refreshHB) end)
			Players.PlayerRemoving:Connect(function(p)
				HitboxSelectedTargets[p] = nil
				task.defer(refreshHB)
			end)
			refreshHB()
		end },
		{ name = "No Recoil", initial = false, getState = function() return ST.NoRecoilEnabled end, onToggle = function(v) ST.NoRecoilEnabled = v; pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end) end, buildDetail = nil },
		{ name = "Firerate", initial = false, getState = function() return ST.FirerateEnabled end, onToggle = function(v) ST.FirerateEnabled = v and true or false end, buildDetail = function(d)
	detailSlider(d, 1, "Cycle interval (sec)", 0.01, 0.3, ST.FirerateInterval or 0.05, 0.01, function(v) ST.FirerateInterval = v end)
end },
		{ name = "Auto Heal (quick)", initial = false, getState = function() return ST.AutoHealQuickEnabled end, onToggle = function(v) ST.AutoHealQuickEnabled = v and true or false end, buildDetail = function(d)
	detailSlider(d, 1, "Heal at HP %", 5, 95, ST.AutoHealQuickPct, 5, function(v) ST.AutoHealQuickPct = v end)
	detailSlider(d, 2, "Heal time (sec)", 0.1, 1, ST.AutoHealQuickDuration, 0.05, function(v) ST.AutoHealQuickDuration = v end)
end },
		{ name = "No Spread (Spas/Remington)", initial = false, getState = function() return ST.NoSpreadEnabled end, onToggle = function(v) ST.NoSpreadEnabled = v; if not v then _G.CLL_NoSpreadDir = nil end; pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end) end, buildDetail = nil },
				{ name = "Reload grenades and C4", initial = false, getState = function() return ST.ThrowReloadEnabled end, onToggle = function(v) ST.ThrowReloadEnabled = v and true or false end, buildDetail = nil },
			{ name = "Dropkick Boost", initial = false, getState = function() return ST.DropkickBoostEnabled end, onToggle = function(v)
			ST.DropkickBoostEnabled = v and true or false
		end, buildDetail = function(d)
			detailSlider(d, 1, "Force", 5, 100, ST.DropkickBoostForce or 42, 1, function(v) ST.DropkickBoostForce = v end)
			detailSlider(d, 2, "Duration", 0.05, 0.6, ST.DropkickBoostDuration or 0.22, 0.01, function(v) ST.DropkickBoostDuration = v end)
			local hint = new("TextLabel", {
				Text = "One boost per dropkick toward the FIRST camera look direction. Force = strength, Duration = push length.",
				Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim,
				TextWrapped = true, BackgroundTransparency = 1,
				Size = UDim2.new(1, -16, 0, 36), LayoutOrder = 20, Parent = d,
			})
		end },
		{ name = "Invis", initial = false, getState = function() return ST.LocalInvisEnabled end, onToggle = function(v)
			SetLocalInvis(v)
		end, buildDetail = function(d)
			local methodRow = new("Frame", {
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 0, Parent = d,
			})
			local mLay = Instance.new("UIListLayout")
			mLay.FillDirection = Enum.FillDirection.Horizontal
			mLay.Padding = UDim.new(0, 6)
			mLay.SortOrder = Enum.SortOrder.LayoutOrder
			mLay.Parent = methodRow
			detailSlider(d, 4, "Walk speed", 8, 200, ST.LocalInvisWalkSpeed or 16, 1, function(v) ST.LocalInvisWalkSpeed = v end)
			detailSlider(d, 5, "Sprint speed", 16, 300, ST.LocalInvisSprintSpeed or 25, 1, function(v) ST.LocalInvisSprintSpeed = v end)
	detailToggle(d, 6, "Orbit void pin", ST.InvisOrbitEnabled ~= false, function(v) ST.InvisOrbitEnabled = v and true or false end)
	detailSlider(d, 7, "Orbit radius", 2, 30, ST.InvisOrbitRadius or 8, 1, function(v) ST.InvisOrbitRadius = v end)
	detailSlider(d, 8, "Orbit speed", 5, 200, ST.InvisOrbitSpeed or 20, 1, function(v) ST.InvisOrbitSpeed = v end)
	detailSlider(d, 9, "Pin distance", 100000, 4000000, math.min(tonumber(ST.InvisPinDistance) or 120000, 4000000), 100000, function(v)
		ST.InvisPinDistance = v
		-- force the void anchor to recompute on the next pin tick
		LI.desyncAnchor = nil
		LI.voidCF = nil
	end)
		end },
	})
end

function buildSpectate()
	local panel = new("Frame", { Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Panel, Parent = pages.Spectate }, { corner(12), stroke() })
	panel:SetAttribute("CLL_ThemeRole", "panel")
	label({ Text = "SPECTATE / TELEPORT", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(260, 20), Position = UDim2.fromOffset(14, 12), Parent = panel })
	local stopBtn = new("TextButton", {
		Text = "Stop Spectate",
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(255, 120, 130),
		AutoButtonColor = false,
		Size = UDim2.fromOffset(116, 24),
		Position = UDim2.fromOffset(282, 4),
		BackgroundColor3 = Theme.Off,
		Parent = panel,
	}, { corner(6), stroke() })
	stopBtn.MouseButton1Click:Connect(function() CLL_PulseBtn(stopBtn); F.StopSpectate() end)
	local list = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -44), Position = UDim2.fromOffset(8, 36), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = panel }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local function refresh()
	task.defer(function() if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end end)
		for _, o in ipairs(list:GetChildren()) do if o:IsA("Frame") then o:Destroy() end end
		for i, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local row = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Row, BackgroundTransparency = 0.25, LayoutOrder = i, Parent = list }, { corner(6) })
				label({ Text = plr.DisplayName or plr.Name, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Theme.Text, Size = UDim2.new(1, -170, 0, 20), Position = UDim2.fromOffset(12, 2), Parent = row })
				label({ Text = "@" .. tostring(plr.Name), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.Dim, Size = UDim2.new(1, -170, 0, 14), Position = UDim2.fromOffset(12, 22), Parent = row })
				local watch = new("TextButton", { Text = "Watch", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Theme.Text, AutoButtonColor = false, Size = UDim2.fromOffset(70, 26), Position = UDim2.new(1, -160, 0.5, -13), BackgroundColor3 = Theme.Off, Parent = row }, { corner(5), stroke() })
				watch.MouseButton1Click:Connect(function() CLL_PulseBtn(watch); F.SpectatePlayer(plr) end)
				local tp = new("TextButton", { Text = "TP", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Theme.Text, AutoButtonColor = false, Size = UDim2.fromOffset(54, 26), Position = UDim2.new(1, -82, 0.5, -13), BackgroundColor3 = Theme.Off, Parent = row }, { corner(5), stroke() })
				tp.MouseButton1Click:Connect(function() CLL_PulseBtn(tp); F.TeleportToPlayer(plr) end)
			end
		end
	end
	refresh()
	Players.PlayerAdded:Connect(refresh)
	Players.PlayerRemoving:Connect(function() task.defer(refresh) end)
end

function buildTarget()
	local left = new("Frame", { Size = UDim2.new(0, 300, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Panel, ClipsDescendants = true, Parent = pages.Target }, { corner(14), stroke() })
	left:SetAttribute("CLL_ThemeRole", "panel")
	local right = new("Frame", { Size = UDim2.new(1, -328, 1, -24), Position = UDim2.fromOffset(320, 12), BackgroundColor3 = Theme.Panel, Parent = pages.Target }, { corner(14), stroke() })
	right:SetAttribute("CLL_ThemeRole", "panel")
	label({ Text = "COMBAT TARGET", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 18), Position = UDim2.fromOffset(14, 12), Parent = left })
	local scroll = new("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -38), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke, CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = left })
	local y = 18
	toggle(scroll, y, L("t_suk"), function(v) ST.isMultiSuk = v; if not v then clearSukReloadState() end end, false, function() return ST.isMultiSuk end, L("d_suk")); y += 54
	toggle(scroll, y, "FSAK Target Lock", function(v) ST.SUK_LockEnabled = v and true or false; if not v then table.clear(F.SUKLocked) end end, false, function() return ST.SUK_LockEnabled end, "Remember targets that leave during a kill cycle and hit them on rejoin."); y += 54
	toggle(scroll, y, L("t_suk_muzzle"), function(v) ST.SUK_MuzzleVelocity = v and true or false end, false, function() return ST.SUK_MuzzleVelocity end, L("d_suk_muzzle")); y += 54
	toggle(scroll, y, L("t_suk_tp"), function(v) ST.SUK_TPToTarget = v end, false, function() return ST.SUK_TPToTarget end, L("d_suk_tp")); y += 54
	local sukWarn = label({
		Text = L("suk_warn"),
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(255, 175, 70),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -36, 0, 44),
		Position = UDim2.fromOffset(PAD, y),
		Parent = scroll,
	})
	table.insert(UI_LangHooks, function() if sukWarn and sukWarn.Parent then sukWarn.Text = L("suk_warn") end end)
	y += 44
	slider(scroll, y, L("t_suk_rps"), 1, 60, ST.SUK_FIRERATE_RPS, 1, function(v) ST.SUK_FIRERATE_RPS = v end, function() return ST.SUK_FIRERATE_RPS end, L("d_suk_rps")); y += 58
	slider(scroll, y, L("t_suk_delay"), 0.01, 0.5, ST.SUK_FireDelay, 0.01, function(v) ST.SUK_FireDelay = v end, function() return ST.SUK_FireDelay end, L("d_suk_delay")); y += 58
	slider(scroll, y, L("t_suk_targets"), 1, 16, ST.SUK_MaxPerTick, 1, function(v) ST.SUK_MaxPerTick = v end, function() return ST.SUK_MaxPerTick end, L("d_suk_targets")); y += 58

	toggle(scroll, y, "FSAK Head Expand", function(v) ST.SUK_HeadExpand = v end, true, function() return ST.SUK_HeadExpand ~= false end, "Invisible local head enlarge on targets so Hit registers more reliably."); y += 54
	slider(scroll, y, "Head Expand Size", 1.5, 10, ST.SUK_HeadExpandSize or 4.5, 0.5, function(v) ST.SUK_HeadExpandSize = v end, function() return ST.SUK_HeadExpandSize or 4.5 end, "Local head cube size while FSAK fires."); y += 58
	toggle(scroll, y, L("t_heal"), function(v) ST.HealEnabled = v; if v then StartHealLoop() else StopHealLoop() end end, false, function() return ST.HealEnabled end, L("d_heal")); y += 54
	slider(scroll, y, L("t_heal_h"), -5, 10, ST.HealFlyHeight or 3.5, 0.5, function(v) ST.HealFlyHeight = v end, function() return ST.HealFlyHeight end, L("d_heal_h")); y += 58
	toggle(scroll, y, L("t_ignore_friends"), function(v) ST.SUK_IgnoreFriends = v end, true, function() return ST.SUK_IgnoreFriends end, L("d_ignore_friends")); y += 54
	toggle(scroll, y, L("t_target_npcs"), function(v) ST.SUK_TargetNPCs = v end, false, function() return ST.SUK_TargetNPCs end, L("d_target_npcs")); y += 54
	toggle(scroll, y, L("t_equip"), function(v) ST.SUK_EquipRequired = v end, ST.SUK_EquipRequired, function() return ST.SUK_EquipRequired end, L("d_equip"))

	label({ Text = "PLAYERS", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(120, 18), Position = UDim2.fromOffset(14, 12), Parent = right })
	local searchBox = new("Frame", { Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 36), BackgroundColor3 = Theme.Row, Parent = right }, { corner(10), stroke() })
	local search = new("TextBox", { PlaceholderText = "Search...", PlaceholderColor3 = Theme.Dim, Text = "", ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Theme.Text, BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(10, 0), Parent = searchBox })
	-- bulk actions
	local actBar = new("Frame", { Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 76), BackgroundTransparency = 1, Parent = right })
	local actLay = Instance.new("UIListLayout")
	actLay.FillDirection = Enum.FillDirection.Horizontal
	actLay.Padding = UDim.new(0, 6)
	actLay.SortOrder = Enum.SortOrder.LayoutOrder
	actLay.Parent = actBar
	local function smallBtn(text, x, w, cb)
		local b = new("TextButton", {
			Text = text, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Theme.Text,
			AutoButtonColor = false,
			Size = UDim2.new(0.32, -4, 1, 0),
			BackgroundColor3 = Theme.Row, Parent = actBar
		}, { corner(8), stroke() })
		b.MouseButton1Click:Connect(cb)
		return b
	end
	local list = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -118), Position = UDim2.fromOffset(8, 112), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = right }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }) })
	local rows = {}
	local function refreshList()
	task.defer(function() if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end end)
		for _, r in pairs(rows) do if r.frame then r.frame:Destroy() end end
		table.clear(rows); local q = string.lower(search.Text or ""); local arr = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and IsWhitelisted(p) then
				SelectedTargets[p] = nil
			elseif p ~= LocalPlayer then
				local n, d = string.lower(p.Name), string.lower(p.DisplayName)
				if q == "" or string.find(n, q, 1, true) or string.find(d, q, 1, true) then table.insert(arr, p) end
			end
		end
		table.sort(arr, function(a, b) return a.DisplayName < b.DisplayName end)
		for i, p in ipairs(arr) do
			local on = SelectedTargets[p] == true
			local isFr = FriendsList[p.UserId] == true
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Row, BackgroundTransparency = 0.25, LayoutOrder = i, Parent = list }, { corner(8) })
			label({ Text = (isFr and "★ " or "") .. p.DisplayName, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = isFr and Color3.fromRGB(85, 255, 127) or Theme.Text, Size = UDim2.new(1, -100, 0, 18), Position = UDim2.fromOffset(12, 3), Parent = row })
			label({ Text = "@" .. p.Name, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.new(1, -100, 0, 14), Position = UDim2.fromOffset(12, 20), Parent = row })
			local friendBtn = new("TextButton", { Text = isFr and "Unfr" or "Friend", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = Theme.Text, AutoButtonColor = false, Size = UDim2.fromOffset(48, 22), Position = UDim2.new(1, -86, 0.5, -11), BackgroundColor3 = isFr and Color3.fromRGB(40, 90, 50) or Theme.Off, Parent = row }, { corner(6), stroke() })
			friendBtn.MouseButton1Click:Connect(function()
				if FriendsList[p.UserId] then FriendsList[p.UserId] = nil else FriendsList[p.UserId] = true end
				refreshList()
				if RefreshFriendsUI then pcall(RefreshFriendsUI) end
			end)
			local btn = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -34, 0.5, -11), BackgroundColor3 = on and Theme.Accent or Theme.Off, Parent = row }, { corner(6), stroke() })
			btn.MouseButton1Click:Connect(function() SelectedTargets[p] = not SelectedTargets[p]; btn.BackgroundColor3 = SelectedTargets[p] and Theme.Accent or Theme.Off end)
			rows[p] = { frame = row, btn = btn }
		end
	end
	smallBtn("Select All", 0, 78, function()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				if not (ST.SUK_IgnoreFriends and FriendsList[p.UserId]) then
					SelectedTargets[p] = true
				end
			end
		end
		refreshList()
	end)
	smallBtn("Clear", 84, 56, function()
		table.clear(SelectedTargets)
		refreshList()
	end)
	smallBtn("Friends Only", 146, 90, function()
		table.clear(SelectedTargets)
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and FriendsList[p.UserId] then SelectedTargets[p] = true end
		end
		refreshList()
	end)
	search:GetPropertyChangedSignal("Text"):Connect(refreshList); Players.PlayerAdded:Connect(function() task.defer(refreshList) end); Players.PlayerRemoving:Connect(function(p)
	if ST.SUK_LockEnabled and SelectedTargets[p] then F.SUKLocked[p.UserId] = true end
	SelectedTargets[p] = nil
	task.defer(refreshList)
end)
Players.PlayerAdded:Connect(function(p)
	if ST.SUK_LockEnabled and F.SUKLocked[p.UserId] then
		SelectedTargets[p] = true
		F.SUKLocked[p.UserId] = nil
		task.defer(refreshList)
	end
end)
refreshList()
end

function buildKeybinds()
	local panel = new("Frame", { Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Panel, Parent = pages.Keybinds }, { corner(12), stroke() })
	panel:SetAttribute("CLL_ThemeRole", "panel")
	label({ Text = "KEYBINDS", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 20), Position = UDim2.fromOffset(14, 12), Parent = panel })
	local list = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -44), Position = UDim2.fromOffset(8, 36), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = panel }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }) })
	local bindRows = {
		{ "Menu", "Menu" }, { "FSAK", "SUK" }, { "No Recoil", "NoRecoil" }, { "Anti-CC", "AntiCC" },
		{ "ESP", "ESP" }, { "Hitbox", "Hitbox" }, { "Fly", "Fly" }, { "Walk Speed", "WalkSpeed" }, { "Jump Power", "JumpPower" },
		{ "Heal", "Heal" }, { "Silent Aim", "SilentAim" }, { "China Hat", "ChinaHat" }, { "Wings", "Wings" }, { "Anti-Lag", "AntiLag" }, { "Spin", "Spin" },
        { "Teleport Heal", "TeleportHeal" }, { "Teleport Cursor", "TeleportCursor" }, { "Fast Shotgun Reload", "ReloadSpas" },
{ "Invis", "LocalInvis" }, { "Dropkick Cursor", "DropkickCursor" }, { "Kick", "KickCursor" }, { "Backkick", "BackKickCursor" },
		{ "Grab Teleport R", "VRGrabRight" }, { "Grab Teleport L", "VRGrabLeft" },
	}
	_G.CLL_BindTitles = _G.CLL_BindTitles or {}
	for i, item in ipairs(bindRows) do
		local title, keyName = item[1], item[2]
		_G.CLL_BindTitles[keyName] = title
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.Row, BackgroundTransparency = 0.25, LayoutOrder = i, Parent = list }, { corner(6) })
		label({ Text = title, Font = Enum.Font.Gotham, TextSize = 14, Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(12, 0), Parent = row })
		local cur = Keys[keyName]
		local bx = -110
		local btn = new("TextButton", { Text = (cur and cur ~= Enum.KeyCode.Unknown) and cur.Name or "None", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text, AutoButtonColor = false, Size = UDim2.fromOffset(100, 24), Position = UDim2.new(1, bx, 0.5, -12), BackgroundColor3 = Theme.Off, Parent = row }, { corner(6), stroke() })
		btn.MouseButton1Click:Connect(function() btn.Text = "..."; ST.isBinding = true; bindTarget = { btn = btn, keyName = keyName } end)
		UI_BindLabels[keyName] = btn
	end
end

function refreshAllBindLabels()
	for keyName, btn in pairs(UI_BindLabels) do
		if btn and btn.Parent then
			local cur = Keys[keyName]
			if typeof(cur) == "EnumItem" and cur ~= Enum.KeyCode.Unknown then
				btn.Text = cur.Name
			else
				btn.Text = "None"
			end
		end
	end
end

function buildVR()
	local scroll = new("ScrollingFrame", { Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 1100), Parent = pages.VR }, { corner(12), stroke() })
	scroll:SetAttribute("CLL_ThemeRole", "panel")
	
	label({ Text = "VR CONTROL (PC ONLY)", Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(300, 24), Position = UDim2.fromOffset(PAD, 20), Parent = scroll })
	divider(scroll, 55)
	local y = 80
	do
		local setSw = toggle(scroll, y, "Enable VR Mode", function(v)
			setVREnabled(v, true)
		end, ST.VREnabled == true, function() return ST.VREnabled == true end)
		VRToggleSetUI = function(on)
			pcall(function() setSw(on and true or false, false) end)
		end
	end
	y = y + 48
	do
		local setSw = toggle(scroll, y, "Enable VR Hybrid Mode", function(v)
			setVRHybridEnabled(v, true)
		end, ST.VRHybridEnabled == true, function() return ST.VRHybridEnabled == true end)
		VRHybridToggleSetUI = function(on)
			pcall(function() setSw(on and true or false, false) end)
		end
	end
	y = y + 48
	label({
		Text = "Tip: hold RMB while turning VR off to restore camera",
		TextSize = 11,
		TextColor3 = Theme.Dim,
		TextWrapped = true,
		Size = UDim2.new(1, -24, 0, 28),
		Position = UDim2.fromOffset(12, y),
		Parent = scroll,
	})
	y = y + 32
	toggle(scroll, y, "VR Target Mode", function(v) ST.VRTargetEnabled = v end, false)
	y = y + 48
	toggle(scroll, y, "Enable Hand Shake", function(v) ST.VRShakeEnabled = v end, false)
	y = y + 52
	slider(scroll, y, "Shake Intensity", 0, 2, ST.VRShakeIntensity, 0.1, function(v) ST.VRShakeIntensity = v end)
	y = y + 55
	slider(scroll, y, "Hand Extend forward (studs)", 0, 10, ST.VRHandExtend or 1.2, 0.25, function(v) ST.VRHandExtend = v end)
	y = y + 55
	slider(scroll, y, "Hand Height", -1, 2, ST.VRHandHeight or 0.2, 0.05, function(v) ST.VRHandHeight = v end)
	y = y + 55
	slider(scroll, y, "Hand Width (gap)", 0.3, 2.5, ST.VRHandWidth or 1.05, 0.05, function(v) ST.VRHandWidth = v end)
	y = y + 55
	slider(scroll, y, "Swing Reach (удар, дальность)", 0.5, 8, ST.VRSwingReach or 2.5, 0.1, function(v) ST.VRSwingReach = v; ST.VRSwingAmp = v end)
	y = y + 55
	slider(scroll, y, "Swing Speed", 6, 24, ST.VRSwingSpeed or 14, 1, function(v) ST.VRSwingSpeed = v end)
	y = y + 50
	-- swing bind button
	label({ Text = "Swing Bind", TextSize = 13, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(120, 24), Position = UDim2.fromOffset(PAD, y - 12), Parent = scroll })
	local swingBindBtn = new("TextButton", {
		Text = "LMB (MouseButton1)",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Theme.Text,
		AutoButtonColor = false,
		Size = UDim2.fromOffset(160, 28),
		Position = UDim2.new(1, -PAD - 160, 0, y - 14),
		BackgroundColor3 = Theme.Row,
		Parent = scroll,
	}, { corner(8), stroke() })
	local listeningSwing = false
	swingBindBtn.MouseButton1Click:Connect(function()
		if listeningSwing then return end
		listeningSwing = true
		swingBindBtn.Text = "Press key/mouse..."
		local conn
		conn = UIS.InputBegan:Connect(function(input, gp)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.MouseButton2
				or input.UserInputType == Enum.UserInputType.MouseButton3 then
				Keys.VRSwing = input.UserInputType
				swingBindBtn.Text = input.UserInputType.Name
				listeningSwing = false
				conn:Disconnect()
			elseif input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then
				Keys.VRSwing = input.KeyCode
				swingBindBtn.Text = input.KeyCode.Name
				listeningSwing = false
				conn:Disconnect()
			end
		end)
	end)
	y = y + 48
	divider(scroll, y)
	y = y + 20
	label({ Text = "VR TARGETS", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(PAD, y), Parent = scroll })
	y = y + 25
	
	local vrList = new("ScrollingFrame", { Size = UDim2.new(1, -40, 0, 150), Position = UDim2.fromOffset(PAD, y), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = scroll }, { new("UIListLayout", { Padding = UDim.new(0, 4) }) })
	y = y + 160
	local vrRows = {}
	local function refreshVRList()
		for _, r in pairs(vrRows) do if r.frame then r.frame:Destroy() end end
		table.clear(vrRows)
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and IsWhitelisted(p) then
				VRSelectedTargets[p] = nil
			elseif p ~= LocalPlayer then
				local on = VRSelectedTargets[p] == true
				local row = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Row, Parent = vrList }, { corner(6) })
				label({ Text = p.DisplayName, TextSize = 13, Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(10, 0), Parent = row })
				local btn = new("TextButton", { Text = "", Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -25, 0.5, -10), BackgroundColor3 = on and Theme.Accent or Theme.Off, Parent = row }, { corner(5), stroke() })
				btn.MouseButton1Click:Connect(function()
					VRSelectedTargets[p] = not VRSelectedTargets[p]
					btn.BackgroundColor3 = VRSelectedTargets[p] and Theme.Accent or Theme.Off
					if VRSelectedTargets[p] and CLL_LogEvent then
						pcall(CLL_LogEvent, "target_vr", {
							targetId = p.UserId,
							targetName = p.Name,
							targetDisplay = p.DisplayName,
							feature = "VR",
						})
					end
				end)
				vrRows[p] = { frame = row }
			end
		end
	end
	refreshVRList()
	Players.PlayerAdded:Connect(function() task.defer(refreshVRList) end); Players.PlayerRemoving:Connect(function(p) VRSelectedTargets[p] = nil; task.defer(refreshVRList) end)

	y = y + 20
	divider(scroll, y)
	y = y + 24
	label({ Text = "VR AURA", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(PAD, y), Parent = scroll })
	y = y + 28
	y = y + 50
	y = y + 55
	y = y + 55
end

function buildProfile()
	local panel = new("Frame", { Name = "ProfilePanel", Size = UDim2.new(1, -40, 1, -40), Position = UDim2.fromOffset(20, 20), BackgroundColor3 = Theme.Panel, ClipsDescendants = true, Parent = pages.Profile }, { corner(16), stroke() })
	panel:SetAttribute("CLL_ThemeRole", "panel")
	local title = label({ Text = L("profile_title"), Font = Enum.Font.GothamMedium, TextSize = 20, Size = UDim2.fromOffset(250, 30), Position = UDim2.fromOffset(PAD, 20), Parent = panel })
	divider(panel, 61)
	local avatar = new("ImageLabel", { Size = UDim2.fromOffset(80, 80), Position = UDim2.fromOffset(PAD, 80), BackgroundColor3 = Theme.Row, Parent = panel }, { round(), stroke() })
	task.spawn(function() local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420); if ok then avatar.Image = img end end)
	label({ Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 22, Size = UDim2.fromOffset(200, 30), Position = UDim2.fromOffset(PAD + 100, 85), Parent = panel })
	label({ Text = "@" .. LocalPlayer.Name, TextSize = 15, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 20), Position = UDim2.fromOffset(PAD + 100, 115), Parent = panel })
	local function profileRoleText()
		if IsWhitelisted(LocalPlayer) then
			return L("profile_ops") -- CLL Operator for WL users
		end
		return (L_TABLE and L_TABLE.profile_user) or (ST.Language == "ru" and "Пользователь" or "User")
	end
	local roleLbl = label({ Text = profileRoleText(), Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Accent, Size = UDim2.fromOffset(200, 18), Position = UDim2.fromOffset(PAD + 100, 138), Parent = panel })
	task.spawn(function()
		while roleLbl and roleLbl.Parent and not ST.isUnloaded do
			roleLbl.Text = profileRoleText()
			task.wait(5)
		end
	end)
	divider(panel, 180)

	local statsTitle = label({ Text = L("profile_stats"), Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(220, 22), Position = UDim2.fromOffset(PAD, 195), Parent = panel })

	local statsBox = new("ScrollingFrame", {
		Size = UDim2.new(1, -PAD * 2, 1, -210),
		Position = UDim2.fromOffset(PAD, 195),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Theme.Accent,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		Parent = panel,
	}, {
		new("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		}),
		new("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 6),
		}),
	})
	statsTitle.Parent = statsBox
	statsTitle.Position = UDim2.fromOffset(0, 0)
	statsTitle.Size = UDim2.new(1, 0, 0, 20)
	statsTitle.LayoutOrder = 0

	local function copyToClipboard(text)
		text = tostring(text or "")
		if text == "" then return false end
		local ok = false
		pcall(function()
			if setclipboard then setclipboard(text); ok = true
			elseif toclipboard then toclipboard(text); ok = true
			elseif typeof(Clipboard) == "table" and Clipboard.set then Clipboard.set(text); ok = true
			end
		end)
		return ok
	end

	local function row(titleKey, order, opts)
		opts = opts or {}
		local r = new("Frame", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Parent = statsBox,
		})
		local t = label({
			Text = L(titleKey), TextSize = 13, TextColor3 = Theme.Dim,
			Size = UDim2.new(0.32, 0, 1, 0), Position = UDim2.fromOffset(0, 0),
			Parent = r,
		})
		local v = label({
			Text = "—", Font = Enum.Font.GothamMedium, TextSize = 13,
			Size = UDim2.new(opts.copy and 0.38 or 0.65, 0, 1, 0),
			Position = UDim2.new(0.32, 0, 0, 0),
			Parent = r,
		})
		local btn = nil
		if opts.copy then
			btn = new("TextButton", {
				Text = opts.copyText or "Copy",
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				BackgroundColor3 = Theme.Row,
				BackgroundTransparency = 0.15,
				Size = UDim2.new(0.28, -4, 0, 22),
				Position = UDim2.new(0.72, 0, 0.5, -11),
				AutoButtonColor = false,
				Parent = r,
			}, { corner(7), stroke(Theme.Accent, 1) })
		end
		return t, v, btn
	end

	local tBuild, vBuild = row("profile_build", 1)
	vBuild.Text = "v16.32"
	local tSess, vSess = row("profile_session", 2)
	local tStat, vStat = row("profile_status", 3)
	vStat.Text = L("profile_active")
	vStat.TextColor3 = Color3.fromRGB(90, 220, 140)
	local tPing, vPing = row("profile_ping", 4)
	local tFps, vFps = row("profile_fps", 5)
	local tFeat, vFeat = row("profile_feat", 6)
	local tUid, vUid = row("profile_uid", 7)
	vUid.Text = tostring(LocalPlayer.UserId)

	local tSrv, vSrv, copyJobBtn = row("profile_server", 8, { copy = true, copyText = "Copy JobId" })
	local fullJob = ""
	pcall(function() fullJob = tostring(game.JobId or "") end)
	vSrv.Text = (#fullJob > 18) and (fullJob:sub(1, 16) .. "…") or (fullJob ~= "" and fullJob or "—")
	if copyJobBtn then
		copyJobBtn.MouseButton1Click:Connect(function()
			local jid = ""
			pcall(function() jid = tostring(game.JobId or "") end)
			if jid == "" then return end
			if copyToClipboard(jid) then
				copyJobBtn.Text = "Copied!"
				task.delay(1.2, function()
					if copyJobBtn and copyJobBtn.Parent then copyJobBtn.Text = "Copy JobId" end
				end)
			else
				vSrv.Text = jid
			end
		end)
	end

	local tPlace, vPlace, copyPlaceBtn = row("profile_place", 9, { copy = true, copyText = "Copy PlaceId" })
	pcall(function() vPlace.Text = tostring(game.PlaceId or "") end)
	if copyPlaceBtn then
		copyPlaceBtn.MouseButton1Click:Connect(function()
			local pid = tostring(game.PlaceId or "")
			if copyToClipboard(pid) then
				copyPlaceBtn.Text = "Copied!"
				task.delay(1.2, function()
					if copyPlaceBtn and copyPlaceBtn.Parent then copyPlaceBtn.Text = "Copy PlaceId" end
				end)
			else
				vPlace.Text = pid
			end
		end)
	end

	table.insert(UI_LangHooks, function()
		if title and title.Parent then title.Text = L("profile_title") end
		if roleLbl and roleLbl.Parent then roleLbl.Text = profileRoleText() end
		if statsTitle and statsTitle.Parent then statsTitle.Text = L("profile_stats") end
		if tBuild then tBuild.Text = L("profile_build") end
		if tSess then tSess.Text = L("profile_session") end
		if tStat then tStat.Text = L("profile_status") end
		if vStat then vStat.Text = L("profile_active") end
		if tPing then tPing.Text = L("profile_ping") end
		if tFps then tFps.Text = L("profile_fps") end
		if tFeat then tFeat.Text = L("profile_feat") end
		if tUid then tUid.Text = L("profile_uid") end
		if tSrv then tSrv.Text = L("profile_server") end
			end)

	task.spawn(function()
		while panel.Parent and not ST.isUnloaded do
			local e = os.clock() - (SessionStartTime or os.clock())
			vSess.Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, math.floor(e) % 60)
			local ping = 0
			pcall(function()
				ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
			end)
			vPing.Text = tostring(ping) .. " ms"
			local fps = 0
			pcall(function()
				fps = math.floor(1 / math.max(RunService.RenderStepped:Wait(), 0.001))
			end)
			-- crude fps from last wait is noisy; use Stats if present
			pcall(function()
				local s = game:GetService("Stats")
				local item = s and s:FindFirstChild("PerformanceStats")
				-- fallback keep previous style
			end)
			vFps.Text = tostring(math.clamp(fps, 1, 240))
			local n = 0
			local flags = {
				ST.isMultiSuk, ST.SilentAimEnabled, ST.VREnabled, ST.HealEnabled,
				ST.TracersEnabled, ST.WalkSpeedEnabled, ST.JumpPowerEnabled, ST.FlyEnabled, ST.SpinEnabled,
				ST.NoClipEnabled, ST.InfiniteJumpEnabled, ST.AntiCCEnabled, ST.AntiSlowEnabled,
				ST.NoRecoilEnabled, ST.NoSpreadEnabled, ST.FullbrightEnabled, ST.AntiLagEnabled,
				ST.RemoveFogEnabled, ST.FootTrailsEnabled, ST.HandTrailsEnabled, ST.HighlightChamsEnabled,
				ST.KillHighlightEnabled, ST.ChinaHatEnabled, ST.WingsEnabled, ST.CameraFOVLocked,
				ST.TrueCrosshairEnabled, ST.AntiCamShakeEnabled, ST.AntiFlashEnabled, ST.MenuGridEnabled,
				ST.HitSoundEnabled, ST.TimeOverrideEnabled, ST.SkyColorEnabled, ST.VRTargetEnabled,
			}
			for _, on in ipairs(flags) do if on then n += 1 end end
			if ESP_Config and ESP_Config.Enabled then n += 1 end
			if Hitbox_Config and Hitbox_Config.Enabled then n += 1 end
			vFeat.Text = tostring(n) .. " on"
			task.wait(1)
		end
	end)
end

function makeColorSlider(parent, y, labelText, value01, onChange)
	-- same language as the other sliders: accent fill + knob + 0-255 readout
	value01 = math.clamp(tonumber(value01) or 0, 0, 1)
	label({ Text = labelText, TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(PAD + 46, y), Parent = parent })
	local valueLbl = label({
		Text = tostring(math.floor(value01 * 255 + 0.5)),
		TextXAlignment = Enum.TextXAlignment.Right,
		Size = UDim2.fromOffset(34, 16),
		Position = UDim2.new(1, -PAD - 34, 0, y - 2),
		Parent = parent,
	})
	local track = new("Frame", {
		Size = UDim2.new(1, -(PAD * 2 + 96), 0, 5),
		Position = UDim2.fromOffset(PAD + 66, y + 5),
		BackgroundColor3 = Theme.Off, BorderSizePixel = 0, Parent = parent,
	}, { corner(3) })
	local fill = new("Frame", {
		Size = UDim2.fromScale(value01, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track,
	}, { corner(3) })
	local knob = new("Frame", {
		Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(value01, 0.5), BackgroundColor3 = Theme.Knob, Parent = track,
	}, { corner(7) })
	pcall(function() fill:SetAttribute("CLL_SliderFill", true); knob:SetAttribute("CLL_SliderKnob", true) end)
	local hit = new("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromScale(0, 0.5), AnchorPoint = Vector2.new(0, 0.5), Parent = track,
	})
	local api = {}
	function api.set(a, fire)
		a = math.clamp(tonumber(a) or 0, 0, 1)
		fill.Size = UDim2.fromScale(a, 1)
		knob.Position = UDim2.fromScale(a, 0.5)
		fill.BackgroundColor3 = Theme.Accent
		valueLbl.Text = tostring(math.floor(a * 255 + 0.5))
		if fire and onChange then onChange(a, fill) end
	end
	local dragging = false
	local function fromX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		api.set(a, true)
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromX(input.Position.X)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			fromX(input.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	subscribeTheme(function()
		fill.BackgroundColor3 = Theme.Accent
		knob.BackgroundColor3 = Theme.Knob
		track.BackgroundColor3 = Theme.Off
	end)
	return api
end

local rebuildMenuGrid -- forward (defined later)
function buildSettings()
    local left = new("Frame", { Size = UDim2.new(0.45, -10, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Panel, Parent = pages.Settings }, { corner(14), stroke() })
	left:SetAttribute("CLL_ThemeRole", "panel")
	local right = new("Frame", { Size = UDim2.new(0.55, -14, 1, -24), Position = UDim2.new(0.45, 10, 0, 12), BackgroundColor3 = Theme.Panel, Parent = pages.Settings }, { corner(14), stroke() })
	right:SetAttribute("CLL_ThemeRole", "panel")

    label({ Text = "INTERFACE", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 18), Position = UDim2.fromOffset(14, 12), Parent = left })
    local leftScroll = new("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -38), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, Parent = left })
    
    local y = 18
	local PAD = PAD or 14
	local function section(title)
		label({ Text = title, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(240, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
		y += 22
	end

	-- ======= 1. GRID =======
	section("1 · GRID")
	toggle(leftScroll, y, L("t_grid"), function(v)
		ST.MenuGridEnabled = v
		if rebuildMenuGrid then pcall(rebuildMenuGrid) end
	end, ST.MenuGridEnabled == true, function() return ST.MenuGridEnabled == true end, L("d_grid"))
	y += 54
	label({ Text = "Grid Style", TextSize = 13, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(140, 18), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	local styleBtn = new("TextButton", {
		Text = tostring(ST.MenuBgStyle or "grid"), Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text,
		AutoButtonColor = false, Size = UDim2.new(1, -PAD * 2 - 150, 0, 28),
		Position = UDim2.fromOffset(PAD + 150, y - 4), BackgroundColor3 = Theme.Row, Parent = leftScroll,
	}, { corner(8), stroke() })
	local styles = { "grid", "chess", "waves" }
	styleBtn.MouseButton1Click:Connect(function()
		local cur = ST.MenuBgStyle or "grid"
		local idx = 1
		for i, s in ipairs(styles) do if s == cur then idx = i break end end
		ST.MenuBgStyle = styles[(idx % #styles) + 1]
		styleBtn.Text = ST.MenuBgStyle
		if rebuildMenuGrid then pcall(rebuildMenuGrid) end
	end)
	y += 44
	slider(leftScroll, y, "Grid Speed", 0.1, 5, ST.MenuGridSpeed or 1, 0.1, function(v) ST.MenuGridSpeed = v end, function() return ST.MenuGridSpeed or 1 end)
	y += 52
	toggle(leftScroll, y, "Grid Line Flow", function(v) ST.MenuGridFlow = v and true or false; if rebuildMenuGrid and ST.MenuGridEnabled then pcall(rebuildMenuGrid) end end, ST.MenuGridFlow ~= false, function() return ST.MenuGridFlow ~= false end, "Flowing highlight along the grid lines."); y += 72
	slider(leftScroll, y, "Grid Transparency", 0.05, 0.85, ST.MenuGridTransparency or 0.42, 0.02, function(v) ST.MenuGridTransparency = v end, function() return ST.MenuGridTransparency or 0.42 end)
	y += 52
	slider(leftScroll, y, "Menu Corner Radius", 0, 28, ST.MenuCornerRadius or 18, 1, function(v)
		pcall(F.applyMenuCornerRadius, v)
	end, function() return ST.MenuCornerRadius or 18 end)
	y += 52
	slider(leftScroll, y, "Grid Rotation", 0, 45, ST.MenuGridRotation or 0, 1, function(v)
		ST.MenuGridRotation = v
		if rebuildMenuGrid and ST.MenuGridEnabled then pcall(rebuildMenuGrid) end
	end, function() return ST.MenuGridRotation or 0 end)
	y += 52
	toggle(leftScroll, y, "Grid under Header", function(v)
		ST.MenuGridUnderHeader = v
		if rebuildMenuGrid then pcall(rebuildMenuGrid) end
	end, ST.MenuGridUnderHeader ~= false, function() return ST.MenuGridUnderHeader ~= false end, "Show grid on header (when header is transparent)")
	y += 54
	toggle(leftScroll, y, "Grid under Sidebar", function(v)
		ST.MenuGridUnderSidebar = v
		if rebuildMenuGrid then pcall(rebuildMenuGrid) end
	end, ST.MenuGridUnderSidebar ~= false, function() return ST.MenuGridUnderSidebar ~= false end, "If sidebar has transparency — show grid behind it")
	y += 54

	-- ======= 2. BACKGROUND =======
	section("2 · BACKGROUND")
	toggle(leftScroll, y, "Menu BG Color", function(v)
		ST.MenuBgColorEnabled = v
		if refreshMenuBackground then pcall(refreshMenuBackground) end
	end, ST.MenuBgColorEnabled == true, function() return ST.MenuBgColorEnabled == true end, "Solid fill under grid")
	y += 54
	label({ Text = "BG COLOR", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	y += 22
	do
		local bc = ST.MenuBgColor or Color3.fromRGB(14, 14, 20)
		local br, bgc, bb = bc.R, bc.G, bc.B
		local prev = new("Frame", { Size = UDim2.fromOffset(28, 72), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = bc, Parent = leftScroll }, { corner(8), stroke() })
		local function pushBg()
			ST.MenuBgColor = Color3.new(br, bgc, bb)
			prev.BackgroundColor3 = ST.MenuBgColor
			if menuBgFill then menuBgFill.BackgroundColor3 = ST.MenuBgColor end
			if refreshMenuBackground then pcall(refreshMenuBackground) end
		end
		local rs = makeColorSlider(leftScroll, y, "R", br, function(v) br = v; pushBg() end); y += 32
		local gs = makeColorSlider(leftScroll, y, "G", bgc, function(v) bgc = v; pushBg() end); y += 32
		local bs = makeColorSlider(leftScroll, y, "B", bb, function(v) bb = v; pushBg() end); y += 48
		table.insert(UI_SliderHooks, function()
			local c = ST.MenuBgColor
			if typeof(c) ~= "Color3" then return end
			br, bgc, bb = c.R, c.G, c.B
			rs.set(br, false); gs.set(bgc, false); bs.set(bb, false)
			prev.BackgroundColor3 = c
		end)
		pushBg()
	end
	toggle(leftScroll, y, "BG Gradient", function(v)
		ST.MenuGradientEnabled = v
		if refreshMenuBackground then pcall(refreshMenuBackground) end
	end, ST.MenuGradientEnabled == true, function() return ST.MenuGradientEnabled == true end, "Second color wash on menu background")
	y += 54
	slider(leftScroll, y, "BG Grad Angle", 0, 360, ST.MenuGradientRotation or 45, 1, function(v)
		ST.MenuGradientRotation = v
		if refreshMenuBackground then pcall(refreshMenuBackground) end
	end, function() return ST.MenuGradientRotation or 45 end)
	y += 52
	label({ Text = "BG GRADIENT COLOR 2", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	y += 22
	do
		local gc = ST.MenuGradientColor2 or Color3.fromRGB(40, 20, 70)
		local gr, gg, gb = gc.R, gc.G, gc.B
		local prev = new("Frame", { Size = UDim2.fromOffset(28, 72), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = gc, Parent = leftScroll }, { corner(8), stroke() })
		local function pushG()
			ST.MenuGradientColor2 = Color3.new(gr, gg, gb)
			prev.BackgroundColor3 = ST.MenuGradientColor2
			if refreshMenuBackground then pcall(refreshMenuBackground) end
		end
		local rs = makeColorSlider(leftScroll, y, "R", gr, function(v) gr = v; pushG() end); y += 32
		local gs = makeColorSlider(leftScroll, y, "G", gg, function(v) gg = v; pushG() end); y += 32
		local bs = makeColorSlider(leftScroll, y, "B", gb, function(v) gb = v; pushG() end); y += 48
		table.insert(UI_SliderHooks, function()
			local c = ST.MenuGradientColor2
			if typeof(c) ~= "Color3" then return end
			gr, gg, gb = c.R, c.G, c.B
			rs.set(gr, false); gs.set(gg, false); bs.set(gb, false)
			prev.BackgroundColor3 = c
		end)
		pushG()
	end

	-- ======= 3. PANELS =======
	section("3 · PANELS")
	toggle(leftScroll, y, "Panel Accent Tint", function(v)
		ST.MenuPanelAccentEnabled = v
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
	end, ST.MenuPanelAccentEnabled == true, function() return ST.MenuPanelAccentEnabled == true end, "Tint sidebar / panels toward accent")
	y += 54
	slider(leftScroll, y, "Accent Strength", 0.02, 0.55, ST.MenuPanelAccentStrength or 0.14, 0.01, function(v)
		ST.MenuPanelAccentStrength = v
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
	end, function() return ST.MenuPanelAccentStrength or 0.14 end)
	y += 52
	toggle(leftScroll, y, "Panel Gradient", function(v)
		ST.MenuPanelGradientEnabled = v
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
	end, ST.MenuPanelGradientEnabled == true, function() return ST.MenuPanelGradientEnabled == true end, "Custom 2-color gradient on panels")
	y += 54
	slider(leftScroll, y, "Panel Grad Angle", 0, 360, ST.MenuPanelGradientRotation or 90, 1, function(v)
		ST.MenuPanelGradientRotation = v
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
	end, function() return ST.MenuPanelGradientRotation or 90 end)
	y += 52
	label({ Text = "PANEL GRAD COLOR 1", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	y += 22
	do
		local gc = ST.MenuPanelGradColor1 or Color3.fromRGB(24, 26, 36)
		local gr, gg, gb = gc.R, gc.G, gc.B
		local prev = new("Frame", { Size = UDim2.fromOffset(28, 72), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = gc, Parent = leftScroll }, { corner(8), stroke() })
		local function push()
			ST.MenuPanelGradColor1 = Color3.new(gr, gg, gb)
			prev.BackgroundColor3 = ST.MenuPanelGradColor1
			if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
		end
		local rs = makeColorSlider(leftScroll, y, "R", gr, function(v) gr = v; push() end); y += 32
		local gs = makeColorSlider(leftScroll, y, "G", gg, function(v) gg = v; push() end); y += 32
		local bs = makeColorSlider(leftScroll, y, "B", gb, function(v) gb = v; push() end); y += 48
		table.insert(UI_SliderHooks, function()
			local c = ST.MenuPanelGradColor1
			if typeof(c) ~= "Color3" then return end
			gr, gg, gb = c.R, c.G, c.B
			rs.set(gr, false); gs.set(gg, false); bs.set(gb, false)
			prev.BackgroundColor3 = c
		end)
		push()
	end
	label({ Text = "PANEL GRAD COLOR 2", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	y += 22
	do
		local gc = ST.MenuPanelGradColor2 or Color3.fromRGB(55, 90, 180)
		local gr, gg, gb = gc.R, gc.G, gc.B
		local prev = new("Frame", { Size = UDim2.fromOffset(28, 72), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = gc, Parent = leftScroll }, { corner(8), stroke() })
		local function push()
			ST.MenuPanelGradColor2 = Color3.new(gr, gg, gb)
			prev.BackgroundColor3 = ST.MenuPanelGradColor2
			if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
		end
		local rs = makeColorSlider(leftScroll, y, "R", gr, function(v) gr = v; push() end); y += 32
		local gs = makeColorSlider(leftScroll, y, "G", gg, function(v) gg = v; push() end); y += 32
		local bs = makeColorSlider(leftScroll, y, "B", gb, function(v) gb = v; push() end); y += 48
		table.insert(UI_SliderHooks, function()
			local c = ST.MenuPanelGradColor2
			if typeof(c) ~= "Color3" then return end
			gr, gg, gb = c.R, c.G, c.B
			rs.set(gr, false); gs.set(gg, false); bs.set(gb, false)
			prev.BackgroundColor3 = c
		end)
		push()
	end

	-- Frame / border stroke gradient
	toggle(leftScroll, y, "Frame Stroke Gradient", function(v)
		ST.MenuFrameStrokeGradEnabled = v
		if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
	end, ST.MenuFrameStrokeGradEnabled == true, function() return ST.MenuFrameStrokeGradEnabled == true end, "Gradient on UI borders (UIStroke frames)")
	y += 54
	slider(leftScroll, y, "Stroke Strength", 0.1, 1, ST.MenuFrameStrokeGradStrength or 0.85, 0.05, function(v)
		ST.MenuFrameStrokeGradStrength = v
		if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end
	end, function() return ST.MenuFrameStrokeGradStrength or 0.85 end)
	y += 52
	slider(leftScroll, y, "UI Stroke Speed", 0, 2.5, ST.MenuFrameStrokeLiquidSpeed or 0.55, 0.05, function(v)
		ST.MenuFrameStrokeLiquidSpeed = v
	end, function() return ST.MenuFrameStrokeLiquidSpeed or 0.55 end)
	y += 52
	slider(leftScroll, y, "Stroke Grad Angle", 0, 360, ST.MenuFrameStrokeGradRotation or 45, 1, function(v)
		ST.MenuFrameStrokeGradRotation = v
		if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end
	end, function() return ST.MenuFrameStrokeGradRotation or 45 end)
	y += 52
	label({ Text = "STROKE GRAD COLOR 1", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	y += 22
	do
		local gc = ST.MenuFrameStrokeGradColor1 or Color3.fromRGB(55, 120, 255)
		local gr, gg, gb = gc.R, gc.G, gc.B
		local prev = new("Frame", { Size = UDim2.fromOffset(28, 72), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = gc, Parent = leftScroll }, { corner(8), stroke() })
		local function push()
			ST.MenuFrameStrokeGradColor1 = Color3.new(gr, gg, gb)
			prev.BackgroundColor3 = ST.MenuFrameStrokeGradColor1
			if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end
		end
		local rs = makeColorSlider(leftScroll, y, "R", gr, function(v) gr = v; push() end); y += 32
		local gs = makeColorSlider(leftScroll, y, "G", gg, function(v) gg = v; push() end); y += 32
		local bs = makeColorSlider(leftScroll, y, "B", gb, function(v) gb = v; push() end); y += 48
		table.insert(UI_SliderHooks, function()
			local c = ST.MenuFrameStrokeGradColor1
			if typeof(c) ~= "Color3" then return end
			gr, gg, gb = c.R, c.G, c.B
			rs.set(gr, false); gs.set(gg, false); bs.set(gb, false)
			prev.BackgroundColor3 = c
		end)
		push()
	end
	label({ Text = "STROKE GRAD COLOR 2", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	y += 22
	do
		local gc = ST.MenuFrameStrokeGradColor2 or Color3.fromRGB(180, 80, 255)
		local gr, gg, gb = gc.R, gc.G, gc.B
		local prev = new("Frame", { Size = UDim2.fromOffset(28, 72), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = gc, Parent = leftScroll }, { corner(8), stroke() })
		local function push()
			ST.MenuFrameStrokeGradColor2 = Color3.new(gr, gg, gb)
			prev.BackgroundColor3 = ST.MenuFrameStrokeGradColor2
			if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end
		end
		local rs = makeColorSlider(leftScroll, y, "R", gr, function(v) gr = v; push() end); y += 32
		local gs = makeColorSlider(leftScroll, y, "G", gg, function(v) gg = v; push() end); y += 32
		local bs = makeColorSlider(leftScroll, y, "B", gb, function(v) gb = v; push() end); y += 48
		table.insert(UI_SliderHooks, function()
			local c = ST.MenuFrameStrokeGradColor2
			if typeof(c) ~= "Color3" then return end
			gr, gg, gb = c.R, c.G, c.B
			rs.set(gr, false); gs.set(gg, false); bs.set(gb, false)
			prev.BackgroundColor3 = c
		end)
		push()
	end

	label({ Text = "PANEL TRANSPARENCY", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	y += 22
	slider(leftScroll, y, "Sidebar", 0, 1, ST.MenuSidebarTransparency or 0, 0.01, function(v)
		ST.MenuSidebarTransparency = v
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
		if rebuildMenuGrid then pcall(rebuildMenuGrid) end
	end, function() return ST.MenuSidebarTransparency or 0 end)
	y += 52
	slider(leftScroll, y, "Content", 0, 1, ST.MenuContentTransparency or 1, 0.01, function(v)
		ST.MenuContentTransparency = v
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
	end, function() return ST.MenuContentTransparency or 1 end)
	y += 52
	slider(leftScroll, y, "Header", 0, 1, ST.MenuHeaderTransparency or 1, 0.01, function(v)
		ST.MenuHeaderTransparency = v
		if applyMenuPanelTransparency then pcall(applyMenuPanelTransparency) end
		if rebuildMenuGrid then pcall(rebuildMenuGrid) end
	end, function() return ST.MenuHeaderTransparency or 1 end)
	y += 52

	-- ======= 4. MISC =======
	section("4 · MISC")
	toggle(leftScroll, y, "Config toasts", function(v)
		ST.NotifyConfig = v
	end, ST.NotifyConfig ~= false, function() return ST.NotifyConfig ~= false end, "Header notifications for save / load / delete / autoload")
	y += 54

	label({ Text = "Accent HSV", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(140, 18), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	local accentPrev = new("Frame", {
		Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -PAD - 36, 0, y),
		BackgroundColor3 = Theme.Accent, Parent = leftScroll
	}, { corner(5), stroke() })
	subscribeTheme(function()
		if accentPrev and accentPrev.Parent then accentPrev.BackgroundColor3 = Theme.Accent end
	end)
	y += 26
	slider(leftScroll, y, "H", 0, 360, ST.AccentH or 220, 1, function(v)
		ST.AccentH = v; accentPrev.BackgroundColor3 = F.accentFromHSV()
	end, function() return ST.AccentH or 220 end)
	y += 52
	slider(leftScroll, y, "S", 0, 1, ST.AccentS or 0.78, 0.01, function(v)
		ST.AccentS = v; accentPrev.BackgroundColor3 = F.accentFromHSV()
	end, function() return ST.AccentS or 0.78 end)
	y += 52
	slider(leftScroll, y, "V", 0, 1, ST.AccentV or 1, 0.01, function(v)
		ST.AccentV = v; accentPrev.BackgroundColor3 = F.accentFromHSV()
	end, function() return ST.AccentV or 1 end)
	y += 52
	local rgbPresets = {
		Color3.fromRGB(55, 120, 255), Color3.fromRGB(255, 80, 120), Color3.fromRGB(80, 255, 160),
		Color3.fromRGB(255, 200, 60), Color3.fromRGB(180, 100, 255), Color3.fromRGB(255, 255, 255),
	}
	local rpi = 1
	local rgbBtn = new("TextButton", {
		Text = "Cycle RGB preset", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text,
		AutoButtonColor = false, Size = UDim2.new(1, -PAD * 2, 0, 28), Position = UDim2.fromOffset(PAD, y),
		BackgroundColor3 = Theme.Row, Parent = leftScroll
	}, { corner(8), stroke() })
	rgbBtn.MouseButton1Click:Connect(function()
		rpi = (rpi % #rgbPresets) + 1
		local c = rgbPresets[rpi]
		Theme.Accent = c; Theme.OnTrack = c; ST.MenuGridColor = c; CosmeticColorCustom = c
		local h, s, v = c:ToHSV()
		ST.AccentH, ST.AccentS, ST.AccentV = h * 360, s, v
		accentPrev.BackgroundColor3 = c
		fireTheme()
		if rebuildMenuGrid and ST.MenuGridEnabled then pcall(rebuildMenuGrid) end
		if UI_SliderHooks then for _, fn in ipairs(UI_SliderHooks) do pcall(fn) end end
	end)
	y += 40
	label({ Text = "Hex #RRGGBB", TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(120, 18), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll })
	local hexBox = new("TextBox", {
		Text = "", PlaceholderText = "#3878FF", Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = Theme.Text, PlaceholderColor3 = Theme.Dim, ClearTextOnFocus = false,
		Size = UDim2.new(1, -PAD * 2 - 120, 0, 28), Position = UDim2.fromOffset(PAD + 120, y - 4),
		BackgroundColor3 = Theme.Row, Parent = leftScroll
	}, { corner(8), stroke() })
	hexBox.FocusLost:Connect(function()
		local raw = tostring(hexBox.Text or ""):gsub("%s", ""):gsub("#", "")
		if #raw == 3 then raw = raw:sub(1,1):rep(2) .. raw:sub(2,2):rep(2) .. raw:sub(3,3):rep(2) end
		if #raw ~= 6 then return end
		local r = tonumber(raw:sub(1, 2), 16)
		local g = tonumber(raw:sub(3, 4), 16)
		local b = tonumber(raw:sub(5, 6), 16)
		if not r or not g or not b then return end
		local c = Color3.fromRGB(r, g, b)
		Theme.Accent = c; Theme.OnTrack = c; ST.MenuGridColor = c; CosmeticColorCustom = c
		local hh, ss, vv = c:ToHSV()
		ST.AccentH, ST.AccentS, ST.AccentV = hh * 360, ss, vv
		accentPrev.BackgroundColor3 = c
		fireTheme()
		if rebuildMenuGrid and ST.MenuGridEnabled then pcall(rebuildMenuGrid) end
		if UI_SliderHooks then
			for _, fn in ipairs(UI_SliderHooks) do pcall(fn) end
		end
	end)
	y += 56
	toggle(leftScroll, y, L("t_wm"), function(v) ST.WatermarkMainVisible = v; if watermarkMain then watermarkMain.Visible = v end end, false, function() return ST.WatermarkMainVisible == true end, L("d_wm")); y += 48
	toggle(leftScroll, y, L("t_wm_binds"), function(v) ST.WatermarkBindsVisible = v; if watermarkBinds then watermarkBinds.Visible = v end end, false, function() return ST.WatermarkBindsVisible == true end, L("d_wm_binds")); y += 48
	toggle(leftScroll, y, L("t_wm_world"), function(v) ST.WatermarkWorldVisible = v; if watermarkWorld then watermarkWorld.Visible = v end end, false, function() return ST.WatermarkWorldVisible == true end, L("d_wm_world")); y += 48
	toggle(leftScroll, y, "Watermark Gradient", function(v) ST.WatermarkGradientEnabled = v end, true, function() return ST.WatermarkGradientEnabled ~= false end, "Animated gradient on the watermark outline."); y += 54
	slider(leftScroll, y, "Watermark Opacity", 0, 0.9, ST.WatermarkTransparency or 0.3, 0.02, function(v)
		ST.WatermarkTransparency = v
		for _, w in ipairs({ watermarkMain, watermarkWorld, watermarkBinds }) do
			if w then pcall(function() w.BackgroundTransparency = v end) end
		end
	end, function() return ST.WatermarkTransparency or 0.3 end); y += 52
	
	local animLbl = label({ Text = "UI Animation: " .. tostring(AnimName), TextSize = 13, Size = UDim2.new(1, -40, 0, 20), Position = UDim2.fromOffset(PAD, y), Parent = leftScroll }); y += 25
	local animBtn = new("TextButton", { Text = "Cycle preset", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text, Size = UDim2.fromOffset(120, 28), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = Theme.Row, AutoButtonColor = false, Parent = leftScroll }, { corner(8), stroke() }); y += 48
	local animIdx = 1
    for i, n in ipairs(AnimOrder or {}) do 
        if n == AnimName then animIdx = i end 
    end
	animBtn.MouseButton1Click:Connect(function() 
        animIdx = (animIdx % #AnimOrder) + 1
        AnimName = AnimOrder[animIdx]
        animLbl.Text = "UI Animation: " .. AnimName 
    end)

	label({ Text = "ACCENT / SOLID COLOR", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(240, 18), Position = UDim2.fromOffset(16, y), Parent = leftScroll }); y += 30
	local accentPrev = new("Frame", { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = Theme.Accent, Parent = leftScroll }, { corner(8), stroke() }); y += 5
	local ar, ag, ab = Theme.Accent.R, Theme.Accent.G, Theme.Accent.B
	local function pushAccent() 
        Theme.Accent = Color3.new(ar, ag, ab)
        Theme.OnTrack = Theme.Accent
        accentPrev.BackgroundColor3 = Theme.Accent
        fireTheme() 
    end
	makeColorSlider(leftScroll, y, "R", ar, function(v, fill) ar = v; pushAccent(); if fill then fill.BackgroundColor3 = Theme.Accent end end); y += 25
	makeColorSlider(leftScroll, y, "G", ag, function(v, fill) ag = v; pushAccent(); if fill then fill.BackgroundColor3 = Theme.Accent end end); y += 25
	makeColorSlider(leftScroll, y, "B", ab, function(v, fill) ab = v; pushAccent(); if fill then fill.BackgroundColor3 = Theme.Accent end end); y += 40

	label({ Text = "CHINA HAT COLOR", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(240, 18), Position = UDim2.fromOffset(16, y), Parent = leftScroll }); y += 28
	local hatC = Cosmetics.getHatColor and Cosmetics.getHatColor() or Color3.fromRGB(255, 220, 40)
	local hr, hg, hb = hatC.R, hatC.G, hatC.B
	local hatPrev = new("Frame", { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(PAD, y), BackgroundColor3 = hatC, Parent = leftScroll }, { corner(8), stroke() }); y += 5
	local function pushHat()
		local c = Color3.new(hr, hg, hb)
		hatPrev.BackgroundColor3 = c
		pcall(function() Cosmetics.setHatColor(c) end)
	end
	makeColorSlider(leftScroll, y, "R", hr, function(v, fill) hr = v; pushHat(); if fill then fill.BackgroundColor3 = Color3.new(hr,0,0) end end); y += 25
	makeColorSlider(leftScroll, y, "G", hg, function(v, fill) hg = v; pushHat(); if fill then fill.BackgroundColor3 = Color3.new(0,hg,0) end end); y += 25
	makeColorSlider(leftScroll, y, "B", hb, function(v, fill) hb = v; pushHat(); if fill then fill.BackgroundColor3 = Color3.new(0,0,hb) end end); y += 40

    leftScroll.CanvasSize = UDim2.fromOffset(0, 2400)
	y += 20
	local rejoinBtn = new("TextButton", { Text = "Rejoin", Size = UDim2.new(1, -40, 0, 40), Position = UDim2.fromOffset(20, y), BackgroundColor3 = Theme.Row, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Theme.Text, AutoButtonColor = false, Parent = leftScroll }, { corner(10), stroke() })
	rejoinBtn.MouseButton1Click:Connect(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end)
	y += 52
	local unhookBtn = new("TextButton", { Text = "UnHook / Unload", Size = UDim2.new(1, -40, 0, 40), Position = UDim2.fromOffset(20, y), BackgroundColor3 = Theme.Row, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Color3.fromRGB(255, 95, 110), AutoButtonColor = false, Parent = leftScroll }, { corner(10), stroke(Color3.fromRGB(255, 95, 110), 1.2) })
	y += 56
	-- easter egg at very bottom (below UnHook)
	local eggY = y
	local eggHost = new("Frame", {
		Size = UDim2.new(1, 0, 0, 66),
		Position = UDim2.fromOffset(0, eggY + 48),
		BackgroundTransparency = 1,
		Visible = ST.EggPistolov == true,
		Parent = leftScroll,
	})
	slider(eggHost, 6, "Volume", 0, 1, ST.MenuMusicVolume or 0.35, 0.05, function(v)
		ST.MenuMusicVolume = v
		if updateMenuMusic then pcall(updateMenuMusic) end
	end, function() return ST.MenuMusicVolume or 0.35 end)
	toggle(leftScroll, eggY, "???", function(v)
		ST.EggPistolov = v and true or false
		ST.MenuMusicEnabled = ST.EggPistolov
		eggHost.Visible = ST.EggPistolov
		CLL_MENU_MUSIC_URL = ST.EggPistolov and EggSongURL or ""
		if updateMenuMusic then pcall(updateMenuMusic) end
		local extra = ST.EggPistolov and 80 or 0
		leftScroll.CanvasSize = UDim2.fromOffset(0, math.max(eggY + 48 + extra + 40, 900))
	end, false, function() return ST.EggPistolov == true end, "")
	y = eggY + 48 + (ST.EggPistolov and 80 or 0)
	leftScroll.CanvasSize = UDim2.fromOffset(0, math.max(y + 40, 1600))
	unhookBtn.MouseButton1Click:Connect(function()
		if ST._unloading then return end
		ST._unloading = true
		pcall(function() unhookBtn.Text = "Unloading..." unhookBtn.Active = false end)
		-- play unload sound, THEN tear everything down
		pcall(function()
			-- hard ceiling 4s — unload always continues
			local hardDeadline = os.clock() + 4
			local sid = resolveUnloadSound and F.resolveUnloadSound() or UnloadSoundReady
			sid = (normalizeSoundId and F.normalizeSoundId(sid)) or sid
			if sid and sid ~= "" then
				local parent = game:GetService("SoundService")
				local s = Instance.new("Sound")
				s.Name = "CLL_UnloadSound"
				s.SoundId = sid
				s.Volume = 1
				s.Looped = false
				s.Parent = parent
				-- brief load wait, never past hard deadline
				while s.TimeLength <= 0 and os.clock() < hardDeadline - 0.2 do
					task.wait(0.03)
				end
				if s.TimeLength > 0 or true then
					pcall(function() s:Play() end)
					local done = false
					local conn
					conn = s.Ended:Connect(function()
						done = true
						if conn then conn:Disconnect() end
					end)
					while not done and os.clock() < hardDeadline do
						task.wait(0.03)
					end
				end
				pcall(function() s:Stop(); s:Destroy() end)
			end
			-- wait remaining until 4s only if we started late? no — always exit by hardDeadline
			while os.clock() < hardDeadline and false do task.wait(0.05) end
		end)
		ST.isUnloaded = true
	pcall(function() local mc=_G.CLL_MenuCursor; if mc and mc.Set then mc.Set(false) end end)
		pcall(function() if SetLocalInvis then SetLocalInvis(false) end end)
		pcall(function() if LocalInvisCleanup then LocalInvisCleanup() end end)
		pcall(function()
			rawset(_G, "CLL_LOADED", nil)
			rawset(_G, "CLL_RUNNING", nil)
			rawset(_G, "CLL_FROM_LOADER", nil)
			rawset(_G, "CLL_LOADED_BY_LOADER", nil)
			rawset(_G, "CLL_SPEC_LOADER_RAN", nil)
			rawset(_G, "CLL_BOOT_TOKEN", nil)
			-- destroy any leftover UI so loader isCllAlive() is false
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, n in ipairs({"CLL", "CLL_GUI", "CLL_Menu", "CLLGui"}) do
					local g = pg:FindFirstChild(n)
					if g then g:Destroy() end
				end
				for _, g in ipairs(pg:GetChildren()) do
					if g.Name:lower():find("cll") then pcall(function() g:Destroy() end) end
				end
			end
		end)
		pcall(function() local s = game:GetService("SoundService"):FindFirstChild("CLL_MenuMusic"); if s then s:Stop(); s:Destroy() end end)
		-- kill every feature flag
		for k, v in pairs(ST) do
			if type(v) == "boolean" and k ~= "isUnloaded" then
				ST[k] = false
			end
		end
		ST.isUnloaded = true
		for k, _ in pairs(Keys) do Keys[k] = Enum.KeyCode.Unknown end
		VRWantEnabled = false
		ESP_Config.Enabled = false
		Hitbox_Config.Enabled = false
		pcall(function() table.clear(HitboxSelectedTargets) end)
		pcall(function()
			if ESP_Cache then
				for char, data in pairs(ESP_Cache) do
					pcall(function()
						if type(data) == "table" then
							for _, o in pairs(data) do
								if typeof(o) == "Instance" then o:Destroy() end
							end
						elseif typeof(data) == "Instance" then
							data:Destroy()
						end
					end)
				end
				table.clear(ESP_Cache)
			end
		end)
		-- wipe visual folders / trails
		pcall(function()
			local f = workspace:FindFirstChild("CLL_Trails")
			if f then f:Destroy() end
			f = workspace:FindFirstChild("CLL_RockArc")
			if f then f:Destroy() end
			for _, pl in ipairs(Players:GetPlayers()) do
				local ch = pl.Character
				if ch then
					local hc = ch:FindFirstChild("CLL_HeadCos")
					if hc then hc:Destroy() end
					local kh = ch:FindFirstChild("CLL_KillHL")
					if kh then kh:Destroy() end
				end
			end
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if pg then
				local g = pg:FindFirstChild("CLL_KillTri")
				if g then g:Destroy() end
			end
			for _, t in pairs(HandTrailParts or {}) do pcall(function() t:Destroy() end) end
			HandTrailParts = {}
		end)
		-- FULL session kill so spec-loader can boot again
		pcall(function()
			local function wipe(g)
				if type(g) ~= "table" then return end
				g.CLL_SESSION_ACTIVE = nil
				g.CLL_LOADED_BY_LOADER = nil
				g.CLL_LOADED_FROM_LOADER = nil
				g.CLL_BOOT_TOKEN = nil
				g.CLL_FROM_LOADER = nil
				g.CLL_Auth = nil
				g.CLL_SESSION = nil
				g.CLL_ANTIBYPASS = nil
				g.CLL_VR_SPAWN_GRACE = nil
			end
			wipe(_G)
			if getgenv then wipe(getgenv()) end
			if shared then wipe(shared) end
		end)
		pcall(function() RunService:UnbindFromRenderStep("CLL_VR") end)
		pcall(function() RunService:UnbindFromRenderStep("CLL_FreeSeatCam") end)
		pcall(function() pcall(function() RunService:UnbindFromRenderStep("CLL_FreeSeatCam") end)
			RunService:UnbindFromRenderStep("CLL_AntiShake") end)
		pcall(function() RunService:UnbindFromRenderStep("CLL_SeatCam") end)
		pcall(function() RunService:UnbindFromRenderStep("CLL_SeatMouse") end)
		pcall(vrShutdown)
		pcall(F.stopSky)
		pcall(stopWeather)
		pcall(function() Cosmetics.setHat(false) end)
		pcall(function() Cosmetics.setWings(false) end)
		pcall(StopHealLoop)
		for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
		table.clear(Connections)
		if flyVelocity then pcall(function() flyVelocity:Destroy() end); flyVelocity = nil end
		if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
		if spinAngular then pcall(function() spinAngular:Destroy() end); spinAngular = nil end
		if wingConn then pcall(function() wingConn:Disconnect() end); wingConn = nil end
		-- restore all hitboxes
		for char, _ in pairs(Hitbox_Cache) do
			pcall(function()
				restoreHitbox(char, char:FindFirstChild("Head"), char:FindFirstChild("HumanoidRootPart"))
			end)
		end
		-- destroy ALL CLL visuals / guis / effects
		pcall(function() if fovCircle then fovCircle:Destroy() end end)
		pcall(function() if trueAimGui then trueAimGui:Destroy() end end)
		pcall(function() if realCrossGui then realCrossGui:Destroy() end end)
		pcall(function() if ESPGui then ESPGui:Destroy() end end)
		pcall(function() if tracerFolder then tracerFolder:Destroy() end end)
		pcall(function()
			for _, name in ipairs({"CLL_Trails", "CLL_RockArc", "CLL_FX", "CLL_Tracers", "CLL_Beams"}) do
				local f = workspace:FindFirstChild(name)
				if f then f:Destroy() end
			end
		end)
		pcall(function()
			for _, pl in ipairs(Players:GetPlayers()) do
				local ch = pl.Character
				if ch then
				for _, c in ipairs(ch:GetDescendants()) do
					if c.Name:find("CLL") or (c:IsA("Highlight") and c.Name:find("CLL")) then
						pcall(function() c:Destroy() end)
					end
				end
				end
			end
		end)
		pcall(function() table.clear(Hitbox_Cache) end)
		pcall(function() if menuGridConn then menuGridConn:Disconnect() end end)
pcall(function() if menuGridFolder then menuGridFolder:Destroy() end end)
pcall(function() if watermarkMain then watermarkMain:Destroy() end end)
		pcall(F.CLL_CleanupKillFX)
		pcall(function() if watermarkWorld then watermarkWorld:Destroy() end end)
		pcall(function() if watermarkBinds then watermarkBinds:Destroy() end end)
		pcall(function()
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, g in ipairs(pg:GetChildren()) do
					if g.Name:find("CLL") then g:Destroy() end
				end
			end
		end)
		pcall(function()
			local hui = gethui and gethui()
			if hui then
				for _, g in ipairs(hui:GetChildren()) do
					if g.Name:find("CLL") then g:Destroy() end
				end
			end
		end)
		pcall(function()
			local cg = game:GetService("CoreGui")
			for _, g in ipairs(cg:GetChildren()) do
				if g.Name:find("CLL") then g:Destroy() end
			end
		end)
		pcall(function() RunService:UnbindFromRenderStep("CLL_VR") end)
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam then
				for _, c in ipairs(cam:GetChildren()) do
					if c.Name:find("Wing") or c.Name:find("China") or c.Name:find("CLL") then c:Destroy() end
				end
			end
		end)
		pcall(function()
			RunService:UnbindFromRenderStep("CLL_AntiShake")
		end)
		pcall(function() if F.uninstallNamecallHook then F.uninstallNamecallHook() end end)
		pcall(function() if F.uninstallIndexHook then F.uninstallIndexHook() end end)
		pcall(function() gui:Destroy() end)
	end)

    label({ Text = "FRIENDS & CONFIG", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.fromOffset(200, 18), Position = UDim2.fromOffset(14, 12), Parent = right })
    local rScroll = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -44), Position = UDim2.fromOffset(8, 36), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, Parent = right })
    
    local rY = 0
    label({ Text = "FRIENDS", TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, rY), Parent = rScroll }); rY += 25
	local friendBox = new("TextBox", { PlaceholderText = "Player name...", PlaceholderColor3 = Theme.Dim, Text = "", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Theme.Text, Size = UDim2.new(1, -100, 0, 32), Position = UDim2.fromOffset(0, rY), BackgroundColor3 = Theme.Row, Parent = rScroll }, { corner(8), stroke() })
	local addFriend = new("TextButton", { Text = "Add", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text, Size = UDim2.fromOffset(90, 32), Position = UDim2.new(1, -90, 0, rY), BackgroundColor3 = Theme.Row, AutoButtonColor = false, Parent = rScroll }, { corner(8), stroke() })
    rY += 40
	
	-- fixed-height list that scrolls internally so rows never cover CONFIG below
	local friendList = Instance.new("ScrollingFrame")
	friendList.Name = "CLL_FriendList"
	friendList.Size = UDim2.new(1, 0, 0, 120)
	friendList.Position = UDim2.fromOffset(0, rY)
	friendList.BackgroundTransparency = 1
	friendList.BorderSizePixel = 0
	friendList.ScrollBarThickness = 5
	friendList.ScrollingDirection = Enum.ScrollingDirection.Y
	friendList.CanvasSize = UDim2.new(0, 0, 0, 0)
	friendList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	friendList.ClipsDescendants = true
	friendList.ZIndex = 2
	friendList.Parent = rScroll
	local flLayout = Instance.new("UIListLayout")
	flLayout.Padding = UDim.new(0, 4)
	flLayout.SortOrder = Enum.SortOrder.LayoutOrder
	flLayout.Parent = friendList
	rY += 130
	local function refreshFriends()
		for _, v in ipairs(friendList:GetChildren()) do
			if v:IsA("Frame") then v:Destroy() end
		end
		local n = 0
		for id, stored in pairs(FriendsList) do
			n += 1
			local pl = Players:GetPlayerByUserId(id)
			local name = pl and (pl.DisplayName .. "  @" .. pl.Name)
				or (type(stored) == "string" and stored)
				or ("ID: " .. tostring(id))
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 30)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = n
			row.Parent = friendList
			pcall(function()
				local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = row
			end)
			local lab = Instance.new("TextLabel")
			lab.BackgroundTransparency = 1
			lab.Text = name
			lab.Font = Enum.Font.Gotham
			lab.TextSize = 13
			lab.TextColor3 = Theme.Text
			lab.TextXAlignment = Enum.TextXAlignment.Left
			lab.TextTruncate = Enum.TextTruncate.AtEnd
			lab.Size = UDim2.new(1, -40, 1, 0)
			lab.Position = UDim2.fromOffset(10, 0)
			lab.Parent = row
			local btn = Instance.new("TextButton")
			btn.Text = "X"
			btn.Size = UDim2.fromOffset(22, 22)
			btn.Position = UDim2.new(1, -28, 0.5, -11)
			btn.BackgroundTransparency = 1
			btn.TextColor3 = Color3.fromRGB(255, 80, 80)
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 14
			btn.Parent = row
			btn.MouseButton1Click:Connect(function()
				FriendsList[id] = nil
				refreshFriends()
			end)
		end
		pcall(function()
			rScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(rY + 80, 400))
		end)
	end
	RefreshFriendsUI = refreshFriends
	addFriend.MouseButton1Click:Connect(function()
		local text = friendBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if text == "" then return end
		local plr = Players:FindFirstChild(text)
		if not plr then
			for _, x in ipairs(Players:GetPlayers()) do
				if x.Name:lower() == text:lower() or x.DisplayName:lower() == text:lower() then
					plr = x; break
				end
			end
		end
		if plr and plr ~= LocalPlayer then
			FriendsList[plr.UserId] = plr.DisplayName .. " (@" .. plr.Name .. ")"
			friendBox.Text = ""
			refreshFriends()
			if CLL_Notify then CLL_Notify("Friend added", FriendsList[plr.UserId]) end
			return
		end
		-- offline resolve
		task.spawn(function()
			local ok, uid = pcall(function()
				return Players:GetUserIdFromNameAsync(text)
			end)
			if ok and type(uid) == "number" and uid > 1000 then
				local ok2, name = pcall(function()
					return Players:GetNameFromUserIdAsync(uid)
				end)
				FriendsList[uid] = (ok2 and name and (name .. " (#" .. uid .. ")")) or ("@" .. text)
				friendBox.Text = ""
				refreshFriends()
				if CLL_Notify then CLL_Notify("Friend added", tostring(FriendsList[uid])) end
			else
				if CLL_Notify then CLL_Notify("Friend", "Player not found") end
			end
		end)
	end)
	refreshFriends()

    label({ Text = "CONFIG", TextSize = 12, TextColor3 = Theme.Dim, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, rY), Parent = rScroll }); rY += 25

	-- executor FS helpers
	local function fs_list(prefix)
		local out = {}
		if not listfiles then return out end
		local ok, files = pcall(listfiles, "")
		if not ok or type(files) ~= "table" then
			ok, files = pcall(listfiles, "./")
		end
		if not ok or type(files) ~= "table" then return out end
		for _, f in ipairs(files) do
			local name = tostring(f):gsub("\\", "/"):match("([^/]+)$") or tostring(f)
			if name:sub(1, #prefix) == prefix and name:sub(-5) == ".json" then
				table.insert(out, name)
			end
		end
		table.sort(out)
		return out
	end
	local function fs_write(path, data)
		if not writefile then return false, "no writefile" end
		local ok, err = pcall(writefile, path, data)
		return ok, err
	end
	local function fs_read(path)
		if not (isfile and readfile) then return nil end
		if not isfile(path) then return nil end
		local ok, body = pcall(readfile, path)
		if ok then return body end
		return nil
	end
	local function fs_del(path)
		if delfile and isfile and isfile(path) then
			pcall(delfile, path)
			return true
		end
		return false
	end

	local CFG_PREFIX = "cll_cfg_"
	local AUTOLOAD_FILE = "cll_autoload.txt"
	local function configPath(name)
		name = tostring(name or "default"):gsub("%s+", "_"):gsub("[^%w_%-]", "")
		if name == "" then name = "default" end
		return CFG_PREFIX .. name .. ".json"
	end
	local function colorToArr(c)
		if typeof(c) == "Color3" then return { c.R, c.G, c.B } end
		return c
	end
	local function arrToColor(a)
		if type(a) == "table" and a[1] then
			return Color3.new(tonumber(a[1]) or 1, tonumber(a[2]) or 1, tonumber(a[3]) or 1)
		end
		return nil
	end
	local function keycodeToStr(k)
		if typeof(k) == "EnumItem" then return k.Name end
		return "Unknown"
	end
	local function strToKeycode(s)
		if type(s) ~= "string" or s == "" or s == "Unknown" then return Enum.KeyCode.Unknown end
		local ok, v = pcall(function() return Enum.KeyCode[s] end)
		if ok and v then return v end
		-- mouse buttons are saved as UserInputType names
		local ok2, v2 = pcall(function() return Enum.UserInputType[s] end)
		if ok2 and v2 then return v2 end
		return Enum.KeyCode.Unknown
	end

	local function collectConfig()
		local esp = {}
		for k, v in pairs(ESP_Config) do
			if typeof(v) == "Color3" then esp[k] = colorToArr(v) else esp[k] = v end
		end
		local keys = {}
		for k, v in pairs(Keys) do keys[k] = keycodeToStr(v) end
		local stSkip = {
			isUnloaded = true, isBinding = true, reloadInProgress = true, isBlockActive = true,
			_reloadRunning = true, _sukChamber = true, 
			HealEnabled = true, FlyEnabled = true, NoClipEnabled = true, isMultiSuk = true,
			VREnabled = true, _spasPickupBusy = true, _reloadStartedAt = true,
		}
		local stDump = {}
		for k, v in pairs(ST) do
			if stSkip[k] then
				-- never persist runtime toggles that freeze the client on load
			else
				local ty = typeof(v)
				if ty == "boolean" or ty == "number" or ty == "string" then
					stDump[k] = v
				elseif ty == "Color3" then
					stDump[k] = colorToArr(v)
				end
			end
		end
		local antiFlags = {}
		for k, v in pairs(AntiCC_Flags or {}) do
			antiFlags[tostring(k)] = v and true or false
		end
		local hbTargets = {}
		for plr, on in pairs(HitboxSelectedTargets or {}) do
			if on and plr and plr.UserId then
				hbTargets[#hbTargets + 1] = plr.UserId
			end
		end
		return {
			version = 4,
			cornerRadius = ST.MenuCornerRadius or 18,
			st = stDump,
			antiCCFlags = antiFlags,
			hitboxTargets = hbTargets,
			hitbox = {
				Enabled = Hitbox_Config.Enabled,
				IncludeNPCs = Hitbox_Config.IncludeNPCs,
				Size = Hitbox_Config.Size,
				Material = Hitbox_Config.Material,
				Transparency = Hitbox_Config.Transparency,
			},
			esp = esp,
			keys = keys,
			anim = AnimName,
			accent = colorToArr(Theme.Accent),
			skyColor = colorToArr(SkyColor),
			hatColor = colorToArr(Cosmetics.getHatColor and Cosmetics.getHatColor() or Color3.fromRGB(255, 220, 40)),
			wingColor = colorToArr(Cosmetics.getWingsColor and Cosmetics.getWingsColor() or Color3.fromRGB(180, 80, 255)),
			killSoundId = CustomKillSoundId,
			gunSounds = CustomGunSoundIds,
			gunSoundsOn = ST.CustomGunSoundsEnabled,
			gunOneForAll = ST.GunSoundOneForAll,
			gunGlobalId = ST.GunSoundGlobalId,
			gunVol = ST.GunSoundVolume,
			hitSound = ST.HitSoundEnabled,
			hitPreset = ST.HitSoundPreset,
			hitCustom = CustomHitSoundId,
			hitVol = ST.HitSoundVolume,
			hitS1 = { on = ST.HitSoundSlot1On, id = ST.HitSoundSlot1Id },
			hitS2 = { on = ST.HitSoundSlot2On, id = ST.HitSoundSlot2Id },
			hitS3 = { on = ST.HitSoundSlot3On, id = ST.HitSoundSlot3Id },
			killHL = ST.KillHighlightEnabled,
			killHLDur = ST.KillHighlightDuration,
			killHLFade = ST.KillHighlightFade,
			killHLColor = {ST.KillHighlightColor.R, ST.KillHighlightColor.G, ST.KillHighlightColor.B},
			killFxCfg = {
				glow = ST.KillFxGlow, scale = ST.KillFxScale, range = ST.KillFxLightRange,
				hl = ST.KillFxHighlight, pillar = ST.KillFxPillar, burst = ST.KillFxBurst,
				shock = ST.KillFxShock, shards = ST.KillFxShards, halo = ST.KillFxHalo, flash = ST.KillFxFlash,
				hlFill = ST.KillFxHL_Fill, hlOut = ST.KillFxHL_Outline,
				pH = ST.KillFxPillar_Height, pW = ST.KillFxPillar_Width, pL = ST.KillFxPillar_Light,
				bN = ST.KillFxBurst_Count, bSp = ST.KillFxBurst_Speed, bSm = ST.KillFxBurst_Smoke,
				sR = ST.KillFxShock_Radius, sLife = ST.KillFxShock_Life,
				shN = ST.KillFxShards_Count, shLen = ST.KillFxShards_Length, shW = ST.KillFxShards_Width,
				hSz = ST.KillFxHalo_Size, hG = ST.KillFxHalo_Glow,
				fStr = ST.KillFxFlash_Strength, fLife = ST.KillFxFlash_Life,
			},
			killBeam = ST.KillBeamEnabled ~= false,
			killEffectStyle = ST.KillEffectStyle or "Highlight",
			friends = (function()
				local a = {}
				for id, name in pairs(FriendsList) do
					a[tostring(id)] = (type(name) == "string" and name) or true
				end
				return a
			end)(),
			whitelist = (function()
				local a = {}
				for id, name in pairs(Whitelist) do
					a[tostring(id)] = (type(name) == "string" and name) or true
				end
				return a
			end)(),
			-- legacy flat fields for older loaders
			suk = ST.isMultiSuk,
			language = ST.Language or "ru",
			fireDelay = ST.SUK_FireDelay,
			silent = ST.SilentAimEnabled,
			fov = ST.SilentAimFOV,
			tracers = ST.TracersEnabled,
			tracerColorSelf = colorToArr(ST.ColorSelf),
			tracerColorOthers = colorToArr(ST.ColorOthers),
			tracerColorFriends = colorToArr(ST.ColorFriends),
			invis = {
				desyncOffset = ST.LocalInvisDesyncOffset,
				desyncDown = ST.LocalInvisDesyncDown,
				desyncMode = ST.LocalInvisDesyncMode,
				walk = ST.LocalInvisWalkSpeed,
				sprint = ST.LocalInvisSprintSpeed,
				},
			menuLook = {
				bgOn = ST.MenuBgColorEnabled == true,
				bg = colorToArr(ST.MenuBgColor),
				gradOn = ST.MenuGradientEnabled == true,
				grad = colorToArr(ST.MenuGradientColor2),
				gradRot = ST.MenuGradientRotation,
				panelAccent = ST.MenuPanelAccentEnabled == true,
				panelAccentStr = ST.MenuPanelAccentStrength,
				panelGrad = ST.MenuPanelGradientEnabled == true,
				panelGradRot = ST.MenuPanelGradientRotation,
				panelGradC1 = colorToArr(ST.MenuPanelGradColor1),
				panelGradC2 = colorToArr(ST.MenuPanelGradColor2),
				strokeGradOn = ST.MenuFrameStrokeGradEnabled == true,
				strokeGradStr = ST.MenuFrameStrokeGradStrength,
				strokeGradRot = ST.MenuFrameStrokeGradRotation,
				strokeLiqSpd = ST.MenuFrameStrokeLiquidSpeed,
				strokeGradC1 = colorToArr(ST.MenuFrameStrokeGradColor1),
				strokeGradC2 = colorToArr(ST.MenuFrameStrokeGradColor2),
				gridUnderH = ST.MenuGridUnderHeader ~= false,
				gridUnderS = ST.MenuGridUnderSidebar ~= false,
				grid = ST.MenuGridEnabled == true,
				gridStyle = ST.MenuBgStyle,
				gridSpeed = ST.MenuGridSpeed,
				gridFlow = ST.MenuGridFlow,
				gridTr = ST.MenuGridTransparency,
				gridRot = ST.MenuGridRotation,
				gridCol = colorToArr(ST.MenuGridColor),
				sideA = ST.MenuSidebarTransparency,
				contentA = ST.MenuContentTransparency,
				headerA = ST.MenuHeaderTransparency,
				dmgOn = ST.DamageNumbersEnabled == true,
				dmgScale = ST.DamageNumbersScale,
				dmgDur = ST.DamageNumbersDuration,
				dmgBounce = ST.DamageNumbersBounce,
				dmgCol = colorToArr(ST.DamageNumbersColor),
				dmgHead = colorToArr(ST.DamageNumbersHeadColor),
				uiOpacity = ST.UIOpacity,
				cornerR = ST.MenuCornerRadius or 18,
				accentH = ST.AccentH,
				accentS = ST.AccentS,
				accentV = ST.AccentV,
			},
		}
	end

local CFG_DEFAULT_ST, CFG_DEFAULT_KEYS, CFG_DEFAULT_ESP, CFG_DEFAULT_HB, CFG_DEFAULT_THEME = {}, {}, {}, {}, {}
for k, v in pairs(ST) do CFG_DEFAULT_ST[k] = v end
for k, v in pairs(Keys) do CFG_DEFAULT_KEYS[k] = v end
for k, v in pairs(ESP_Config) do CFG_DEFAULT_ESP[k] = v end
for k, v in pairs(Hitbox_Config) do CFG_DEFAULT_HB[k] = v end
for k, v in pairs(Theme) do CFG_DEFAULT_THEME[k] = v end

local CFG_D_KILL, CFG_D_GUNS, CFG_D_SKY, CFG_D_ANIM, CFG_D_ANTI = CustomKillSoundId, {}, SkyColor, AnimName, {}
for k, v in pairs(CustomGunSoundIds or {}) do CFG_D_GUNS[k] = v end
for k, v in pairs(AntiCC_Flags or {}) do CFG_D_ANTI[k] = v end

-- Smooth config recolour: capture the menu colours before a config is applied,
-- then lerp them into place so switching configs fades instead of snapping.
-- Smooth config recolour (v14.59 logic + path fallback + extra props).
local function pathKey(o)
	local parts = {}
	local cur = o
	while cur do
		parts[#parts + 1] = tostring(cur.Name) .. "|" .. cur.ClassName
		if cur == gui then break end
		cur = cur.Parent
	end
	return table.concat(parts, "/")
end
local function captureGUIColors(root)
	local map, byPath = {}, {}
	if not root then return map, byPath end
	pcall(function()
		local all = root:GetDescendants()
		all[#all + 1] = root
		for _, o in ipairs(all) do
			if not o:GetAttribute("NoTheme") then
				local rec = {}
				for _, prop in ipairs({ "BackgroundColor3", "TextColor3", "ImageColor3",
					"BackgroundTransparency", "TextTransparency", "ImageTransparency", "TextStrokeTransparency" }) do
					local ok, v = pcall(function() return o[prop] end)
					if ok and (typeof(v) == "Color3" or type(v) == "number") then rec[prop] = v end
				end
				if o:IsA("UIStroke") then
					rec.Color = o.Color
					rec.Transparency = o.Transparency
					rec.Thickness = o.Thickness
				elseif o:IsA("UIGradient") then
					rec.ColorSeq = o.Color
				elseif o:IsA("UICorner") then
					rec.Corner = o.CornerRadius
				elseif o:IsA("UIOpacity") then
					rec.Opacity = o.Opacity
				elseif o:IsA("CanvasGroup") then
					rec.GroupTransparency = o.GroupTransparency
				end
				map[o] = rec
				byPath[pathKey(o)] = o
			end
		end
	end)
	return map, byPath
end

local function captureSliderState(root)
	local map = {}
	if not root then return map end
	pcall(function()
		for _, o in ipairs(root:GetDescendants()) do
			if o:GetAttribute("CLL_SliderFill") then
				local ok, sz = pcall(function() return o.Size.X.Scale end)
				if ok and type(sz) == "number" then
					local knob, ka = nil, nil
					if o.Parent then
						for _, ch in ipairs(o.Parent:GetChildren()) do
							if ch:GetAttribute("CLL_SliderKnob") then
								knob = ch
								local ok2, k = pcall(function() return ch.Position.X.Scale end)
								if ok2 and type(k) == "number" then ka = k end
								break
							end
						end
					end
					map[o] = { a = sz, knob = knob, ka = ka }
				end
			end
		end
	end)
	return map
end

local ActiveColorTween = nil
function F.smoothConfigColors(from, accentFrom, sliderFrom)
	if ActiveColorTween then
		pcall(function() ActiveColorTween:Disconnect() end)
		ActiveColorTween = nil
	end
	if not from or not gui then return end
	local to, toPath = captureGUIColors(gui)
	local entries = {}
	local accentTo = Theme.Accent
	for obj, props in pairs(from) do
		local tq = to[obj]
		local target = obj
		if not tq then
			local p = pathKey(obj)
			local alt = toPath[p]
			if alt then target, tq = alt, to[alt] end
		end
		if tq and target.Parent then
			for prop, fc in pairs(props) do
				local tc = tq[prop]
				if prop == "ColorSeq" and typeof(fc) == "ColorSequence" and typeof(tc) == "ColorSequence" then
					entries[#entries + 1] = { seq = true, o = target, p = prop, a = fc, b = tc }
				elseif typeof(fc) == "Color3" and typeof(tc) == "Color3" then
					entries[#entries + 1] = { o = target, p = prop, a = fc, b = tc }
				elseif type(fc) == "number" and type(tc) == "number" then
					entries[#entries + 1] = { num = true, o = target, p = prop, a = fc, b = tc }
				elseif typeof(fc) == "UDim" and typeof(tc) == "UDim" then
					entries[#entries + 1] = { udim = true, o = target, p = prop, a = fc, b = tc }
				end
			end
		end
	end
	if accentFrom and typeof(accentFrom) == "Color3" and typeof(accentTo) == "Color3" then
		entries[#entries + 1] = { accent = true, a = accentFrom, b = accentTo }
	end
	if sliderFrom then
		local sliderTo = captureSliderState(gui)
		for fill, st in pairs(sliderFrom) do
			local nt = sliderTo[fill]
			if nt and type(nt.a) == "number" then
				entries[#entries + 1] = { slider = true, o = fill, a = st.a, b = nt.a, knob = st.knob, ka = st.ka, kb = nt.ka }
			end
		end
	end
	if #entries == 0 then return end
	local function applyAt(e)
		for _, en in ipairs(entries) do
			pcall(function()
				if en.accent then
					Theme.Accent = en.a:Lerp(en.b, e)
					Theme.OnTrack = Theme.Accent
				elseif en.slider then
					en.o.Size = UDim2.fromScale(en.a + (en.b - en.a) * e, 1)
					if en.knob and en.ka and en.kb then en.knob.Position = UDim2.fromScale(en.ka + (en.kb - en.ka) * e, 0.5) end
				elseif en.seq then
					local ka, kb = en.a:GetKeypoints(), en.b:GetKeypoints()
					if #ka == #kb then
						local pts = {}
						for i = 1, #kb do pts[i] = ColorSequenceKeypoint.new(kb[i].Time, ka[i].Value:Lerp(kb[i].Value, e)) end
						en.o[en.p] = ColorSequence.new(pts)
					else
						en.o[en.p] = en.b
					end
				elseif en.udim then
					en.o[en.p] = UDim.new(en.a.Scale + (en.b.Scale - en.a.Scale) * e, en.a.Offset + (en.b.Offset - en.a.Offset) * e)
				elseif en.num then
					en.o[en.p] = en.a + (en.b - en.a) * e
				else
					en.o[en.p] = en.a:Lerp(en.b, e)
				end
			end)
		end
	end
	applyAt(0)
	local t0 = os.clock()
	local dur = 0.55
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local x = math.clamp((os.clock() - t0) / dur, 0, 1)
		applyAt(x * x * (3 - 2 * x))
		if x >= 1 then
			conn:Disconnect()
			if ActiveColorTween == conn then ActiveColorTween = nil end
			pcall(fireTheme)
		end
	end)
	ActiveColorTween = conn
end

function applyConfig(data)
	local smoothFrom = captureGUIColors(gui)
	local smoothAccentFrom = Theme.Accent and Color3.new(Theme.Accent.R, Theme.Accent.G, Theme.Accent.B) or nil
	local smoothSliderFrom = captureSliderState(gui)
		-- FULL RESET: a newly loaded config must not inherit anything from the previous one
		for k in pairs(ST) do
			local d = CFG_DEFAULT_ST[k]
			if d ~= nil then
				if typeof(d) == "Color3" then ST[k] = Color3.new(d.R, d.G, d.B) else ST[k] = d end
			end
		end
		for k in pairs(Keys) do Keys[k] = CFG_DEFAULT_KEYS[k] or Enum.KeyCode.Unknown end
		for k in pairs(ESP_Config) do ESP_Config[k] = CFG_DEFAULT_ESP[k] end
		for k in pairs(Hitbox_Config) do Hitbox_Config[k] = CFG_DEFAULT_HB[k] end
		for k in pairs(Theme) do Theme[k] = CFG_DEFAULT_THEME[k] end
		table.clear(FriendsList); table.clear(Whitelist)
		CustomKillSoundId = CFG_D_KILL
		table.clear(CustomGunSoundIds)
		for k, v in pairs(CFG_D_GUNS) do CustomGunSoundIds[k] = v end
		SkyColor = CFG_D_SKY
		AnimName = CFG_D_ANIM
		table.clear(AntiCC_Flags)
		for k, v in pairs(CFG_D_ANTI) do AntiCC_Flags[k] = v end
		if type(data) ~= "table" then return end
		-- full ST table (v3) — only known ST keys; never invent fields; never start freezers
		if type(data.st) == "table" then
			local skipKeys = {
				isUnloaded = true, isBinding = true, reloadInProgress = true, isBlockActive = true,
				_reloadRunning = true, _sukChamber = true, VREnabled = true,
				HealEnabled = true,
				FlyEnabled = true, NoClipEnabled = true, isMultiSuk = true,
				_spasPickupBusy = true, _reloadStartedAt = true,
				-- LocalInvisEnabled allowed in config
			}
			for k, v in pairs(data.st) do
				if skipKeys[k] then
					-- skip
				elseif ST[k] == nil then
					-- unknown key from old configs — ignore (prevents ST pollution)
				elseif typeof(ST[k]) == "Color3" then
					local c = (type(v) == "table") and arrToColor(v) or nil
					if c then ST[k] = c end
				elseif type(ST[k]) == "boolean" and type(v) == "boolean" then
					ST[k] = v
				elseif type(ST[k]) == "number" and type(v) == "number" then
					ST[k] = v
				elseif type(ST[k]) == "string" and type(v) == "string" then
					ST[k] = v
				end
			end
		end

		if type(data.invis) == "table" then
			local inv = data.invis
			-- old configs called the teleport method "desync"
			if inv.method == "desync" then inv.method = "teleport" end
			-- legacy configs stored the void park (offset 0 / down 4000). Ignore
			-- those values so desync stays at the Extension-style small offset.
			if type(inv.desyncOffset) == "number" and math.abs(inv.desyncOffset) <= 500 then ST.LocalInvisDesyncOffset = inv.desyncOffset end
			if type(inv.desyncDown) == "number" and inv.desyncDown <= 500 and inv.desyncDown >= 0 then ST.LocalInvisDesyncDown = inv.desyncDown end
			if inv.desyncMode == "axis" or inv.desyncMode == "look" then ST.LocalInvisDesyncMode = inv.desyncMode end
			if type(inv.walk) == "number" then ST.LocalInvisWalkSpeed = inv.walk end
			if type(inv.sprint) == "number" then ST.LocalInvisSprintSpeed = inv.sprint end
		end
		if type(data.antiCCFlags) == "table" then
			for k, v in pairs(data.antiCCFlags) do
				if AntiCC_Flags[k] ~= nil then
					AntiCC_Flags[k] = v and true or false
				elseif type(k) == "string" then
					AntiCC_Flags[k] = v and true or false
				end
			end
		end
		if type(data.hitboxTargets) == "table" then
			table.clear(HitboxSelectedTargets)
			for _, id in ipairs(data.hitboxTargets) do
				local uid = tonumber(id)
				if uid then
					local plr = Players:GetPlayerByUserId(uid)
					if plr then HitboxSelectedTargets[plr] = true end
				end
			end
		end
		-- legacy flat keys
		if data.fireDelay then ST.SUK_FireDelay = data.fireDelay end
		if data.sukMax then ST.SUK_MaxPerTick = data.sukMax end
		if data.healH then ST.HealFlyHeight = data.healH end
		if data.ignoreFriends ~= nil then ST.SUK_IgnoreFriends = data.ignoreFriends end
		if data.npcs ~= nil then ST.SUK_TargetNPCs = data.npcs end
		if data.silent ~= nil then ST.SilentAimEnabled = data.silent end; pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
		if data.fov then ST.SilentAimFOV = data.fov end
		-- never auto-start SUK from config (freezes / FPS); user toggles manually
		-- if data.suk ~= nil then ST.isMultiSuk = data.suk end
		if data.language == "en" or data.language == "ru" then ST.Language = data.language end
		-- heal never auto-starts from config
		if data.heal ~= nil then
			ST.HealEnabled = false
			pcall(StopHealLoop)
		end
		if type(data.hitbox) == "table" then
			for k, v in pairs(data.hitbox) do Hitbox_Config[k] = v end
		end
		if type(data.esp) == "table" then
			for k, v in pairs(data.esp) do
				local c = arrToColor(v)
				if c then ESP_Config[k] = c else ESP_Config[k] = v end
			end
		end
		if data.chams ~= nil then ST.HighlightChamsEnabled = data.chams end
		if ST.HighlightChamsEnabled then ST._ChamsFade = 0 end
		if data.tracers ~= nil then ST.TracersEnabled = data.tracers end
		if data.tracerDur then ST.TracerDuration = data.tracerDur end
		if data.tracerSelf ~= nil then ST.TracerSelfEnabled = data.tracerSelf end
		if data.tracerOthers ~= nil then ST.TracerOthersEnabled = data.tracerOthers; ST.TracersOthers = data.tracerOthers end
		if data.tracerFriends ~= nil then ST.TracerFriendsEnabled = data.tracerFriends end
		if data.tracerColorSelf then local c = arrToColor(data.tracerColorSelf); if c then ST.ColorSelf = c end end
		if data.tracerColorOthers then local c = arrToColor(data.tracerColorOthers); if c then ST.ColorOthers = c end end
		if data.tracerColorFriends then local c = arrToColor(data.tracerColorFriends); if c then ST.ColorFriends = c end end
		if data.walk ~= nil then ST.WalkSpeedEnabled = data.walk end
		if data.walkV then ST.WalkSpeedValue = data.walkV end
		if data.jump ~= nil then ST.JumpPowerEnabled = data.jump end
		if data.jumpV then ST.JumpPowerValue = data.jumpV end
		if data.fly ~= nil then ST.FlyEnabled = data.fly end
		if data.flyS then ST.FlySpeed = data.flyS end
		if data.spin ~= nil then ST.SpinEnabled = data.spin end
		if data.spinS then ST.SpinSpeed = data.spinS end
		if data.noclip ~= nil then ST.NoClipEnabled = data.noclip end
		if data.infJump ~= nil then ST.InfiniteJumpEnabled = data.infJump end
		if data.noRecoil ~= nil then ST.NoRecoilEnabled = data.noRecoil end
		if data.antiCC ~= nil then ST.AntiCCEnabled = data.antiCC; ST.AntiSlowEnabled = data.antiCC end
		if data.chinaHat ~= nil then ST.ChinaHatEnabled = data.chinaHat; pcall(function() Cosmetics.setHat(data.chinaHat) end) end
		if data.wings ~= nil then ST.WingsEnabled = data.wings; pcall(function() Cosmetics.setWings(data.wings) end) end
		if data.hatColor then local c = arrToColor(data.hatColor); if c then pcall(function() Cosmetics.setHatColor(c) end) end end
		if data.wingColor then local c = arrToColor(data.wingColor); if c then pcall(function() Cosmetics.setWingsColor(c) end) end end
		if data.antiLag ~= nil then ST.AntiLagEnabled = data.antiLag end
		if data.removeFog ~= nil then ST.RemoveFogEnabled = data.removeFog end
		if data.fullbright ~= nil then ST.FullbrightEnabled = data.fullbright end
		if data.timeOn ~= nil then ST.TimeOverrideEnabled = data.timeOn end
		if data.timeV then ST.TimeOverrideValue = data.timeV end
		if data.camFov ~= nil then ST.CameraFOVLocked = data.camFov; ST.AntiCamShakeEnabled = data.camFov end
		if data.camFovV then ST.CameraFOVValue = data.camFovV end
		if data.maxZoom ~= nil then ST.MaxZoomEnabled = data.maxZoom end
		if data.maxZoomV then ST.MaxZoomValue = data.maxZoomV end
		if data.skyOn ~= nil then ST.SkyColorEnabled = data.skyOn end
		if data.skyColor then local c = arrToColor(data.skyColor); if c then SkyColor = c end end
		if data.vrShake ~= nil then ST.VRShakeEnabled = data.vrShake end
		if data.vrShakeI then ST.VRShakeIntensity = data.vrShakeI end
		if data.vrHand then ST.VRHandExtend = data.vrHand end
		if data.trueAim ~= nil then ST.TrueCrosshairEnabled = data.trueAim end
		if data.antiFlash ~= nil then ST.AntiFlashEnabled = data.antiFlash end
		if data.noBlur ~= nil then ST.NoBlurEnabled = data.noBlur end
		if data.antiShake ~= nil then ST.AntiCamShakeEnabled = data.antiShake end
		if data.killSoundOn ~= nil then ST.CustomKillSoundEnabled = data.killSoundOn end
		if data.killSoundId then CustomKillSoundId = data.killSoundId end
		if data.gunSoundsOn ~= nil then ST.CustomGunSoundsEnabled = data.gunSoundsOn end
		if type(data.gunSounds) == "table" then
			for k, v in pairs(data.gunSounds) do CustomGunSoundIds[k] = v end
		end
		if data.gunSoundsOn ~= nil then ST.CustomGunSoundsEnabled = data.gunSoundsOn and true or false end
		if data.gunOneForAll ~= nil then ST.GunSoundOneForAll = data.gunOneForAll and true or false end
		if type(data.gunGlobalId) == "string" then ST.GunSoundGlobalId = data.gunGlobalId end
		if type(data.gunVol) == "number" then ST.GunSoundVolume = data.gunVol end
		if data.hitSound ~= nil then ST.HitSoundEnabled = data.hitSound and true or false end
		if type(data.hitVol) == "number" then ST.HitSoundVolume = data.hitVol end
		local function loadHitSlot(key, onKey, idKey)
			local s = data[key]
			if type(s) == "table" then
				if s.on ~= nil then ST[onKey] = s.on and true or false end
				if s.id ~= nil then ST[idKey] = tostring(s.id) end
			end
		end
		loadHitSlot("hitS1", "HitSoundSlot1On", "HitSoundSlot1Id")
		loadHitSlot("hitS2", "HitSoundSlot2On", "HitSoundSlot2Id")
		loadHitSlot("hitS3", "HitSoundSlot3On", "HitSoundSlot3Id")
		if type(data.keys) == "table" then
			for k, v in pairs(data.keys) do
				if Keys[k] ~= nil then Keys[k] = strToKeycode(v) end
			end
		end
		if data.anim and AnimPresets[data.anim] then AnimName = data.anim end
		if data.accent then
			local c = arrToColor(data.accent)
			if c then Theme.Accent = c; pcall(fireTheme) end
		end
		-- never auto-enable VR / VR Hybrid from config
		pcall(function() setVRHybridEnabled(false, false) end)
		ST.VREnabled = false
		VRWantEnabled = false
		-- re-apply visual side effects for newly saved features
		pcall(function()
			if ST.HandTrailsEnabled and LocalPlayer.Character then
				attachHandTrails(LocalPlayer.Character)
			else
				for _, t in pairs(HandTrailParts or {}) do pcall(function() t:Destroy() end) end
				HandTrailParts = {}
			end
		end)
		if type(data.cornerRadius) == "number" then pcall(F.applyMenuCornerRadius, data.cornerRadius) end
		if type(data.menuLook) == "table" then
			local m = data.menuLook
			local function col(key, stkey)
				local c = arrToColor(m[key])
				if c then ST[stkey] = c end
			end
			if m.bgOn ~= nil then ST.MenuBgColorEnabled = m.bgOn and true or false end
			col("bg", "MenuBgColor")
			if m.gradOn ~= nil then ST.MenuGradientEnabled = m.gradOn and true or false end
			col("grad", "MenuGradientColor2")
			if type(m.gradRot) == "number" then ST.MenuGradientRotation = m.gradRot end
			if m.panelAccent ~= nil then ST.MenuPanelAccentEnabled = m.panelAccent and true or false end
			if type(m.panelAccentStr) == "number" then ST.MenuPanelAccentStrength = m.panelAccentStr end
			if m.panelGrad ~= nil then ST.MenuPanelGradientEnabled = m.panelGrad and true or false end
			if type(m.panelGradRot) == "number" then ST.MenuPanelGradientRotation = m.panelGradRot end
			col("panelGradC1", "MenuPanelGradColor1")
			col("panelGradC2", "MenuPanelGradColor2")
			if m.strokeGradOn ~= nil then ST.MenuFrameStrokeGradEnabled = m.strokeGradOn and true or false end
			if type(m.strokeGradStr) == "number" then ST.MenuFrameStrokeGradStrength = m.strokeGradStr end
			if type(m.strokeGradRot) == "number" then ST.MenuFrameStrokeGradRotation = m.strokeGradRot end
			if type(m.strokeLiqSpd) == "number" then ST.MenuFrameStrokeLiquidSpeed = m.strokeLiqSpd end
			col("strokeGradC1", "MenuFrameStrokeGradColor1")
			col("strokeGradC2", "MenuFrameStrokeGradColor2")
			if m.gridUnderH ~= nil then ST.MenuGridUnderHeader = m.gridUnderH and true or false end
			if m.gridUnderS ~= nil then ST.MenuGridUnderSidebar = m.gridUnderS and true or false end
			if m.grid ~= nil then ST.MenuGridEnabled = m.grid and true or false end
			if type(m.gridStyle) == "string" then ST.MenuBgStyle = m.gridStyle end
			if type(m.gridSpeed) == "number" then ST.MenuGridSpeed = m.gridSpeed end
			if type(m.gridFlow) == "boolean" then ST.MenuGridFlow = m.gridFlow end
			if type(m.gridTr) == "number" then ST.MenuGridTransparency = m.gridTr end
			if type(m.gridRot) == "number" then ST.MenuGridRotation = m.gridRot end
			col("gridCol", "MenuGridColor")
			if type(m.sideA) == "number" then ST.MenuSidebarTransparency = m.sideA end
			if type(m.contentA) == "number" then ST.MenuContentTransparency = m.contentA end
			if type(m.headerA) == "number" then ST.MenuHeaderTransparency = m.headerA end
			if m.dmgOn ~= nil then ST.DamageNumbersEnabled = m.dmgOn and true or false end
			if type(m.dmgScale) == "number" then ST.DamageNumbersScale = m.dmgScale end
			if type(m.dmgDur) == "number" then ST.DamageNumbersDuration = m.dmgDur end
			if type(m.dmgBounce) == "number" then ST.DamageNumbersBounce = m.dmgBounce end
			col("dmgCol", "DamageNumbersColor")
			col("dmgHead", "DamageNumbersHeadColor")
			if type(m.uiOpacity) == "number" then ST.UIOpacity = m.uiOpacity end
			if type(m.cornerR) == "number" then pcall(F.applyMenuCornerRadius, m.cornerR) end
			if type(m.accentH) == "number" then ST.AccentH = m.accentH end
			if type(m.accentS) == "number" then ST.AccentS = m.accentS end
			if type(m.accentV) == "number" then ST.AccentV = m.accentV end
		end
		F._SkipGridRebuild = true
		pcall(function() if refreshMenuBackground then refreshMenuBackground() end end)
		pcall(function() if applyMenuPanelTransparency then applyMenuPanelTransparency() end end)
		F._SkipGridRebuild = nil
		pcall(function()
			for _, fn in ipairs(UI_SyncHooks or {}) do pcall(fn) end
		end)
		pcall(function()
			for _, fn in ipairs(UI_SliderHooks or {}) do pcall(fn) end
		end)
		if data.killHL ~= nil then ST.KillHighlightEnabled = data.killHL end
		if data.killHLDur then ST.KillHighlightDuration = data.killHLDur end
		if data.killHLFade then ST.KillHighlightFade = data.killHLFade end
		if data.killHLColor then local c = arrToColor(data.killHLColor); if c then ST.KillHighlightColor = c end end
		if type(data.killFxCfg) == "table" then
			local k = data.killFxCfg
			local function set(key, stkey)
				if k[key] ~= nil then ST[stkey] = k[key] end
			end
			set("glow", "KillFxGlow"); set("scale", "KillFxScale"); set("range", "KillFxLightRange")
			set("hl", "KillFxHighlight"); set("pillar", "KillFxPillar"); set("burst", "KillFxBurst")
			set("shock", "KillFxShock"); set("shards", "KillFxShards"); set("halo", "KillFxHalo"); set("flash", "KillFxFlash")
			set("hlFill", "KillFxHL_Fill"); set("hlOut", "KillFxHL_Outline")
			set("pH", "KillFxPillar_Height"); set("pW", "KillFxPillar_Width"); set("pL", "KillFxPillar_Light")
			set("bN", "KillFxBurst_Count"); set("bSp", "KillFxBurst_Speed"); set("bSm", "KillFxBurst_Smoke")
			set("sR", "KillFxShock_Radius"); set("sLife", "KillFxShock_Life")
			set("shN", "KillFxShards_Count"); set("shLen", "KillFxShards_Length"); set("shW", "KillFxShards_Width")
			set("hSz", "KillFxHalo_Size"); set("hG", "KillFxHalo_Glow")
			set("fStr", "KillFxFlash_Strength"); set("fLife", "KillFxFlash_Life")
			if ST.KillFxPillar ~= nil then ST.KillBeamEnabled = ST.KillFxPillar end
		end
		if data.killBeam ~= nil then ST.KillBeamEnabled = data.killBeam and true or false end
		if data.killEffectStyle then ST.KillEffectStyle = tostring(data.killEffectStyle) end
		if type(data.friends) == "table" then
			table.clear(FriendsList)
			for k, v in pairs(data.friends) do
				local id, name = nil, nil
				-- array form {12345,67890} → keys 1,2 values are ids
				if type(k) == "number" and type(v) == "number" then
					id, name = v, true
				elseif type(k) == "number" and type(v) == "string" then
					id, name = k, v
				elseif type(k) == "string" then
					id = tonumber(k)
					name = (type(v) == "string" and v) or true
				elseif type(v) == "table" then
					id = tonumber(v.id or v.UserId or v[1])
					name = v.name or v.Name or v[2] or true
				elseif type(v) == "number" then
					id = v
					name = true
				end
				if id and id > 0 then -- ignore bogus 1,2 from bad array loads
					FriendsList[id] = name or true
				end
			end
			if type(data.whitelist) == "table" then
				table.clear(Whitelist)
				for k, v in pairs(data.whitelist) do
					local id, name = nil, true
					if type(k) == "number" then id, name = k, (type(v) == "string" and v) or true
					else id = tonumber(v) or tonumber(k) end
					if id then Whitelist[id] = name or true end
				end
			end
			if RefreshFriendsUI then pcall(RefreshFriendsUI) end
		end
		-- never auto-start freezers (user toggles after load)
		ST.isBinding = false
		bindTarget = nil
		ST.SkyEnabled = false
		ST.HealEnabled = false
		ST.FlyEnabled = false
		ST.NoClipEnabled = false
		ST.isMultiSuk = false
		pcall(function() setVRHybridEnabled(false, false) end)
		ST.VREnabled = false
		-- clamp movement values so a bad config cannot softlock walk
		if type(ST.WalkSpeedValue) == "number" then
			ST.WalkSpeedValue = math.clamp(ST.WalkSpeedValue, 8, 200)
		end
		if type(ST.JumpPowerValue) == "number" then
			ST.JumpPowerValue = math.clamp(ST.JumpPowerValue, 20, 500)
		end
		pcall(function()
			if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
			if flyGyro then flyGyro:Destroy(); flyGyro = nil end
			if spinAngular then spinAngular:Destroy(); spinAngular = nil end
		end)
		pcall(function()
			if F.stopSky then F.stopSky() end
			if StopHealLoop then StopHealLoop() end
			if setVREnabled then setVREnabled(false, false) end
		end)
		pcall(function()
			if Cosmetics then
				Cosmetics.setHat(ST.ChinaHatEnabled == true)
				Cosmetics.setWings(ST.WingsEnabled == true)
			end
		end)
		pcall(updateFOVCircle)
		-- character unstick (VR anchors only — do not touch every part)
		pcall(function()
			local ch = LocalPlayer.Character
			if not ch then return end
			local hum = ch:FindFirstChildOfClass("Humanoid")
			local root = ch:FindFirstChild("HumanoidRootPart")
			if hum then
				hum.PlatformStand = false
				hum.Sit = false
				hum.AutoRotate = true
				if ST.WalkSpeedEnabled then
					hum.WalkSpeed = ST.WalkSpeedValue or 16
				else
					hum.WalkSpeed = 16
				end
				if not ST.JumpPowerEnabled then
					hum.UseJumpPower = true
					hum.JumpPower = 50
				end
				pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
			end
			if root then
				root.Anchored = false
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
			for _, bp in ipairs(ch:GetDescendants()) do
				if bp:IsA("BasePart") and bp:GetAttribute("CLL_VR_Anchored") then
					bp.Anchored = false
					bp:SetAttribute("CLL_VR_Anchored", nil)
				end
			end
		end)
		-- menu must stay closable (isBinding was the stuck-open cause, not grid)
		pcall(function()
			if window then
				window.Visible = true
			end
			if animFactor then animFactor.Value = 1 end
			if true then -- menu open state via _G
				-- ensure state matches visible menu
				_G.CLL_MenuIsOpen = true
			end
		end)
		-- ONE deferred UI pass (was called 2–3× per load → hitch / dead input)
		task.defer(function()
			pcall(function()
				for _, fn in ipairs(UI_SyncHooks or {}) do pcall(fn) end
			end)
			pcall(function()
				if UI_SliderHooks then
					for _, fn in ipairs(UI_SliderHooks) do pcall(fn) end
				end
			end)
			pcall(function()
				if refreshAllBindLabels then refreshAllBindLabels() end
			end)
			pcall(function()
				if watermarkMain then watermarkMain.Visible = ST.WatermarkMainVisible == true end
				if watermarkBinds then watermarkBinds.Visible = ST.WatermarkBindsVisible == true end
				if watermarkWorld then watermarkWorld.Visible = ST.WatermarkWorldVisible == true end			end)
			-- grid: restore from config if user had it on — do NOT force off
			pcall(function()
				if rebuildMenuGrid then rebuildMenuGrid() end
			end)
			pcall(function() F.smoothConfigColors(smoothFrom, smoothAccentFrom, smoothSliderFrom) end)
		end)
	end

function saveConfigNamed(name, overwrite)
		local path = configPath(name)
		if not overwrite and isfile and isfile(path) then
			if CLL_Notify and ST.NotifyConfig ~= false then
				CLL_Notify("Config", "Already exists: " .. tostring(name), 2.4, "warn")
			end
			return false, "exists"
		end
		local ok, err = fs_write(path, HttpService:JSONEncode(collectConfig()))
		if CLL_Notify and ST.NotifyConfig ~= false then
			if ok then CLL_Notify("Config saved", tostring(name), 2.5, "success")
			else CLL_Notify("Save failed", tostring(err or name), 2.8, "error") end
		end
		return ok, err
	end

	local function loadConfigNamed(name)
		local body = fs_read(configPath(name))
		if not body then
			if CLL_Notify and ST.NotifyConfig ~= false then
				CLL_Notify("Load failed", "Missing: " .. tostring(name), 2.6, "error")
			end
			return false, "missing"
		end
		local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok or type(data) ~= "table" then
			if CLL_Notify and ST.NotifyConfig ~= false then
				CLL_Notify("Load failed", "Bad JSON: " .. tostring(name), 2.6, "error")
			end
			return false, "bad_json"
		end
		applyConfig(data)
		if CLL_Notify and ST.NotifyConfig ~= false then
			CLL_Notify("Config loaded", tostring(name), 2.5, "success")
		end
		return true
	end

	local function deleteConfigNamed(name)
		local ok = fs_del(configPath(name))
		if CLL_Notify and ST.NotifyConfig ~= false then
			if ok then CLL_Notify("Config deleted", tostring(name), 2.4, "warn")
			else CLL_Notify("Delete failed", tostring(name), 2.5, "error") end
		end
		return ok
	end

	local function setAutoload(name)
		if name == nil or name == "" then
			fs_del(AUTOLOAD_FILE)
			if CLL_Notify and ST.NotifyConfig ~= false then
				CLL_Notify("Autoload", "Cleared", 2.2, "info")
			end
			return
		end
		fs_write(AUTOLOAD_FILE, tostring(name))
		if CLL_Notify and ST.NotifyConfig ~= false then
			CLL_Notify("Autoload set", tostring(name), 2.4, "success")
		end
	end

	local function getAutoload()
		local body = fs_read(AUTOLOAD_FILE)
		if body and body ~= "" then return body:gsub("%s+", "") end
		return nil
	end

	-- UI
	local cfgBox = new("TextBox", {
		Text = getAutoload() or "default",
		PlaceholderText = "config name",
		PlaceholderColor3 = Theme.Dim,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = Theme.Text,
		Size = UDim2.new(1, -100, 0, 32),
		Position = UDim2.fromOffset(0, rY),
		BackgroundColor3 = Theme.Row,
		ClearTextOnFocus = false,
		Parent = rScroll,
	}, { corner(8), stroke() })

	local cfgStatus = label({
		Text = "autoload: " .. tostring(getAutoload() or "none"),
		TextSize = 12,
		TextColor3 = Theme.Dim,
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.fromOffset(0, rY + 200),
		Parent = rScroll,
	})

	local function mkBtn(text, xOff, y, w, cb)
		local b = new("TextButton", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextColor3 = Theme.Text,
			Size = UDim2.fromOffset(w or 90, 28),
			Position = UDim2.new(1, -xOff, 0, y),
			BackgroundColor3 = Theme.Row,
			Parent = rScroll,
		}, { corner(8), stroke() })
		b.MouseButton1Click:Connect(cb)
		return b
	end

	mkBtn("Save", 90, rY, 90, function()
		local name = cfgBox.Text
		local ok, err = saveConfigNamed(name, true)
		cfgStatus.Text = ok and ("saved: " .. configPath(name)) or ("save fail: " .. tostring(err))
		refreshCfgList()
	end)
	rY += 36

	mkBtn("Load", 90, rY, 90, function()
		local ok, err = loadConfigNamed(cfgBox.Text)
		cfgStatus.Text = ok and ("loaded: " .. cfgBox.Text) or ("load fail: " .. tostring(err))
	end)
	local loadBtnLeft = new("TextButton", {
		Text = "Overwrite save",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Theme.Text,
		Size = UDim2.new(1, -100, 0, 28),
		Position = UDim2.fromOffset(0, rY),
		BackgroundColor3 = Theme.Row,
		Parent = rScroll,
	}, { corner(8), stroke() })
	loadBtnLeft.MouseButton1Click:Connect(function()
		local ok, err = saveConfigNamed(cfgBox.Text, true)
		cfgStatus.Text = ok and ("overwritten: " .. cfgBox.Text) or ("fail: " .. tostring(err))
		refreshCfgList()
	end)
	rY += 36

	mkBtn("Delete", 90, rY, 90, function()
		local name = cfgBox.Text
		if deleteConfigNamed(name) then
			cfgStatus.Text = "deleted: " .. name
			if getAutoload() == name then setAutoload(nil) end
			refreshCfgList()
		else
			cfgStatus.Text = "delete fail / missing"
		end
	end)
	local autoBtn = new("TextButton", {
		Text = "Set Autoload",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Theme.Text,
		Size = UDim2.new(1, -100, 0, 28),
		Position = UDim2.fromOffset(0, rY),
		BackgroundColor3 = Theme.Row,
		Parent = rScroll,
	}, { corner(8), stroke() })
	autoBtn.MouseButton1Click:Connect(function()
		setAutoload(cfgBox.Text)
		cfgStatus.Text = "autoload = " .. tostring(cfgBox.Text)
		refreshCfgList()
	end)
	rY += 36

	local clearAuto = new("TextButton", {
		Text = "Clear Autoload",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Theme.Text,
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.fromOffset(0, rY),
		BackgroundColor3 = Theme.Row,
		Parent = rScroll,
	}, { corner(8), stroke() })
	clearAuto.MouseButton1Click:Connect(function()
		setAutoload(nil)
		cfgStatus.Text = "autoload cleared"
		refreshCfgList()
	end)
	rY += 36

	rY += 24

	local cfgList = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 140),
		Position = UDim2.fromOffset(0, rY),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Parent = rScroll,
	}, { corner(8), stroke(), new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
	rY += 150

	function refreshCfgList()
	task.defer(function() if applyMenuFrameStrokeGradients then pcall(applyMenuFrameStrokeGradients) end end)
		for _, ch in ipairs(cfgList:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextButton") then ch:Destroy() end
		end
		local files = fs_list(CFG_PREFIX)
		local auto = getAutoload()
		if #files == 0 then
			label({
				Text = "no configs on disk",
				TextSize = 12,
				TextColor3 = Theme.Dim,
				Size = UDim2.new(1, -8, 0, 22),
				Parent = cfgList,
			})
		end
		for i, fname in ipairs(files) do
			local short = fname:gsub("^" .. CFG_PREFIX, ""):gsub("%.json$", "")
			local row = new("Frame", {
				Size = UDim2.new(1, -6, 0, 28),
				BackgroundColor3 = Theme.Row,
				LayoutOrder = i,
				Parent = cfgList,
			}, { corner(6) })
			local tag = (auto == short) and " [AUTO]" or ""
			label({
				Text = short .. tag,
				TextSize = 12,
				Size = UDim2.new(1, -120, 1, 0),
				Position = UDim2.fromOffset(8, 0),
				Parent = row,
			})
			local lb = new("TextButton", {
				Text = "Load",
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextColor3 = Theme.Text,
				Size = UDim2.fromOffset(44, 22),
				Position = UDim2.new(1, -100, 0.5, -11),
				BackgroundColor3 = Theme.Off,
				Parent = row,
			}, { corner(5) })
			lb:SetAttribute("NoTheme", true)
			lb.BackgroundColor3 = Color3.fromRGB(40, 44, 48)
			lb.TextColor3 = Color3.fromRGB(220, 220, 220)
			lb.MouseButton1Click:Connect(function()
				cfgBox.Text = short
				local ok, err = loadConfigNamed(short)
				cfgStatus.Text = ok and ("loaded: " .. short) or ("fail: " .. tostring(err))
			end)
			local db = new("TextButton", {
				Text = "Del",
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextColor3 = Theme.Text,
				Size = UDim2.fromOffset(36, 22),
				Position = UDim2.new(1, -50, 0.5, -11),
				BackgroundColor3 = Theme.Off,
				Parent = row,
			}, { corner(5) })
			db:SetAttribute("NoTheme", true)
			db.BackgroundColor3 = Color3.fromRGB(40, 44, 48)
			db.TextColor3 = Color3.fromRGB(220, 220, 220)
			db.MouseButton1Click:Connect(function()
				deleteConfigNamed(short)
				if auto == short then setAutoload(nil) end
				refreshCfgList()
				cfgStatus.Text = "deleted: " .. short
			end)
		end
		task.defer(function()
			local layout = cfgList:FindFirstChildOfClass("UIListLayout")
			if layout then
				cfgList.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
			end
		end)
		cfgStatus.Text = "autoload: " .. tostring(getAutoload() or "none") .. " | " .. #files .. " file(s)"
		task.defer(function()
			pcall(applyMenuFrameStrokeGradients)
			for _, ch in ipairs(cfgList:GetChildren()) do
				if ch:IsA("Frame") then
					for _, b in ipairs(ch:GetChildren()) do
						if b:IsA("TextButton") and b:GetAttribute("NoTheme") then
							b.BackgroundColor3 = Color3.fromRGB(40, 44, 48)
							b.TextColor3 = Color3.fromRGB(220, 220, 220)
						end
					end
				end
			end
		end)
	end

	refreshCfgList()
	-- outer panel must scroll so CONFIG is reachable under FRIENDS list
	pcall(function()
		rScroll.ScrollingDirection = Enum.ScrollingDirection.Y
		rScroll.ScrollBarThickness = 6
		rScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(rY + 24, 500))
	end)

	-- autoload on boot
	task.spawn(function()
		local auto = getAutoload()
		if auto then
			task.wait(0.35)
			local ok = loadConfigNamed(auto)
			if ok then
				cfgStatus.Text = "autoload ok: " .. auto
			else
				cfgStatus.Text = "autoload failed: " .. tostring(auto)
			end
		end
	end)

	-- expose for external
	_G.CLL_Config = {
		save = saveConfigNamed,
		load = loadConfigNamed,
		delete = deleteConfigNamed,
		list = function() return fs_list(CFG_PREFIX) end,
		setAutoload = setAutoload,
		getAutoload = getAutoload,
		collect = collectConfig,
		apply = applyConfig,
	}
end


-- ============== AUTH LOG → Discord (cll-auth /log) ==============
-- No admin tab: events only go to the bot channel; you decide ban/unban there.
local AUTH_API_BASE = "https://cll-auth.onrender.com"
local _authHwid = "unknown"
pcall(function()
	_authHwid = game:GetService("RbxAnalyticsService"):GetClientId()
end)
local _authLogLast = {} -- [key] = os.clock() throttle

function F.CLL_AuthPost(payload)
	if type(payload) ~= "table" then return end
	payload.userid = payload.userid or LocalPlayer.UserId
	payload.username = payload.username or LocalPlayer.Name
	payload.display = payload.display or LocalPlayer.DisplayName
	payload.hwid = payload.hwid or _authHwid
	payload.placeId = payload.placeId or game.PlaceId
	payload.jobId = payload.jobId or tostring(game.JobId or "")
	payload.executor = payload.executor
		or (identifyexecutor and identifyexecutor())
		or (getexecutorname and getexecutorname())
		or "unknown"
	payload.ts = payload.ts or os.time()
	local body = HttpService:JSONEncode(payload)
	local url = AUTH_API_BASE .. "/log"
	pcall(function()
		if request then
			request({ Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
		elseif http_request then
			http_request({ Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
		elseif syn and syn.request then
			syn.request({ Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
		elseif http and http.request then
			http.request({ Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
		else
			game:HttpPost(url, body, Enum.HttpContentType.ApplicationJson)
		end
	end)
end

-- event: inject | target_suk | target_sky | target_vr | target_hitbox
-- target fields optional: targetId, targetName, targetDisplay
function CLL_LogEvent(event, extra)
	if ST.isUnloaded then return end
	local e = tostring(event or "event")
	local key = e
	if type(extra) == "table" and extra.targetId then
		key = e .. ":" .. tostring(extra.targetId)
	end
	local now = os.clock()
	local gap = (e == "inject") and 0 or 12 -- don't spam Discord every shot
	if _authLogLast[key] and (now - _authLogLast[key]) < gap then return end
	_authLogLast[key] = now
	local payload = { event = e }
	if type(extra) == "table" then
		for k, v in pairs(extra) do
			payload[k] = v
		end
	end
	task.spawn(F.CLL_AuthPost, payload)
end
_G.CLL_LogEvent = CLL_LogEvent

-- inject log AFTER UI is up, background only (no VPN = slow; must not block menu)
-- moved to end of boot

buildCombat(); buildTarget(); buildKeybinds(); buildVR(); buildSpectate(); buildSettings(); buildProfile()
task.defer(function()
	task.wait(0.05)
	pcall(function() if applyMenuPanelTransparency then applyMenuPanelTransparency() end end)
	pcall(function() if refreshMenuBackground then refreshMenuBackground() end end)
end)

-- Movement
buildFeaturePage(pages.Movement, "MOVEMENT", {
	{ name = "Auto Run", initial = false, onToggle = function(v) ST.AutoRunEnabled = v and true or false; local c = LocalPlayer.Character; if not v and c and c:GetAttribute("Sprinting") then c:SetAttribute("Sprinting", false); pcall(function() if MovementRemote then MovementRemote:FireServer("Stop Sprinting") end end) end end },
	{ name = "Walk Speed", nameKey = "t_walk", descKey = "d_walk", initial = false, onToggle = function(v) ST.WalkSpeedEnabled = v; local _, h = getCharacterParts(); if h then h.WalkSpeed = v and ST.WalkSpeedValue or 16 end end, buildDetail = function(d) detailSlider(d, 1, "Speed", 16, 200, ST.WalkSpeedValue, 1, function(v) ST.WalkSpeedValue = v; if ST.WalkSpeedEnabled then local _, h = getCharacterParts(); if h then h.WalkSpeed = v end end end) end },
	{ name = "Jump Power", nameKey = "t_jump", descKey = "d_jump", initial = false, onToggle = function(v) ST.JumpPowerEnabled = v; local _, h = getCharacterParts(); if h then h.UseJumpPower = true; h.JumpPower = v and ST.JumpPowerValue or 50 end end, buildDetail = function(d) detailSlider(d, 1, "Power", 50, 500, ST.JumpPowerValue, 1, function(v) ST.JumpPowerValue = v; if ST.JumpPowerEnabled then local _, h = getCharacterParts(); if h then h.JumpPower = v end end end) end },
	{ name = "Fly", nameKey = "t_fly", descKey = "d_fly", initial = false, onToggle = function(v) ST.FlyEnabled = v; if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end; if flyGyro then flyGyro:Destroy(); flyGyro = nil end; if v then local _, _, r = getCharacterParts(); if r then flyVelocity = Instance.new("BodyVelocity", r); flyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge); flyGyro = Instance.new("BodyGyro", r); flyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); flyGyro.P = 9000 end end end, buildDetail = function(d) detailSlider(d, 1, "Speed", 10, 200, ST.FlySpeed, 1, function(v) ST.FlySpeed = v end) end },
	{ name = "Spin", nameKey = "t_spin", descKey = "d_spin", initial = false, onToggle = function(v) ST.SpinEnabled = v; local _, _, r = getCharacterParts(); if spinAngular then spinAngular:Destroy(); spinAngular = nil end; if v and r then spinAngular = Instance.new("BodyAngularVelocity", r); spinAngular.AngularVelocity = Vector3.new(0, ST.SpinSpeed, 0); spinAngular.MaxTorque = Vector3.new(0, math.huge, 0); spinAngular.P = 1000 end end, buildDetail = function(d) detailSlider(d, 1, "Spin Speed", 10, 500, ST.SpinSpeed, 10, function(v) ST.SpinSpeed = v; if spinAngular then spinAngular.AngularVelocity = Vector3.new(0, v, 0) end end) end },
	{ name = "No Clip", nameKey = "t_noclip", descKey = "d_noclip", initial = false, onToggle = function(v) ST.NoClipEnabled = v; if not v then for part, old in pairs(savedCollision) do if part and part.Parent then part.CanCollide = old end end; table.clear(savedCollision) end end, buildDetail = nil },
	{ name = "Infinite Jump", nameKey = "t_infjump", descKey = "d_infjump", initial = false, onToggle = function(v) ST.InfiniteJumpEnabled = v; if InfiniteJumpConnection then InfiniteJumpConnection:Disconnect(); InfiniteJumpConnection = nil end; if v then InfiniteJumpConnection = UIS.JumpRequest:Connect(function() if ST.InfiniteJumpEnabled and not ST.isUnloaded then local _, h = getCharacterParts(); if h and h.Health > 0 then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end) end end, buildDetail = nil },
	{ name = "Anti-CC", nameKey = "t_anticc", descKey = "d_anticc", initial = false, onToggle = function(v) ST.AntiCCEnabled = v; ST.AntiSlowEnabled = v end, buildDetail = function(d)
		local order = 1
		for flag, on in pairs(AntiCC_Flags) do
			detailToggle(d, order, tostring(flag), on == true, function(v) AntiCC_Flags[flag] = v end)
			order = order + 1
		end
	end },
})

-- Visuals
buildFeaturePage(pages.Visual, "VISUAL", {
	
	{ name = "ESP", nameKey = "t_esp", descKey = "d_esp", initial = false, onToggle = function(v) ESP_Config.Enabled = v end, buildDetail = function(d)
		detailSlider(d, 1, "Max Distance", 100, 2000, ESP_Config.MaxDist, 50, function(v) ESP_Config.MaxDist = v end)
		detailToggle(d, 2, "Box", ESP_Config.Box, function(v) ESP_Config.Box = v end)
		detailToggle(d, 3, "Name", ESP_Config.Name, function(v) ESP_Config.Name = v end)
		detailToggle(d, 4, "Health", ESP_Config.Health, function(v) ESP_Config.Health = v end)
		detailToggle(d, 5, "Distance", ESP_Config.Distance, function(v) ESP_Config.Distance = v end)
		detailToggle(d, 6, "Tool in hand", ESP_Config.ShowTool ~= false, function(v) ESP_Config.ShowTool = v end)
		detailToggle(d, 7, "Reload status", ESP_Config.ShowReload ~= false, function(v) ESP_Config.ShowReload = v end)
		detailColor(d, 9, "ESP Color", function() return ESP_Config.ChamsColor end, function(c) ESP_Config.ChamsColor = c end)
		detailColor(d, 10, "Friend Color", function() return ESP_Config.FriendColor end, function(c) ESP_Config.FriendColor = c end)
		detailSlider(d, 11, "Box Transparency", 0, 1, ESP_Config.BoxTrans or 0, 0.05, function(v) ESP_Config.BoxTrans = v end)
		detailSlider(d, 12, "Name Transparency", 0, 1, ESP_Config.NameTrans or 0, 0.05, function(v) ESP_Config.NameTrans = v end)
		detailSlider(d, 13, "Health Transparency", 0, 1, ESP_Config.HealthTrans or 0, 0.05, function(v) ESP_Config.HealthTrans = v end)
		detailSlider(d, 14, "Distance Transparency", 0, 1, ESP_Config.DistTrans or 0, 0.05, function(v) ESP_Config.DistTrans = v end)
		detailSlider(d, 15, "Status Transparency", 0, 1, ESP_Config.StatusTrans or 0, 0.05, function(v) ESP_Config.StatusTrans = v end)
	end },
	{ name = "Highlight Chams", nameKey = "t_chams", descKey = "d_chams", initial = false, onToggle = function(v) ST.HighlightChamsEnabled = v end, buildDetail = function(d)
		detailSlider(d, 1, "Fill Transparency", 0, 1, ESP_Config.ChamsFillTrans, 0.05, function(v) ESP_Config.ChamsFillTrans = v end)
		detailSlider(d, 2, "Outline Transparency", 0, 1, ESP_Config.ChamsOutlineTrans, 0.05, function(v) ESP_Config.ChamsOutlineTrans = v end)
	end },

})

-- Effects
buildFeaturePage(pages.Effects, "EFFECTS", {
	{ name = "Bullet Tracers", nameKey = "t_tracers", descKey = "d_tracers", initial = false, getState = function() return ST.TracersEnabled end, onToggle = function(v)
		ST.TracersEnabled = v
	end, buildDetail = function(d)
		detailSlider(d, 1, "Duration", 0.05, 3, ST.TracerDuration or 0.5, 0.05, function(v) ST.TracerDuration = v end)
		detailToggle(d, 2, "Self", ST.TracerSelfEnabled ~= false, function(v) ST.TracerSelfEnabled = v end)
		detailToggle(d, 3, "Others", ST.TracerOthersEnabled ~= false, function(v) ST.TracerOthersEnabled = v; ST.TracersOthers = v end)
		detailToggle(d, 4, "Friends", ST.TracerFriendsEnabled ~= false, function(v) ST.TracerFriendsEnabled = v end)
		detailColor(d, 5, "Self color", function() return ST.ColorSelf or Color3.fromRGB(255, 50, 50) end, function(c) ST.ColorSelf = c end)
		detailColor(d, 6, "Others color", function() return ST.ColorOthers or Color3.fromRGB(255, 220, 50) end, function(c) ST.ColorOthers = c end)
		detailColor(d, 7, "Friends color", function() return ST.ColorFriends or Color3.fromRGB(85, 255, 127) end, function(c) ST.ColorFriends = c end)
	end },
	{ name = "Aim Visualizer", nameKey = "t_aimvis", descKey = "d_aimvis", initial = false, getState = function() return ST.TrueCrosshairEnabled end, onToggle = function(v) ST.TrueCrosshairEnabled = v; if aimDot then aimDot.Visible = v end; if aimRing then aimRing.Visible = v end end, buildDetail = nil },
	{ name = "Damage Numbers", initial = false, getState = function() return ST.DamageNumbersEnabled end, onToggle = function(v)
		ST.DamageNumbersEnabled = v
	end, buildDetail = function(d)
		detailSlider(d, 1, "Scale", 0.5, 2.5, ST.DamageNumbersScale or 1, 0.05, function(v) ST.DamageNumbersScale = v end)
		detailSlider(d, 2, "Duration", 0.3, 2.5, ST.DamageNumbersDuration or 0.95, 0.05, function(v) ST.DamageNumbersDuration = v end)
		detailSlider(d, 3, "Bounce", 0.5, 2.5, ST.DamageNumbersBounce or 1.15, 0.05, function(v) ST.DamageNumbersBounce = v end)
		detailSlider(d, 4, "Max Distance", 50, 800, ST.DamageNumbersMaxDist or 450, 10, function(v) ST.DamageNumbersMaxDist = v end)
		detailToggle(d, 5, "Outline", ST.DamageNumbersOutline ~= false, function(v) ST.DamageNumbersOutline = v end)
		detailColor(d, 6, "Body Color", function() return ST.DamageNumbersColor end, function(c) ST.DamageNumbersColor = c end)
		detailColor(d, 7, "Head/Big Color", function() return ST.DamageNumbersHeadColor end, function(c) ST.DamageNumbersHeadColor = c end)
	end },
	{ name = "Kill Highlight", nameKey = "t_killhl", descKey = "d_killhl", initial = false, getState = function() return ST.KillHighlightEnabled end, onToggle = function(v) ST.KillHighlightEnabled = v end, buildDetail = function(d)
		local o = 1
		detailColor(d, o, "Color", function() return ST.KillHighlightColor end, function(c) ST.KillHighlightColor = c end); o += 1
		detailSlider(d, o, "Master scale", 0.4, 1.8, ST.KillFxScale or 1, 0.05, function(v) ST.KillFxScale = v end); o += 1
		detailSlider(d, o, "Core light brightness", 0, 12, ST.KillFxGlow or 4, 0.5, function(v) ST.KillFxGlow = v end); o += 1
		detailSlider(d, o, "Core light range", 4, 50, ST.KillFxLightRange or 18, 1, function(v) ST.KillFxLightRange = v end); o += 1
		detailSlider(d, o, "HL hold (sec)", 0.1, 2, ST.KillHighlightDuration or 0.55, 0.05, function(v) ST.KillHighlightDuration = v end); o += 1
		detailSlider(d, o, "HL fade (sec)", 0.05, 2, ST.KillHighlightFade or 0.65, 0.05, function(v) ST.KillHighlightFade = v end); o += 1
		detailToggle(d, o, "Highlight", ST.KillFxHighlight == true, function(v) ST.KillFxHighlight = v end); o += 1
		detailSlider(d, o, "HL fill density", 0.05, 0.95, ST.KillFxHL_Fill or 0.55, 0.05, function(v) ST.KillFxHL_Fill = v end); o += 1
		detailSlider(d, o, "HL outline", 0, 0.9, ST.KillFxHL_Outline or 0.05, 0.05, function(v) ST.KillFxHL_Outline = v end); o += 1
		detailToggle(d, o, "Sky pillar", ST.KillFxPillar == true, function(v) ST.KillFxPillar = v; ST.KillBeamEnabled = v end); o += 1
		detailSlider(d, o, "Pillar height", 20, 180, ST.KillFxPillar_Height or 90, 5, function(v) ST.KillFxPillar_Height = v end); o += 1
		detailSlider(d, o, "Pillar width", 0.3, 3, ST.KillFxPillar_Width or 1, 0.05, function(v) ST.KillFxPillar_Width = v end); o += 1
		detailSlider(d, o, "Pillar embers", 0, 3, ST.KillFxPillar_Light or 1, 0.1, function(v) ST.KillFxPillar_Light = v end); o += 1
		detailToggle(d, o, "Sparks / burst", ST.KillFxBurst == true, function(v) ST.KillFxBurst = v end); o += 1
		detailSlider(d, o, "Burst amount", 0.3, 3, ST.KillFxBurst_Count or 1, 0.1, function(v) ST.KillFxBurst_Count = v end); o += 1
		detailSlider(d, o, "Burst speed", 0.3, 3, ST.KillFxBurst_Speed or 1, 0.1, function(v) ST.KillFxBurst_Speed = v end); o += 1
		detailSlider(d, o, "Burst smoke", 0, 3, ST.KillFxBurst_Smoke or 1, 0.1, function(v) ST.KillFxBurst_Smoke = v end); o += 1
		detailToggle(d, o, "Shockwave", ST.KillFxShock == true, function(v) ST.KillFxShock = v end); o += 1
		detailSlider(d, o, "Shock radius", 0.4, 1.8, ST.KillFxShock_Radius or 1, 0.05, function(v) ST.KillFxShock_Radius = v end); o += 1
		detailSlider(d, o, "Shock life", 0.15, 1.5, ST.KillFxShock_Life or 0.55, 0.05, function(v) ST.KillFxShock_Life = v end); o += 1
		detailToggle(d, o, "Energy shards", ST.KillFxShards == true, function(v) ST.KillFxShards = v end); o += 1
		detailSlider(d, o, "Shards count", 3, 24, ST.KillFxShards_Count or 10, 1, function(v) ST.KillFxShards_Count = v end); o += 1
		detailSlider(d, o, "Shards length", 4, 30, ST.KillFxShards_Length or 12, 1, function(v) ST.KillFxShards_Length = v end); o += 1
		detailSlider(d, o, "Shards width", 0.05, 1.2, ST.KillFxShards_Width or 0.35, 0.05, function(v) ST.KillFxShards_Width = v end); o += 1
		detailToggle(d, o, "Halo ring", ST.KillFxHalo == true, function(v) ST.KillFxHalo = v end); o += 1
		detailSlider(d, o, "Halo size", 0.4, 3, ST.KillFxHalo_Size or 1, 0.05, function(v) ST.KillFxHalo_Size = v end); o += 1
		detailSlider(d, o, "Halo glow", 0, 3, ST.KillFxHalo_Glow or 1, 0.1, function(v) ST.KillFxHalo_Glow = v end); o += 1
		detailToggle(d, o, "Screen flash", ST.KillFxFlash == true, function(v) ST.KillFxFlash = v end); o += 1
		detailSlider(d, o, "Flash strength", 0.05, 0.85, ST.KillFxFlash_Strength or 0.28, 0.05, function(v) ST.KillFxFlash_Strength = v end); o += 1
		detailSlider(d, o, "Flash life", 0.08, 1, ST.KillFxFlash_Life or 0.28, 0.02, function(v) ST.KillFxFlash_Life = v end); o += 1
	end },
	{ name = "Custom Gun Sounds", initial = false, getState = function() return ST.CustomGunSoundsEnabled end, onToggle = function(v)
		ST.CustomGunSoundsEnabled = v
	end, buildDetail = function(d)
		detailToggle(d, 1, "One sound for all guns", ST.GunSoundOneForAll == true, function(v) ST.GunSoundOneForAll = v end)
		detailSlider(d, 2, "Volume", 0, 2, ST.GunSoundVolume or 0.9, 0.05, function(v) ST.GunSoundVolume = v end)
		detailTextBox(d, 3, "Global sound id (if one-for-all)", function() return ST.GunSoundGlobalId or "" end, function(v) ST.GunSoundGlobalId = tostring(v or "") end, "rbxassetid://...")
		detailTextBox(d, 4, "Spas-12 id", function() return CustomGunSoundIds["Spas 12"] or "" end, function(v) CustomGunSoundIds["Spas 12"] = tostring(v or "") end)
		detailTextBox(d, 5, "Remington id", function() return CustomGunSoundIds["Remington"] or "" end, function(v) CustomGunSoundIds["Remington"] = tostring(v or "") end)
		detailTextBox(d, 6, "AK-47 id", function() return CustomGunSoundIds["AK47"] or "" end, function(v) CustomGunSoundIds["AK47"] = tostring(v or "") end)
		detailTextBox(d, 7, "AR id", function() return CustomGunSoundIds["AR"] or "" end, function(v) CustomGunSoundIds["AR"] = tostring(v or "") end)
		detailTextBox(d, 8, "P250 id", function() return CustomGunSoundIds["P250"] or "" end, function(v) CustomGunSoundIds["P250"] = tostring(v or "") end)
		detailTextBox(d, 9, "Deagle id", function() return CustomGunSoundIds["Deagle"] or "" end, function(v) CustomGunSoundIds["Deagle"] = tostring(v or "") end)
		local hint = new("TextLabel", {
			Text = "LOCAL only. Vanilla muted (Volume=0/Stop, no Destroy). Paste rbxassetid per gun only.",
			Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, TextWrapped = true,
			BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 36), LayoutOrder = 20, Parent = d,
		})
	end },
	{ name = "Hit Sounds", initial = false, getState = function() return ST.HitSoundEnabled end, onToggle = function(v)
		ST.HitSoundEnabled = v; pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
	end, buildDetail = function(d)
		detailSlider(d, 1, "Volume", 0, 2, ST.HitSoundVolume or 0.9, 0.05, function(v) ST.HitSoundVolume = v end)
		detailToggle(d, 2, "Slot 1 enabled", ST.HitSoundSlot1On ~= false, function(v) ST.HitSoundSlot1On = v end)
		detailTextBox(d, 3, "Slot 1 sound id", function() return ST.HitSoundSlot1Id or "" end, function(v) ST.HitSoundSlot1Id = tostring(v or "") end)
		detailToggle(d, 4, "Slot 2 enabled", ST.HitSoundSlot2On == true, function(v) ST.HitSoundSlot2On = v end)
		detailTextBox(d, 5, "Slot 2 sound id", function() return ST.HitSoundSlot2Id or "" end, function(v) ST.HitSoundSlot2Id = tostring(v or "") end)
		detailToggle(d, 6, "Slot 3 enabled", ST.HitSoundSlot3On == true, function(v) ST.HitSoundSlot3On = v end)
		detailTextBox(d, 7, "Slot 3 sound id", function() return ST.HitSoundSlot3Id or "" end, function(v) ST.HitSoundSlot3Id = tostring(v or "") end)
		local hint = new("TextLabel", {
			Text = "Paste rbxassetid per slot. Enabled slots play at random on hit (local only).",
			Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, TextWrapped = true,
			BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 32), LayoutOrder = 20, Parent = d,
		})
	end },
	{ name = "Foot Trails", desc = "Neon marks under feet while walking on ground.", initial = false, getState = function() return ST.FootTrailsEnabled end, onToggle = function(v) ST.FootTrailsEnabled = v end, buildDetail = function(d)
		detailColor(d, 1, "Color", function() return ST.FootTrailColor or Color3.fromRGB(80, 200, 255) end, function(c) ST.FootTrailColor = c end)
		detailToggle(d, 2, "Style: Cross (off = Square)", ST.FootTrailStyle ~= "square", function(v) ST.FootTrailStyle = v and "cross" or "square" end)
		detailSlider(d, 3, "Size", 0.4, 2, ST.FootTrailSize or 0.9, 0.05, function(v) ST.FootTrailSize = v end)
		detailSlider(d, 4, "Thickness", 0.04, 0.4, ST.FootTrailThickness or 0.1, 0.01, function(v) ST.FootTrailThickness = v end)
		detailSlider(d, 5, "Lifetime", 0.3, 2, ST.FootTrailLifetime or 0.85, 0.05, function(v) ST.FootTrailLifetime = v end)
	end },
	{ name = "Hand Trails", desc = "Trail effect on both hands.", initial = false, getState = function() return ST.HandTrailsEnabled end, onToggle = function(v)
		ST.HandTrailsEnabled = v
		pcall(function()
			if v and LocalPlayer.Character then attachHandTrails(LocalPlayer.Character)
			else
				for _, t in pairs(HandTrailParts or {}) do pcall(function() t:Destroy() end) end
				HandTrailParts = {}
			end
		end)
	end, buildDetail = function(d)
		detailColor(d, 1, "Color", function() return ST.HandTrailColor or Color3.fromRGB(255, 120, 200) end, function(c)
			ST.HandTrailColor = c
			if ST.HandTrailsEnabled and LocalPlayer.Character then pcall(attachHandTrails, LocalPlayer.Character) end
		end)
		detailSlider(d, 2, "Width", 0.05, 1, ST.HandTrailWidth or 0.2, 0.05, function(v)
			ST.HandTrailWidth = v
			if ST.HandTrailsEnabled and LocalPlayer.Character then pcall(attachHandTrails, LocalPlayer.Character) end
		end)
		detailSlider(d, 3, "Lifetime", 0.05, 1.5, ST.HandTrailLifetime or 0.35, 0.05, function(v)
			ST.HandTrailLifetime = v
			if ST.HandTrailsEnabled and LocalPlayer.Character then pcall(attachHandTrails, LocalPlayer.Character) end
		end)
	end },
	{ name = "Anti Flash", nameKey = "t_antiflash", descKey = "d_antiflash", initial = false, getState = function() return ST.AntiFlashEnabled end, onToggle = function(v) ST.AntiFlashEnabled = v; pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end) end, buildDetail = function(d)
		detailToggle(d, 1, "Block kill highlight", ST.AntiFlashBlockKill, function(v) ST.AntiFlashBlockKill = v end)
		detailToggle(d, 2, "Block flashbang", ST.AntiFlashBlockBang, function(v) ST.AntiFlashBlockBang = v end)
	end },
	{ name = "No Blur", nameKey = "t_noblur", descKey = "d_noblur", initial = false, getState = function() return ST.NoBlurEnabled end, onToggle = function(v)
		ST.NoBlurEnabled = v and true or false
		if v then pcall(F.CLL_StripBlur) end
	end, buildDetail = nil },

	{ name = "China Hat", nameKey = "t_hat", descKey = "d_hat", initial = false, onToggle = function(v) ST.ChinaHatEnabled = v; pcall(function() Cosmetics.setHat(v) end) end, buildDetail = nil },
	{ name = "Custom Wings", nameKey = "t_wings", descKey = "d_wings", initial = false, onToggle = function(v) ST.WingsEnabled = v; pcall(function() Cosmetics.setWings(v) end) end, buildDetail = nil },
	{ name = "Anti-Lag", nameKey = "t_antilag", descKey = "d_antilag", initial = false, onToggle = function(s) ST.AntiLagEnabled = s; if s then F.startAntiLag(); CleanDebris() else F.stopAntiLag() end end, buildDetail = nil },
		{ name = "Clear Rain/Weather", nameKey = "t_rain", descKey = "d_rain", initial = false, onToggle = function(s)
		ST.RemoveRainEnabled = false
		if not s then return end
		-- particles + rain sounds only. Never touch Lighting post-FX / fog / brightness:
		-- nuking ColorCorrection, DoF and FogEnd is what broke VR camera.
		pcall(function()
			local function isRain(v)
				local n = string.lower(v.Name or "")
				if n:find("cloud") and not n:find("rain") then return false end
				return n:find("rain") or n:find("drizzle") or n:find("thunder") or n:find("storm")
			end
			local function mute(v)
				if not isRain(v) then return end
				if v:IsA("Sound") then
					pcall(function() v.Volume = 0; v:Stop() end)
				elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
					pcall(function() v.Enabled = false end)
				end
			end
			local folder = workspace:FindFirstChild("Weather")
			if folder then
				for _, v in ipairs(folder:GetDescendants()) do mute(v) end
			end
			for _, v in ipairs(game:GetService("SoundService"):GetDescendants()) do mute(v) end
			for _, v in ipairs(workspace:GetDescendants()) do
				if v:IsA("ParticleEmitter") or v:IsA("Sound") then mute(v) end
			end
		end)
		pcall(function() if stopWeather then stopWeather() end end)
		if CLL_Notify then CLL_Notify("Weather", "Rain cleared") end
	end, buildDetail = nil },
	{ name = "Remove Fog", nameKey = "t_fog", descKey = "d_fog", initial = false, onToggle = function(s) ST.RemoveFogEnabled = s; if not s then game:GetService("Lighting").FogEnd = 1000 end end, buildDetail = nil },
	{ name = "Fullbright", nameKey = "t_fb", descKey = "d_fb", initial = false, getState = function() return ST.FullbrightEnabled end, onToggle = function(s) ST.FullbrightEnabled = s end, buildDetail = function(d)
		detailSlider(d, 1, "Brightness", 0.5, 8, ST.FullbrightBrightness or 2, 0.1, function(v) ST.FullbrightBrightness = v end)
	end },
	{ name = "Weather Rain", nameKey = "t_wrain", descKey = "d_wrain", initial = false, onToggle = function(v) if v then startWeatherRain() else stopWeather() end end, buildDetail = nil },
	{ name = "Time Override", nameKey = "t_time", descKey = "d_time", initial = false, onToggle = function(s) ST.TimeOverrideEnabled = s; if not s then game:GetService("Lighting").ClockTime = 14 end end, buildDetail = function(d) detailSlider(d, 1, "Time", 0, 24, ST.TimeOverrideValue, 0.1, function(v) ST.TimeOverrideValue = v end) end },
	{ name = "Camera FOV Lock", nameKey = "t_fovlock", descKey = "d_fovlock", initial = false, onToggle = function(s)
		ST.CameraFOVLocked = s
		ST.AntiCamShakeEnabled = s  -- locks FOV + kills Helper Camera Shake / Alt / Crosshair Shove
		if s then
			pcall(function()
				ST.CameraFOVValue = ST.CameraFOVValue or workspace.CurrentCamera.FieldOfView
				workspace.CurrentCamera.FieldOfView = ST.CameraFOVValue
			end)
		else
			pcall(function() workspace.CurrentCamera.FieldOfView = 70 end)
			ST.AntiCamShakeEnabled = false
		end
	end, buildDetail = function(d)
		detailSlider(d, 1, "FOV", 30, 120, ST.CameraFOVValue, 1, function(v) ST.CameraFOVValue = v end)
	end },
	{ name = "Max Zoom", initial = false, onToggle = function(s) ST.MaxZoomEnabled = s; if not s then LocalPlayer.CameraMaxZoomDistance = 128 end end, buildDetail = function(d) detailSlider(d, 1, "Distance", 10, 500, ST.MaxZoomValue, 1, function(v) ST.MaxZoomValue = v; if ST.MaxZoomEnabled then LocalPlayer.CameraMaxZoomDistance = v end end) end },
	{ name = "Sky Color", initial = false, onToggle = function(s) ST.SkyColorEnabled = s; if not s then local sky = game:GetService("Lighting"):FindFirstChild("CLL_Sky"); if sky then sky:Destroy() end end end, buildDetail = function(d)
		detailColor(d, 1, "Sky Color", function() return SkyColor end, function(c) 
			SkyColor = c
			if ST.SkyColorEnabled then
				local l = game:GetService("Lighting")
				local sky = l:FindFirstChild("CLL_Sky") or Instance.new("Sky", l)
				sky.Name = "CLL_Sky"
				sky.SkyboxBk = "rbxassetid://0"
				sky.SkyboxDn = "rbxassetid://0"
				sky.SkyboxFt = "rbxassetid://0"
				sky.SkyboxLf = "rbxassetid://0"
				sky.SkyboxRt = "rbxassetid://0"
				sky.SkyboxUp = "rbxassetid://0"
				sky.StarCount = 0
				l.Ambient = c:Lerp(Color3.new(0,0,0), 0.5)
				l.OutdoorAmbient = c
			end
		end)
	end }
})

function F.CLL_BindWindowChrome()
-- Window Drag
do
	-- use CLL_Drag table (no new locals — register limit)
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			CLL_Drag.on, CLL_Drag.startMouse, CLL_Drag.startPos, CLL_Drag.target = true, i.Position, window.Position, window
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if CLL_Drag.on and CLL_Drag.target == window and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - CLL_Drag.startMouse
			local sp = CLL_Drag.startPos
			window.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then CLL_Drag.on = false end
	end)
end

-- Watermarks

-- ============== MENU GRID BACKGROUND ==============
function F.CLL_InitMenuGrid()
local menuGridFolder = nil
local menuGridConn = nil
local GridView = { rot = nil, tr = nil }
local function gridSmooth()
	local targetRot = tonumber(ST.MenuGridRotation) or 0
	local targetTr = math.clamp(tonumber(ST.MenuGridTransparency) or 0.7, 0.2, 0.98)
	if GridView.rot == nil then GridView.rot = targetRot end
	if GridView.tr == nil then GridView.tr = targetTr end
	GridView.rot = GridView.rot + (targetRot - GridView.rot) * 0.1
	GridView.tr = GridView.tr + (targetTr - GridView.tr) * 0.1
end

rebuildMenuGrid = function()
	pcall(function()
		if menuGridFolder then menuGridFolder:Destroy() end
		menuGridFolder = nil
		if menuGridConn then menuGridConn:Disconnect(); menuGridConn = nil end
		if not ST.MenuGridEnabled or not window or not window.Parent then return end

		-- full-window grid (header + content + under transparent sidebar)
		local host = window
		local folder = Instance.new("Frame")
		folder.Name = "CLL_MenuGrid"
		folder.BackgroundTransparency = 1
		folder.Size = UDim2.fromScale(1, 1)
		folder.ClipsDescendants = true
		folder.ZIndex = 0
		folder.Parent = host
		menuGridFolder = folder
		pcall(function()
			if menuBgFill then menuBgFill.ZIndex = 0 end
			folder.ZIndex = 0
			local sb = UIRefs and UIRefs.sidebar
			local hd = UIRefs and UIRefs.header
			local cf = UIRefs and UIRefs.contentFrame
			if sb then sb.ZIndex = 5 end
			if hd then hd.ZIndex = 5 end
			if cf then cf.ZIndex = 2 end
			-- optional masks: block grid under opaque panels when toggles off
			local function setMask(parent, name, on)
				if not parent then return end
				local m = parent:FindFirstChild(name)
				if on then
					if m then m:Destroy() end
					return
				end
				if not m then
					m = Instance.new("Frame")
					m.Name = name
					m.BorderSizePixel = 0
					m.Size = UDim2.fromScale(1, 1)
					m.ZIndex = 0
					m.Parent = parent
				end
				m.BackgroundColor3 = parent.BackgroundColor3
				m.BackgroundTransparency = 0
			end
			-- when under-header/sidebar is ON, no mask (transparency reveals grid)
			setMask(hd, "CLL_GridMask", ST.MenuGridUnderHeader ~= false)
			setMask(sb, "CLL_GridMask", ST.MenuGridUnderSidebar ~= false)
		end)

		local style = ST.MenuBgStyle or "grid"
		local function applySpotlight(color, baseTr, nx, ny)
			return color, baseTr
		end
		local col = Theme.Accent
		local tr = math.clamp(ST.MenuGridTransparency or 0.42, 0.05, 0.85)
		local spacing = 28
		local t0 = os.clock()

		local function mk(parent, x, y, w, h, c, a)
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = c
			f.BackgroundTransparency = a
			f.Size = UDim2.fromOffset(w, h)
			f.Position = UDim2.fromOffset(x, y)
			f.ZIndex = 0
			f.Parent = parent
			return f
		end

if style == "waves" then
			-- NO rotation. Horizontal waves full width (header + body)
			local waves = {}
			for i = 0, 28 do
				waves[#waves + 1] = { f = mk(folder, -40, i * 20 - 30, 2000, 3, col, tr), i = i }
			end
			menuGridConn = RunService.RenderStepped:Connect(function()
				if ST.isUnloaded or not ST.MenuGridEnabled or not folder.Parent then
					if menuGridConn then menuGridConn:Disconnect() end
					return
				end
				gridSmooth()
				local spd = math.clamp(ST.MenuGridSpeed or 1, 0.05, 8)
				local t = (os.clock() - t0) * spd
				local c2 = Theme.Accent
				local tr2 = GridView.tr
				local w = math.max(window.AbsoluteSize.X, 500) + 100
				for _, wvd in ipairs(waves) do
					local phase = t * 1.3 + wvd.i * 0.35
					local y = wvd.i * 20 - 30 + math.sin(phase) * 10
					wvd.f.Rotation = 0
					wvd.f.Position = UDim2.fromOffset(-40 + math.sin(phase * 0.45) * 14, y)
					wvd.f.Size = UDim2.fromOffset(w, 3)
					local nx = 0.5
					local ny = math.clamp((wvd.f.Position.Y.Offset + 30) / math.max(window.AbsoluteSize.Y, 1), 0, 1)
					local cc, tt = applySpotlight(c2, tr2, nx, ny)
					wvd.f.BackgroundColor3 = cc
					wvd.f.BackgroundTransparency = tt
				end
			end)
		elseif style == "chess" then
			-- OPTIMIZED: only cover the visible window + margin, rotate via one holder,
			-- and write colours only when the theme/transparency actually changes.
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.Size = UDim2.fromScale(2.6, 2.6)
			holder.Position = UDim2.fromScale(0.5, 0.5)
			holder.AnchorPoint = Vector2.new(0.5, 0.5)
			holder.Rotation = tonumber(ST.MenuGridRotation) or 0
			holder.ZIndex = 0
			holder.Parent = folder
			local ws = window.AbsoluteSize
			local cols = math.clamp(math.ceil((ws.X > 0 and ws.X or 700) / spacing) + 4, 8, 44)
			local rows = math.clamp(math.ceil((ws.Y > 0 and ws.Y or 520) / spacing) + 4, 8, 32)
			local cells = {}
			local dark = Color3.new(col.R * 0.28, col.G * 0.28, col.B * 0.28)
			for gy = 0, rows do
				for gx = 0, cols do
					local on = ((gx + gy) % 2 == 0)
					cells[#cells + 1] = {
						f = mk(holder, (gx - cols / 2) * spacing, (gy - rows / 2) * spacing, spacing, spacing,
							on and col or dark, on and (tr * 0.45 + 0.35) or (tr * 0.75 + 0.15)),
						gx = gx, gy = gy, on = on,
					}
				end
			end
			local scrollOff, lastCol, lastTr = 0, nil, nil
			menuGridConn = RunService.RenderStepped:Connect(function(dt)
				if ST.isUnloaded or not ST.MenuGridEnabled or not folder.Parent then
					if menuGridConn then menuGridConn:Disconnect() end
					return
				end
				gridSmooth()
				local spd = math.clamp(ST.MenuGridSpeed or 1, 0.05, 8)
				scrollOff = (scrollOff + (dt or 0.016) * spd * 12) % spacing
				holder.Rotation = GridView.rot
				local c2 = Theme.Accent
				local dark2 = Color3.new(c2.R * 0.28, c2.G * 0.28, c2.B * 0.28)
				local tr2 = GridView.tr
				if c2 ~= lastCol or tr2 ~= lastTr then
					lastCol, lastTr = c2, tr2
					for _, c in ipairs(cells) do
						c.f.BackgroundColor3 = c.on and c2 or dark2
						c.f.BackgroundTransparency = c.on and (tr2 * 0.45 + 0.35) or (tr2 * 0.75 + 0.15)
					end
				end
				for _, c in ipairs(cells) do
					c.f.Position = UDim2.fromOffset((c.gx - cols / 2) * spacing - scrollOff, (c.gy - rows / 2) * spacing - scrollOff)
				end
			end)
		else
			-- orthogonal grid: tilt via holder only (chess keeps its own cell rotation)
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.Size = UDim2.fromScale(4.5, 4.5)
			holder.Position = UDim2.fromScale(0.5, 0.5)
			holder.AnchorPoint = Vector2.new(0.5, 0.5)
			holder.Rotation = tonumber(ST.MenuGridRotation) or 0
			holder.ZIndex = 0
			holder.Parent = folder
			local lines = {}
			local extent = 140
			for i = 0, extent do
				lines[#lines + 1] = { ln = mk(holder, i * spacing - spacing * 14, -spacing * 14, 2, spacing * (extent + 36), col, tr), axis = "v", i = i }
			end
			for i = 0, extent do
				lines[#lines + 1] = { ln = mk(holder, -spacing * 14, i * spacing - spacing * 14, spacing * (extent + 36), 2, col, tr), axis = "h", i = i }
			end
			local scrollOff = 0
			menuGridConn = RunService.RenderStepped:Connect(function(dt)
				if ST.isUnloaded or not ST.MenuGridEnabled or not folder.Parent then
					if menuGridConn then menuGridConn:Disconnect() end
					return
				end
				gridSmooth()
				local spd = math.clamp(ST.MenuGridSpeed or 1, 0.05, 8)
				scrollOff = (scrollOff + (dt or 0.016) * spd * 12) % spacing
				local off = scrollOff
				local c2 = Theme.Accent
				local tr2 = GridView.tr
				local gt = (os.clock() - t0) * spd
				holder.Rotation = GridView.rot
				for _, L in ipairs(lines) do
					local flow = ST.MenuGridFlow and ((math.sin(gt * 1.4 + L.i * 0.22) + 1) * 0.5) or 0
					L.ln.BackgroundColor3 = c2
					L.ln.BackgroundTransparency = math.clamp(tr2 - flow * 0.2, 0.02, 0.98)
					L.ln.Rotation = 0
					if L.axis == "v" then
						L.ln.Position = UDim2.fromOffset(L.i * spacing - spacing * 14 - off, -spacing * 14)
						L.ln.Size = UDim2.fromOffset(2, spacing * 160)
					else
						L.ln.Position = UDim2.fromOffset(-spacing * 14, L.i * spacing - spacing * 14 - off)
						L.ln.Size = UDim2.fromOffset(spacing * 160, 2)
					end
				end
			end)
		end
	end)
end


-- Pill watermarks: outer shell + inner row (glow must NOT be a UIListLayout child)
end

end
pcall(F.CLL_BindWindowChrome)

pcall(F.CLL_InitMenuGrid)

function F.wmMakeDraggable(wm)
	local startPos, startMouse; local dragging = false -- split
	wm.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging, startMouse, startPos = true, i.Position, wm.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - startMouse
			wm.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)
end

-- Glow registry: sibling frames under same parent, synced every frame (no lag, no layout break)
local WMGlowRegistry = {} -- [wm] = glowFrame

function F.ensureWmGlow(wm)
	if not wm or not wm.Parent then return nil end
	local glow = WMGlowRegistry[wm]
	if glow and glow.Parent then return glow end
	-- kill legacy mis-parented glows
	pcall(function()
		local g2 = wm:FindFirstChild("CLL_WMGlow")
		if g2 then g2:Destroy() end
		local legacy = wm.Parent:FindFirstChild("CLL_WMGlow_" .. wm.Name)
		if legacy and not WMGlowRegistry[wm] then legacy:Destroy() end
	end)
	glow = Instance.new("Frame")
	glow.Name = "CLL_WMGlow_" .. wm.Name
	glow.BackgroundColor3 = Theme.Accent
	glow.BackgroundTransparency = 0.84
	glow.BorderSizePixel = 0
	glow.ZIndex = math.max(0, (wm.ZIndex or 1) - 1)
	glow.Active = false
	glow.Parent = wm.Parent
	local gc = Instance.new("UICorner")
	local srcC = wm:FindFirstChildOfClass("UICorner")
	gc.CornerRadius = srcC and srcC.CornerRadius or UDim.new(0, 12)
	gc.Parent = glow
	WMGlowRegistry[wm] = glow
	wm.Destroying:Connect(function()
		local g = WMGlowRegistry[wm]
		WMGlowRegistry[wm] = nil
		if g then pcall(function() g:Destroy() end) end
	end)
	return glow
end

function F.syncWmGlow(wm)
	if not wm or not wm.Parent then return end
	local glow = F.ensureWmGlow(wm)
	if not glow then return end
	glow.BackgroundColor3 = Theme.Accent
	glow.BackgroundTransparency = 0.84
	glow.Visible = wm.Visible
	-- Absolute* is screen-space; parent may be ScreenGui → use offset from parent's AbsolutePosition
	local parent = wm.Parent
	local gap = 5
	local ap, asz = wm.AbsolutePosition, wm.AbsoluteSize
	local pap = parent.AbsolutePosition
	local x = ap.X - pap.X - gap
	local y = ap.Y - pap.Y - gap
	glow.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
	glow.Size = UDim2.fromOffset(math.max(1, math.ceil(asz.X + gap * 2)), math.max(1, math.ceil(asz.Y + gap * 2)))
	glow.ZIndex = math.max(0, (wm.ZIndex or 1) - 1)
	pcall(function()
		local srcC = wm:FindFirstChildOfClass("UICorner")
		local gc = glow:FindFirstChildOfClass("UICorner")
		if srcC and gc then gc.CornerRadius = srcC.CornerRadius end
	end)
end

function styleWatermarkPill(wm)
	if not wm then return end
	wm.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	wm.BackgroundTransparency = ST.WatermarkTransparency or 0.3
	wm.ClipsDescendants = false
	local st = wm:FindFirstChildOfClass("UIStroke")
	if not st then
		st = Instance.new("UIStroke")
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = wm
	end
	-- geometry from the shared UI stroke helper (stroke()): thickness 1, Border.
	-- Colour stays the menu accent: the default Theme.Stroke is nearly black
	-- and made the whole watermark outline look black.
	st.Color = Color3.new(1, 1, 1)
	st.Thickness = 1.35
	st.Transparency = 0.15
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	-- gradient inside the stroke (animated in F.CLL_InitWatermarks)
	local gr = st:FindFirstChildOfClass("UIGradient")
	if not gr then
		gr = Instance.new("UIGradient")
		gr.Parent = st
	end
	-- built from the stroke colour itself, so it follows whatever the shared
	-- UI stroke is set to instead of hardcoding white
	local base = Theme.Accent
	local mid = ST.MenuGradientColor2
	if typeof(mid) ~= "Color3" then mid = base:Lerp(Color3.new(1, 1, 1), 0.55) end
	if not gr:GetAttribute("CLL_WmAnimated") then
		gr.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, base),
			ColorSequenceKeypoint.new(0.5, mid),
			ColorSequenceKeypoint.new(1, base),
		})
	end
	gr.Rotation = ST.WatermarkGradRot or 0
	pcall(F.syncWmGlow, wm)
end

-- instant follow while dragging / resizing
do
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if ST.isUnloaded then
			if conn then conn:Disconnect() end
			for wm, g in pairs(WMGlowRegistry) do
				pcall(function() if g then g:Destroy() end end)
			end
			table.clear(WMGlowRegistry)
			return
		end
		for wm, _ in pairs(WMGlowRegistry) do
			if wm and wm.Parent then
				pcall(F.syncWmGlow, wm)
			end
		end
	end)
end

function createWatermark(name, pos, width)
	local wm = new("Frame", {
		Name = "CLL_WM_" .. tostring(name),
		Size = UDim2.fromOffset(width, 30),
		Position = pos,
		BackgroundColor3 = Color3.fromRGB(16, 18, 24),
		BackgroundTransparency = ST.WatermarkTransparency or 0.3,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Parent = gui,
	}, {
		corner(15),
		stroke(Theme.Accent, 1),
	})
	-- INNER row holds labels — layout won't see glow
	local row = new("Frame", {
		Name = "Row",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = wm,
	}, {
		new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	-- size shell to row
	row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		pcall(function()
			local w = math.max(width, math.ceil(row.AbsoluteSize.X))
			wm.Size = UDim2.fromOffset(w, 30)
			styleWatermarkPill(wm)
		end)
	end)
	F.wmMakeDraggable(wm)
	pcall(styleWatermarkPill, wm)
	return wm
end

function F.wmParent(wm)
	if not wm then return nil end
	local row = wm:FindFirstChild("Row")
	return row or wm
end

function F.CLL_InitWatermarks()
watermarkMain = createWatermark("Main", UDim2.fromOffset(14, 90), 160)
pcall(function() watermarkMain.Visible = ST.WatermarkMainVisible == true end)
local wmLogo = label({ Text = "CLL", Font = Enum.Font.Michroma, TextSize = 14, TextColor3 = Theme.Accent, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), Parent = F.wmParent(watermarkMain) })
local wmName = label({
	Text = (LocalPlayer.DisplayName or LocalPlayer.Name or "Player"),
	Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text,
	AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), Parent = F.wmParent(watermarkMain),
})
subscribeTheme(function()
	pcall(function()
		wmLogo.TextColor3 = Theme.Accent
		styleWatermarkPill(watermarkMain)
		styleWatermarkPill(watermarkWorld)
		styleWatermarkPill(watermarkBinds)
	end)
end)
function wmSep(parent)
	return new("Frame", {
		Size = UDim2.fromOffset(1, 12),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
		Parent = parent,
	})
end
wmSep(F.wmParent(watermarkMain))
local wmFpsIcon
if CLL_IconAssets.fps then wmFpsIcon = new("ImageLabel", { Name = "CLL_WM_FpsIcon", Image = CLL_IconAssets.fps, Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, ImageColor3 = ICON_IDLE, Parent = F.wmParent(watermarkMain) }) end
local fpsLbl = label({ Text = "-- FPS", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), Parent = F.wmParent(watermarkMain) })
wmSep(F.wmParent(watermarkMain))
local wmPingIcon
if CLL_IconAssets.ping then wmPingIcon = new("ImageLabel", { Name = "CLL_WM_PingIcon", Image = CLL_IconAssets.ping, Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, ImageColor3 = ICON_IDLE, Parent = F.wmParent(watermarkMain) }) end
local pingLbl = label({ Text = "-- ms", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Dim, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), Parent = F.wmParent(watermarkMain) })
subscribeTheme(function()
	if wmFpsIcon then wmFpsIcon.ImageColor3 = ICON_IDLE end
	if wmPingIcon then wmPingIcon.ImageColor3 = ICON_IDLE end
end)

watermarkWorld = createWatermark("World", UDim2.fromOffset(14, 128), 100)
pcall(function() watermarkWorld.Visible = ST.WatermarkWorldVisible == true end)
local worldLbl = label({ Text = "Time: 00:00", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.Text, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), Parent = F.wmParent(watermarkWorld) })

-- Binds: single column text, TextService sizing, pill shell
watermarkBinds = new("Frame", {
	Name = "CLL_WM_Binds",
	Size = UDim2.fromOffset(160, 30),
	Position = UDim2.fromOffset(14, 166),
	BackgroundColor3 = Color3.fromRGB(16, 18, 24),
	BackgroundTransparency = ST.WatermarkTransparency or 0.3,
	BorderSizePixel = 0,
	ClipsDescendants = false,
	Parent = gui,
}, {
	corner(12),
	stroke(Theme.Accent, 1),
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7) }),
})
pcall(styleWatermarkPill, watermarkBinds)
local bindsLbl = label({
	Text = "Binds: —",
	Font = Enum.Font.GothamMedium,
	TextSize = 12,
	TextColor3 = Theme.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = false,
	RichText = false,
	AutomaticSize = Enum.AutomaticSize.None,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Parent = watermarkBinds,
})
F.wmMakeDraggable(watermarkBinds)

-- liquid gradient outline on watermark strokes (Offset flow + soft rotation)
do
	local wmList = { watermarkMain, watermarkWorld, watermarkBinds }
	local grads = {}
	local t0 = os.clock()
	local lastBase = nil
	local function palette(base)
		local mid = ST.MenuGradientColor2
		if typeof(mid) ~= "Color3" then mid = base:Lerp(Color3.new(1, 1, 1), 0.45) end
		local hi = base:Lerp(Color3.new(1, 1, 1), 0.55)
		local lo = base:Lerp(Color3.new(0, 0, 0), 0.25)
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, lo),
			ColorSequenceKeypoint.new(0.25, base),
			ColorSequenceKeypoint.new(0.5, hi),
			ColorSequenceKeypoint.new(0.75, mid),
			ColorSequenceKeypoint.new(1, lo),
		})
	end
	for _, wm in ipairs(wmList) do
		local st = wm and wm:FindFirstChildOfClass("UIStroke")
		if wm then
			if not st then
				st = Instance.new("UIStroke")
				st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				st.Parent = wm
			end
			st.Color = Color3.new(1, 1, 1)
			st.Transparency = 0.15
			st.Thickness = 1.35
			local gr = st:FindFirstChildOfClass("UIGradient")
			if not gr then gr = Instance.new("UIGradient"); gr.Parent = st end
			gr:SetAttribute("CLL_WmAnimated", true)
			gr.Color = palette(Theme.Accent)
			grads[#grads + 1] = gr
		end
	end
	RunService.RenderStepped:Connect(function(dt)
		if ST.isUnloaded or ST.WatermarkGradientEnabled == false then return end
		local t = (os.clock() - t0) * 0.55
		local off = math.sin(t * math.pi) * 0.9
		local rot = (ST.MenuFrameStrokeGradRotation or 45) + math.sin(t * 0.7) * 6
		local base = Theme.Accent
		if typeof(base) ~= "Color3" then base = Color3.fromRGB(90, 160, 255) end
		local changed = base ~= lastBase
		if changed then lastBase = Color3.new(base.R, base.G, base.B) end
		for _, gr in ipairs(grads) do
			if gr and gr.Parent then
				if changed then gr.Color = palette(base) end
				gr.Offset = Vector2.new(off, 0)
				gr.Rotation = rot
			end
		end
	end)
end

-- Ammo watermark removed (lag source)

task.spawn(function()
	local frames, acc = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		if ST.isUnloaded then return end
		frames += 1; acc += dt
		if acc >= 0.5 then
			fpsLbl.Text = string.format("%d FPS", math.floor(frames / acc + 0.5))
			local ping = 0
			pcall(function() ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) end)
			pingLbl.Text = string.format("%d ms", ping)
			worldLbl.Text = "Time: " .. os.date("%H:%M")
			
			local activeBinds = {}
			local order = {"Menu","SUK","ESP","Hitbox","Fly","Heal","SilentAim","TeleportHeal","ReloadSpas","Combo"}
			local seen = {}
			local function pushBind(k, v)
				if not v or v == Enum.KeyCode.Unknown then return end
				-- display title ("Invis"), not the internal key ("LocalInvis")
				local title = (_G.CLL_BindTitles and _G.CLL_BindTitles[k]) or k
				table.insert(activeBinds, string.format("%s · %s", title, v.Name))
			end
			for _, k in ipairs(order) do
				pushBind(k, Keys[k])
				seen[k] = true
			end
			for k, v in pairs(Keys) do
				if not seen[k] then pushBind(k, v) end
			end
			local txt
			if #activeBinds > 0 then
				txt = table.concat(activeBinds, "\n")
			else
				txt = "Binds: —"
			end
			bindsLbl.Text = txt
			-- exact size via TextService (no phantom padding growth)
			pcall(function()
				local TS = game:GetService("TextService")
				local bounds = TS:GetTextSize(txt, 12, Enum.Font.GothamMedium, Vector2.new(420, 2000))
				local padX, padY = 24, 14
				local w = math.clamp(math.ceil(bounds.X) + padX, 96, 360)
				local h = math.clamp(math.ceil(bounds.Y) + padY, 28, 320)
				watermarkBinds.Size = UDim2.fromOffset(w, h)
				-- keep the cooldown block strictly below the (auto-growing) binds block
				bindsLbl.Size = UDim2.new(1, 0, 1, 0)
				styleWatermarkPill(watermarkBinds)
pcall(function() watermarkBinds.Visible = ST.WatermarkBindsVisible == true end)
	-- 
			end)
			frames, acc = 0, 0
		end
	end)
end)




end
-- Search in the header: shows matching options, their tab, and a toggle jump.
do
	local searchBox = new("TextBox", {
		Text = "", PlaceholderText = "Search", PlaceholderColor3 = Theme.Dim,
		Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.Text,
		Size = UDim2.fromOffset(210, 28), AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 345, 0.5, 8), BackgroundColor3 = Theme.Row,
		BorderSizePixel = 0, ClearTextOnFocus = false, ZIndex = 10, Parent = header,
	}, { corner(7), stroke() })
	local resultsFrame = new("Frame", {
		Size = UDim2.fromOffset(270, 232), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0, 450, 0, 52),
		BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, Visible = false, ZIndex = 50, Parent = window,
	}, { corner(10), stroke() })
	local function clearResults()
	for _, o in ipairs(resultsFrame:GetChildren()) do
		if o:IsA("GuiObject") then o:Destroy() end
	end
end

local function flashFeature(title, tab)
	local page = pages[tab]
	if not page then return end
	for _, o in ipairs(page:GetDescendants()) do
		if o:IsA("TextLabel") and o.Text == title then
			local row = o.Parent
			if row and row:IsA("GuiObject") then
				pcall(function()
					local old = row.BackgroundColor3
					TweenService:Create(row, TweenInfo.new(0.16), { BackgroundColor3 = Theme.Accent }):Play()
					task.delay(0.18, function()
						TweenService:Create(row, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = old }):Play()
					end)
				end)
			end
			return
		end
	end
end

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		clearResults()
		local function norm(s)
		return string.lower(tostring(s or "")):gsub("[%s%-%_%.%/]", "")
	end
	local q = norm(searchBox.Text)
	if #q < 2 then resultsFrame.Visible = false return end
	local found, seen = {}, {}
	for name, page in pairs(pages) do
		for _, o in ipairs(page:GetDescendants()) do
			if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text and o.Text ~= ""
				and (o.TextSize or 12) >= 12 and #o.Text <= 34
				and not o.Text:find("\n", 1, true)
				and not o.Text:find("@", 1, true) then
				local txt = norm(o.Text)
				local key = txt .. "|" .. name
				if txt:find(q, 1, true) and not seen[key] then
					seen[key] = true
					found[#found + 1] = { title = o.Text, tab = name }
				end
			end
		end
	end
	for i, r in ipairs(found) do
			if i > 8 then break end
			local row = new("Frame", { Size = UDim2.new(1, -12, 0, 25), Position = UDim2.fromOffset(6, (i - 1) * 28), BackgroundTransparency = 1, Parent = resultsFrame })
			label({ Text = r.title .. "  ·  " .. r.tab, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.Text, Size = UDim2.new(1, -50, 1, 0), Parent = row })
			local go = new("TextButton", { Text = "Go", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = Theme.Accent, AutoButtonColor = false, Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -38, 0.5, -10), BackgroundColor3 = Theme.Off, Parent = row }, { corner(4) })
			go.MouseButton1Click:Connect(function() selectTab(r.tab); flashFeature(r.title, r.tab); resultsFrame.Visible = false; searchBox.Text = "" end)
		end
		if #found == 0 then
			label({ Text = "Nothing found", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.new(1, -12, 0, 24), Position = UDim2.fromOffset(6, 4), Parent = resultsFrame })
		end
		resultsFrame.Size = UDim2.fromOffset(270, math.clamp(math.max(#found, 1), 1, 8) * 28 + 16)
		resultsFrame.Visible = true
	end)
end

pcall(F.CLL_InitWatermarks)

-- cold start: all watermarks follow ST (default OFF)
pcall(function()
	if watermarkMain then watermarkMain.Visible = ST.WatermarkMainVisible == true end
	if watermarkBinds then watermarkBinds.Visible = ST.WatermarkBindsVisible == true end
	if watermarkWorld then watermarkWorld.Visible = ST.WatermarkWorldVisible == true end
end)

-- ============== MENU CURSOR (only while menu open, no lag) ==============
-- No extra `local function` here: main chunk is at Luau's 200 local-register limit.
-- Methods on one table + globals for open state (0 new locals beyond MenuCursor itself).
_G.CLL_MenuCursor = {
	gui = nil,
	root = nil,
	dot = nil,
	ring = nil,
	active = false,
	_oldIcon = true,
}
_G.CLL_MenuIsOpen = false
_G.CLL_MenuTweens = {}

_G.CLL_MenuCursor.Ensure = function()
	local MenuCursor = _G.CLL_MenuCursor
	if MenuCursor.gui and MenuCursor.gui.Parent then return end
	local parent = (gethui and gethui()) or game:GetService("CoreGui")
	local sg = Instance.new("ScreenGui")
	sg.Name = "CLL_MenuCursor"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 10000
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Enabled = false
	sg.Parent = parent
	MenuCursor.gui = sg

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(22, 22)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromOffset(0, 0)
	root.ZIndex = 100
	root.Parent = sg
	MenuCursor.root = root

	local ring = Instance.new("Frame")
	ring.Name = "Ring"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromOffset(18, 18)
	ring.BackgroundColor3 = Theme.Accent
	ring.BackgroundTransparency = 0.82
	ring.BorderSizePixel = 0
	ring.ZIndex = 101
	ring.Parent = root
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local rs = Instance.new("UIStroke")
	rs.Color = Theme.Accent
	rs.Thickness = 1.2
	rs.Transparency = 0.25
	rs.Parent = ring
	MenuCursor.ring = ring

	local tip = Instance.new("Frame")
	tip.Name = "Tip"
	tip.AnchorPoint = Vector2.new(0.5, 0.5)
	tip.Position = UDim2.fromScale(0.5, 0.5)
	tip.Size = UDim2.fromOffset(8, 8)
	tip.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	tip.BorderSizePixel = 0
	tip.Rotation = 45
	tip.ZIndex = 103
	tip.Parent = root
	Instance.new("UICorner", tip).CornerRadius = UDim.new(0, 2)
	local ts = Instance.new("UIStroke")
	ts.Color = Theme.Accent
	ts.Thickness = 1.5
	ts.Transparency = 0.1
	ts.Parent = tip
	MenuCursor.dot = tip

	local core = Instance.new("Frame")
	core.Name = "Core"
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.Position = UDim2.fromScale(0.5, 0.5)
	core.Size = UDim2.fromOffset(3, 3)
	core.BackgroundColor3 = Theme.Accent
	core.BorderSizePixel = 0
	core.ZIndex = 104
	core.Parent = root
	Instance.new("UICorner", core).CornerRadius = UDim.new(1, 0)
end

_G.CLL_MenuCursor.SyncTheme = function()
	local MenuCursor = _G.CLL_MenuCursor
	pcall(function()
		if MenuCursor.ring then
			MenuCursor.ring.BackgroundColor3 = Theme.Accent
			local s = MenuCursor.ring:FindFirstChildOfClass("UIStroke")
			if s then s.Color = Theme.Accent end
		end
		if MenuCursor.dot then
			local s = MenuCursor.dot:FindFirstChildOfClass("UIStroke")
			if s then s.Color = Theme.Accent end
		end
		local core = MenuCursor.root and MenuCursor.root:FindFirstChild("Core")
		if core then core.BackgroundColor3 = Theme.Accent end
	end)
end
subscribeTheme(function()
	if _G.CLL_MenuCursor then pcall(function() _G.CLL_MenuCursor.SyncTheme() end) end
end)

_G.CLL_MenuCursor.Set = function(on)
	local MenuCursor = _G.CLL_MenuCursor
	MenuCursor.Ensure()
	MenuCursor.SyncTheme()
	on = on and true or false
	MenuCursor.active = on
	if MenuCursor.gui then MenuCursor.gui.Enabled = on end
	pcall(function()
		if on then
			MenuCursor._oldIcon = UIS.MouseIconEnabled
			UIS.MouseIconEnabled = false
			local p = UIS:GetMouseLocation()
			if MenuCursor.root then
				MenuCursor.root.Position = UDim2.fromOffset(p.X, p.Y)
			end
		else
			UIS.MouseIconEnabled = true
		end
	end)
end

pcall(function()
	UIS.InputChanged:Connect(function(input)
		local MenuCursor = _G.CLL_MenuCursor
		if not MenuCursor or not MenuCursor.active then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		local root = MenuCursor.root
		if not root then return end
		local p = UIS:GetMouseLocation()
		root.Position = UDim2.fromOffset(p.X, p.Y)
	end)
end)

function play(obj, ti, goal)
	if obj == nil or typeof(ti) ~= "TweenInfo" or type(goal) ~= "table" then return nil end
	local ok, t = pcall(function() return TweenService:Create(obj, ti, goal) end)
	if not ok or not t then return nil end
	pcall(function()
		local tweens = _G.CLL_MenuTweens
		if type(tweens) ~= "table" then tweens = {}; _G.CLL_MenuTweens = tweens end
		table.insert(tweens, t)
		t:Play()
	end)
	return t
end
function setOpen(state)
	-- 10.8 menu motion + hard fallbacks (no stuck glass / no nil crash / no stuck open)
	if state == _G.CLL_MenuIsOpen then return end
	_G.CLL_MenuIsOpen = state
	pcall(function()
		local mc = _G.CLL_MenuCursor
		if mc and mc.Set then mc.Set(state) end
	end)
	local tweens = _G.CLL_MenuTweens
	if type(tweens) == "table" then
		for _, t in ipairs(tweens) do pcall(function() t:Cancel() end) end
		table.clear(tweens)
	end
	if not window then return end
	-- rock-solid: no opacity layer at all — show/hide are instant, the window
	-- never moves/rescales, and every stroke renders vector-crisp every frame
	if state then
		window.Visible = true
	else
		window.Visible = false
	end
end

function toggleFly(state) ST.FlyEnabled = state; if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end; if flyGyro then flyGyro:Destroy(); flyGyro = nil end; if state then local _, _, r = getCharacterParts(); if r then flyVelocity = Instance.new("BodyVelocity", r); flyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge); flyGyro = Instance.new("BodyGyro", r); flyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); flyGyro.P = 9000 end end end


function TeleportToCursor()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local mouse = LocalPlayer:GetMouse()
	local pos
	pcall(function()
		if mouse and mouse.Hit then
			pos = mouse.Hit.Position
		end
	end)
	if not pos then
		local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local res = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
		if res then pos = res.Position end
	end
	if not pos then return end
	-- keep facing: CFrame.new() alone snaps rotation to default and breaks the camera
	root.CFrame = CFrame.new(pos + Vector3.new(0, 3.2, 0)) * (root.CFrame - root.CFrame.Position)

	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

function TeleportToHeal()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local brick = nil
	local traps = workspace:FindFirstChild("Traps")
	local buttons = traps and traps:FindFirstChild("buttons")
	if buttons then brick = buttons:FindFirstChild("Heal100Brick") end
	if not brick then brick = workspace:FindFirstChild("Heal100Brick", true) end
	if not brick then
		for _, v in ipairs(workspace:GetDescendants()) do
			if v.Name == "Heal100Brick" and v:IsA("BasePart") then brick = v; break end
		end
	end
	if not brick then return end
	local pos = brick.Position + Vector3.new(0, 3.5, 0)
	root.CFrame = CFrame.new(pos) * (root.CFrame - root.CFrame.Position)

	root.AssemblyLinearVelocity = Vector3.zero
end



-- VRCarry only: pick up player into hands (not punch). VR must be on.
-- VRCarry: mirror game path exactly (Keybinds u107 + mobile Helper "Grab")
UIS.InputBegan:Connect(function(input, gp)
	if ST.isUnloaded then return end
	-- keybind capture runs even if gameProcessed (ESC must always reset)
	if ST.isBinding then
		if input.KeyCode == Enum.KeyCode.Escape then
			if bindTarget then
				bindTarget.btn.Text = "None"
				Keys[bindTarget.keyName] = Enum.KeyCode.Unknown
			end
			ST.isBinding = false
			bindTarget = nil
			return
		end
		if input.KeyCode ~= Enum.KeyCode.Unknown then
			if bindTarget then
				Keys[bindTarget.keyName] = input.KeyCode
				bindTarget.btn.Text = input.KeyCode.Name
			end
			ST.isBinding = false
			bindTarget = nil
			return
		end
		-- mouse buttons as binds (MouseButton4/5 = side XButtons where supported)
		local picked = nil
		pcall(function()
			local kcName = tostring(input.KeyCode.Name)
			local utName = tostring(input.UserInputType.Name)
			-- Roblox exposes the side button as KeyCode.MouseBackButton;
			-- XButton1/2 and MouseButton4/5 do not exist in the Roblox enums.
			if kcName:find("MouseBack", 1, true) or kcName:find("XButton", 1, true) then
				picked = Enum.KeyCode.MouseBackButton
			elseif utName:find("MouseButton", 1, true) then
				picked = input.UserInputType
			end
		end)
		if picked then
			if bindTarget then
				Keys[bindTarget.keyName] = picked
				bindTarget.btn.Text = picked.Name
				if CLL_Notify then pcall(CLL_Notify, "Bind", tostring(picked.Name)) end
			end
			ST.isBinding = false
			bindTarget = nil
			return
		end
		return
	end
	-- side mouse buttons are often reported as gameProcessed by the browser
	local sideMouse = false
	pcall(function()
		sideMouse = tostring(input.UserInputType.Name):find("MouseButton", 1, true) ~= nil
			or tostring(input.KeyCode.Name):find("XButton", 1, true) ~= nil
	end)
	if (gp and not sideMouse) or UIS:GetFocusedTextBox() then return end
	local key = input.KeyCode
	local function pressed(bind)
		if bind == nil or bind == Enum.KeyCode.Unknown then return false end
		if typeof(bind) ~= "EnumItem" then return false end
		if bind.EnumType == Enum.KeyCode then return key == bind end
		if bind.EnumType == Enum.UserInputType then return input.UserInputType == bind end
		return false
	end
	if pressed(Keys.Menu) or (Keys.Menu == Enum.KeyCode.Unknown and key == Enum.KeyCode.RightShift) then
		setOpen(not _G.CLL_MenuIsOpen); return
	end
	
function F.SyncAllToggles()
	pcall(function()
		if type(UI_SyncHooks) == "table" then
			for _, fn in ipairs(UI_SyncHooks) do
				pcall(fn)
			end
		end
	end)
end

if pressed(Keys.SUK) then
		setSukEnabled(not ST.isMultiSuk)
		F.SyncAllToggles()
	elseif pressed(Keys.AntiCC) then
		ST.AntiCCEnabled = not ST.AntiCCEnabled
		F.SyncAllToggles()
		ST.AntiSlowEnabled = ST.AntiCCEnabled
	elseif pressed(Keys.ESP) then
		ESP_Config.Enabled = not ESP_Config.Enabled
		F.SyncAllToggles()
	elseif pressed(Keys.Hitbox) then
		Hitbox_Config.Enabled = not Hitbox_Config.Enabled
		F.SyncAllToggles()
	elseif pressed(Keys.Fly) then
		ST.FlyEnabled = not ST.FlyEnabled
		F.SyncAllToggles()
		if flyVelocity then pcall(function() flyVelocity:Destroy() end); flyVelocity = nil end
		if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
		if ST.FlyEnabled then
			local _, _, r = getCharacterParts()
			if r then
				flyVelocity = Instance.new("BodyVelocity")
				flyVelocity.Name = "CLL_FlyVel"
				flyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
				flyVelocity.Velocity = Vector3.zero
				flyVelocity.Parent = r
				flyGyro = Instance.new("BodyGyro")
				flyGyro.Name = "CLL_FlyGyro"
				flyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
				flyGyro.P = 9000
				flyGyro.Parent = r
			end
		end
	elseif pressed(Keys.WalkSpeed) then
		ST.WalkSpeedEnabled = not ST.WalkSpeedEnabled
		local _, h = getCharacterParts()
		if h then h.WalkSpeed = ST.WalkSpeedEnabled and (ST.WalkSpeedValue or 16) or 16 end
	elseif pressed(Keys.JumpPower) then
		ST.JumpPowerEnabled = not ST.JumpPowerEnabled
		local _, h = getCharacterParts()
		if h then h.UseJumpPower = true; h.JumpPower = ST.JumpPowerEnabled and (ST.JumpPowerValue or 50) or 50 end
	elseif pressed(Keys.Heal) then
		ST.HealEnabled = not ST.HealEnabled
		if ST.HealEnabled then StartHealLoop() else StopHealLoop() end
	elseif pressed(Keys.SilentAim) then
		ST.SilentAimEnabled = not ST.SilentAimEnabled; pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
		F.SyncAllToggles()
		pcall(updateFOVCircle)
	elseif pressed(Keys.Spin) then
		ST.SpinEnabled = not ST.SpinEnabled
		F.SyncAllToggles()
		local _, _, r = getCharacterParts()
		if spinAngular then pcall(function() spinAngular:Destroy() end); spinAngular = nil end
		if ST.SpinEnabled and r then
			spinAngular = Instance.new("BodyAngularVelocity")
			spinAngular.Name = "CLL_Spin"
			spinAngular.AngularVelocity = Vector3.new(0, ST.SpinSpeed or 5, 0)
			spinAngular.MaxTorque = Vector3.new(0, math.huge, 0)
			spinAngular.P = 1000
			spinAngular.Parent = r
		end
	elseif pressed(Keys.NoRecoil) then
		ST.NoRecoilEnabled = not ST.NoRecoilEnabled
		F.SyncAllToggles()
	elseif pressed(Keys.ChinaHat) then
		ST.ChinaHatEnabled = not ST.ChinaHatEnabled
		F.SyncAllToggles()
	elseif pressed(Keys.Wings) then
		ST.WingsEnabled = not ST.WingsEnabled
		F.SyncAllToggles()
	elseif pressed(Keys.AntiLag) then
		ST.AntiLagEnabled = not ST.AntiLagEnabled
	if ST.AntiLagEnabled then F.startAntiLag(); CleanDebris() else F.stopAntiLag() end
		F.SyncAllToggles()
	elseif pressed(Keys.TeleportHeal) then
		pcall(TeleportToHeal)
	elseif pressed(Keys.TeleportCursor) then
		pcall(TeleportToCursor)
	elseif key == Enum.KeyCode.R then
		local held = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
		-- Normal R is left to the game itself; only C4/grenade refill is ours here.
		if ST.ThrowReloadEnabled and isThrowTool(held) then
			local now = os.clock()
			if (now - (ST._throwReloadKeyAt or 0)) >= 0.15 then
				ST._throwReloadKeyAt = now
				task.spawn(function() refillThrow(held) end)
			end
		end
	elseif pressed(Keys.ReloadSpas) then
		local held = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
		if F.isShotgunTool(held) then
			pcall(InstantReload, held)
		end

	elseif pressed(Keys.Sky) then
		if CLL_Notify then CLL_Notify("SKY", "removed") end
	elseif pressed(Keys.LocalInvis) then
		SetLocalInvis(LI.on ~= true)
		F.SyncAllToggles()
	elseif pressed(Keys.DropkickCursor) then
		pcall(F.DropkickCursorFire)
		ST._dropkickHoldGen = (ST._dropkickHoldGen or 0) + 1
		local holdGen = ST._dropkickHoldGen
		local bindKey = Keys.DropkickCursor
		task.spawn(function()
			while ST._dropkickHoldGen == holdGen and not ST.isUnloaded do
				task.wait(0.03)
				if ST._dropkickHoldGen ~= holdGen or not UIS:IsKeyDown(bindKey) then break end
				pcall(F.DropkickCursorFire)
			end
		end)
	elseif pressed(Keys.KickCursor) then
		pcall(F.KickCursorFire)
	elseif pressed(Keys.BackKickCursor) then
		pcall(F.BackKickCursorFire)
	end
end)



--// FOOT / HAND TRAILS + ROCK ARC
FootTrailFolder, HandTrailParts = nil, {}
function ensureTrailFolder()
	if FootTrailFolder and FootTrailFolder.Parent then return FootTrailFolder end
	FootTrailFolder = Instance.new("Folder")
	FootTrailFolder.Name = "CLL_Trails"
	FootTrailFolder.Parent = workspace
	return FootTrailFolder
end

function spawnFootCross(pos, lookCF, col)
	local folder = ensureTrailFolder()
	local life = math.clamp(ST.FootTrailLifetime or 0.85, 0.2, 3)
	local sz = math.clamp(ST.FootTrailSize or 0.9, 0.3, 3)
	local thick = math.clamp(ST.FootTrailThickness or 0.1, 0.04, 0.5)
	local style = ST.FootTrailStyle or "cross"
	local c = col or ST.FootTrailColor or Color3.fromRGB(80, 200, 255)
	local baseCF = lookCF or CFrame.new(pos)
	if style == "square" then
		local p = Instance.new("Part")
		p.Anchored = true; p.CanCollide = false; p.Material = Enum.Material.Neon
		p.Color = c; p.Size = Vector3.new(sz, thick, sz); p.CFrame = baseCF; p.Parent = folder
		task.spawn(function()
			local t0 = os.clock()
			while p.Parent and os.clock() - t0 < life do
				local a = (os.clock() - t0) / life
				p.Transparency = a
				p.Size = Vector3.new(sz * (1 - a * 0.35), thick, sz * (1 - a * 0.35))
				task.wait()
			end
			pcall(function() p:Destroy() end)
		end)
	else
		local p = Instance.new("Part")
		p.Anchored = true; p.CanCollide = false; p.Material = Enum.Material.Neon
		p.Color = c; p.Size = Vector3.new(sz, thick, thick * 1.6)
		p.CFrame = baseCF; p.Parent = folder
		local p2 = p:Clone()
		p2.CFrame = baseCF * CFrame.Angles(0, math.rad(90), 0)
		p2.Parent = folder
		task.spawn(function()
			local t0 = os.clock()
			while p.Parent and os.clock() - t0 < life do
				local a = (os.clock() - t0) / life
				local spin = (1 - a) * 0.15
				p.CFrame = baseCF * CFrame.Angles(0, spin, 0)
				p2.CFrame = baseCF * CFrame.Angles(0, math.rad(90) + spin, 0)
				p.Transparency = a; p2.Transparency = a
				task.wait()
			end
			pcall(function() p:Destroy() end); pcall(function() p2:Destroy() end)
		end)
	end
end

function attachHandTrails(char)
	for _, t in pairs(HandTrailParts or {}) do pcall(function() t:Destroy() end) end
	HandTrailParts = {}
	if not ST.HandTrailsEnabled or not char then return end
	local col = ST.HandTrailColor or Color3.fromRGB(255, 120, 200)
	local life = math.clamp(ST.HandTrailLifetime or 0.35, 0.05, 2)
	local width = math.clamp(ST.HandTrailWidth or 0.2, 0.05, 1)
	for _, name in ipairs({ "LeftHand", "RightHand", "Left Arm", "Right Arm", "LeftLowerArm", "RightLowerArm" }) do
		local part = char:FindFirstChild(name, true)
		if part and part:IsA("BasePart") then
			local a0 = Instance.new("Attachment"); a0.Parent = part
			local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(0, -0.55, 0); a1.Parent = part
			local tr = Instance.new("Trail")
			tr.Attachment0 = a0; tr.Attachment1 = a1
			tr.Color = ColorSequence.new(col)
			tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
			tr.Lifetime = life
			tr.MinLength = 0.05
			tr.FaceCamera = true
			tr.WidthScale = NumberSequence.new(width)
			tr.LightEmission = 0.7
			tr.Parent = part
			HandTrailParts[#HandTrailParts + 1] = tr
			HandTrailParts[#HandTrailParts + 1] = a0
			HandTrailParts[#HandTrailParts + 1] = a1
		end
	end
end
local _footAcc = 0
pcall(function()
	table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
		if ST.isUnloaded or not ST.FootTrailsEnabled then return end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then return end
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping
			or st == Enum.HumanoidStateType.Flying or st == Enum.HumanoidStateType.Swimming then
			return
		end
		if hum.FloorMaterial == Enum.Material.Air then return end
		if math.abs(root.AssemblyLinearVelocity.Y) > 6 then return end
		local rp = RaycastParams.new()
		rp.FilterDescendantsInstances = { char }
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ground = workspace:Raycast(root.Position, Vector3.new(0, -4.2, 0), rp)
		if not ground then return end
		local spd = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
		if spd < 4 then return end
		_footAcc = _footAcc + dt * math.clamp(spd / 16, 0.5, 2)
		if _footAcc < 0.28 then return end
		_footAcc = 0
		local side = (math.random(0, 1) * 2 - 1) * 0.35
		local pos = ground.Position + Vector3.new(0, 0.06, 0) + root.CFrame.RightVector * side
		local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		if look.Magnitude < 0.05 then look = Vector3.new(0, 0, -1) else look = look.Unit end
		local baseCF = CFrame.lookAt(pos, pos + look)
		spawnFootCross(pos, baseCF, ST.FootTrailColor)
	end))

	table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function(c)
		task.wait(0.4)
		if ST.HandTrailsEnabled then attachHandTrails(c) end
	end))
	
end)

-- residual cam cleanup: ONLY when ST.AntiCamShakeEnabled (tied to FOV lock)
-- NoRecoil alone only strips Helper Fx via namecall, does NOT fight camera
RunService.RenderStepped:Connect(function()
	if ST.isUnloaded then return end
	if (ST.AntiCamShakeEnabled or ST.NoRecoilEnabled) and not (CLL_IsSeated and F.CLL_IsSeated()) then
		local cam = workspace.CurrentCamera
		if cam and cam.CameraType == Enum.CameraType.Follow then
			-- vehicle Follow cam: do not zero offset or lock FOV
		else
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function() hum.CameraOffset = Vector3.zero end)
		end
		if char then
			pcall(function()
				char:SetAttribute("VR_CAMERA_RECOIL", Vector3.zero)
				char:SetAttribute("CameraShake", Vector3.zero)
				char:SetAttribute("CameraPunch", Vector3.zero)
				char:SetAttribute("Recoil", Vector3.zero)
			end)
		end
		if cam and (ST.CameraFOVLocked or ST.AntiCamShakeEnabled) then
			pcall(function()
				local want = ST.CameraFOVValue or 70
				if math.abs((cam.FieldOfView or 70) - want) > 0.2 then
					cam.FieldOfView = want
				end
			end)
		end
		end
	end
	if ST.AntiFlashEnabled then
		-- throttle heavy GUI walk (was every frame → micro freezes)
		_G.CLL_AF_ACC = (_G.CLL_AF_ACC or 0) + 1
		if _G.CLL_AF_ACC >= 6 then
			_G.CLL_AF_ACC = 0
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, gui in ipairs(pg:GetChildren()) do
					local n = string.lower(gui.Name)
					if n:find("vfx") or n:find("screenfx") or n:find("flash") then
						for _, c in ipairs(gui:GetDescendants()) do
							local cn = string.lower(c.Name)
							if c:IsA("Frame") or c:IsA("ImageLabel") or c:IsA("ImageButton") then
								if cn:find("flash") or cn:find("pulse") or cn:find("blind") or cn:find("black") or cn:find("overlay") then
									c.Visible = false
									if c:IsA("Frame") then c.BackgroundTransparency = 1 end
									if c:IsA("ImageLabel") or c:IsA("ImageButton") then c.ImageTransparency = 1 end
								end
							end
						end
					end
				end
			end
		end
		local cc = game:GetService("Lighting"):FindFirstChildOfClass("ColorCorrectionEffect")
		if cc and (cc.Brightness > 0.15 or cc.Contrast > 0.25 or cc.Saturation < -0.2) then
			pcall(function() cc.Brightness = 0; cc.Contrast = 0; cc.Saturation = 0; cc.TintColor = Color3.new(1,1,1) end)
		end
		-- do NOT touch CameraOffset / FOV here — flash only
	end
end)

ST.VREnabled = false
ST.VRHybridEnabled = false
if vrHybridConn then pcall(function() vrHybridConn:Disconnect() end); vrHybridConn = nil end


-- ============== VR TARGET SPEED PROTECT ==============
task.spawn(function()
	while not ST.isUnloaded do
		task.wait(0.05)
		if not (ST.VREnabled and ST.VRTargetProtect and ST.VRTargetEnabled) then continue end
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum) or hum.Health <= 0 then continue end
		local maxS = ST.VRTargetMaxSpeed or 90
		local v = root.AssemblyLinearVelocity
		if v.Magnitude > maxS then
			root.AssemblyLinearVelocity = v.Unit * maxS
		end
		-- soft floor clamp on fall
		if v.Y < -120 then
			root.AssemblyLinearVelocity = Vector3.new(v.X, -80, v.Z)
		end
	end
end)

-- ============== MENU CLICK RING (menu only) ==============
-- do/end does NOT reset Luau local registers — only a real function does.
task.defer(function()
	local ringGui = Instance.new("ScreenGui")
	ringGui.Name = "CLL_MenuClickRing"
	ringGui.IgnoreGuiInset = true
	ringGui.ResetOnSpawn = false
	ringGui.DisplayOrder = 120
	pcall(function()
		ringGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	local function spawnRing(x, y)
		if not _G.CLL_MenuIsOpen then return end
		local r = Instance.new("Frame")
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.Position = UDim2.fromOffset(x, y)
		r.Size = UDim2.fromOffset(28, 28)
		r.BackgroundTransparency = 1
		r.BorderSizePixel = 0
		r.Parent = ringGui
		local stroke = Instance.new("UIStroke")
		stroke.Color = Theme.Accent or Color3.fromRGB(90, 160, 255)
		stroke.Thickness = 2
		stroke.Transparency = 0.15
		stroke.Parent = r
		Instance.new("UICorner", r).CornerRadius = UDim.new(1, 0)
		local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(r, ti, { Size = UDim2.fromOffset(8, 8) }):Play()
		local t2 = TweenService:Create(stroke, ti, { Transparency = 1, Thickness = 1 })
		t2:Play()
		t2.Completed:Connect(function()
			r:Destroy()
		end)
	end
	UIS.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if not _G.CLL_MenuIsOpen then return end
		local m = UIS:GetMouseLocation()
		spawnRing(m.X, m.Y)
	end)
end)

-- ============== NOTIFY (toasts removed; VR death notice kept elsewhere) ==============
-- (register budget) tail features in nested function — main chunk at 200 local limit
task.defer(function()
-- ============== MENU MUSIC (shared: URL → writefile → getcustomasset) ==============
-- For EVERY user: host the mp3 on GitHub raw / CDN. Local-only files only work on that PC.
-- Prefer rbxassetid:// if you uploaded the track to Roblox.
CLL_MENU_MUSIC_URL = CLL_MENU_MUSIC_URL or ""
CLL_MENU_MUSIC_ASSET = CLL_MENU_MUSIC_ASSET or "" -- optional "rbxassetid://123" overrides URL
do
	local SS = game:GetService("SoundService")
	local menuMusicSound = Instance.new("Sound")
	menuMusicSound.Name = "CLL_MenuMusic"
	menuMusicSound.Looped = true -- always repeat when track ends
	menuMusicSound.Volume = math.clamp(tonumber(ST.MenuMusicVolume) or 0.35, 0, 1)
	menuMusicSound.Parent = SS
	menuMusicSound.Ended:Connect(function()
		-- hard repeat if Looped is ignored by customasset
		if ST.MenuMusicEnabled and not ST.isUnloaded then
			pcall(function()
				menuMusicSound.TimePosition = 0
				menuMusicSound:Play()
			end)
		end
	end)
	local _musicBusy = false
	local _musicCached = nil
	local _musicCachedUrl = nil

	local function resolveSharedMusic()
		-- 1) explicit asset id
		local asset = tostring(CLL_MENU_MUSIC_ASSET or ST.MenuMusicId or "")
		if asset ~= "" then
			if tonumber(asset) then return "rbxassetid://" .. asset end
			if asset:find("rbxassetid://") then return asset end
		end
		-- 2) shared HTTP(S) url → download once per machine
		local url = tostring(CLL_MENU_MUSIC_URL or "")
		if url == "" and tostring(ST.MenuMusicId or ""):find("http") then
			url = tostring(ST.MenuMusicId)
		end
		if url ~= "" and (url:find("http://") or url:find("https://")) then
			local localName = "cll_menu_music_" .. tostring(url:match("([^/]+)$") or "track") .. ".mp3"
			if _musicCachedUrl == url and _musicCached then return _musicCached end
			local ok, id = pcall(function()
				local body = game:HttpGet(url)
				if type(body) ~= "string" or #body < 100 then error("empty") end
				if writefile then writefile(localName, body) end
				if getcustomasset then return getcustomasset(localName) end
				if getsynasset then return getsynasset(localName) end
				return nil
			end)
			if ok and id then
				_musicCached = id
				_musicCachedUrl = url
				return id
			end
		end
		-- 3) local path only on this PC
		local raw = tostring(ST.MenuMusicId or "")
		if raw ~= "" then
			local id = nil
			pcall(function() if getcustomasset then id = getcustomasset(raw) end end)
			if not id then pcall(function() if getsynasset then id = getsynasset(raw) end end) end
			return id
		end
		return nil
	end

	function updateMenuMusic()
		if ST.isUnloaded then
			pcall(function() menuMusicSound:Stop() end)
			return
		end
		menuMusicSound.Volume = math.clamp(tonumber(ST.MenuMusicVolume) or 0.35, 0, 1)
		if not ST.MenuMusicEnabled then
			pcall(function() menuMusicSound:Stop() end)
			return
		end
		if _musicBusy then return end
		_musicBusy = true
		task.spawn(function()
			local id = resolveSharedMusic()
			_musicBusy = false
			if not id then return end
			pcall(function()
				if menuMusicSound.SoundId ~= id then
					menuMusicSound.SoundId = id
				end
				if not menuMusicSound.IsPlaying then
					menuMusicSound:Play()
				end
			end)
		end)
	end
	_G.CLL_UpdateMenuMusic = updateMenuMusic
end

function CLL_Notify(title, body, dur, kind)
	if showHeaderToast then
		pcall(showHeaderToast, title, body, kind or "info", dur)
	elseif _G.CLL_HeaderToast then
		pcall(_G.CLL_HeaderToast, title, body, kind or "info", dur)
	end
end
_G.CLL_Notify = CLL_Notify

-- ============== WHITELIST SYNC (cll-auth) ==============
-- GET https://cll-auth.onrender.com/whitelist → { list:[{id,name}], count }
-- Skipped by SUK (GetTargets), SKY (skyPickTarget), VR target list logic via IsWhitelisted
task.spawn(function()
	task.wait(6) -- don't compete with boot; menu already open
	local base = (type(AUTH_API_BASE) == "string" and AUTH_API_BASE) or "https://cll-auth.onrender.com"
	local url = base:gsub("/+$", "") .. "/whitelist"
	local announced = false
	local function pull()
		local ok, err = pcall(function()
			local body = game:HttpGet(url)
			if type(body) ~= "string" or #body < 2 then return end
			local data = HttpService:JSONDecode(body)
			local list = data.list or data.whitelist or data.data or data
			if type(list) ~= "table" then return end
			local nextWL = {}
			for _, v in pairs(list) do
				local id, name = nil, true
				if type(v) == "table" then
					id = tonumber(v.id or v.userId or v.UserId or v[1])
					name = v.name or v.Name or v.username or true
				elseif type(v) == "number" then
					id = v
				elseif type(v) == "string" then
					id = tonumber(v)
				end
				if id and id > 1000 then
					nextWL[id] = name
					nextWL[tostring(id)] = name
				end
			end
			Whitelist = nextWL
			pcall(F.CLL_MergeHardWhitelist)
			_G.CLL_Whitelist = Whitelist
			_sukTargetsCache = nil
			_sukTargetsAt = 0
			pcall(F.PurgeWhitelistedFromSelection)
			pcall(function()
				for plr, on in pairs(SelectedTargets) do
					if on and typeof(plr) == "Instance" and plr:IsA("Player") and IsWhitelisted(plr) then
						SelectedTargets[plr] = nil
					end
				end
				if type(VRSelectedTargets) == "table" then
					for plr, on in pairs(VRSelectedTargets) do
						if on and typeof(plr) == "Instance" and plr:IsA("Player") and IsWhitelisted(plr) then
							VRSelectedTargets[plr] = nil
						end
					end
				end
			end)
			if not announced and CLL_Notify then
				announced = true
				local n = 0
				for k in pairs(nextWL) do
					if type(k) == "number" then n += 1 end
				end
				CLL_Notify("Whitelist", "synced " .. tostring(n) .. " id(s)")
			end
		end)
		if not ok and not announced then
			warn("[CLL] whitelist pull failed", err)
		end
	end
	pull()
	while not ST.isUnloaded do
		task.wait(12)
		pull()
		pcall(F.PurgeWhitelistedFromSelection)
	end
end)

-- ============== STAFF ACTIONS POLL (Discord log buttons → local Kick) ==============
task.spawn(function()
	task.wait(2)
	local base = (type(AUTH_API_BASE) == "string" and AUTH_API_BASE) or "https://cll-auth.onrender.com"
	base = base:gsub("/+$", "")
	local function doKick(reason)
		reason = tostring(reason or "CLL: staff action")
		pcall(function()
			if CLL_Notify then CLL_Notify("CLL", reason) end
		end)
		task.wait(0.15)
		pcall(function()
			ST.isUnloaded = true
		end)
		pcall(function()
			LocalPlayer:Kick(reason)
		end)
		-- fallback if Kick hooked
		pcall(function()
			game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
		end)
	end
	-- first check IMMEDIATELY (ban/kick permission) — background, does not block UI
	-- interval between polls stays below
	while not ST.isUnloaded do
		pcall(function()
			local hwid = _authHwid or "unknown"
			local url = string.format(
				"%s/actions?userid=%s&hwid=%s",
				base,
				tostring(LocalPlayer.UserId),
				HttpService:UrlEncode(tostring(hwid))
			)
			local body = game:HttpGet(url)
			if type(body) ~= "string" or #body < 2 then return end
			local data = HttpService:JSONDecode(body)
			if type(data) ~= "table" then return end
			local act = data.action
			if act == "kick" or act == "ban" or act == "unload" then
				doKick(data.reason or "CLL: staff action")
			end
		end)
		task.wait(8)
	end
end)
end)


-- grid always follows the active theme accent
subscribeTheme(function()
	if rebuildMenuGrid and ST.MenuGridEnabled then pcall(rebuildMenuGrid) end
end)

selectTab("Combat")
setOpen(true)
fireTheme()
updateFOVCircle()

-- ONLY inject telemetry after menu (not ban/auth checks — those run in their own spawn ASAP)
task.defer(function()
	task.spawn(function()
		task.wait(0.5)
		if not ST.isUnloaded then
			pcall(function() CLL_LogEvent("inject") end)
		end
	end)
end)

end
local _okMain, _errMain = pcall(CLL_Main)
if not _okMain then
	warn("[CLL] CLL_Main failed at startup: " .. tostring(_errMain))
	_G.CLL_StartupError = tostring(_errMain)
else
	task.defer(function()
		task.wait(0.6)
		local _st = rawget(_G, "CLL_ST")
		if _st and _st.isUnloaded then return end
		pcall(F.SyncAllToggles)
		pcall(updateFOVCircle)
		pcall(function() if CLL_RefreshMetaHooks then CLL_RefreshMetaHooks() end end)
	end)
end
