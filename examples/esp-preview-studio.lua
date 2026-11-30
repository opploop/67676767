-- The local player avatar and three appearance presets.
return function(Rayfield)
    local player = game:GetService("Players").LocalPlayer
    local rig = player.Character or player.CharacterAdded:Wait()
    local window = Rayfield:CreateWindow({
        name = "ESP Preview Studio",
        subtitle = "3D part selection and skin presets",
        size = Vector2.new(850, 620),
        autoTranslate = false,
        configuration = { autoLoad = false, autoSave = false },
    })
    local tab = window:CreateTab({ name = "3D Studio", icon = "lucide:box" })
    local layout = tab:CreateGroup({ direction = "row" })
    local rigColumn = layout:CreateGroup({ direction = "column", weight = 1 })
    local espColumn = layout:CreateGroup({ direction = "column", weight = 1 })
    local rigPreview = rigColumn:CreateESPPreview({
        title = "Rig",
        character = rig,
        height = 275,
        autoRotate = false,
        animateHealth = false,
        box = false,
        name = false,
        distance = false,
        healthBar = false,
        partSelection = true,
        skins = {
            { id = "original", name = "Original" },
            {
                id = "glacier",
                name = "Glacier",
                color = Color3.fromRGB(94, 161, 216),
                material = Enum.Material.SmoothPlastic,
                parts = { Head = Color3.fromRGB(213, 243, 255), UpperTorso = Color3.fromRGB(43, 78, 134) },
            },
            {
                id = "ember",
                name = "Ember",
                color = Color3.fromRGB(190, 73, 57),
                parts = { Head = Color3.fromRGB(255, 183, 110), UpperTorso = Color3.fromRGB(86, 41, 56) },
            },
        },
        selectedSkin = "original",
    })
    local studio = espColumn:CreateESPPreview({
        title = "ESP Preview",
        character = rig,
        height = 275,
        autoRotate = false,
        animateHealth = false,
        box = "Corner",
        boxThickness = 2,
        boxFill = true,
        healthGradient = true,
        healthText = true,
        skeleton = true,
        headDot = true,
        badges = {
            { text = "BOSS", color = Color3.fromRGB(255, 201, 112) },
            { text = "ARMOR", color = Color3.fromRGB(145, 201, 255) },
        },
        partSelection = true,
    })
    rigColumn:CreateToggle({
        name = "Natural pose",
        value = true,
        callback = function(enabled)
            local pose = if enabled then "Natural" else "Neutral"
            rigPreview:Set({ pose = pose })
            studio:Set({ pose = pose })
        end,
    })
    espColumn:CreateToggle({
        name = "Chams",
        callback = function(enabled)
            studio:Set({
                chams = enabled,
                chamsFillColor = Color3.fromRGB(151, 139, 255),
                chamsFillTransparency = 0.45,
                chamsOutlineColor = Color3.fromRGB(201, 195, 255),
                chamsOutlineTransparency = 0.55,
            })
        end,
    })
    local prop = Instance.new("Tool")
    prop.Name = "Survey Scanner"
    local function piece(name, size, position, color)
        local part = Instance.new("Part")
        part.Name, part.Size, part.Position, part.Color = name, size, position, color
        part.Parent = prop
    end
    piece("Handle", Vector3.new(7.6, 0.72, 0.85), Vector3.zero, Color3.fromRGB(47, 58, 72))
    piece("Panel", Vector3.new(4.8, 0.45, 0.9), Vector3.new(-0.4, 0.5, 0), Color3.fromRGB(177, 200, 220))
    piece("Sensor", Vector3.new(0.75, 1.1, 1.18), Vector3.new(3.5, 0.07, 0), Color3.fromRGB(92, 224, 218))
    piece("Grip", Vector3.new(0.88, 1.13, 0.76), Vector3.new(-2.2, -0.8, 0), Color3.fromRGB(60, 71, 82))
    local skinTab = window:CreateTab({ name = "Skin Preview", icon = "lucide:layers" })
    local skin = skinTab:CreateSkinPreview({
        name = "Survey Scanner",
        model = prop,
        height = 250,
        items = {
            { name = "Original" },
            {
                name = "Copper",
                partName = "Panel",
                color = Color3.fromRGB(225, 134, 84),
                material = Enum.Material.Metal,
                reflectance = 0.12,
            },
            {
                name = "Glacier",
                partNames = { "Panel", "Sensor" },
                color = Color3.fromRGB(105, 180, 255),
                material = Enum.Material.SmoothPlastic,
            },
            {
                name = "Avatar image",
                image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(player.UserId),
            },
        },
    })
    prop:Destroy()
    return { window = window, rig = rigPreview, studio = studio, skin = skin, skinTab = skinTab, rigTab = tab }
end
