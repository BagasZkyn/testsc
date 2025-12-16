-- EnowHub Fishing Script - Deobfuscated
-- Version: 0.0.2 Beta
-- Developer: enowdev
-- Status: Active

local fluentUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/enowhuB/Fluent-Extended/master/main.lua"))()
local request = http_request or request or HttpPost

local gameServices = {
    player = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Replion"):WaitForChild("Client")),
    rendering = game:GetService("RunService").RenderStepped,
    fishing = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Fishing")),
    webhook = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Webhook")),
    automation = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Automation")),
    teleport = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Teleport")),
    quest = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Quest")),
    server = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Server")),
    trade = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Trade")),
    event = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Event"))
}

local uiModules = {}

-- Webhook Module
uiModules.webhook = (function()
    return function(config, player)
        local function sendTest(config)
            if not config.data.webhookURL or config.data.webhookURL == "" then
                return false, "No webhook URL configured"
            end
            
            local embed = {
                author = {
                    name = "EnowHub",
                    icon_url = "https://github.com/enowhuB",
                    url = "https://github.com/enowhuB"
                },
                title = player.Name .. " Test Webhook",
                description = "This is a test notification from EnowHub",
                color = 3447003,
                fields = {
                    {name = " Player", value = player.Name, inline = true},
                    {name = "t User ID", value = tostring(player.UserId), inline = true},
                    {name = "C Status", value = "Working!", inline = true}
                },
                footer = {text = string.format("EnowHub | %s", os.date("%d %B %Y, %H:%M:%S"))},
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
            
            local payload = {embeds = {embed}}
            local encoded = game:GetService("HttpService"):JSONEncode(payload)
            local response = request({
                Url = config.data.webhookURL,
                Method = "POST",
                Headers = {["Content-Type"] = "application/json"},
                Body = encoded
            })
            
            if response.StatusCode ~= 204 and response.StatusCode ~= 200 then
                error("Discord returned error: " .. response.StatusCode)
            end
        end
        
        if uiModules then return true, "Test webhook sent successfully!"
        else return false, "Failed to send: " .. tostring(t)
        end
    end
end)()

-- Auto Monitoring Module
uiModules.automation = (function()
    return function(UI, config, fishing, automation)
        local section = UI.Automation:AddDropdownSection("Auto Buy Weather")
        
        local selectedWeathers = {}
        for index, weatherName in ipairs(config.data.selectedWeathers or {}) do
            selectedWeathers[weatherName] = true
        end
        
        local weatherDropdown = section:AddDropdown("SelectedWeathers", {
            Title = "Select Weathers",
            Values = {"Wind", "Snow", "Cloudy", "Storm", "Radiant", "Dark Hunt"},
            Multi = true,
            Default = selectedWeathers,
            Callback = function(selected)
                automation.setSelectedWeathers(selected, config)
            end
        })
        
        section:AddToggle("AutoBuyWeather", {
            Title = "Auto Buy Weather",
            Default = config.data.autoBuyWeather,
            Callback = function(enabled)
                automation.toggleAutoBuyWeather(enabled, config, fishing)
            end
        })
        
        section:AddButton({
            Title = "Buy Selected Weathers Now",
            Description = "Manually buy selected weathers",
            Callback = function()
                automation.buySelectedWeathers(config, fishing)
            end
        })
        
        section.Close()
        
        -- Merchant & Shop Section
        local merchantSection = UI.Automation:AddDropdownSection("Merchant & Shop")
        
        local shopData = (getgenv()).EnowHubShopData and (getgenv()).EnowHubShopData.merchant or {"Loading..."}
        local selectedMerchantItems = {}
        for index, itemName in ipairs(config.data.selectedMerchantItems or {}) do
            selectedMerchantItems[itemName] = true
        end
        
        local merchantDropdown = merchantSection:AddDropdown("MerchantItems", {
            Title = "Select Merchant Items",
            Values = shopData,
            Multi = true,
            Default = selectedMerchantItems,
            Callback = function(selected)
                automation.setSelectedMerchantItems(selected, config)
            end
        })
        
        merchantSection:AddToggle("AutoBuyMerchant", {
            Title = "Auto Buy Merchant",
            Default = config.data.autoBuyMerchant or false,
            Callback = function(enabled)
                automation.toggleAutoBuyMerchant(enabled, config, fishing)
            end
        })
        
        merchantSection:AddButton({
            Title = "Buy Selected Items Now",
            Description = "Manually buy selected merchant items",
            Callback = function()
                automation.buySelectedMerchantItems(config, fishing)
            end
        })
        
        -- Fishing Rods & Baits Section
        local selectedRod = nil
        local rodDropdown = merchantSection:AddDropdown("RodItems", {
            Title = "Fishing Rods",
            Values = {"Loading..."},
            Multi = false,
            Default = nil,
            Callback = function(selected)
                selectedRod = selected
            end
        })
        
        merchantSection:AddButton({
            Title = "Buy Selected Rod",
            Description = "Purchase selected rod",
            Callback = function()
                automation.buyRodByName(selectedRod, config, fishing)
            end
        })
        
        local selectedBait = nil
        local rods = (getgenv()).EnowHubShopData and (getgenv()).EnowHubShopData.rods or {"Loading..."}
        local baits = (getgenv()).EnowHubShopData and (getgenv()).EnowHubShopData.baits or {"Loading..."}
        
        local baitDropdown = merchantSection:AddDropdown("BaitItems", {
            Title = "Baits",
            Values = baits,
            Multi = false,
            Default = nil,
            Callback = function(selected)
                selectedBait = selected
            end
        })
        
        if rodDropdown and (rodDropdown.SetValues and (#rods > 0 and rods[1] ~= "Loading...")) then
            pcall(function()
                rodDropdown:SetValues(rods)
            end)
        end
        
        merchantSection:AddButton({
            Title = "Buy Selected Bait",
            Description = "Purchase selected bait",
            Callback = function()
                automation.buyBaitByName(selectedBait, config, fishing)
            end
        })
        
        merchantSection.Close()
        
        -- Auto Enchant Section
        local enchantSection = UI.Automation:AddDropdownSection("Auto Enchant")
        
        enchantSection:AddParagraph({
            Title = "Instructions",
            Content = "Select enchants you want, toggle to start. Will auto-stop when match found. Make sure you have Enchant Stones in inventory."
        })
        
        local enchantStatus = enchantSection:AddParagraph({
            Title = "Status",
            Content = "Idle"
        })
        
        automation:setStatusCallback(function(status)
            enchantStatus:SetDesc(status)
        end)
        
        local enchantNames = automation.getEnchantNames()
        local selectedEnchants = {}
        for index, enchantName in ipairs(config.data.selectedEnchants1 or {}) do
            selectedEnchants[enchantName] = true
        end
        
        local enchantDropdown = enchantSection:AddDropdown("SelectedEnchants", {
            Title = "Target Enchants",
            Values = enchantNames,
            Multi = true,
            Default = selectedEnchants,
            Callback = function(selected)
                automation.setSelectedEnchants(selected, config, 1)
            end
        })
        
        local enchantToggle
        enchantToggle = enchantSection:AddToggle("AutoEnchant", {
            Title = "Auto Enchant",
            Default = config.data.autoEnchant1 or false,
            Callback = function(enabled)
                local result = automation.toggleAutoEnchant(enabled, config, fishing, 1)
                if not result and enabled then
                    task.wait(.1)
                    if enchantToggle and enchantToggle.SetValue then
                        enchantToggle:SetValue(false)
                    end
                end
            end
        })
        
        if automation.setEnchantUIHandlers then
            automation.setEnchantUIHandlers(1, {
                setStatus = function(status)
                    if enchantStatus and enchantStatus.SetDesc then
                        enchantStatus:SetDesc(status)
                    end
                end,
                setToggle = function(enabled)
                    if enchantToggle and enchantToggle.SetValue then
                        enchantToggle:SetValue(enabled)
                    end
                end
            })
        end
        
        enchantSection.Close()
        
        -- Auto Place Totem Section
        local totemSection = UI.Automation:AddDropdownSection("Auto Place Totem")
        
        local selectedTotem = "Luck Totem"
        local availableTotems = automation.getAvailableTotems()
        if #availableTotems == 0 then
            availableTotems = {"Luck Totem", "Mutation Totem", "Shiny Totem"}
        end
        
        totemSection:AddDropdown("TotemType", {
            Title = "Totem Type",
            Values = availableTotems,
            Default = availableTotems[1] or "Luck Totem",
            Callback = function(selected)
                selectedTotem = selected
            end
        })
        
        totemSection:AddToggle("AutoPlaceTotem", {
            Title = "Auto Place Totem",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    automation.startAutoPlaceTotem(selectedTotem)
                    fishing:Notify({
                        Title = "Auto Totem",
                        Content = "Auto place totem started",
                        Duration = 3
                    })
                else
                    automation.stopAutoPlaceTotem()
                    fishing:Notify({
                        Title = "Auto Totem",
                        Content = "Auto place totem stopped",
                        Duration = 3
                    })
                end
            end
        })
        
        totemSection.Close()
    end
end)()

-- Event Module
uiModules.event = (function()
    return function(UI, config, fishing, event, automation)
        local lochnesSection = UI.Event:AddDropdownSection("Lochness Monster Event")
        
        local lochnesStatus = lochnesSection:AddParagraph({
            Title = "Lochness Monster Status",
            Content = "Loading event status..."
        })
        
        task.spawn(function()
            while true do
                task.wait(1)
                local status, data = event.getLochnessStatus()
                if lochnesStatus and lochnesStatus.SetDesc then
                    lochnesStatus:SetDesc(status)
                end
            end
        end)
        
        lochnesSection:AddToggle("AutoJoinLochness", {
            Title = "Auto Join Event",
            Description = "Auto teleport and start fishing when event starts",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    event.startLochnessAutoJoin(fishing, config, automation)
                    fishing:Notify({
                        Title = "Lochness Monster",
                        Content = "Auto join enabled! Waiting for event...",
                        Duration = 3
                    })
                else
                    event.stopLochnessAutoJoin()
                    fishing:Notify({
                        Title = "Lochness Monster",
                        Content = "Auto join disabled!",
                        Duration = 2
                    })
                end
            end
        })
        
        lochnesSection.Close()
        
        -- Ocean Event Section
        local oceanSection = UI.Event:AddDropdownSection("Ocean Event")
        
        oceanSection:AddDropdown("SelectOceanEvents", {
            Title = "Select Event",
            Values = event.getOceanEventList(),
            Multi = false,
            Default = 1,
            Callback = function(selected)
                event.setSelectedOceanEvent(selected)
            end
        })
        
        oceanSection:AddToggle("AutoJoinOcean", {
            Title = "Auto Join Event",
            Description = "Auto teleport and start fishing when selected event spawns",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    event.startOceanAutoJoin(fishing, config, automation)
                    fishing:Notify({
                        Title = "Ocean Event",
                        Content = "Auto join enabled! Waiting for event...",
                        Duration = 3
                    })
                else
                    event.stopOceanAutoJoin(fishing, config, automation)
                    fishing:Notify({
                        Title = "Ocean Event",
                        Content = "Auto join disabled!",
                        Duration = 2
                    })
                end
            end
        })
        
        oceanSection.Close()
    end
end)()

-- Fishing Module
uiModules.fishing = (function()
    return function(UI, config, fishing, automation)
        local modeSection = UI.Fishing:AddDropdownSection("Fishing Mode")
        
        local modeDropdown = modeSection:AddDropdown("FishingMode", {
            Title = "Fishing Mode",
            Values = {"Legit", "Instant Fishing", "Blatant V1", "Blatant V2"},
            Multi = false,
            Default = config.data.fishingMode or "Legit",
            Callback = function(selected)
                fishing.setMode(selected, config)
                automation:Notify({
                    Title = "Fishing",
                    Content = "Mode set to " .. selected,
                    Duration = 2
                })
            end
        })
        
        modeSection:AddToggle("AutoFishing", {
            Title = "Enable Auto Fishing",
            Default = config.data.autoFishing,
            Callback = function(enabled)
                fishing.toggleAutoFishing(enabled, config, automation)
            end
        })
        
        modeSection:AddButton({
            Title = "Fix Stuck Now",
            Description = "Manually fix stuck fishing state",
            Callback = function()
                fishing.fixStuck(config, automation)
            end
        })
        
        modeSection:AddToggle("AutoFixStuck", {
            Title = "Auto Fix Stuck",
            Default = config.data.autoFixStuck,
            Callback = function(enabled)
                fishing.toggleFixStuck(enabled, config)
            end
        })
        
        -- Fishing Settings Section
        local settingsSection = UI.Fishing:AddDropdownSection("Fishing Settings")
        
        settingsSection:AddParagraph({
            Title = "Instant Fishing",
            Content = "Auto-detect rod delay or set manually"
        })
        
        settingsSection:AddInput("InstantDelay", {
            Title = "Catch Delay",
            Default = tostring(config.data.instantFishingDelay),
            Placeholder = "0.5 (seconds)",
            Numeric = true,
            Finished = true,
            Callback = function(input)
                local delay = tonumber(input)
                if delay then
                    fishing.setInstantDelay(delay, config)
                    automation:Notify({
                        Title = "Fishing",
                        Content = "Instant delay set to " .. delay,
                        Duration = 2
                    })
                end
            end
        })
        
        settingsSection:AddParagraph({
            Title = "Blatant Mode",
            Content = "Settings for Blatant V1 & V2"
        })
        
        settingsSection:AddInput("BlatantWaitAfterCharge", {
            Title = "Wait After Charge",
            Default = tostring(config.data.blatantWaitAfterCharge),
            Placeholder = "1.3 (seconds)",
            Numeric = true,
            Finished = true,
            Callback = function(input)
                local delay = tonumber(input)
                if delay then
                    fishing.setBlatantWaitAfterCharge(delay, config)
                    automation:Notify({
                        Title = "Fishing",
                        Content = "Wait after charge set to " .. delay,
                        Duration = 2
                    })
                end
            end
        })
        
        settingsSection:AddInput("BlatantDelayEq", {
            Title = "Delay Equipment",
            Default = tostring(config.data.blatantDelayEq),
            Placeholder = "0.3 (seconds)",
            Numeric = true,
            Finished = true,
            Callback = function(input)
                local delay = tonumber(input)
                if delay then
                    fishing.setBlatantDelayEq(delay, config)
                    automation:Notify({
                        Title = "Fishing",
                        Content = "Delay equipment set to " .. delay,
                        Duration = 2
                    })
                end
            end
        })
        
        settingsSection.Close()
        
        -- Auto Sell Section
        local sellSection = UI.Fishing:AddDropdownSection("Auto Sell")
        
        sellSection:AddToggle("AutoSellByInterval", {
            Title = "Auto Sell by Interval",
            Default = config.data.autoSellByInterval,
            Callback = function(enabled)
                fishing.toggleAutoSellByInterval(enabled, config, automation)
            end
        })
        
        sellSection:AddInput("AutoSellInterval", {
            Title = "Sell Interval",
            Default = tostring(config.data.autoSellInterval),
            Placeholder = "300 (seconds)",
            Numeric = true,
            Finished = true,
            Callback = function(input)
                local interval = tonumber(input)
                if interval and interval >= 1 then
                    fishing.setAutoSellInterval(interval, config)
                    automation:Notify({
                        Title = "Auto Sell",
                        Content = "Interval set to " .. (interval .. " seconds"),
                        Duration = 2
                    })
                end
            end
        })
        
        sellSection:AddToggle("AutoSellByCount", {
            Title = "Auto Sell by Count",
            Default = config.data.autoSellByCount,
            Callback = function(enabled)
                fishing.toggleAutoSellByCount(enabled, config, automation)
            end
        })
        
        sellSection:AddInput("AutoSellFishCount", {
            Title = "Threshold",
            Default = tostring(config.data.autoSellFishCount),
            Placeholder = "50 (count)",
            Numeric = true,
            Finished = true,
            Callback = function(input)
                local count = tonumber(input)
                if count and count >= 1 then
                    fishing.setAutoSellFishCount(count, config)
                    automation:Notify({
                        Title = "Auto Sell",
                        Content = "Threshold set to " .. (count .. " fish"),
                        Duration = 2
                    })
                end
            end
        })
        
        sellSection:AddButton({
            Title = "Sell All Now",
            Description = "Manually sell all fish",
            Callback = function()
                fishing.sellAllNow(automation)
            end
        })
        
        sellSection.Close()
        
        -- Favorite Section
        local favoriteSection = UI.Fishing:AddDropdownSection("Favorite")
        
        favoriteSection:AddParagraph({
            Title = "Favorite Criteria",
            Content = "Fish data is cached for fast loading. Delete enowhuB/fishit/fish_data.json to refresh."
        })
        
        local fishData = (getgenv()).EnowHubFishData or {
            fishNames = {"Loading..."},
            variants = {"Loading..."},
            tiers = {"Loading..."}
        }
        
        local fishNames = fishData.fishNames
        local variants = fishData.variants
        local tiers = fishData.tiers
        
        local favoriteNames = {}
        if config.data.autoFavoriteFishNames then
            for fishName, isSelected in pairs(config.data.autoFavoriteFishNames) do
                favoriteNames[fishName] = true
            end
        end
        
        local favoriteDropdown = favoriteSection:AddDropdown("AutoFavoriteFishNames", {
            Title = "by Name",
            Values = fishNames,
            Multi = true,
            Default = favoriteNames,
            AllowNull = true,
            Callback = function(selected)
                local result = {}
                if type(selected) == "table" then
                    for fishName, isSelected in pairs(selected) do
                        if isSelected then result[fishName] = true end
                    end
                end
                fishing.setAutoFavoriteFishNames(result, config)
            end
        })
        
        local favoriteVariants = {}
        if config.data.autoFavoriteFishVariants then
            for variantName, isSelected in pairs(config.data.autoFavoriteFishVariants) do
                favoriteVariants[variantName] = true
            end
        end
        
        favoriteSection:AddDropdown("AutoFavoriteFishVariants", {
            Title = "by Variant",
            Values = variants,
            Multi = true,
            Default = favoriteVariants,
            AllowNull = true,
            Callback = function(selected)
                local result = {}
                if type(selected) == "table" then
                    for fishName, isSelected in pairs(selected) do
                        if isSelected then result[fishName] = true end
                    end
                end
                fishing.setAutoFavoriteFishVariants(result, config)
            end
        })
        
        local favoriteTiers = {}
        if config.data.autoFavoriteFishTiers then
            for tierName, isSelected in pairs(config.data.autoFavoriteFishTiers) do
                favoriteTiers[tierName] = true
            end
        end
        
        favoriteSection:AddDropdown("AutoFavoriteFishTiers", {
            Title = "by Rarity",
            Values = tiers,
            Multi = true,
            Default = favoriteTiers,
            AllowNull = true,
            Callback = function(selected)
                print("[Auto Favorite] Tier callback triggered")
                print("[Auto Favorite] Selected type:", type(selected))
                local result = {}
                if type(selected) == "table" then
                    for tierName, isSelected in pairs(selected) do
                        if isSelected then
                            print("[Auto Favorite] Adding tier:", tierName)
                            result[tierName] = true
                        end
                    end
                end
                fishing.setAutoFavoriteFishTiers(result, config)
                print("[Auto Favorite] Saved tiers count:", (function()
                    local count = 0
                    for tierName in pairs(config.data.autoFavoriteFishTiers) do
                        count = count + 1
                    end
                    return count
                end)())
            end
        })
        
        favoriteSection:AddButton({
            Title = "Reset All Filters",
            Description = "Clear all name, variant, and rarity filters",
            Callback = function()
                fishing.setAutoFavoriteFishNames({}, config)
                fishing.setAutoFavoriteFishVariants({}, config)
                fishing.setAutoFavoriteFishTiers({}, config)
                print("[Auto Favorite] All filters cleared!")
            end
        })
        
        favoriteSection:AddToggle("AutoFavoriteFish", {
            Title = "Auto Favorite (Event-based)",
            Description = "Automatically favorite fish when caught",
            Default = config.data.autoFavoriteFish,
            Callback = function(enabled)
                fishing.toggleAutoFavoriteFish(enabled, config)
                if enabled then
                    task.wait(.2)
                    fishing.setupAutoFavoriteListener(config, automation)
                    automation:Notify({
                        Title = "Auto Favorite",
                        Content = "Auto favorite enabled!",
                        Duration = 2
                    })
                else
                    fishing.stopAutoFavoriteListener(config)
                    automation:Notify({
                        Title = "Auto Favorite",
                        Content = "Auto favorite disabled!",
                        Duration = 2
                    })
                end
            end
        })
        
        favoriteSection:AddButton({
            Title = "Favorite Inventory Now",
            Description = "Scan and favorite all matching fish in inventory",
            Callback = function()
                fishing.scanAndFavoriteInventory(config, automation)
            end
        })
        
        favoriteSection.Close()
        
        -- Unfavorite Section
        local unfavoriteSection = UI.Fishing:AddDropdownSection("Unfavorite")
        
        unfavoriteSection:AddParagraph({
            Title = "Unfavorite Criteria",
            Content = "Select which fish to automatically unfavorite by name, variant, or rarity"
        })
        
        local unfavoriteNames = {}
        if config.data.autoUnfavoriteFishNames then
            for fishName, isSelected in pairs(config.data.autoUnfavoriteFishNames) do
                unfavoriteNames[fishName] = true
            end
        end
        
        unfavoriteSection:AddDropdown("AutoUnfavoriteFishNames", {
            Title = "by Name",
            Values = fishNames,
            Multi = true,
            Default = unfavoriteNames,
            AllowNull = true,
            Callback = function(selected)
                local result = {}
                if type(selected) == "table" then
                    for fishName, isSelected in pairs(selected) do
                        if isSelected then result[fishName] = true end
                    end
                end
                fishing.setAutoUnfavoriteFishNames(result, config)
            end
        })
        
        local unfavoriteVariants = {}
        if config.data.autoUnfavoriteFishVariants then
            for variantName, isSelected in pairs(config.data.autoUnfavoriteFishVariants) do
                unfavoriteVariants[variantName] = true
            end
        end
        
        unfavoriteSection:AddDropdown("AutoUnfavoriteFishVariants", {
            Title = "by Variant",
            Values = variants,
            Multi = true,
            Default = unfavoriteVariants,
            AllowNull = true,
            Callback = function(selected)
                local result = {}
                if type(selected) == "table" then
                    for fishName, isSelected in pairs(selected) do
                        if isSelected then result[fishName] = true end
                    end
                end
                fishing.setAutoUnfavoriteFishVariants(result, config)
            end
        })
        
        local unfavoriteTiers = {}
        if config.data.autoUnfavoriteFishTiers then
            for tierName, isSelected in pairs(config.data.autoUnfavoriteFishTiers) do
                unfavoriteTiers[tierName] = true
            end
        end
        
        unfavoriteSection:AddDropdown("AutoUnfavoriteFishTiers", {
            Title = "by Rarity",
            Values = tiers,
            Multi = true,
            Default = unfavoriteTiers,
            AllowNull = true,
            Callback = function(selected)
                local result = {}
                if type(selected) == "table" then
                    for fishName, isSelected in pairs(selected) do
                        if isSelected then result[fishName] = true end
                    end
                end
                fishing.setAutoUnfavoriteFishTiers(result, config)
            end
        })
        
        unfavoriteSection:AddButton({
            Title = "Reset All Filters",
            Description = "Clear all name, variant, and rarity filters",
            Callback = function()
                fishing.setAutoUnfavoriteFishNames({}, config)
                fishing.setAutoUnfavoriteFishVariants({}, config)
                fishing.setAutoUnfavoriteFishTiers({}, config)
                print("[Auto Unfavorite] All filters cleared!")
            end
        })
        
        unfavoriteSection:AddButton({
            Title = "Unfavorite Inventory Now",
            Description = "Scan and unfavorite all matching fish in inventory",
            Callback = function()
                fishing.scanAndUnfavoriteInventory(config, automation)
            end
        })
        
        unfavoriteSection.Close()
    end
end)()

-- Home Module
uiModules.home = (function()
    return function(UI, player, library)
        local section = UI.Home:AddDropdownSection("EnowHub")
        
        section:AddParagraph({
            Title = "Welcome to EnowHub",
            Content = "This script is still in development. Please report bugs to our Discord server."
        })
        
        section:AddParagraph({
            Title = "Version Information",
            Content = "Version: 0.0.2 Beta\nDeveloper: enowdev\nStatus: Active"
        })
        
        section:AddButton({
            Title = "Join Discord Server",
            Description = "Click to copy Discord invite link",
            Callback = function()
                if setclipboard then
                    setclipboard("https://discord.gg/enowhuB")
                    library:Notify({
                        Title = "Discord",
                        Content = "Discord link copied to clipboard!",
                        Duration = 3
                    })
                end
            end
        })
        
        local profileSection = UI.Home:AddDropdownSection("Profile")
        
        profileSection:AddButton({
            Title = "Copy Username: " .. player.Name,
            Description = "Copy your Roblox username",
            Callback = function()
                if setclipboard then
                    setclipboard(player.Name)
                    library:Notify({
                        Title = "Copied",
                        Content = "Username copied to clipboard!",
                        Duration = 2
                    })
                end
            end
        })
        
        profileSection:AddButton({
            Title = "Copy User ID: " .. tostring(player.UserId),
            Description = "Copy your Roblox User ID",
            Callback = function()
                if setclipboard then
                    setclipboard(tostring(player.UserId))
                    library:Notify({
                        Title = "Copied",
                        Content = "User ID copied to clipboard!",
                        Duration = 2
                    })
                end
            end
        })
        
        profileSection:AddButton({
            Title = "Copy Place ID: " .. tostring(game.PlaceId),
            Description = "Copy current game Place ID",
            Callback = function()
                if setclipboard then
                    setclipboard(tostring(game.PlaceId))
                    library:Notify({
                        Title = "Copied",
                        Content = "Place ID copied to clipboard!",
                        Duration = 2
                    })
                end
            end
        })
        
        profileSection:AddButton({
            Title = "Copy Job ID",
            Description = "Copy current server Job ID",
            Callback = function()
                if setclipboard then
                    setclipboard(game.JobId)
                    library:Notify({
                        Title = "Copied",
                        Content = "Job ID copied to clipboard!",
                        Duration = 2
                    })
                end
            end
        })
        
        profileSection.Close()
    end
end)()

-- Quest Module
uiModules.quest = (function()
    return function(UI, config, library, quest, fishing)
        local ArtifactQuest = quest.ArtifactLeverQuest.new()
        local RuinQuest = quest.RuinPressurePlateQuest.new()
        local IronCavernQuest = quest.IronCavernTotemQuest.new()
        local DeepSeaQuest = quest.DeepSeaQuest.new()
        local ElementJungleQuest = quest.ElementJungleQuest.new()
        
        (getgenv()).EnowHubArtifactQuestInstance = ArtifactQuest
        (getgenv()).EnowHubRuinQuestInstance = RuinQuest
        (getgenv()).EnowHubIronCavernQuestInstance = IronCavernQuest
        (getgenv()).EnowHubDeepSeaQuestInstance = DeepSeaQuest
        (getgenv()).EnowHubElementJungleQuestInstance = ElementJungleQuest
        
        local artifactSection = UI.Quest:AddDropdownSection("Auto Artifact Quest")
        
        local artifactStatus = artifactSection:AddParagraph({
            Title = "Quest Status",
            Content = "Click refresh to check progress"
        })
        
        ArtifactQuest:setStatusCallback(function(status)
            artifactStatus:SetDesc(status)
        end)
        
        artifactSection:AddButton({
            Title = "Check Progress",
            Description = "Refresh quest progress",
            Callback = function()
                artifactStatus:SetDesc("Loading...")
                task.wait(.3)
                artifactStatus:SetDesc(ArtifactQuest:getStatus())
            end
        })
        
        artifactSection:AddToggle("AutoArtifact", {
            Title = "Auto Form Artifacts & Place Lever",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    if not config.data.autoFixStuck then
                        fishing.toggleFixStuck(true, config)
                    end
                    if not config.data.autoFishing then
                        fishing.toggleAutoFishing(true, config, library)
                    end
                    ArtifactQuest:start(function(completed)
                        if completed and not config.data.autoFishing then
                            fishing.toggleAutoFishing(true, config, library)
                        end
                    end)
                    library:Notify({
                        Title = "Artifact Lever",
                        Content = "Quest started! (Auto Fishing & Fix Stuck enabled)",
                        Duration = 3
                    })
                else
                    ArtifactQuest:stop()
                    if config.data.autoFishing then
                        fishing.toggleAutoFishing(false, config, library)
                    end
                    library:Notify({
                        Title = "Artifact Lever",
                        Content = "Quest stopped! (Auto Fishing disabled)",
                        Duration = 2
                    })
                end
            end
        })
        
        artifactSection.Close()
        
        -- Ruin Pressure Plate Section
        local ruinSection = UI.Quest:AddDropdownSection("Auto Ancient Ruin Quest")
        
        local ruinStatus = ruinSection:AddParagraph({
            Title = "Quest Status",
            Content = "Click refresh to check progress"
        })
        
        RuinQuest:setStatusCallback(function(status)
            ruinStatus:SetDesc(status)
        end)
        
        ruinSection:AddButton({
            Title = "Check Progress",
            Description = "Refresh quest progress",
            Callback = function()
                ruinStatus:SetDesc("Loading...")
                task.wait(.3)
                ruinStatus:SetDesc(RuinQuest:getStatus())
            end
        })
        
        ruinSection:AddToggle("AutoRuinPlate", {
            Title = "Auto Form Pressure Plates",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    if not config.data.autoFixStuck then
                        fishing.toggleFixStuck(true, config)
                    end
                    if not config.data.autoFishing then
                        fishing.toggleAutoFishing(true, config, library)
                    end
                    RuinQuest:start(function(completed)
                        if completed and not config.data.autoFishing then
                            fishing.toggleAutoFishing(true, config, library)
                        end
                    end)
                    library:Notify({
                        Title = "Pressure Plate",
                        Content = "Quest started! (Auto Fishing & Fix Stuck enabled)",
                        Duration = 3
                    })
                else
                    RuinQuest:stop()
                    if config.data.autoFishing then
                        fishing.toggleAutoFishing(false, config, library)
                    end
                    library:Notify({
                        Title = "Pressure Plate",
                        Content = "Quest stopped! (Auto Fishing disabled)",
                        Duration = 2
                    })
                end
            end
        })
        
        ruinSection.Close()
        
        -- Iron Cavern Section
        local ironSection = UI.Quest:AddDropdownSection("Iron Cavern Totem Quest")
        
        local ironStatus = ironSection:AddParagraph({
            Title = "Iron Cavern Totem Status",
            Content = "Click refresh to check progress"
        })
        
        IronCavernQuest:setStatusCallback(function(status)
            ironStatus:SetDesc(status)
        end)
        
        ironSection:AddButton({
            Title = "Check Progress",
            Description = "Refresh iron cavern totem progress",
            Callback = function()
                ironStatus:SetDesc("Loading...")
                task.wait(.3)
                ironStatus:SetDesc(IronCavernQuest:getStatus())
            end
        })
        
        ironSection:AddToggle("AutoIronCavernTotem", {
            Title = "Auto Form Iron Cavern Totems",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    if not config.data.autoFixStuck then
                        fishing.toggleFixStuck(true, config)
                    end
                    if not config.data.autoFishing then
                        fishing.toggleAutoFishing(true, config, library)
                    end
                    IronCavernQuest:start(function(completed)
                        if completed and not config.data.autoFishing then
                            fishing.toggleAutoFishing(true, config, library)
                        end
                    end)
                    library:Notify({
                        Title = "Iron Cavern Totem",
                        Content = "Quest started! (Auto Fishing & Fix Stuck enabled)",
                        Duration = 3
                    })
                else
                    IronCavernQuest:stop()
                    if config.data.autoFishing then
                        fishing.toggleAutoFishing(false, config, library)
                    end
                    library:Notify({
                        Title = "Iron Cavern Totem",
                        Content = "Quest stopped! (Auto Fishing disabled)",
                        Duration = 2
                    })
                end
            end
        })
        
        ironSection.Close()
        
        -- Deep Sea Section
        local deepSeaSection = UI.Quest:AddDropdownSection("Auto Ghostfin Rod")
        
        local deepSeaStatus = deepSeaSection:AddParagraph({
            Title = "Quest Status",
            Content = "Click refresh to check progress"
        })
        
        DeepSeaQuest:setStatusCallback(function(status)
            deepSeaStatus:SetDesc(status)
        end)
        
        deepSeaSection:AddButton({
            Title = "Refresh quest Progress",
            Description = "Update quest progress",
            Callback = function()
                deepSeaStatus:SetDesc("Loading...")
                task.wait(.3)
                deepSeaStatus:SetDesc(DeepSeaQuest:getStatus())
            end
        })
        
        deepSeaSection:AddToggle("AutoDeepSeaTracker", {
            Title = "Auto Ghostfin Rod Quest",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    if not config.data.autoFixStuck then
                        fishing.toggleFixStuck(true, config)
                    end
                    if not config.data.autoFishing then
                        fishing.toggleAutoFishing(true, config, library)
                    end
                    DeepSeaQuest:start()
                    library:Notify({
                        Title = "Ghostfin Quest",
                        Content = "Auto tracker enabled! (Auto Fishing & Fix Stuck enabled)",
                        Duration = 3
                    })
                else
                    DeepSeaQuest:stop()
                    if config.data.autoFishing then
                        fishing.toggleAutoFishing(false, config, library)
                    end
                    library:Notify({
                        Title = "Ghostfin Quest",
                        Content = "Auto tracker disabled! (Auto Fishing disabled)",
                        Duration = 2
                    })
                end
            end
        })
        
        deepSeaSection.Close()
        
        -- Element Jungle Section
        local elementSection = UI.Quest:AddDropdownSection("Auto Element Rod Quest")
        
        local elementStatus = elementSection:AddParagraph({
            Title = "Quest Status",
            Content = "Click refresh to check progress"
        })
        
        ElementJungleQuest:setStatusCallback(function(status)
            elementStatus:SetDesc(status)
        end)
        
        elementSection:AddButton({
            Title = "Refresh Quest Progress",
            Description = "Update quest progress",
            Callback = function()
                elementStatus:SetDesc("Loading...")
                task.wait(.3)
                elementStatus:SetDesc(ElementJungleQuest:getStatus())
            end
        })
        
        elementSection:AddToggle("AutoElementJungleTracker", {
            Title = "Auto Element Rod Quest",
            Default = false,
            Callback = function(enabled)
                if enabled then
                    if not config.data.autoFixStuck then
                        fishing.toggleFixStuck(true, config)
                    end
                    if not config.data.autoFishing then
                        fishing.toggleAutoFishing(true, config, library)
                    end
                    ElementJungleQuest:start()
                    library:Notify({
                        Title = "Element Rod Quest",
                        Content = "Auto tracker enabled! (Auto Fishing & Fix Stuck enabled)",
                        Duration = 3
                    })
                else
                    ElementJungleQuest:stop()
                    if config.data.autoFishing then
                        fishing.toggleAutoFishing(false, config, library)
                    end
                    library:Notify({
                        Title = "Element Rod Quest",
                        Content = "Auto tracker disabled! (Auto Fishing disabled)",
                        Duration = 2
                    })
                end
            end
        })
        
        elementSection.Close()
    end
end)()

-- Server Module
uiModules.server = (function()
    return function(UI, config, library, server)
        local Players = game:GetService("Players")
        local LocalPlayer = Players.LocalPlayer
        
        local reconnectSection = UI.Server:AddSection("Auto Reconnect")
        
        reconnectSection:AddParagraph({
            Title = "Auto Reconnect",
            Content = "Automatically reconnect when disconnected from the game"
        })
        
        local reconnectModeDropdown = reconnectSection:AddDropdown("ReconnectMode", {
            Title = "Reconnect Mode",
            Values = {"Current Server", "Random Server"},
            Default = config.data.reconnectMode or "Current Server",
            Callback = function(selected)
                config.data.reconnectMode = selected
                config.save()
            end
        })
        
        local reconnectToggle = reconnectSection:AddToggle("AutoReconnect", {
            Title = "Enable Auto Reconnect",
            Default = config.data.autoReconnect or false,
            Callback = function(enabled)
                config.data.autoReconnect = enabled
                config.save()
                if enabled then
                    library:Notify({
                        Title = "Auto Reconnect",
                        Content = "Auto reconnect enabled",
                        Duration = 2
                    })
                else
                    library:Notify({
                        Title = "Auto Reconnect",
                        Content = "Auto reconnect disabled",
                        Duration = 2
                    })
                end
            end
        })
        
        local autoExecuteToggle = reconnectSection:AddToggle("AutoExecute", {
            Title = "Auto Execute Script on Reconnect",
            Default = config.data.autoExecuteOnReconnect or false,
            Callback = function(enabled)
                config.data.autoExecuteOnReconnect = enabled
                config.save()
                if enabled then
                    library:Notify({
                        Title = "Auto Reconnect",
                        Content = "Will attempt to auto-execute after reconnect",
                        Duration = 3
                    })
                else
                    library:Notify({
                        Title = "Auto Reconnect",
                        Content = "Auto-execute disabled",
                        Duration = 2
                    })
                end
            end
        })
        
        reconnectSection:AddParagraph({
            Title = "Note",
            Content = "Auto-execute may not work on all executors. If it doesn't work, manually execute the script after reconnect."
        })
        
        -- Respawn Point Section
        local respawnSection = UI.Server:AddSection("Respawn Point")
        
        respawnSection:AddParagraph({
            Title = "Respawn Point",
            Content = "Set a custom respawn location for reconnect"
        })
        
        local respawnStatus = config.data.respawnPoint and (config.data.respawnPoint.cframe and "Respawn: Saved") or "Respawn: Not Set"
        local respawnParagraph = respawnSection:AddParagraph({
            Title = "Status",
            Content = respawnStatus
        })
        
        respawnSection:AddButton({
            Title = "Set Current Pos as Respawn",
            Callback = function()
                local character = LocalPlayer.Character
                if not character then
                    library:Notify({
                        Title = "Respawn Point",
                        Content = "Character not found!",
                        Duration = 2
                    })
                    return
                end
                local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
                if not humanoidRootPart then
                    library:Notify({
                        Title = "Respawn Point",
                        Content = "HumanoidRootPart not found!",
                        Duration = 2
                    })
                    return
                end
                local success, error = pcall(function()
                    local cframe = humanoidRootPart.CFrame
                    local components = {cframe:GetComponents()}
                    local serialized = table.concat(components, ", ")
                    if not config.data.respawnPoint then
                        config.data.respawnPoint = {}
                    end
                    config.data.respawnPoint.cframe = serialized
                    config.save()
                    local position = cframe.Position
                    respawnParagraph:SetDesc(string.format("Respawn: %.1f, %.1f, %.1f", position.X, position.Y, position.Z))
                    library:Notify({
                        Title = "Respawn Point",
                        Content = string.format("Saved at: %.1f, %.1f, %.1f", position.X, position.Y, position.Z),
                        Duration = 3
                    })
                end)
                if not success then
                    library:Notify({
                        Title = "Respawn Point",
                        Content = "Error: " .. tostring(error),
                        Duration = 3
                    })
                end
            end
        })
        
        local respawnEnabledToggle = respawnSection:AddToggle("RespawnEnabled", {
            Title = "TP to Respawn on Reconnect",
            Default = config.data.respawnPoint and config.data.respawnPoint.enabled or false,
            Callback = function(enabled)
                if not config.data.respawnPoint then
                    config.data.respawnPoint = {}
                end
                config.data.respawnPoint.enabled = enabled
                config.save()
                if enabled then
                    if not config.data.respawnPoint.cframe then
                        library:Notify({
                            Title = "Respawn Point",
                            Content = "Warning: No respawn point set!",
                            Duration = 3
                        })
                    else
                        library:Notify({
                            Title = "Respawn Point",
                            Content = "Will teleport on reconnect",
                            Duration = 2
                        })
                    end
                else
                    library:Notify({
                        Title = "Respawn Point",
                        Content = "Respawn teleport disabled",
                        Duration = 2
                    })
                end
            end
        })
        
        respawnSection:AddButton({
            Title = "Teleport to Respawn Now",
            Callback = function()
                server.teleportToRespawn(config, library)
            end
        })
        
        respawnSection:AddButton({
            Title = "Clear Respawn Point",
            Callback = function()
                if not config.data.respawnPoint then
                    config.data.respawnPoint = {}
                end
                config.data.respawnPoint.cframe = nil
                config.data.respawnPoint.enabled = false
                config.save()
                respawnParagraph:SetDesc("Respawn: Not Set")
                library:Notify({
                    Title = "Respawn Point",
                    Content = "Respawn point cleared",
                    Duration = 2
                })
            end
        })
    end
end)()

print("[EnowHub] Script deobfuscation complete!")
print("[EnowHub] This is a deobfuscated version for understanding purposes only.")
