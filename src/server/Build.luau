-- Small helpers for building models from primitives.
local Build = {}

export type Options = {
	name: string?,
	color: Color3?,
	material: Enum.Material?,
	collide: boolean?,
	transparency: number?,
	shape: Enum.PartType?,
	shadow: boolean?,
}

function Build.part(parent: Instance, size: Vector3, cframe: CFrame, options: Options?): Part
	local o: Options = options or {}
	local part = Instance.new("Part")
	part.Name = o.name or "Part"
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Color = o.color or Color3.new(1, 1, 1)
	part.Material = o.material or Enum.Material.SmoothPlastic
	part.CanCollide = if o.collide == nil then true else o.collide
	part.CanTouch = false
	part.Transparency = o.transparency or 0
	part.CastShadow = if o.shadow == nil then true else o.shadow
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if o.shape then
		part.Shape = o.shape
	end
	part.Parent = parent
	return part
end

-- A stretched sphere. Useful for cartoon bodies.
function Build.blob(parent: Instance, size: Vector3, cframe: CFrame, options: Options?): Part
	local part = Build.part(parent, size, cframe, options)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

function Build.light(parent: Instance, range: number, brightness: number, color: Color3)
	local light = Instance.new("PointLight")
	light.Range = range
	light.Brightness = brightness
	light.Color = color
	light.Parent = parent
end

function Build.sign(part: BasePart, face: Enum.NormalId, text: string, color: Color3, font: Enum.Font?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.2
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.94, 0.84)
	label.Position = UDim2.fromScale(0.03, 0.08)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = font or Enum.Font.FredokaOne
	label.Parent = gui
	gui.Parent = part
end

-- A speech bubble or label that floats above a part.
function Build.bubble(adornee: BasePart, offset: Vector3, size: UDim2): (BillboardGui, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Adornee = adornee
	gui.StudsOffsetWorldSpace = offset
	gui.Size = size
	gui.AlwaysOnTop = true
	gui.MaxDistance = 120
	gui.Enabled = false
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.fromRGB(255, 214, 74)
	label.TextStrokeColor3 = Color3.fromRGB(46, 28, 40)
	label.TextStrokeTransparency = 0
	label.Text = ""
	label.Parent = gui
	gui.Parent = adornee
	return gui, label
end

return Build
