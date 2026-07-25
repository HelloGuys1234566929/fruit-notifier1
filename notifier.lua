local local_player = game.Players.LocalPlayer
local notifier = local_player.PlayerGui:WaitForChild("Main"):WaitForChild("[OLD]Radar")
local TweenService = game:GetService("TweenService")

-- Displays text on the same label that we use to locate fruits (notifier)

local Translations = {
	["en-us"] = {
		scriptEnabled = "Script enabled successfully",
		notifierOn = "Notifier (ON)",
		notifierOff = "Notifier (OFF)",
		notifierEnabled = "Notifier enabled successfully",
		notifierDisabled = "Notifier disabled successfully",
		switchNotify = "Shows spawned fruits location",
		fruitFound = "%s found: %dm away",
		fruitDespawned = "Fruit despawned/collected",
		defaultFruit = "A fruit",
		fruitPrefix = "%s fruit",
	},
	["pt-br"] = {
		scriptEnabled = "Script ativado com sucesso",
		notifierOn = "Notificador (ATIVADO)",
		notifierOff = "Notificador (DESATIVADO)",
		notifierEnabled = "Notificador ativado com sucesso",
		notifierDisabled = "Notificador desativado com sucesso",
		switchNotify = "Mostra a localizacao das frutas spawnadas",
		fruitFound = "%s encontrada a: %dm",
		fruitDespawned = "Fruta despawnada/coletada",
		defaultFruit = "Uma fruta",
		fruitPrefix = "Fruta %s",
	},
	["tr-tr"] = {
		scriptEnabled = "Betik başarıyla etkinleştirildi",
		notifierOn = "Bildirici (AÇIK)",
		notifierOff = "Bildirici (KAPALI)",
		notifierEnabled = "Bildirici başarıyla etkinleştirildi",
		notifierDisabled = "Bildirici başarıyla devre dışı bırakıldı",
		switchNotify = "Doğan meyvelerin konumunu gösterir",
		fruitFound = "%s bulundu: %dm uzakta",
		fruitDespawned = "Meyve kayboldu/toplandı",
		defaultFruit = "Bir meyve",
		fruitPrefix = "%s meyvesi",
	},
	["es-es"] = {
		scriptEnabled = "Script activado con éxito",
		notifierOn = "Notificador (ACTIVADO)",
		notifierOff = "Notificador (DESACTIVADO)",
		notifierEnabled = "Notificador activado con éxito",
		notifierDisabled = "Notificador desactivado con éxito",
		switchNotify = "Muestra la ubicación de las frutas aparecidas",
		fruitFound = "%s encontrada a: %dm de distancia",
		fruitDespawned = "Fruta desaparecida/recolectada",
		defaultFruit = "Una fruta",
		fruitPrefix = "Fruta %s",
	},
}

-- Fetch the player's locale, format to lowercase, and fallback to "en-us" if missing
local userLocale = string.lower(game:GetService("LocalizationService").RobloxLocaleId)
local t = Translations[userLocale] or Translations["en-us"]

-- Top-Left Floating Status Notification with smooth fade out
local function showTopLeftBanner(message, isEnabled)
	local mainGui = local_player.PlayerGui:WaitForChild("Main")
	
	-- Clear old banner if one exists
	if mainGui:FindFirstChild("NotifierStatusBanner") then
		mainGui.NotifierStatusBanner:Destroy()
	end

	local banner = Instance.new("TextLabel")
	banner.Name = "NotifierStatusBanner"
	banner.Parent = mainGui
	
	-- Visual styling
	banner.AnchorPoint = Vector2.new(0, 0)
	banner.Position = UDim2.new(0.02, 0, 0.05, 0) -- Top-Left corner
	banner.Size = UDim2.new(0, 260, 0, 35)
	banner.BackgroundTransparency = 0.3
	banner.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	banner.BorderSizePixel = 0
	
	-- Green checkmark for ON/ON-LOAD, Red X for OFF
	local prefix = isEnabled and "✓ " or "✗ "
	banner.Text = prefix .. message
	banner.TextColor3 = isEnabled and Color3.fromRGB(0, 255, 120) or Color3.fromRGB(255, 80, 80)
	banner.TextSize = 14
	banner.Font = Enum.Font.SourceSansBold
	banner.TextTransparency = 0
	
	local corner = Instance.new("UICorner", banner)
	corner.CornerRadius = UDim.new(0, 8)

	-- Wait 3 seconds, then smoothly fade out over 1 second
	task.spawn(function()
		task.wait(3)
		
		local fadeInfo = TweenInfo.new(1, Enum.EasingStyle.Linear)
		local fadeTween = TweenService:Create(banner, fadeInfo, {
			TextTransparency = 1,
			BackgroundTransparency = 1
		})
		
		fadeTween:Play()
		fadeTween.Completed:Connect(function()
			banner:Destroy()
		end)
	end)
end

local function showText(text, time)
	notifier.Text = text
	notifier.Visible = true

	task.wait(time)

	notifier.Visible = false
end

-- Plays sound (like when a fruit spawn)
local function playSound(asset_id, pb_speed)
	local sound = Instance.new("Sound", workspace)
	sound.SoundId = asset_id
	sound.Volume = 1
	sound.PlaybackSpeed = pb_speed
	sound:Play()

	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

-- Little colored dot (green = on / red = off)
local function createLed()
	local twitter_button = local_player.PlayerGui.Main.Code
	if twitter_button:FindFirstChild("NotifierLed") then
		twitter_button.NotifierLed:Destroy()
	end
	
	local led = Instance.new("Frame")
	led.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	led.BackgroundTransparency = 0.3
	led.Position = UDim2.new(1.3, 0, 0.35, 0)
	led.Size = UDim2.new(0, 8, 0, 8)
	led.Name = "NotifierLed"
	led.Parent = twitter_button

	local border = Instance.new("UICorner", led)
	border.CornerRadius = UDim.new(1)
	
	twitter_button.Activated:Connect(function()
		led.Visible = not led.Visible
	end)

	return led	
end

-- Switch to turn the notifier on/off
local function createSwitch()
	local settings_button = local_player.PlayerGui.Main.Settings
	if settings_button:FindFirstChild("NotifierSwitch") then
		settings_button.NotifierSwitch:Destroy()
	end
	
	local switch = settings_button.DmgCounterButton:Clone()
	
	switch.Notify.Text = t.switchNotify
	switch.TextLabel.Text = t.notifierOff

	switch.Position = UDim2.new(-1.2, 0, -4.03, 0)
	switch.Size = UDim2.new(5, 0, 0.8, 0)
	switch.Name = "NotifierSwitch"
	
	switch.Parent = settings_button
	
	settings_button.Activated:Connect(function()
		switch.Visible = not switch.Visible
	end)

	return switch
end

local workspace_connection

-- To be called when a fruit spawns
local function enableNotifier(fruit)
	local fruit_name = t.defaultFruit
	local fruit_child = fruit:WaitForChild("Handle")

	for _, descendant in ipairs(fruit:GetChildren()) do
		if descendant:IsA("MeshPart") and string.sub(descendant.Name, 1, 7) == "Meshes/" then
			local i = string.find(descendant.Name, '_')

			fruit_name = string.sub(descendant.Name, 8, i - 1)

			if string.lower(fruit_name) == "magu" then
				fruit_name = "Magma"
			elseif string.lower(fruit_name) == "smouke" then
				fruit_name = "Smoke"
			elseif string.lower(fruit_name) == "quaketest" then
				fruit_name = "Quake"
			end

			fruit_name = fruit_name:gsub("%d+", '')
			fruit_name = string.format(t.fruitPrefix, fruit_name:gsub("^%l", string.upper))
			break
		end
	end

	playSound("rbxassetid://3997124966", 4)
	notifier.Visible = true
	local fruit_alive = true

	while fruit_alive and workspace_connection do
		local distance = math.floor((local_player.Character:WaitForChild("UpperTorso").Position - fruit_child.Position).Magnitude * 0.15)
		notifier.Text = string.format(t.fruitFound, fruit_name, distance)

		task.wait(0.2)
		fruit_alive = workspace:FindFirstChild(fruit.Name)
	end

	if not fruit_alive then
		playSound("rbxassetid://4612375233", 1)
		showText(t.fruitDespawned, 3)
	end
end

local led = createLed()
local switch = createSwitch()

local function onSwitchClick()
	if workspace_connection then
		workspace_connection:Disconnect()
		workspace_connection = nil
		
		led.BackgroundColor3 = Color3.fromRGB(255, 0, 0)

		switch.TextLabel.Text = t.notifierOff
		showTopLeftBanner(t.notifierDisabled, false) -- Shows red X top-left alert
	else
		led.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
		
		switch.TextLabel.Text = t.notifierOn
		showTopLeftBanner(t.notifierEnabled, true) -- Shows green ✓ top-left alert

		workspace_connection = workspace.ChildAdded:Connect(function(child)
			if child.Name == "Fruit " then
				task.spawn(enableNotifier, child)
			end
		end)

		local fruit = workspace:FindFirstChild("Fruit ")

		if fruit then
			task.spawn(enableNotifier, fruit)
		end
	end
end

-- Show top-left banner on startup
showTopLeftBanner(t.scriptEnabled, true)

-- Enables the notifier on startup by simulating a switch click
onSwitchClick()

-- Enables/disables the notifier when notifier switch is clicked
switch.Activated:Connect(onSwitchClick)
