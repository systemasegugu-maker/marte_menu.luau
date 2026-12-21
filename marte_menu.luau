-- LocalScript
-- Coloque em: StarterPlayer > StarterPlayerScripts
print("[Marte] script iniciou")

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local okCapture, CaptureService = pcall(function()
	return game:GetService("CaptureService")
end)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local descarregado = false
local conexoes = {}

local function registrarConexao(conn)
	table.insert(conexoes, conn)
	return conn
end

local abaAtual = "aimbot"
local aimbotAtivo = false
local segurandoM2 = false
local alvoSelecionado = nil
local filtro = ""
local menuAberto = false
local modoLista = "players"
local modoMaisProximo = false
local ignorarTime = false
local modoEditarTime = false
local modoBlacklist = false

-- Configurações de FOV, Wall Check e Stream Spoof
local fovAtivo = false
local fovRaio = 120
local FOV_MIN = 20
local FOV_MAX = 500
local FOV_PASSO = 15

local wallCheckAtivo = false
local streamSpoof = false
local capturaEmAndamento = false

-- Configurações da aba Misc
local velocidadeAtiva = false
local velocidadeValor = 32
local VEL_MIN, VEL_MAX, VEL_PASSO = 1, 300, 4

local puloAtivo = false
local puloValor = 80
local PULO_MIN, PULO_MAX, PULO_PASSO = 10, 400, 10

local girarAtivo = false
local girarValor = 15
local GIRAR_MIN, GIRAR_MAX, GIRAR_PASSO = 1, 100, 5

local dashAtivo = false
local dashValor = 90
local DASH_MIN, DASH_MAX, DASH_PASSO = 20, 400, 10
local ultimoDash = 0
local DASH_COOLDOWN = 0.35

local espAtivo = false
local espDistancia = 300
local ESP_MIN, ESP_MAX, ESP_PASSO = 25, 2000, 50
local espLinhas = {}

local killAuraAtivo = false
local killAuraAlcance = 25
local KA_MIN, KA_MAX, KA_PASSO = 5, 150, 5
local ultimoKillAura = 0
local KA_COOLDOWN = 0.20

local antiStunAtivo = false

local autoFugaAtivo = false
local autoFugaPorcentagem = 30
local FUGA_MIN, FUGA_MAX, FUGA_PASSO = 10, 80, 5
local autoFugaAltura = 260
local ALTURA_MIN, ALTURA_MAX, ALTURA_PASSO = 50, 1500, 25
local fugindoPorVida = false
local posicaoAntesFuga = nil

local hitboxAtiva = false
local hitboxTamanho = 12
local HITBOX_MIN, HITBOX_MAX, HITBOX_PASSO = 4, 50, 2
local hitboxOriginais = {}

local rayPunchAtivo = false
local rayPunchAlcance = 60
local RP_MIN, RP_MAX, RP_PASSO = 15, 300, 10
local ultimoRayPunch = 0
local RP_COOLDOWN = 0.25

local keyValidada = false
local keyExpiraEm = 0
local SEGREDO_MARTE = "M4RT3_G3R4D0R_K3Y_2026_#9X7Q"
local keyGui
local keyStatus

local blacklist = {}
local timeAliados = {}

-- Paleta Verde + Azul
local VERDE_NEON = Color3.fromRGB(45, 225, 130)
local VERDE_HOVER = Color3.fromRGB(80, 245, 155)
local AZUL_NEON = Color3.fromRGB(45, 150, 255)
local AZUL_HOVER = Color3.fromRGB(75, 175, 255)
local AZUL_FUNDO = Color3.fromRGB(12, 26, 48)
local FUNDO_ESCURO = Color3.fromRGB(8, 18, 32)
local BORDA_NEUTRA = Color3.fromRGB(35, 95, 125)
local TEXTO_CLARO = Color3.fromRGB(235, 255, 248)
local TEXTO_ESCURO = Color3.fromRGB(6, 18, 28)
local VERMELHO = Color3.fromRGB(185, 45, 55)

-- Coloque aqui o Asset ID da imagem da NASA após subir no Roblox Studio / Creator Hub
local IMAGEM_FUNDO_ID = "rbxassetid://COLOQUE_SEU_ID_AQUI"

---------------------------------------------------------------------
-- Círculo de FOV + Overlay de ESP Esqueleto
---------------------------------------------------------------------
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "MarteFOV"
fovGui.IgnoreGuiInset = true
fovGui.ResetOnSpawn = false
fovGui.DisplayOrder = 5
fovGui.Parent = player:WaitForChild("PlayerGui")

local fovCirculo = Instance.new("Frame")
fovCirculo.Name = "CirculoFOV"
fovCirculo.AnchorPoint = Vector2.new(0.5, 0.5)
fovCirculo.Position = UDim2.fromScale(0.5, 0.5)
fovCirculo.Size = UDim2.fromOffset(fovRaio * 2, fovRaio * 2)
fovCirculo.BackgroundTransparency = 1
fovCirculo.Visible = false
fovCirculo.Parent = fovGui
Instance.new("UICorner", fovCirculo).CornerRadius = UDim.new(1, 0)

local fovStroke = Instance.new("UIStroke", fovCirculo)
fovStroke.Thickness = 1.5
fovStroke.Color = VERDE_NEON
fovStroke.Transparency = 0.2

local espGui = Instance.new("ScreenGui")
espGui.Name = "MarteESPSkeleton"
espGui.IgnoreGuiInset = true
espGui.ResetOnSpawn = false
espGui.DisplayOrder = 4
espGui.Enabled = false
espGui.Parent = player:WaitForChild("PlayerGui")

---------------------------------------------------------------------
-- GUI Principal
---------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "MarteMenu"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 562)
frame.Position = UDim2.new(0.5, -140, 0.5, -281)
frame.BackgroundColor3 = Color3.new(1, 1, 1)
frame.BackgroundTransparency = 0.15
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

local fundoGradiente = Instance.new("UIGradient", frame)
fundoGradiente.Color = ColorSequence.new(Color3.fromRGB(10, 48, 38), Color3.fromRGB(8, 22, 54))
fundoGradiente.Rotation = 90

-- Imagem de fundo (NASA)
local fundoImagem = Instance.new("ImageLabel")
fundoImagem.Name = "FundoImagem"
fundoImagem.Size = UDim2.fromScale(1, 1)
fundoImagem.Position = UDim2.fromScale(0, 0)
fundoImagem.BackgroundTransparency = 1
fundoImagem.Image = IMAGEM_FUNDO_ID
fundoImagem.ImageTransparency = 0.72
fundoImagem.ScaleType = Enum.ScaleType.Fit
fundoImagem.ZIndex = 1
fundoImagem.Parent = frame
Instance.new("UICorner", fundoImagem).CornerRadius = UDim.new(0, 14)

local borda = Instance.new("UIStroke", frame)
borda.Thickness = 3
borda.Color = Color3.new(1, 1, 1)
borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local bordaGradiente = Instance.new("UIGradient", borda)
bordaGradiente.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, VERDE_NEON),
	ColorSequenceKeypoint.new(0.35, AZUL_NEON),
	ColorSequenceKeypoint.new(0.5, FUNDO_ESCURO),
	ColorSequenceKeypoint.new(0.65, AZUL_NEON),
	ColorSequenceKeypoint.new(1, VERDE_NEON),
})

local escala = Instance.new("UIScale", frame)
escala.Scale = 0.6

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, 0, 0, 34)
titulo.BackgroundTransparency = 1
titulo.Text = "🛸 MARTE MENU 👽"
titulo.TextColor3 = VERDE_NEON
titulo.Font = Enum.Font.GothamBlack
titulo.TextSize = 17
titulo.ZIndex = 2
titulo.Parent = frame

local tituloBorda = Instance.new("UIStroke", titulo)
tituloBorda.Thickness = 1.5
tituloBorda.Color = TEXTO_ESCURO

-- Barra de Abas
local barraAbas = Instance.new("Frame")
barraAbas.Size = UDim2.new(1, -24, 0, 26)
barraAbas.Position = UDim2.fromOffset(12, 36)
barraAbas.BackgroundTransparency = 1
barraAbas.ZIndex = 2
barraAbas.Parent = frame
local layoutAbas = Instance.new("UIListLayout", barraAbas)
layoutAbas.FillDirection = Enum.FillDirection.Horizontal
layoutAbas.HorizontalAlignment = Enum.HorizontalAlignment.Center
layoutAbas.Padding = UDim.new(0, 6)

local function criarBotaoAba(texto)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.5, -3, 1, 0)
	b.BackgroundColor3 = AZUL_FUNDO
	b.BackgroundTransparency = 0.15
	b.Text = texto
	b.TextColor3 = TEXTO_CLARO
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.AutoButtonColor = false
	b.ZIndex = 2
	b.Parent = barraAbas
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local s = Instance.new("UIStroke", b)
	s.Thickness = 1.5
	s.Color = BORDA_NEUTRA
	s.Transparency = 0.25
	return b, s
end

local abaBotaoAimbot, strokeAbaAimbot = criarBotaoAba("🛸 AIMBOT")
local abaBotaoMisc, strokeAbaMisc = criarBotaoAba("👾 MISC")

-- Containers das páginas
local paginaAimbot = Instance.new("Frame")
paginaAimbot.Size = UDim2.new(1, 0, 1, -108)
paginaAimbot.Position = UDim2.fromOffset(0, 66)
paginaAimbot.BackgroundTransparency = 1
paginaAimbot.Visible = true
paginaAimbot.ZIndex = 2
paginaAimbot.Parent = frame

local paginaMisc = Instance.new("ScrollingFrame")
paginaMisc.Size = UDim2.new(1, 0, 1, -108)
paginaMisc.Position = UDim2.fromOffset(0, 66)
paginaMisc.BackgroundTransparency = 1
paginaMisc.BorderSizePixel = 0
paginaMisc.ScrollBarThickness = 4
paginaMisc.ScrollBarImageColor3 = VERDE_NEON
paginaMisc.CanvasSize = UDim2.new()
paginaMisc.AutomaticCanvasSize = Enum.AutomaticSize.Y
paginaMisc.Visible = false
paginaMisc.ZIndex = 2
paginaMisc.Parent = frame
local padMisc = Instance.new("UIPadding", paginaMisc)
padMisc.PaddingBottom = UDim.new(0, 10)

local function selecionarAba(nome)
	abaAtual = nome
	local emAimbot = (nome == "aimbot")
	paginaAimbot.Visible = emAimbot
	paginaMisc.Visible = not emAimbot

	TweenService:Create(abaBotaoAimbot, TweenInfo.new(0.2), {
		BackgroundColor3 = emAimbot and VERDE_NEON or AZUL_FUNDO,
		TextColor3 = emAimbot and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeAbaAimbot.Color = emAimbot and VERDE_NEON or BORDA_NEUTRA

	TweenService:Create(abaBotaoMisc, TweenInfo.new(0.2), {
		BackgroundColor3 = (not emAimbot) and AZUL_NEON or AZUL_FUNDO,
		TextColor3 = (not emAimbot) and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeAbaMisc.Color = (not emAimbot) and AZUL_NEON or BORDA_NEUTRA
end

abaBotaoAimbot.MouseButton1Click:Connect(function() selecionarAba("aimbot") end)
abaBotaoMisc.MouseButton1Click:Connect(function() selecionarAba("misc") end)
selecionarAba("aimbot")

-- Botão Descarregar (fixo no rodapé)
local botaoDescarregar = Instance.new("TextButton")
botaoDescarregar.Size = UDim2.new(1, -24, 0, 28)
botaoDescarregar.Position = UDim2.fromOffset(12, 524)
botaoDescarregar.BackgroundColor3 = VERMELHO
botaoDescarregar.BackgroundTransparency = 0.15
botaoDescarregar.Text = "👾 DESCARREGAR SCRIPT"
botaoDescarregar.TextColor3 = TEXTO_CLARO
botaoDescarregar.Font = Enum.Font.GothamBold
botaoDescarregar.TextSize = 12
botaoDescarregar.AutoButtonColor = false
botaoDescarregar.ZIndex = 2
botaoDescarregar.Parent = frame
Instance.new("UICorner", botaoDescarregar).CornerRadius = UDim.new(0, 8)
local strokeDescarregar = Instance.new("UIStroke", botaoDescarregar)
strokeDescarregar.Thickness = 1.5
strokeDescarregar.Color = Color3.fromRGB(220, 70, 80)
strokeDescarregar.Transparency = 0.2

---------------------------------------------------------------------
-- Conteúdo da Aba AIMBOT
---------------------------------------------------------------------
local botaoAimbot = Instance.new("TextButton")
botaoAimbot.Size = UDim2.new(1, -24, 0, 38)
botaoAimbot.Position = UDim2.fromOffset(12, 2)
botaoAimbot.BackgroundColor3 = AZUL_FUNDO
botaoAimbot.BackgroundTransparency = 0.1
botaoAimbot.Text = "Aimbot (M2): DESATIVADO"
botaoAimbot.TextColor3 = TEXTO_CLARO
botaoAimbot.Font = Enum.Font.GothamBold
botaoAimbot.TextSize = 14
botaoAimbot.AutoButtonColor = false
botaoAimbot.ZIndex = 2
botaoAimbot.Parent = paginaAimbot
Instance.new("UICorner", botaoAimbot).CornerRadius = UDim.new(0, 10)

local botaoBorda = Instance.new("UIStroke", botaoAimbot)
botaoBorda.Thickness = 2
botaoBorda.Color = BORDA_NEUTRA

local lista = Instance.new("ScrollingFrame")
lista.Size = UDim2.new(1, -24, 0, 200)
lista.Position = UDim2.fromOffset(12, 48)
lista.BackgroundColor3 = FUNDO_ESCURO
lista.BackgroundTransparency = 0.22
lista.BorderSizePixel = 0
lista.ScrollBarThickness = 4
lista.ScrollBarImageColor3 = VERDE_NEON
lista.CanvasSize = UDim2.new()
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.ZIndex = 2
lista.Parent = paginaAimbot
Instance.new("UICorner", lista).CornerRadius = UDim.new(0, 10)

local listaBorda = Instance.new("UIStroke", lista)
listaBorda.Thickness = 1.5
listaBorda.Color = AZUL_NEON
listaBorda.Transparency = 0.35

local layout = Instance.new("UIListLayout", lista)
layout.Padding = UDim.new(0, 3)

local padding = Instance.new("UIPadding", lista)
padding.PaddingTop = UDim.new(0, 4)
padding.PaddingLeft = UDim.new(0, 4)
padding.PaddingRight = UDim.new(0, 4)

local busca = Instance.new("TextBox")
busca.Size = UDim2.new(1, -24, 0, 34)
busca.Position = UDim2.fromOffset(12, 258)
busca.BackgroundColor3 = FUNDO_ESCURO
busca.BackgroundTransparency = 0.22
busca.PlaceholderText = "🤓 Pesquisar player..."
busca.Text = ""
busca.TextColor3 = TEXTO_CLARO
busca.PlaceholderColor3 = Color3.fromRGB(130, 175, 190)
busca.Font = Enum.Font.Gotham
busca.TextSize = 14
busca.ClearTextOnFocus = false
busca.ZIndex = 2
busca.Parent = paginaAimbot
Instance.new("UICorner", busca).CornerRadius = UDim.new(0, 10)

local buscaBorda = Instance.new("UIStroke", busca)
buscaBorda.Thickness = 1.5
buscaBorda.Color = BORDA_NEUTRA
buscaBorda.Transparency = 0.25

local linha1 = Instance.new("Frame")
linha1.Size = UDim2.new(1, -24, 0, 30)
linha1.Position = UDim2.fromOffset(12, 298)
linha1.BackgroundTransparency = 1
linha1.ZIndex = 2
linha1.Parent = paginaAimbot
local layout1 = Instance.new("UIListLayout", linha1)
layout1.FillDirection = Enum.FillDirection.Horizontal
layout1.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout1.Padding = UDim.new(0, 4)

local linha2 = Instance.new("Frame")
linha2.Size = UDim2.new(1, -24, 0, 30)
linha2.Position = UDim2.fromOffset(12, 334)
linha2.BackgroundTransparency = 1
linha2.ZIndex = 2
linha2.Parent = paginaAimbot
local layout2 = Instance.new("UIListLayout", linha2)
layout2.FillDirection = Enum.FillDirection.Horizontal
layout2.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout2.Padding = UDim.new(0, 4)

local linha3 = Instance.new("Frame")
linha3.Size = UDim2.new(1, -24, 0, 32)
linha3.Position = UDim2.fromOffset(12, 370)
linha3.BackgroundTransparency = 1
linha3.ZIndex = 2
linha3.Parent = paginaAimbot
local layout3 = Instance.new("UIListLayout", linha3)
layout3.FillDirection = Enum.FillDirection.Horizontal
layout3.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout3.Padding = UDim.new(0, 4)

local linha4 = Instance.new("Frame")
linha4.Size = UDim2.new(1, -24, 0, 30)
linha4.Position = UDim2.fromOffset(12, 408)
linha4.BackgroundTransparency = 1
linha4.ZIndex = 2
linha4.Parent = paginaAimbot
local layout4 = Instance.new("UIListLayout", linha4)
layout4.FillDirection = Enum.FillDirection.Horizontal
layout4.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout4.Padding = UDim.new(0, 4)

print("[Marte] gui + frame OK")

local atualizarLista
local restaurarHitboxes
local botoesModo = {}

local function chaveTime(modelo, pObj)
	local p = pObj or (modelo and Players:GetPlayerFromCharacter(modelo))
	if p then
		return "U:" .. tostring(p.UserId)
	end
	return modelo
end

local function estaNoMeuTime(modelo, pObj)
	local chave = chaveTime(modelo, pObj)
	if not chave then return false end
	return timeAliados[chave] == true
end

local function toggleMeuTime(modelo, pObj)
	local chave = chaveTime(modelo, pObj)
	if not chave then return false end
	if timeAliados[chave] then
		timeAliados[chave] = nil
		return false
	else
		timeAliados[chave] = true
		return true
	end
end

local function sincronizarVisibilidade()
	if descarregado then return end
	local ocultar = streamSpoof or capturaEmAndamento
	fovCirculo.Visible = fovAtivo and (not ocultar)
	espGui.Enabled = espAtivo and (not ocultar)
	if ocultar then
		gui.Enabled = false
	else
		gui.Enabled = menuAberto
	end
end

local function criarBotaoModo(texto, modo, largura, parent)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(largura, -3, 1, 0)
	b.BackgroundColor3 = AZUL_FUNDO
	b.BackgroundTransparency = 0.15
	b.Text = texto
	b.TextColor3 = TEXTO_CLARO
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.AutoButtonColor = false
	b.ZIndex = 2
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", b)
	stroke.Thickness = 1.5
	stroke.Color = BORDA_NEUTRA
	stroke.Transparency = 0.25

	b.MouseButton1Click:Connect(function()
		modoLista = modo
		alvoSelecionado = nil
		busca.PlaceholderText = modo == "npc" and "🤓 Pesquisar NPC..." or "🤓 Pesquisar player..."
		filtro = busca.Text:lower()
		for _, child in ipairs(botoesModo) do
			if child.button and child.button.Parent then
				local ativo = child.button == b
				TweenService:Create(child.button, TweenInfo.new(0.2), {
					BackgroundColor3 = ativo and VERDE_NEON or AZUL_FUNDO,
					TextColor3 = ativo and TEXTO_ESCURO or TEXTO_CLARO,
				}):Play()
				local s = child.button:FindFirstChildOfClass("UIStroke")
				if s then s.Color = ativo and VERDE_NEON or BORDA_NEUTRA end
			end
		end
		if atualizarLista then atualizarLista(true) end
	end)
	table.insert(botoesModo, { button = b, modo = modo })
	return b
end

local botaoPlayers = criarBotaoModo("👽 PLAYERS", "players", 0.36, linha1)
local botaoNPC = criarBotaoModo("👾 NPC", "npc", 0.30, linha1)

local botaoProximo = Instance.new("TextButton")
botaoProximo.Size = UDim2.new(0.34, -3, 1, 0)
botaoProximo.BackgroundColor3 = AZUL_FUNDO
botaoProximo.BackgroundTransparency = 0.15
botaoProximo.Text = "🛸 PERTO"
botaoProximo.TextColor3 = TEXTO_CLARO
botaoProximo.Font = Enum.Font.GothamBold
botaoProximo.TextSize = 12
botaoProximo.AutoButtonColor = false
botaoProximo.ZIndex = 2
botaoProximo.Parent = linha1
Instance.new("UICorner", botaoProximo).CornerRadius = UDim.new(0, 8)

local strokeProximo = Instance.new("UIStroke", botaoProximo)
strokeProximo.Thickness = 1.5
strokeProximo.Color = BORDA_NEUTRA
strokeProximo.Transparency = 0.25

botaoProximo.MouseButton1Click:Connect(function()
	modoMaisProximo = not modoMaisProximo
	botaoProximo.Text = modoMaisProximo and "🛸 PERTO 👽" or "🛸 PERTO"
	TweenService:Create(botaoProximo, TweenInfo.new(0.2), {
		BackgroundColor3 = modoMaisProximo and VERDE_NEON or AZUL_FUNDO,
		TextColor3 = modoMaisProximo and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeProximo.Color = modoMaisProximo and VERDE_NEON or BORDA_NEUTRA
end)

-- Linha 2: Time + Editar Time + Blacklist
local botaoTime = Instance.new("TextButton")
botaoTime.Size = UDim2.new(0.38, -3, 1, 0)
botaoTime.BackgroundColor3 = AZUL_FUNDO
botaoTime.BackgroundTransparency = 0.15
botaoTime.Text = "🤓 TIME: OFF"
botaoTime.TextColor3 = TEXTO_CLARO
botaoTime.Font = Enum.Font.GothamBold
botaoTime.TextSize = 11
botaoTime.AutoButtonColor = false
botaoTime.ZIndex = 2
botaoTime.Parent = linha2
Instance.new("UICorner", botaoTime).CornerRadius = UDim.new(0, 8)

local strokeTime = Instance.new("UIStroke", botaoTime)
strokeTime.Thickness = 1.5
strokeTime.Color = BORDA_NEUTRA
strokeTime.Transparency = 0.25

local botaoEditarTime = Instance.new("TextButton")
botaoEditarTime.Size = UDim2.new(0.32, -3, 1, 0)
botaoEditarTime.BackgroundColor3 = AZUL_FUNDO
botaoEditarTime.BackgroundTransparency = 0.15
botaoEditarTime.Text = "🥸 +TIME"
botaoEditarTime.TextColor3 = TEXTO_CLARO
botaoEditarTime.Font = Enum.Font.GothamBold
botaoEditarTime.TextSize = 11
botaoEditarTime.AutoButtonColor = false
botaoEditarTime.ZIndex = 2
botaoEditarTime.Parent = linha2
Instance.new("UICorner", botaoEditarTime).CornerRadius = UDim.new(0, 8)

local strokeEditarTime = Instance.new("UIStroke", botaoEditarTime)
strokeEditarTime.Thickness = 1.5
strokeEditarTime.Color = BORDA_NEUTRA
strokeEditarTime.Transparency = 0.25

local botaoBlacklist = Instance.new("TextButton")
botaoBlacklist.Size = UDim2.new(0.30, -3, 1, 0)
botaoBlacklist.BackgroundColor3 = AZUL_FUNDO
botaoBlacklist.BackgroundTransparency = 0.15
botaoBlacklist.Text = "👾 BLACK"
botaoBlacklist.TextColor3 = TEXTO_CLARO
botaoBlacklist.Font = Enum.Font.GothamBold
botaoBlacklist.TextSize = 11
botaoBlacklist.AutoButtonColor = false
botaoBlacklist.ZIndex = 2
botaoBlacklist.Parent = linha2
Instance.new("UICorner", botaoBlacklist).CornerRadius = UDim.new(0, 8)

local strokeBlacklist = Instance.new("UIStroke", botaoBlacklist)
strokeBlacklist.Thickness = 1.5
strokeBlacklist.Color = BORDA_NEUTRA
strokeBlacklist.Transparency = 0.25

local function atualizarVisualBotoesEdicao()
	if modoEditarTime then
		botaoEditarTime.Text = "🥸 EDIT..."
		TweenService:Create(botaoEditarTime, TweenInfo.new(0.2), {
			BackgroundColor3 = AZUL_NEON,
			TextColor3 = TEXTO_ESCURO,
		}):Play()
		strokeEditarTime.Color = AZUL_NEON
	else
		botaoEditarTime.Text = "🥸 +TIME"
		TweenService:Create(botaoEditarTime, TweenInfo.new(0.2), {
			BackgroundColor3 = AZUL_FUNDO,
			TextColor3 = TEXTO_CLARO,
		}):Play()
		strokeEditarTime.Color = BORDA_NEUTRA
	end

	if modoBlacklist then
		botaoBlacklist.Text = "👾 EDIT..."
		TweenService:Create(botaoBlacklist, TweenInfo.new(0.2), {
			BackgroundColor3 = VERMELHO,
			TextColor3 = TEXTO_CLARO,
		}):Play()
		strokeBlacklist.Color = VERMELHO
	else
		botaoBlacklist.Text = "👾 BLACK"
		TweenService:Create(botaoBlacklist, TweenInfo.new(0.2), {
			BackgroundColor3 = AZUL_FUNDO,
			TextColor3 = TEXTO_CLARO,
		}):Play()
		strokeBlacklist.Color = BORDA_NEUTRA
	end
end

botaoTime.MouseButton1Click:Connect(function()
	ignorarTime = not ignorarTime
	botaoTime.Text = ignorarTime and "🤓 TIME: ON" or "🤓 TIME: OFF"
	TweenService:Create(botaoTime, TweenInfo.new(0.2), {
		BackgroundColor3 = ignorarTime and VERDE_NEON or AZUL_FUNDO,
		TextColor3 = ignorarTime and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeTime.Color = ignorarTime and VERDE_NEON or BORDA_NEUTRA
	if atualizarLista then
		atualizarLista(true)
	end
end)

botaoEditarTime.MouseButton1Click:Connect(function()
	modoEditarTime = not modoEditarTime
	if modoEditarTime then
		modoBlacklist = false
	end
	atualizarVisualBotoesEdicao()
	if atualizarLista then atualizarLista(true) end
end)

botaoBlacklist.MouseButton1Click:Connect(function()
	modoBlacklist = not modoBlacklist
	if modoBlacklist then
		modoEditarTime = false
	end
	atualizarVisualBotoesEdicao()
	if atualizarLista then atualizarLista(true) end
end)

-- Helper para criar linha de controle numérico (Toggle + - + Valor + +)
local function criarControleNumerico(parent, yPos, textoOff, textoOn, valorInicial, minVal, maxVal, passo, onToggle, onChange)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -24, 0, 34)
	row.Position = UDim2.fromOffset(12, yPos)
	row.BackgroundTransparency = 1
	row.ZIndex = 2
	row.Parent = parent
	local rl = Instance.new("UIListLayout", row)
	rl.FillDirection = Enum.FillDirection.Horizontal
	rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rl.Padding = UDim.new(0, 4)

	local ativo = false
	local valor = valorInicial

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.52, -3, 1, 0)
	btn.BackgroundColor3 = AZUL_FUNDO
	btn.BackgroundTransparency = 0.15
	btn.Text = textoOff
	btn.TextColor3 = TEXTO_CLARO
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.AutoButtonColor = false
	btn.ZIndex = 2
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local sBtn = Instance.new("UIStroke", btn)
	sBtn.Thickness = 1.5
	sBtn.Color = BORDA_NEUTRA
	sBtn.Transparency = 0.25

	local menos = Instance.new("TextButton")
	menos.Size = UDim2.new(0.14, -3, 1, 0)
	menos.BackgroundColor3 = AZUL_FUNDO
	menos.BackgroundTransparency = 0.15
	menos.Text = "-"
	menos.TextColor3 = TEXTO_CLARO
	menos.Font = Enum.Font.GothamBlack
	menos.TextSize = 15
	menos.AutoButtonColor = false
	menos.ZIndex = 2
	menos.Parent = row
	Instance.new("UICorner", menos).CornerRadius = UDim.new(0, 8)
	local sMenos = Instance.new("UIStroke", menos)
	sMenos.Thickness = 1.5
	sMenos.Color = BORDA_NEUTRA
	sMenos.Transparency = 0.25

	local caixa = Instance.new("TextBox")
	caixa.Size = UDim2.new(0.20, -3, 1, 0)
	caixa.BackgroundColor3 = FUNDO_ESCURO
	caixa.BackgroundTransparency = 0.2
	caixa.Text = tostring(valor)
	caixa.TextColor3 = TEXTO_CLARO
	caixa.Font = Enum.Font.GothamBold
	caixa.TextSize = 12
	caixa.ClearTextOnFocus = false
	caixa.ZIndex = 2
	caixa.Parent = row
	Instance.new("UICorner", caixa).CornerRadius = UDim.new(0, 8)
	local sCaixa = Instance.new("UIStroke", caixa)
	sCaixa.Thickness = 1.5
	sCaixa.Color = BORDA_NEUTRA
	sCaixa.Transparency = 0.25

	local mais = Instance.new("TextButton")
	mais.Size = UDim2.new(0.14, -3, 1, 0)
	mais.BackgroundColor3 = AZUL_FUNDO
	mais.BackgroundTransparency = 0.15
	mais.Text = "+"
	mais.TextColor3 = TEXTO_CLARO
	mais.Font = Enum.Font.GothamBlack
	mais.TextSize = 15
	mais.AutoButtonColor = false
	mais.ZIndex = 2
	mais.Parent = row
	Instance.new("UICorner", mais).CornerRadius = UDim.new(0, 8)
	local sMais = Instance.new("UIStroke", mais)
	sMais.Thickness = 1.5
	sMais.Color = BORDA_NEUTRA
	sMais.Transparency = 0.25

	local function setValor(v)
		valor = math.clamp(math.round(v), minVal, maxVal)
		caixa.Text = tostring(valor)
		onChange(valor)
	end

	btn.MouseButton1Click:Connect(function()
		ativo = not ativo
		btn.Text = ativo and textoOn or textoOff
		TweenService:Create(btn, TweenInfo.new(0.2), {
			BackgroundColor3 = ativo and VERDE_NEON or AZUL_FUNDO,
			TextColor3 = ativo and TEXTO_ESCURO or TEXTO_CLARO,
		}):Play()
		sBtn.Color = ativo and VERDE_NEON or BORDA_NEUTRA
		onToggle(ativo)
	end)

	menos.MouseButton1Click:Connect(function() setValor(valor - passo) end)
	mais.MouseButton1Click:Connect(function() setValor(valor + passo) end)
	caixa.FocusLost:Connect(function()
		local n = tonumber(caixa.Text)
		if n then setValor(n) else caixa.Text = tostring(valor) end
	end)
end

-- Linha 3: Controles de FOV
local botaoFOV = Instance.new("TextButton")
botaoFOV.Size = UDim2.new(0.52, -3, 1, 0)
botaoFOV.BackgroundColor3 = AZUL_FUNDO
botaoFOV.BackgroundTransparency = 0.15
botaoFOV.Text = "🛸 FOV: OFF"
botaoFOV.TextColor3 = TEXTO_CLARO
botaoFOV.Font = Enum.Font.GothamBold
botaoFOV.TextSize = 12
botaoFOV.AutoButtonColor = false
botaoFOV.ZIndex = 2
botaoFOV.Parent = linha3
Instance.new("UICorner", botaoFOV).CornerRadius = UDim.new(0, 8)

local strokeFOV = Instance.new("UIStroke", botaoFOV)
strokeFOV.Thickness = 1.5
strokeFOV.Color = BORDA_NEUTRA
strokeFOV.Transparency = 0.25

local botaoFOVMenos = Instance.new("TextButton")
botaoFOVMenos.Size = UDim2.new(0.14, -3, 1, 0)
botaoFOVMenos.BackgroundColor3 = AZUL_FUNDO
botaoFOVMenos.BackgroundTransparency = 0.15
botaoFOVMenos.Text = "-"
botaoFOVMenos.TextColor3 = TEXTO_CLARO
botaoFOVMenos.Font = Enum.Font.GothamBlack
botaoFOVMenos.TextSize = 15
botaoFOVMenos.AutoButtonColor = false
botaoFOVMenos.ZIndex = 2
botaoFOVMenos.Parent = linha3
Instance.new("UICorner", botaoFOVMenos).CornerRadius = UDim.new(0, 8)
local strokeMenos = Instance.new("UIStroke", botaoFOVMenos)
strokeMenos.Thickness = 1.5
strokeMenos.Color = BORDA_NEUTRA
strokeMenos.Transparency = 0.25

local caixaFOV = Instance.new("TextBox")
caixaFOV.Size = UDim2.new(0.20, -3, 1, 0)
caixaFOV.BackgroundColor3 = FUNDO_ESCURO
caixaFOV.BackgroundTransparency = 0.2
caixaFOV.Text = tostring(fovRaio)
caixaFOV.TextColor3 = TEXTO_CLARO
caixaFOV.Font = Enum.Font.GothamBold
caixaFOV.TextSize = 12
caixaFOV.ClearTextOnFocus = false
caixaFOV.ZIndex = 2
caixaFOV.Parent = linha3
Instance.new("UICorner", caixaFOV).CornerRadius = UDim.new(0, 8)
local strokeCaixaFOV = Instance.new("UIStroke", caixaFOV)
strokeCaixaFOV.Thickness = 1.5
strokeCaixaFOV.Color = BORDA_NEUTRA
strokeCaixaFOV.Transparency = 0.25

local botaoFOVMais = Instance.new("TextButton")
botaoFOVMais.Size = UDim2.new(0.14, -3, 1, 0)
botaoFOVMais.BackgroundColor3 = AZUL_FUNDO
botaoFOVMais.BackgroundTransparency = 0.15
botaoFOVMais.Text = "+"
botaoFOVMais.TextColor3 = TEXTO_CLARO
botaoFOVMais.Font = Enum.Font.GothamBlack
botaoFOVMais.TextSize = 15
botaoFOVMais.AutoButtonColor = false
botaoFOVMais.ZIndex = 2
botaoFOVMais.Parent = linha3
Instance.new("UICorner", botaoFOVMais).CornerRadius = UDim.new(0, 8)
local strokeMais = Instance.new("UIStroke", botaoFOVMais)
strokeMais.Thickness = 1.5
strokeMais.Color = BORDA_NEUTRA
strokeMais.Transparency = 0.25

local function atualizarFOVVisual(novoRaio)
	fovRaio = math.clamp(math.round(novoRaio), FOV_MIN, FOV_MAX)
	caixaFOV.Text = tostring(fovRaio)
	fovCirculo.Size = UDim2.fromOffset(fovRaio * 2, fovRaio * 2)
	sincronizarVisibilidade()
end

botaoFOV.MouseButton1Click:Connect(function()
	fovAtivo = not fovAtivo
	botaoFOV.Text = fovAtivo and "🛸 FOV: ON" or "🛸 FOV: OFF"
	TweenService:Create(botaoFOV, TweenInfo.new(0.2), {
		BackgroundColor3 = fovAtivo and VERDE_NEON or AZUL_FUNDO,
		TextColor3 = fovAtivo and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeFOV.Color = fovAtivo and VERDE_NEON or BORDA_NEUTRA
	sincronizarVisibilidade()
end)

botaoFOVMenos.MouseButton1Click:Connect(function()
	atualizarFOVVisual(fovRaio - FOV_PASSO)
end)

botaoFOVMais.MouseButton1Click:Connect(function()
	atualizarFOVVisual(fovRaio + FOV_PASSO)
end)

caixaFOV.FocusLost:Connect(function()
	local n = tonumber(caixaFOV.Text)
	if n then
		atualizarFOVVisual(n)
	else
		caixaFOV.Text = tostring(fovRaio)
	end
end)

-- Linha 4: Wall Check + Stream Spoof
local botaoParede = Instance.new("TextButton")
botaoParede.Size = UDim2.new(0.50, -3, 1, 0)
botaoParede.BackgroundColor3 = AZUL_FUNDO
botaoParede.BackgroundTransparency = 0.15
botaoParede.Text = "👽 PAREDE: OFF"
botaoParede.TextColor3 = TEXTO_CLARO
botaoParede.Font = Enum.Font.GothamBold
botaoParede.TextSize = 12
botaoParede.AutoButtonColor = false
botaoParede.ZIndex = 2
botaoParede.Parent = linha4
Instance.new("UICorner", botaoParede).CornerRadius = UDim.new(0, 8)
local strokeParede = Instance.new("UIStroke", botaoParede)
strokeParede.Thickness = 1.5
strokeParede.Color = BORDA_NEUTRA
strokeParede.Transparency = 0.25

botaoParede.MouseButton1Click:Connect(function()
	wallCheckAtivo = not wallCheckAtivo
	botaoParede.Text = wallCheckAtivo and "👽 PAREDE: ON" or "👽 PAREDE: OFF"
	TweenService:Create(botaoParede, TweenInfo.new(0.2), {
		BackgroundColor3 = wallCheckAtivo and VERDE_NEON or AZUL_FUNDO,
		TextColor3 = wallCheckAtivo and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeParede.Color = wallCheckAtivo and VERDE_NEON or BORDA_NEUTRA
end)

local botaoStream = Instance.new("TextButton")
botaoStream.Size = UDim2.new(0.50, -3, 1, 0)
botaoStream.BackgroundColor3 = AZUL_FUNDO
botaoStream.BackgroundTransparency = 0.15
botaoStream.Text = "🥸 STREAM: OFF"
botaoStream.TextColor3 = TEXTO_CLARO
botaoStream.Font = Enum.Font.GothamBold
botaoStream.TextSize = 12
botaoStream.AutoButtonColor = false
botaoStream.ZIndex = 2
botaoStream.Parent = linha4
Instance.new("UICorner", botaoStream).CornerRadius = UDim.new(0, 8)
local strokeStream = Instance.new("UIStroke", botaoStream)
strokeStream.Thickness = 1.5
strokeStream.Color = BORDA_NEUTRA
strokeStream.Transparency = 0.25

local function setStreamSpoof(ativo)
	if descarregado then return end
	streamSpoof = ativo
	botaoStream.Text = streamSpoof and "🥸 STREAM: ON" or "🥸 STREAM: OFF"
	TweenService:Create(botaoStream, TweenInfo.new(0.2), {
		BackgroundColor3 = streamSpoof and AZUL_NEON or AZUL_FUNDO,
		TextColor3 = streamSpoof and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeStream.Color = streamSpoof and AZUL_NEON or BORDA_NEUTRA
	if streamSpoof then
		menuAberto = false
	end
	sincronizarVisibilidade()
end

botaoStream.MouseButton1Click:Connect(function()
	setStreamSpoof(not streamSpoof)
end)

if okCapture and CaptureService then
	pcall(function()
		registrarConexao(CaptureService.CaptureBegan:Connect(function()
			capturaEmAndamento = true
			sincronizarVisibilidade()
		end))
		registrarConexao(CaptureService.CaptureEnded:Connect(function()
			capturaEmAndamento = false
			sincronizarVisibilidade()
		end))
	end)
end

TweenService:Create(botaoPlayers, TweenInfo.new(0.2), {
	BackgroundColor3 = VERDE_NEON, TextColor3 = TEXTO_ESCURO,
}):Play()
local strokePlayers = botaoPlayers:FindFirstChildOfClass("UIStroke")
if strokePlayers then strokePlayers.Color = VERDE_NEON end

---------------------------------------------------------------------
-- Conteúdo da Aba MISC
---------------------------------------------------------------------
local infoMisc = Instance.new("TextLabel")
infoMisc.Size = UDim2.new(1, -24, 0, 26)
infoMisc.Position = UDim2.fromOffset(12, 8)
infoMisc.BackgroundTransparency = 1
infoMisc.Text = "🛸 CONFIGURAÇÕES DE MOVIMENTO & ESP"
infoMisc.TextColor3 = AZUL_NEON
infoMisc.Font = Enum.Font.GothamBold
infoMisc.TextSize = 11
infoMisc.ZIndex = 2
infoMisc.Parent = paginaMisc

local function getHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid"), char
end

criarControleNumerico(
	paginaMisc, 44,
	"🛸 VELOCIDADE: OFF", "🛸 VELOCIDADE: ON",
	velocidadeValor, VEL_MIN, VEL_MAX, VEL_PASSO,
	function(ativo)
		velocidadeAtiva = ativo
		local hum = getHumanoid()
		if hum and not ativo then
			hum.WalkSpeed = 16
		end
	end,
	function(v)
		velocidadeValor = v
	end
)

criarControleNumerico(
	paginaMisc, 90,
	"👽 PULO: OFF", "👽 PULO: ON",
	puloValor, PULO_MIN, PULO_MAX, PULO_PASSO,
	function(ativo)
		puloAtivo = ativo
		local hum = getHumanoid()
		if hum and not ativo then
			hum.JumpPower = 50
		end
	end,
	function(v)
		puloValor = v
	end
)

criarControleNumerico(
	paginaMisc, 136,
	"👾 GIRAR: OFF", "👾 GIRAR: ON",
	girarValor, GIRAR_MIN, GIRAR_MAX, GIRAR_PASSO,
	function(ativo)
		girarAtivo = ativo
		local hum = getHumanoid()
		if hum then
			hum.AutoRotate = not ativo
		end
	end,
	function(v)
		girarValor = v
	end
)

criarControleNumerico(
	paginaMisc, 182,
	"🤓 DASH (Q): OFF", "🤓 DASH (Q): ON",
	dashValor, DASH_MIN, DASH_MAX, DASH_PASSO,
	function(ativo)
		dashAtivo = ativo
	end,
	function(v)
		dashValor = v
	end
)

criarControleNumerico(
	paginaMisc, 228,
	"🥸 ESP (m): OFF", "🥸 ESP (m): ON",
	espDistancia, ESP_MIN, ESP_MAX, ESP_PASSO,
	function(ativo)
		espAtivo = ativo
		sincronizarVisibilidade()
	end,
	function(v)
		espDistancia = v
	end
)

criarControleNumerico(
	paginaMisc, 274,
	"👽 KILL AURA: OFF", "👽 KILL AURA: ON",
	killAuraAlcance, KA_MIN, KA_MAX, KA_PASSO,
	function(ativo)
		killAuraAtivo = ativo
	end,
	function(v)
		killAuraAlcance = v
	end
)

local botaoAntiStun = Instance.new("TextButton")
botaoAntiStun.Size = UDim2.new(1, -24, 0, 34)
botaoAntiStun.Position = UDim2.fromOffset(12, 320)
botaoAntiStun.BackgroundColor3 = AZUL_FUNDO
botaoAntiStun.BackgroundTransparency = 0.15
botaoAntiStun.Text = "🤓 ANTI STUN: OFF"
botaoAntiStun.TextColor3 = TEXTO_CLARO
botaoAntiStun.Font = Enum.Font.GothamBold
botaoAntiStun.TextSize = 12
botaoAntiStun.AutoButtonColor = false
botaoAntiStun.ZIndex = 2
botaoAntiStun.Parent = paginaMisc
Instance.new("UICorner", botaoAntiStun).CornerRadius = UDim.new(0, 8)
local strokeAntiStun = Instance.new("UIStroke", botaoAntiStun)
strokeAntiStun.Thickness = 1.5
strokeAntiStun.Color = BORDA_NEUTRA
strokeAntiStun.Transparency = 0.25

botaoAntiStun.MouseButton1Click:Connect(function()
	antiStunAtivo = not antiStunAtivo
	botaoAntiStun.Text = antiStunAtivo and "🤓 ANTI STUN: ON" or "🤓 ANTI STUN: OFF"
	TweenService:Create(botaoAntiStun, TweenInfo.new(0.2), {
		BackgroundColor3 = antiStunAtivo and VERDE_NEON or AZUL_FUNDO,
		TextColor3 = antiStunAtivo and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	strokeAntiStun.Color = antiStunAtivo and VERDE_NEON or BORDA_NEUTRA
end)

criarControleNumerico(
	paginaMisc, 366,
	"🛸 AUTO-FUGA (%): OFF", "🛸 AUTO-FUGA (%): ON",
	autoFugaPorcentagem, FUGA_MIN, FUGA_MAX, FUGA_PASSO,
	function(ativo)
		autoFugaAtivo = ativo
		if not ativo and fugindoPorVida then
			fugindoPorVida = false
			local _, char = getHumanoid()
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and posicaoAntesFuga then
				root.CFrame = posicaoAntesFuga
				root.AssemblyLinearVelocity = Vector3.zero
			end
			posicaoAntesFuga = nil
		end
	end,
	function(v)
		autoFugaPorcentagem = v
	end
)

-- Linha de ajuste de Altura do Auto-Fuga
do
	local rowAlt = Instance.new("Frame")
	rowAlt.Size = UDim2.new(1, -24, 0, 34)
	rowAlt.Position = UDim2.fromOffset(12, 412)
	rowAlt.BackgroundTransparency = 1
	rowAlt.ZIndex = 2
	rowAlt.Parent = paginaMisc
	local rlAlt = Instance.new("UIListLayout", rowAlt)
	rlAlt.FillDirection = Enum.FillDirection.Horizontal
	rlAlt.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rlAlt.Padding = UDim.new(0, 4)

	local lblAlt = Instance.new("TextLabel")
	lblAlt.Size = UDim2.new(0.52, -3, 1, 0)
	lblAlt.BackgroundColor3 = AZUL_FUNDO
	lblAlt.BackgroundTransparency = 0.15
	lblAlt.Text = "🛸 ALTURA FUGA (m)"
	lblAlt.TextColor3 = TEXTO_CLARO
	lblAlt.Font = Enum.Font.GothamBold
	lblAlt.TextSize = 11
	lblAlt.ZIndex = 2
	lblAlt.Parent = rowAlt
	Instance.new("UICorner", lblAlt).CornerRadius = UDim.new(0, 8)
	local sLblAlt = Instance.new("UIStroke", lblAlt)
	sLblAlt.Thickness = 1.5
	sLblAlt.Color = BORDA_NEUTRA
	sLblAlt.Transparency = 0.25

	local btnMenosAlt = Instance.new("TextButton")
	btnMenosAlt.Size = UDim2.new(0.14, -3, 1, 0)
	btnMenosAlt.BackgroundColor3 = AZUL_FUNDO
	btnMenosAlt.BackgroundTransparency = 0.15
	btnMenosAlt.Text = "-"
	btnMenosAlt.TextColor3 = TEXTO_CLARO
	btnMenosAlt.Font = Enum.Font.GothamBlack
	btnMenosAlt.TextSize = 15
	btnMenosAlt.AutoButtonColor = false
	btnMenosAlt.ZIndex = 2
	btnMenosAlt.Parent = rowAlt
	Instance.new("UICorner", btnMenosAlt).CornerRadius = UDim.new(0, 8)
	local sMenosAlt = Instance.new("UIStroke", btnMenosAlt)
	sMenosAlt.Thickness = 1.5
	sMenosAlt.Color = BORDA_NEUTRA
	sMenosAlt.Transparency = 0.25

	local caixaAlt = Instance.new("TextBox")
	caixaAlt.Size = UDim2.new(0.20, -3, 1, 0)
	caixaAlt.BackgroundColor3 = FUNDO_ESCURO
	caixaAlt.BackgroundTransparency = 0.2
	caixaAlt.Text = tostring(autoFugaAltura)
	caixaAlt.TextColor3 = TEXTO_CLARO
	caixaAlt.Font = Enum.Font.GothamBold
	caixaAlt.TextSize = 12
	caixaAlt.ClearTextOnFocus = false
	caixaAlt.ZIndex = 2
	caixaAlt.Parent = rowAlt
	Instance.new("UICorner", caixaAlt).CornerRadius = UDim.new(0, 8)
	local sCaixaAlt = Instance.new("UIStroke", caixaAlt)
	sCaixaAlt.Thickness = 1.5
	sCaixaAlt.Color = BORDA_NEUTRA
	sCaixaAlt.Transparency = 0.25

	local btnMaisAlt = Instance.new("TextButton")
	btnMaisAlt.Size = UDim2.new(0.14, -3, 1, 0)
	btnMaisAlt.BackgroundColor3 = AZUL_FUNDO
	btnMaisAlt.BackgroundTransparency = 0.15
	btnMaisAlt.Text = "+"
	btnMaisAlt.TextColor3 = TEXTO_CLARO
	btnMaisAlt.Font = Enum.Font.GothamBlack
	btnMaisAlt.TextSize = 15
	btnMaisAlt.AutoButtonColor = false
	btnMaisAlt.ZIndex = 2
	btnMaisAlt.Parent = rowAlt
	Instance.new("UICorner", btnMaisAlt).CornerRadius = UDim.new(0, 8)
	local sMaisAlt = Instance.new("UIStroke", btnMaisAlt)
	sMaisAlt.Thickness = 1.5
	sMaisAlt.Color = BORDA_NEUTRA
	sMaisAlt.Transparency = 0.25

	local function setAlt(v)
		autoFugaAltura = math.clamp(math.round(v), ALTURA_MIN, ALTURA_MAX)
		caixaAlt.Text = tostring(autoFugaAltura)
	end
	btnMenosAlt.MouseButton1Click:Connect(function() setAlt(autoFugaAltura - ALTURA_PASSO) end)
	btnMaisAlt.MouseButton1Click:Connect(function() setAlt(autoFugaAltura + ALTURA_PASSO) end)
	caixaAlt.FocusLost:Connect(function()
		local n = tonumber(caixaAlt.Text)
		if n then setAlt(n) else caixaAlt.Text = tostring(autoFugaAltura) end
	end)
end

criarControleNumerico(
	paginaMisc, 458,
	"👾 HITBOX: OFF", "👾 HITBOX: ON",
	hitboxTamanho, HITBOX_MIN, HITBOX_MAX, HITBOX_PASSO,
	function(ativo)
		hitboxAtiva = ativo
		if not ativo and restaurarHitboxes then
			restaurarHitboxes()
		end
	end,
	function(v)
		hitboxTamanho = v
	end
)

criarControleNumerico(
	paginaMisc, 504,
	"🛸 RAY PUNCH: OFF", "🛸 RAY PUNCH: ON",
	rayPunchAlcance, RP_MIN, RP_MAX, RP_PASSO,
	function(ativo)
		rayPunchAtivo = ativo
	end,
	function(v)
		rayPunchAlcance = v
	end
)

print("[Marte] botoes OK")

---------------------------------------------------------------------
-- Caches
---------------------------------------------------------------------
local cacheNPCs = {}
local cachePlayers = {}
local assinaturaAtual = ""

local function buildCachePlayers()
	local novo = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local char = p.Character
			local head = char and char:FindFirstChild("Head")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if head and hum and hum.Health > 0 then
				table.insert(novo, {
					nome = p.Name,
					modelo = char,
					head = head,
					playerObj = p,
					tipo = "player",
				})
			end
		end
	end
	cachePlayers = novo
end

local function buildCacheNPCs()
	local novo = {}
	local ok = pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("Model") then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				local head = obj:FindFirstChild("Head")
				if hum and head and hum.Health > 0 then
					if not Players:GetPlayerFromCharacter(obj) then
						table.insert(novo, {
							nome = obj.Name,
							modelo = obj,
							head = head,
							tipo = "npc",
						})
					end
				end
			end
		end
	end)
	if ok then cacheNPCs = novo end
end

local function getAlvosFiltrados()
	local fonte = (modoLista == "npc") and cacheNPCs or cachePlayers
	local alvos = {}
	for _, a in ipairs(fonte) do
		if a.modelo.Parent and a.head.Parent then
			local passaFiltro = (filtro == "") or string.find(a.nome:lower(), filtro, 1, true)
			if passaFiltro then
				table.insert(alvos, a)
			end
		end
	end
	return alvos
end

local function estaNaBlacklist(modelo)
	for _, m in ipairs(blacklist) do
		if m == modelo then return true end
	end
	return false
end

local function toggleBlacklist(modelo)
	for i, m in ipairs(blacklist) do
		if m == modelo then
			table.remove(blacklist, i)
			return false
		end
	end
	table.insert(blacklist, modelo)
	return true
end

local function limparBlacklist()
	for i = #blacklist, 1, -1 do
		local m = blacklist[i]
		if not m or not m.Parent then
			table.remove(blacklist, i)
		else
			local hum = m:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then
				table.remove(blacklist, i)
			end
		end
	end
end

local ultimoClique = 0
local DEBOUNCE = 0.15

atualizarLista = function(forcar)
	if descarregado then return end
	limparBlacklist()
	local alvos = getAlvosFiltrados()

	if alvoSelecionado then
		local modeloAindaExiste = alvoSelecionado.Parent ~= nil
		local head = alvoSelecionado:FindFirstChild("Head")
		local hum = alvoSelecionado:FindFirstChildOfClass("Humanoid")
		if not (modeloAindaExiste and head and hum and hum.Health > 0) then
			alvoSelecionado = nil
		end
	end

	local partes = {}
	for _, a in ipairs(alvos) do
		partes[#partes + 1] = a.nome
		partes[#partes + 1] = (a.modelo == alvoSelecionado) and "1" or "0"
		partes[#partes + 1] = estaNaBlacklist(a.modelo) and "B" or "-"
		partes[#partes + 1] = estaNoMeuTime(a.modelo, a.playerObj) and "T" or "-"
	end
	local assinatura = table.concat(partes, "|")

	if not forcar and assinatura == assinaturaAtual then
		return
	end
	assinaturaAtual = assinatura

	for _, item in ipairs(lista:GetChildren()) do
		if item:IsA("TextButton") then
			item:Destroy()
		end
	end

	if alvoSelecionado then
		local aindaValido = false
		for _, a in ipairs(alvos) do
			if a.modelo == alvoSelecionado then
				aindaValido = true
				break
			end
		end
		if not aindaValido then alvoSelecionado = nil end
	end

	for _, a in ipairs(alvos) do
		local selecionado = (a.modelo == alvoSelecionado)
		local bloq = estaNaBlacklist(a.modelo)
		local noMeuTime = estaNoMeuTime(a.modelo, a.playerObj)
		local corBase, corTexto

		if bloq then
			corBase = VERMELHO
			corTexto = TEXTO_CLARO
		elseif noMeuTime then
			corBase = AZUL_NEON
			corTexto = TEXTO_ESCURO
		elseif selecionado then
			corBase = VERDE_NEON
			corTexto = TEXTO_ESCURO
		else
			corBase = AZUL_FUNDO
			corTexto = TEXTO_CLARO
		end

		local icone = a.tipo == "npc" and "👾 " or "👽 "
		local prefixo = ""
		if bloq then
			prefixo = "🥸 "
		elseif noMeuTime then
			prefixo = "🤓 "
		elseif selecionado then
			prefixo = "🛸 "
		else
			prefixo = icone
		end
		local sufixo = noMeuTime and " [TIME]" or ""

		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -8, 0, 28)
		b.BackgroundColor3 = corBase
		b.BackgroundTransparency = 0.15
		b.Text = prefixo .. a.nome .. sufixo
		b.TextColor3 = corTexto
		b.Font = Enum.Font.GothamMedium
		b.TextSize = 13
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.AutoButtonColor = false
		b.ZIndex = 2
		b.Parent = lista
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

		b.MouseEnter:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.15), {
				BackgroundColor3 = bloq and Color3.fromRGB(215, 70, 80)
					or (noMeuTime and AZUL_HOVER
					or (selecionado and VERDE_HOVER or BORDA_NEUTRA)),
			}):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = corBase }):Play()
		end)
		b.MouseButton1Click:Connect(function()
			local agora = os.clock()
			if agora - ultimoClique < DEBOUNCE then
				return
			end
			ultimoClique = agora

			if modoBlacklist then
				toggleBlacklist(a.modelo)
				if alvoSelecionado == a.modelo and estaNaBlacklist(a.modelo) then
					alvoSelecionado = nil
				end
			elseif modoEditarTime then
				toggleMeuTime(a.modelo, a.playerObj)
				if alvoSelecionado == a.modelo and estaNoMeuTime(a.modelo, a.playerObj) and ignorarTime then
					alvoSelecionado = nil
				end
			else
				if estaNaBlacklist(a.modelo) then
					return
				end
				if ignorarTime and estaNoMeuTime(a.modelo, a.playerObj) then
					return
				end
				if alvoSelecionado == a.modelo then
					alvoSelecionado = nil
				else
					alvoSelecionado = a.modelo
				end
			end
			atualizarLista(true)
		end)
	end
end

local function refreshTudo(forcar)
	buildCachePlayers()
	if modoLista == "npc" then
		buildCacheNPCs()
	end
	atualizarLista(forcar)
end

task.spawn(function()
	while not descarregado do
		buildCachePlayers()
		if modoLista == "npc" then
			buildCacheNPCs()
		end
		if menuAberto then
			atualizarLista(false)
		end
		task.wait(1)
	end
end)

registrarConexao(busca:GetPropertyChangedSignal("Text"):Connect(function()
	filtro = busca.Text:lower()
	if menuAberto then
		atualizarLista(true)
	end
end))

print("[Marte] listas OK")

---------------------------------------------------------------------
-- Posição auxiliar
---------------------------------------------------------------------
local function minhaPosicao()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		return root.Position
	end
	return camera.CFrame.Position
end

---------------------------------------------------------------------
-- ESP Esqueleto (R15 & R6) com limite de distância
---------------------------------------------------------------------
local OSSOS_R15 = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

local OSSOS_R6 = {
	{ "Head", "Torso" },
	{ "Torso", "Left Arm" },
	{ "Torso", "Right Arm" },
	{ "Torso", "Left Leg" },
	{ "Torso", "Right Leg" },
}

local function obterLinhaESP(indice)
	local linha = espLinhas[indice]
	if not linha then
		linha = Instance.new("Frame")
		linha.AnchorPoint = Vector2.new(0.5, 0.5)
		linha.BorderSizePixel = 0
		linha.BackgroundTransparency = 0.1
		linha.Visible = false
		linha.Parent = espGui
		espLinhas[indice] = linha
	end
	return linha
end

local function atualizarESPEsqueleto()
	local usado = 0
	if espAtivo and espGui.Enabled then
		local origemRef = minhaPosicao()
		for _, a in ipairs(cachePlayers) do
			local char = a.modelo
			local head = a.head
			if char and char.Parent and head and head.Parent then
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 and (head.Position - origemRef).Magnitude <= espDistancia then
					local cor = VERDE_NEON
					if estaNaBlacklist(char) then
						cor = VERMELHO
					elseif estaNoMeuTime(char, a.playerObj) then
						cor = AZUL_NEON
					end

					local ossos = char:FindFirstChild("UpperTorso") and OSSOS_R15 or OSSOS_R6
					for _, par in ipairs(ossos) do
						local p1 = char:FindFirstChild(par[1])
						local p2 = char:FindFirstChild(par[2])
						if p1 and p2 and p1:IsA("BasePart") and p2:IsA("BasePart") then
							local v1 = camera:WorldToViewportPoint(p1.Position)
							local v2 = camera:WorldToViewportPoint(p2.Position)
							if v1.Z > 0 and v2.Z > 0 then
								usado += 1
								local linha = obterLinhaESP(usado)
								local dx = v2.X - v1.X
								local dy = v2.Y - v1.Y
								local dist = math.sqrt(dx * dx + dy * dy)
								linha.Position = UDim2.fromOffset((v1.X + v2.X) * 0.5, (v1.Y + v2.Y) * 0.5)
								linha.Size = UDim2.fromOffset(dist, 2)
								linha.Rotation = math.deg(math.atan2(dy, dx))
								linha.BackgroundColor3 = cor
								linha.Visible = true
							end
						end
					end
				end
			end
		end
	end

	for i = usado + 1, #espLinhas do
		if espLinhas[i].Visible then
			espLinhas[i].Visible = false
		end
	end
end

---------------------------------------------------------------------
-- Animações
---------------------------------------------------------------------
local EMOJIS_ORBITA = { "🛸", "👽", "👾", "🤓", "🥸", "👽", "🛸", "👾" }
local orbitais = {}
for i, emoji in ipairs(EMOJIS_ORBITA) do
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Size = UDim2.fromOffset(30, 30)
	l.BackgroundTransparency = 1
	l.Text = emoji
	l.TextColor3 = VERDE_NEON
	l.TextSize = 24
	l.ZIndex = 10
	l.Parent = frame
	orbitais[i] = l
end

local function explosao()
	local emojis = { "🥸", "🤓", "👽", "🛸", "👾" }
	for i = 1, 18 do
		local l = Instance.new("TextLabel")
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(0.5, 0.5)
		l.Size = UDim2.fromOffset(30, 30)
		l.BackgroundTransparency = 1
		l.Text = emojis[math.random(#emojis)]
		l.TextColor3 = VERDE_NEON
		l.TextSize = math.random(18, 34)
		l.ZIndex = 20
		l.Parent = frame
		local ang = math.rad(i * (360 / 18) + math.random(-8, 8))
		local dist = math.random(180, 280)
		local destino = UDim2.new(0.5, math.cos(ang) * dist, 0.5, math.sin(ang) * dist - 30)
		local tw = TweenService:Create(l, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = destino,
			TextTransparency = 1,
			Rotation = math.random(-120, 120),
		})
		tw:Play()
		tw.Completed:Connect(function() l:Destroy() end)
	end
end

registrarConexao(RunService.RenderStepped:Connect(function()
	if descarregado or not gui.Enabled then return end
	local t = os.clock()
	bordaGradiente.Rotation = (t * 90) % 360
	borda.Thickness = 3 + math.sin(t * 3) * 1
	borda.Transparency = 0.1 + (math.sin(t * 2) + 1) * 0.15
	local rx = frame.Size.X.Offset / 2 + 16
	local ry = frame.Size.Y.Offset / 2 + 16
	for i, l in ipairs(orbitais) do
		local ang = t * 0.6 + (i / #orbitais) * math.pi * 2
		local flutua = math.sin(t * 3 + i) * 5
		l.Position = UDim2.new(0.5, math.cos(ang) * rx, 0.5, math.sin(ang) * ry + flutua)
		l.Rotation = math.sin(t * 2 + i) * 18
		l.TextSize = 22 + math.sin(t * 4 + i) * 4
		l.TextTransparency = 0.05 + (math.sin(t * 2.5 + i * 1.3) + 1) * 0.2
	end
end))

---------------------------------------------------------------------
-- Abrir / Fechar
---------------------------------------------------------------------
local function abrirMenu()
	if descarregado or streamSpoof or capturaEmAndamento then return end
	menuAberto = true
	sincronizarVisibilidade()
	escala.Scale = 0.6
	TweenService:Create(escala, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	explosao()
	refreshTudo(true)
end

local function fecharMenu()
	menuAberto = false
	local tw = TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.6 })
	tw:Play()
	tw.Completed:Connect(function()
		if not menuAberto and not descarregado then
			sincronizarVisibilidade()
		end
	end)
end

---------------------------------------------------------------------
-- Aimbot + Misc + ESP Loop
---------------------------------------------------------------------
local function pegarCabeca(modelo)
	if not modelo then return nil end
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	local head = modelo:FindFirstChild("Head")
	if hum and hum.Health > 0 and head then
		return head
	end
end

local function alvoVivo(head)
	if not head or not head.Parent then return false end
	local modelo = head.Parent
	local hum = modelo and modelo:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function alvoPermitido(a)
	if ignorarTime and estaNoMeuTime(a.modelo, a.playerObj) then
		return false
	end
	if estaNaBlacklist(a.modelo) then
		return false
	end
	return true
end

local function temLinhaDeVisao(head)
	if not wallCheckAtivo then
		return true
	end
	local origem = camera.CFrame.Position
	local direcao = head.Position - origem
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = player.Character and { player.Character } or {}
	params.IgnoreWater = true

	local resultado = workspace:Raycast(origem, direcao, params)
	if not resultado then
		return true
	end
	return resultado.Instance:IsDescendantOf(head.Parent)
end

local function dentroDoFOV(head)
	if not fovAtivo then
		return true, 0
	end
	local posTela, naTela = camera:WorldToViewportPoint(head.Position)
	if not naTela or posTela.Z <= 0 then
		return false, math.huge
	end
	local centro = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local distTela = (Vector2.new(posTela.X, posTela.Y) - centro).Magnitude
	return distTela <= fovRaio, distTela
end

local function melhorAlvo()
	if alvoSelecionado then
		local head = pegarCabeca(alvoSelecionado)
		if head and alvoVivo(head) then
			local okFOV = dentroDoFOV(head)
			local bloqueadoPorTime = ignorarTime and estaNoMeuTime(alvoSelecionado, nil)
			if not bloqueadoPorTime and not estaNaBlacklist(alvoSelecionado) and okFOV and temLinhaDeVisao(head) then
				return head
			end
		end
	end

	local fonte = (modoLista == "npc") and cacheNPCs or cachePlayers

	if modoMaisProximo then
		local ref = minhaPosicao()
		local melhor, melhorDist = nil, math.huge
		for _, a in ipairs(fonte) do
			local head = a.head
			if head and head.Parent and alvoVivo(head) and alvoPermitido(a) then
				local okFOV = dentroDoFOV(head)
				if okFOV and temLinhaDeVisao(head) then
					local d = (head.Position - ref).Magnitude
					if d < melhorDist then
						melhor, melhorDist = head, d
					end
				end
			end
		end
		return melhor
	end

	if fovAtivo then
		local melhor, melhorDistTela = nil, math.huge
		for _, a in ipairs(fonte) do
			local head = a.head
			if head and head.Parent and alvoVivo(head) and alvoPermitido(a) then
				local okFOV, distTela = dentroDoFOV(head)
				if okFOV and distTela < melhorDistTela and temLinhaDeVisao(head) then
					melhor, melhorDistTela = head, distTela
				end
			end
		end
		return melhor
	end

	local melhor, melhorDot = nil, -1
	for _, a in ipairs(fonte) do
		local head = a.head
		if head and head.Parent and alvoVivo(head) and alvoPermitido(a) and temLinhaDeVisao(head) then
			local dir = (head.Position - camera.CFrame.Position).Unit
			local dot = camera.CFrame.LookVector:Dot(dir)
			if dot > melhorDot then
				melhor, melhorDot = head, dot
			end
		end
	end
	return melhor
end

local function executarDash()
	local agora = os.clock()
	if agora - ultimoDash < DASH_COOLDOWN then return end
	local hum, char = getHumanoid()
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and hum.Health > 0 and root) then return end

	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then
		dir = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
	end
	if dir.Magnitude < 0.01 then return end
	dir = dir.Unit

	ultimoDash = agora
	local velAtual = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(dir.X * dashValor, velAtual.Y, dir.Z * dashValor)
end

local function dispararGolpe(char, modeloAlvo)
	if not (char and modeloAlvo) then return end
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end

	if typeof(firetouchinterest) == "function" then
		local atacantes = {}
		if tool then
			local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
			if handle then table.insert(atacantes, handle) end
		end
		for _, nomeParte in ipairs({ "RightHand", "Right Arm", "LeftHand", "Left Arm", "HumanoidRootPart" }) do
			local p = char:FindFirstChild(nomeParte)
			if p and p:IsA("BasePart") then
				table.insert(atacantes, p)
			end
		end

		local alvosPart = {}
		for _, nomeAlvo in ipairs({ "HumanoidRootPart", "UpperTorso", "Torso", "Head" }) do
			local p = modeloAlvo:FindFirstChild(nomeAlvo)
			if p and p:IsA("BasePart") then
				table.insert(alvosPart, p)
			end
		end

		pcall(function()
			for _, atk in ipairs(atacantes) do
				for _, tgt in ipairs(alvosPart) do
					firetouchinterest(atk, tgt, 0)
					firetouchinterest(atk, tgt, 1)
				end
			end
		end)
	end
end

local function executarKillAura(char)
	local agora = os.clock()
	if agora - ultimoKillAura < KA_COOLDOWN then return end

	local ref = minhaPosicao()
	local fonte = (modoLista == "npc") and cacheNPCs or cachePlayers
	local melhorModelo, melhorDist = nil, killAuraAlcance

	for _, a in ipairs(fonte) do
		local head = a.head
		if head and head.Parent and alvoVivo(head) and alvoPermitido(a) then
			local parte = head.Parent:FindFirstChild("HumanoidRootPart") or head
			local d = (parte.Position - ref).Magnitude
			if d <= melhorDist then
				melhorModelo = head.Parent
				melhorDist = d
			end
		end
	end

	if not melhorModelo then return end
	ultimoKillAura = agora
	dispararGolpe(char, melhorModelo)
end

local function aplicarAntiStun(hum, char)
	if hum.PlatformStand then
		hum.PlatformStand = false
	end
	if hum.Sit then
		hum.Sit = false
	end
	local estado = hum:GetState()
	if estado == Enum.HumanoidStateType.Physics
		or estado == Enum.HumanoidStateType.Ragdoll
		or estado == Enum.HumanoidStateType.FallingDown then
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
	if not velocidadeAtiva and hum.WalkSpeed < 16 then
		hum.WalkSpeed = 16
	end
	if not puloAtivo and hum.JumpPower < 50 then
		hum.JumpPower = 50
	end
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BasePart") then
			if obj.Anchored then
				obj.Anchored = false
			end
		elseif obj:IsA("BodyVelocity") or obj:IsA("BodyPosition") or obj:IsA("LinearVelocity") or obj:IsA("AlignPosition") then
			obj:Destroy()
		elseif obj:IsA("Weld") or obj:IsA("WeldConstraint") or obj:IsA("RopeConstraint") then
			local p0 = obj:IsA("RopeConstraint") and (obj.Attachment0 and obj.Attachment0.Parent) or obj.Part0
			local p1 = obj:IsA("RopeConstraint") and (obj.Attachment1 and obj.Attachment1.Parent) or obj.Part1
			if (p0 and not p0:IsDescendantOf(char)) or (p1 and not p1:IsDescendantOf(char)) then
				obj:Destroy()
			end
		end
	end
end

local function aplicarAutoFuga(hum, char)
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local maxHp = math.max(hum.MaxHealth, 1)
	local pct = (hum.Health / maxHp) * 100

	if not fugindoPorVida then
		if pct <= autoFugaPorcentagem then
			posicaoAntesFuga = root.CFrame
			fugindoPorVida = true
			root.CFrame = posicaoAntesFuga + Vector3.new(0, autoFugaAltura, 0)
			root.AssemblyLinearVelocity = Vector3.zero
		end
	else
		local alvoRecuperacao = math.min(autoFugaPorcentagem + 25, 95)
		if pct >= alvoRecuperacao then
			fugindoPorVida = false
			if posicaoAntesFuga then
				root.CFrame = posicaoAntesFuga
				root.AssemblyLinearVelocity = Vector3.zero
				posicaoAntesFuga = nil
			end
		else
			root.AssemblyLinearVelocity = Vector3.zero
			if posicaoAntesFuga and root.Position.Y < posicaoAntesFuga.Position.Y + math.max(autoFugaAltura - 40, 20) then
				root.CFrame = posicaoAntesFuga + Vector3.new(0, autoFugaAltura, 0)
			end
		end
	end
end

restaurarHitboxes = function()
	for root, dados in pairs(hitboxOriginais) do
		if root and root.Parent then
			pcall(function()
				root.Size = dados.Size
				root.Transparency = dados.Transparency
				root.CanCollide = dados.CanCollide
				root.Massless = dados.Massless
			end)
		end
	end
	table.clear(hitboxOriginais)
end

local function atualizarHitboxes()
	if not hitboxAtiva then return end
	local fonte = (modoLista == "npc") and cacheNPCs or cachePlayers
	local tamanhoAlvo = Vector3.new(hitboxTamanho, hitboxTamanho, hitboxTamanho)
	local ativos = {}

	for _, a in ipairs(fonte) do
		local modelo = a.modelo
		if modelo and modelo.Parent and alvoPermitido(a) then
			local hum = modelo:FindFirstChildOfClass("Humanoid")
			local root = modelo:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root and root:IsA("BasePart") then
				ativos[root] = true
				if not hitboxOriginais[root] then
					hitboxOriginais[root] = {
						Size = root.Size,
						Transparency = root.Transparency,
						CanCollide = root.CanCollide,
						Massless = root.Massless,
					}
				end
				if root.Size ~= tamanhoAlvo then
					root.Size = tamanhoAlvo
				end
				root.Transparency = 0.7
				root.CanCollide = false
				root.Massless = true
			end
		end
	end

	for root, dados in pairs(hitboxOriginais) do
		if not ativos[root] then
			if root and root.Parent then
				pcall(function()
					root.Size = dados.Size
					root.Transparency = dados.Transparency
					root.CanCollide = dados.CanCollide
					root.Massless = dados.Massless
				end)
			end
			hitboxOriginais[root] = nil
		end
	end
end

local function mostrarFeixeRayPunch(origem, destino, acertou)
	local dist = (destino - origem).Magnitude
	if dist < 0.5 then return end
	local feixe = Instance.new("Part")
	feixe.Name = "MarteRayPunchBeam"
	feixe.Anchored = true
	feixe.CanCollide = false
	feixe.CanQuery = false
	feixe.CanTouch = false
	feixe.Material = Enum.Material.Neon
	feixe.Color = acertou and VERDE_NEON or AZUL_NEON
	feixe.Transparency = 0.2
	feixe.Size = Vector3.new(0.22, 0.22, dist)
	feixe.CFrame = CFrame.lookAt(origem, destino) * CFrame.new(0, 0, -dist / 2)
	feixe.Parent = workspace
	task.delay(0.12, function()
		if feixe and feixe.Parent then
			feixe:Destroy()
		end
	end)
end

local function executarRayPunch()
	local agora = os.clock()
	if agora - ultimoRayPunch < RP_COOLDOWN then return end
	local hum, char = getHumanoid()
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and hum.Health > 0 and char and myRoot) then return end

	ultimoRayPunch = agora
	local mousePos = UserInputService:GetMouseLocation()
	local raio = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
	local origem = raio.Origin
	local direcao = raio.Direction * rayPunchAlcance

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	params.IgnoreWater = true

	local resultado = workspace:Spherecast(origem, 2.5, direcao, params) or workspace:Raycast(origem, direcao, params)
	local pontoVisualOrigem = (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or myRoot)
	local posInicio = pontoVisualOrigem.Position
	local posFim = resultado and resultado.Position or (origem + direcao)

	local acertouAlvo = false
	if resultado and resultado.Instance then
		local modeloAlvo = resultado.Instance:FindFirstAncestorOfClass("Model")
		if modeloAlvo and modeloAlvo ~= char then
			local humAlvo = modeloAlvo:FindFirstChildOfClass("Humanoid")
			if humAlvo and humAlvo.Health > 0 then
				local pAlvo = Players:GetPlayerFromCharacter(modeloAlvo)
				local permitido = not estaNaBlacklist(modeloAlvo) and not (ignorarTime and estaNoMeuTime(modeloAlvo, pAlvo))
				if permitido then
					acertouAlvo = true
					local parteAlvo = modeloAlvo:FindFirstChild("HumanoidRootPart") or resultado.Instance
					local posOriginal = myRoot.CFrame
					myRoot.CFrame = parteAlvo.CFrame * CFrame.new(0, 0, 2.5)
					dispararGolpe(char, modeloAlvo)
					task.delay(0.05, function()
						if myRoot and myRoot.Parent and not fugindoPorVida then
							myRoot.CFrame = posOriginal
							myRoot.AssemblyLinearVelocity = Vector3.zero
						end
					end)
				end
			end
		end
	end

	mostrarFeixeRayPunch(posInicio, posFim, acertouAlvo)
end

registrarConexao(RunService.RenderStepped:Connect(function(dt)
	if descarregado or not keyValidada then return end

	if keyExpiraEm > 0 and os.time() > keyExpiraEm then
		keyValidada = false
		menuAberto = false
		sincronizarVisibilidade()
		if keyGui then
			keyGui.Enabled = true
			if keyStatus then
				keyStatus.Text = "⏰ Sua key expirou! Gere uma nova."
				keyStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
			end
		end
		return
	end

	-- Misc: Velocidade, Pulo, Girar, Anti Stun, Auto-Fuga e Kill Aura
	local hum, char = getHumanoid()
	if hum and hum.Health > 0 then
		if autoFugaAtivo and char then
			aplicarAutoFuga(hum, char)
		end
		if antiStunAtivo and char then
			aplicarAntiStun(hum, char)
		end
		if velocidadeAtiva and hum.WalkSpeed ~= velocidadeValor then
			hum.WalkSpeed = velocidadeValor
		end
		if puloAtivo then
			if not hum.UseJumpPower then
				hum.UseJumpPower = true
			end
			if hum.JumpPower ~= puloValor then
				hum.JumpPower = puloValor
			end
		end
		if girarAtivo and char then
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				hum.AutoRotate = false
				root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(girarValor * 60 * dt), 0)
			end
		end
		if killAuraAtivo then
			executarKillAura(char)
		end
	end

	-- ESP Esqueleto + Hitbox
	atualizarESPEsqueleto()
	atualizarHitboxes()

	-- Aimbot (apenas segurando M2)
	if aimbotAtivo and segurandoM2 then
		local alvo = melhorAlvo()
		if alvo then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, alvo.Position)
		end
	end
end))

botaoAimbot.MouseButton1Click:Connect(function()
	aimbotAtivo = not aimbotAtivo
	botaoAimbot.Text = aimbotAtivo and "👽 Aimbot (M2): ATIVADO" or "Aimbot (M2): DESATIVADO"
	TweenService:Create(botaoAimbot, TweenInfo.new(0.25), {
		BackgroundColor3 = aimbotAtivo and VERDE_NEON or AZUL_FUNDO,
		TextColor3 = aimbotAtivo and TEXTO_ESCURO or TEXTO_CLARO,
	}):Play()
	botaoBorda.Color = aimbotAtivo and VERDE_NEON or BORDA_NEUTRA
end)

---------------------------------------------------------------------
-- Descarregar script (Unload)
---------------------------------------------------------------------
local function descarregarScript()
	if descarregado then return end
	descarregado = true
	aimbotAtivo = false
	segurandoM2 = false
	menuAberto = false
	espAtivo = false
	killAuraAtivo = false
	antiStunAtivo = false
	autoFugaAtivo = false
	fugindoPorVida = false
	posicaoAntesFuga = nil
	hitboxAtiva = false
	rayPunchAtivo = false
	alvoSelecionado = nil
	if restaurarHitboxes then restaurarHitboxes() end

	local hum = getHumanoid()
	if hum then
		if velocidadeAtiva then hum.WalkSpeed = 16 end
		if puloAtivo then hum.JumpPower = 50 end
		if girarAtivo then hum.AutoRotate = true end
	end

	for _, conn in ipairs(conexoes) do
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(conexoes)
	table.clear(cachePlayers)
	table.clear(cacheNPCs)
	table.clear(blacklist)
	table.clear(timeAliados)
	table.clear(espLinhas)

	if espGui then espGui:Destroy() end
	if fovGui then fovGui:Destroy() end
	if keyGui then keyGui:Destroy() end
	if gui then gui:Destroy() end
	print("[Marte] script descarregado")
end

botaoDescarregar.MouseButton1Click:Connect(descarregarScript)

---------------------------------------------------------------------
-- Sistema de Key (somente keys do Gerador Marte)
---------------------------------------------------------------------
local function mul32(a, b)
	local ah = bit32.rshift(a, 16)
	local al = bit32.band(a, 0xFFFF)
	local bh = bit32.rshift(b, 16)
	local bl = bit32.band(b, 0xFFFF)
	local low = al * bl
	local mid = (ah * bl + al * bh) % 0x10000
	return bit32.band(low + mid * 0x10000, 0xFFFFFFFF)
end

local function hash32(str, seed)
	local h = bit32.band(seed, 0xFFFFFFFF)
	for i = 1, #str do
		h = bit32.bxor(h, string.byte(str, i))
		h = mul32(h, 0x01000193)
		h = bit32.lrotate(h, 7)
	end
	h = bit32.bxor(h, bit32.rshift(h, 16))
	h = mul32(h, 0x85EBCA6B)
	h = bit32.bxor(h, bit32.rshift(h, 13))
	h = mul32(h, 0xC2B2AE35)
	h = bit32.bxor(h, bit32.rshift(h, 16))
	return string.format("%08X", h)
end

local function assinaturaKey(expiraHex, nomeUsuario)
	local userLimpo = string.lower(string.gsub(nomeUsuario or "", "%s+", ""))
	local payload = expiraHex .. ":" .. userLimpo .. ":" .. SEGREDO_MARTE
	return hash32(payload, 0x811C9DC5) .. hash32(payload, 0x9E3779B9)
end

local function validarKey(texto)
	local limpo = string.gsub(texto or "", "%s+", ""):upper()
	local expiraHex, sigHex = string.match(limpo, "^MARTE%-(%x+)%-(%x+)$")
	if not expiraHex or not sigHex then
		return false, "Formato inválido! Use MARTE-XXXX-XXXX"
	end
	local esperada = assinaturaKey(expiraHex, player.Name)
	if sigHex ~= esperada then
		return false, "Key inválida ou não pertence ao usuário " .. player.Name .. "!"
	end
	local expiraTs = tonumber(expiraHex, 16)
	if not expiraTs then
		return false, "Timestamp inválido!"
	end
	local agora = os.time()
	if agora > expiraTs then
		return false, "Key expirada! Gere uma nova no Gerador."
	end
	return true, expiraTs
end

keyGui = Instance.new("ScreenGui")
keyGui.Name = "MarteKeySystem"
keyGui.ResetOnSpawn = false
keyGui.DisplayOrder = 10
keyGui.Enabled = true
keyGui.Parent = player:WaitForChild("PlayerGui")

local keyFrame = Instance.new("Frame")
keyFrame.Size = UDim2.fromOffset(300, 232)
keyFrame.Position = UDim2.new(0.5, -150, 0.5, -116)
keyFrame.BackgroundColor3 = Color3.new(1, 1, 1)
keyFrame.BackgroundTransparency = 0.1
keyFrame.BorderSizePixel = 0
keyFrame.Active = true
keyFrame.Draggable = true
keyFrame.Parent = keyGui
Instance.new("UICorner", keyFrame).CornerRadius = UDim.new(0, 14)

local keyGrad = Instance.new("UIGradient", keyFrame)
keyGrad.Color = ColorSequence.new(Color3.fromRGB(10, 48, 38), Color3.fromRGB(8, 22, 54))
keyGrad.Rotation = 90

local keyBorda = Instance.new("UIStroke", keyFrame)
keyBorda.Thickness = 2.5
keyBorda.Color = VERDE_NEON

local keyTitulo = Instance.new("TextLabel")
keyTitulo.Size = UDim2.new(1, 0, 0, 34)
keyTitulo.BackgroundTransparency = 1
keyTitulo.Text = "🛸 MARTE MENU - KEY 👽"
keyTitulo.TextColor3 = VERDE_NEON
keyTitulo.Font = Enum.Font.GothamBlack
keyTitulo.TextSize = 16
keyTitulo.Parent = keyFrame

local keyUserLabel = Instance.new("TextLabel")
keyUserLabel.Size = UDim2.new(1, -24, 0, 20)
keyUserLabel.Position = UDim2.fromOffset(12, 34)
keyUserLabel.BackgroundTransparency = 1
keyUserLabel.Text = "👽 Usuário: " .. player.Name
keyUserLabel.TextColor3 = AZUL_NEON
keyUserLabel.Font = Enum.Font.GothamBold
keyUserLabel.TextSize = 12
keyUserLabel.Parent = keyFrame

keyStatus = Instance.new("TextLabel")
keyStatus.Size = UDim2.new(1, -24, 0, 26)
keyStatus.Position = UDim2.fromOffset(12, 56)
keyStatus.BackgroundTransparency = 1
keyStatus.Text = "🤓 Key exclusiva para este usuário"
keyStatus.TextColor3 = TEXTO_CLARO
keyStatus.Font = Enum.Font.Gotham
keyStatus.TextSize = 11
keyStatus.TextWrapped = true
keyStatus.Parent = keyFrame

local keyInput = Instance.new("TextBox")
keyInput.Size = UDim2.new(1, -24, 0, 36)
keyInput.Position = UDim2.fromOffset(12, 88)
keyInput.BackgroundColor3 = FUNDO_ESCURO
keyInput.BackgroundTransparency = 0.15
keyInput.PlaceholderText = "MARTE-XXXXXXXX-XXXXXXXXXXXXXXXX"
keyInput.Text = ""
keyInput.TextColor3 = TEXTO_CLARO
keyInput.PlaceholderColor3 = Color3.fromRGB(120, 165, 180)
keyInput.Font = Enum.Font.GothamBold
keyInput.TextSize = 12
keyInput.ClearTextOnFocus = false
keyInput.Parent = keyFrame
Instance.new("UICorner", keyInput).CornerRadius = UDim.new(0, 8)
local keyInputStroke = Instance.new("UIStroke", keyInput)
keyInputStroke.Thickness = 1.5
keyInputStroke.Color = AZUL_NEON

local btnValidarKey = Instance.new("TextButton")
btnValidarKey.Size = UDim2.new(1, -24, 0, 34)
btnValidarKey.Position = UDim2.fromOffset(12, 134)
btnValidarKey.BackgroundColor3 = VERDE_NEON
btnValidarKey.Text = "🛸 VALIDAR KEY"
btnValidarKey.TextColor3 = TEXTO_ESCURO
btnValidarKey.Font = Enum.Font.GothamBlack
btnValidarKey.TextSize = 13
btnValidarKey.AutoButtonColor = false
btnValidarKey.Parent = keyFrame
Instance.new("UICorner", btnValidarKey).CornerRadius = UDim.new(0, 8)

local btnFecharKey = Instance.new("TextButton")
btnFecharKey.Size = UDim2.new(1, -24, 0, 28)
btnFecharKey.Position = UDim2.fromOffset(12, 178)
btnFecharKey.BackgroundColor3 = VERMELHO
btnFecharKey.Text = "👾 DESCARREGAR"
btnFecharKey.TextColor3 = TEXTO_CLARO
btnFecharKey.Font = Enum.Font.GothamBold
btnFecharKey.TextSize = 12
btnFecharKey.AutoButtonColor = false
btnFecharKey.Parent = keyFrame
Instance.new("UICorner", btnFecharKey).CornerRadius = UDim.new(0, 8)

btnFecharKey.MouseButton1Click:Connect(descarregarScript)

btnValidarKey.MouseButton1Click:Connect(function()
	local ok, resultado = validarKey(keyInput.Text)
	if ok then
		keyValidada = true
		keyExpiraEm = resultado
		keyGui.Enabled = false
		local restante = math.max(0, resultado - os.time())
		print(string.format("[Marte] Key validada para %s! Expira em %d minutos.", player.Name, math.floor(restante / 60)))
		abrirMenu()
	else
		keyStatus.Text = "❌ " .. tostring(resultado)
		keyStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
	end
end)

---------------------------------------------------------------------
-- Insert abre/fecha menu | F2 Stream Spoof | Q Dash | M2 ativa o aim
---------------------------------------------------------------------
registrarConexao(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if descarregado or not keyValidada then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		if not gameProcessed then
			segurandoM2 = true
		end
		return
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not gameProcessed and rayPunchAtivo then
			executarRayPunch()
		end
		return
	end
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.Insert then
		if menuAberto then fecharMenu() else abrirMenu() end
	elseif input.KeyCode == Enum.KeyCode.F2 then
		setStreamSpoof(not streamSpoof)
	elseif input.KeyCode == Enum.KeyCode.Q and dashAtivo then
		executarDash()
	end
end))

registrarConexao(UserInputService.InputEnded:Connect(function(input)
	if descarregado then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		segurandoM2 = false
	end
end))

registrarConexao(UserInputService.WindowFocusReleased:Connect(function()
	segurandoM2 = false
end))

print("[Marte] script pronto - Insert abre/fecha | Segure M2 para mirar | Q dash | F2 stream spoof")
