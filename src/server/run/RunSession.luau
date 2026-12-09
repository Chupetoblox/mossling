--!strict
-- Una run de un jugador: avanza la simulación y refleja el resultado en su personaje.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Biomes = require(Shared.config.Biomes)
local CharacterConfig = require(Shared.config.Character)
local Run = require(Shared.config.Run)
local Store = require(Shared.config.Store)
local ArenaSim = require(Shared.logic.ArenaSim)
local ArenaState = require(Shared.logic.ArenaState)
local Feeding = require(Shared.logic.Feeding)
local Picks = require(Shared.logic.Picks)
local Terrarium = require(Shared.logic.Terrarium)
local Payloads = require(Shared.net.Payloads)
local RunPublisher = require(script.Parent.RunPublisher)

export type RunSession = {
	player: Player,
	runId: number,
	slot: number,
	origin: Vector3,
	status: Payloads.RunStatus,
	state: ArenaState.State?,
	random: Random,
	snapshotTimer: number,
	vitalsTimer: number,
	-- Segundos mostrando el resultado.
	finishedFor: number,
	-- Número de la última oferta enviada, para no repetirla.
	sentOffer: number,
	-- Segundos que quedan para decidir si revive.
	reviveLeft: number,
}

-- Cobra la run terminada; lo resuelve quien conoce los datos del jugador.
export type Settle = (player: Player, run: Terrarium.RunSummary) -> Terrarium.Reward

local RunSessionModule = {}

local function biome(): Biomes.Biome
	return Biomes.byId[Run.biomeId]
end

local function roll(session: RunSession): () -> number
	return function()
		return session.random:NextNumber()
	end
end

local function publishState(session: RunSession)
	RunPublisher.state(session.player, {
		status = session.status,
		runId = session.runId,
		origin = session.origin,
	})
end

-- Velocidad según la build y el combo; durante la pausa el bicho no se mueve.
local function applyMovement(session: RunSession, state: ArenaState.State)
	local character = session.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = if ArenaSim.isFrozen(state) then 0 else Feeding.walkSpeed(state)
	end
end

local function publishOffer(session: RunSession, state: ArenaState.State)
	local ready = state.metamorphosis == 0 and not state.outcome
	if state.offer and ready and state.offerSerial ~= session.sentOffer then
		session.sentOffer = state.offerSerial
		applyMovement(session, state)
		RunPublisher.offer(session.player, session.runId, state)
	end
end

function RunSessionModule.new(
	player: Player,
	runId: number,
	slot: number,
	origin: Vector3
): RunSession
	local session: RunSession = {
		player = player,
		runId = runId,
		slot = slot,
		origin = origin,
		status = "preparing",
		state = nil,
		random = Random.new(),
		snapshotTimer = 0,
		vitalsTimer = 0,
		finishedFor = 0,
		sentOffer = 0,
		reviveLeft = 0,
	}
	publishState(session)
	return session
end

-- El cliente ya armó la arena: se mueve el personaje y arranca la simulación.
function RunSessionModule.activate(
	session: RunSession,
	character: Model,
	evolution: { [string]: number },
	canRevive: boolean
)
	local state, events = ArenaSim.new(biome(), evolution, roll(session))
	state.canRevive = canRevive
	session.state = state
	session.status = "active"
	character:PivotTo(CFrame.new(session.origin + Vector3.new(0, 3, 0)))
	character:SetAttribute(CharacterConfig.sizeAttribute, 0)
	character:SetAttribute(CharacterConfig.formAttribute, state.formId)
	applyMovement(session, state)
	publishState(session)
	RunPublisher.entities(session.player, session.runId, events)
	RunPublisher.build(session.player, session.runId, state)
	RunPublisher.progress(session.player, state, events)
	RunPublisher.vitals(session.player, session.runId, state, false)
end

local function readInput(session: RunSession): ArenaSim.Input?
	local character = session.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return nil
	end
	local offset = root.Position - session.origin
	return { x = offset.X, z = offset.Z }
end

-- La forma se replica al empezar: el cliente propio la disfraza hasta revelarla.
local function publishForm(session: RunSession, state: ArenaState.State, events: ArenaState.Events)
	local formId = events.evolving
	if formId then
		local character = session.player.Character :: Model
		character:SetAttribute(CharacterConfig.formAttribute, formId)
		applyMovement(session, state)
		RunPublisher.metamorphosis(session.player, {
			runId = session.runId,
			fromFormId = events.evolvedFrom or "larva",
			formId = formId,
			seconds = state.metamorphosis,
		})
	elseif events.evolved then
		applyMovement(session, state)
		RunPublisher.build(session.player, session.runId, state)
		RunPublisher.vitals(session.player, session.runId, state, false)
	end
end

local function publishResult(session: RunSession, state: ArenaState.State, settle: Settle)
	local reward = settle(session.player, {
		size = state.size,
		formId = state.formId,
		victory = state.outcome == "victory",
		owned = state.owned,
	})
	applyMovement(session, state)
	RunPublisher.vitals(session.player, session.runId, state, false)
	RunPublisher.result(session.player, session.runId, state, reward)
end

local function publishStep(session: RunSession, state: ArenaState.State, events: ArenaState.Events)
	RunPublisher.entities(session.player, session.runId, events)
	if events.gained > 0 then
		local character = session.player.Character :: Model
		character:SetAttribute(CharacterConfig.sizeAttribute, state.size)
	end
	if events.gained > 0 or events.comboChanged then
		RunPublisher.progress(session.player, state, events)
	end
	if events.comboChanged then
		applyMovement(session, state)
	end
	RunPublisher.effects(session.player, events)
	publishForm(session, state, events)
	publishOffer(session, state)
	if events.hurt > 0 or events.bossSpawned or events.bossChanged then
		RunPublisher.vitals(session.player, session.runId, state, events.hurt > 0)
	end
end

-- Vida y tiempo viajan a ritmo fijo; los golpes se avisan al instante.
local function publishPeriodic(session: RunSession, state: ArenaState.State, dt: number)
	session.snapshotTimer += dt
	if session.snapshotTimer >= 1 / Run.snapshotRate then
		session.snapshotTimer %= 1 / Run.snapshotRate
		RunPublisher.snapshot(session.player, state)
	end
	session.vitalsTimer += dt
	if session.vitalsTimer >= 1 / Run.vitalsRate then
		session.vitalsTimer %= 1 / Run.vitalsRate
		RunPublisher.vitals(session.player, session.runId, state, false)
	end
end

-- Cayó: se le ofrece revivir y la arena espera.
local function offerRevive(session: RunSession, state: ArenaState.State, tokens: number)
	session.reviveLeft = Store.offer.seconds
	applyMovement(session, state)
	RunPublisher.vitals(session.player, session.runId, state, true)
	RunPublisher.reviveOffer(session.player, {
		runId = session.runId,
		seconds = Store.offer.seconds,
		tokens = tokens,
		size = state.size,
		formId = state.formId,
	})
end

function RunSessionModule.giveUp(session: RunSession, settle: Settle)
	local state = session.state
	if state and ArenaSim.giveUp(state) then
		publishResult(session, state, settle)
	end
end

function RunSessionModule.isDowned(session: RunSession): boolean
	local state = session.state
	return state ~= nil and state.downed
end

function RunSessionModule.revive(session: RunSession): boolean
	local state = session.state
	if not state then
		return false
	end
	local revived, events = ArenaSim.revive(state)
	if revived then
		RunPublisher.entities(session.player, session.runId, events)
		applyMovement(session, state)
		RunPublisher.vitals(session.player, session.runId, state, false)
		RunPublisher.revived(session.player, session.runId)
	end
	return revived
end

-- Con la compra abierta el plazo se alarga; al cerrarla vuelve al normal.
function RunSessionModule.setBuying(session: RunSession, buying: boolean)
	if RunSessionModule.isDowned(session) then
		session.reviveLeft = if buying then Store.offer.purchaseSeconds else Store.offer.seconds
	end
end

function RunSessionModule.step(
	session: RunSession,
	dt: number,
	settle: Settle,
	tokens: (player: Player) -> number
)
	local state = session.state
	local input = state and readInput(session)
	if not state or not input then
		return
	end
	if state.outcome then
		session.finishedFor += dt
		return
	end
	if state.downed then
		session.reviveLeft -= dt
		if session.reviveLeft <= 0 then
			RunSessionModule.giveUp(session, settle)
		end
		return
	end
	local events = ArenaSim.step(state, biome(), input, dt, roll(session))
	publishStep(session, state, events)
	if events.downed then
		offerRevive(session, state, tokens(session.player))
	end
	if events.finished then
		publishResult(session, state, settle)
	end
	publishPeriodic(session, state, dt)
end

-- El resultado ya se mostró suficiente tiempo sin que el jugador volviera.
function RunSessionModule.expired(session: RunSession): boolean
	return session.finishedFor >= Run.resultTimeoutSeconds
end

function RunSessionModule.choose(session: RunSession, id: string)
	local state = session.state
	if not state or not Picks.choose(state, id, roll(session)) then
		return
	end
	applyMovement(session, state)
	RunPublisher.build(session.player, session.runId, state)
	publishOffer(session, state)
end

function RunSessionModule.dash(session: RunSession)
	local state = session.state
	if state then
		ArenaSim.dash(state)
	end
end

-- Avisa al cliente que vuelve al hub.
function RunSessionModule.close(session: RunSession)
	session.status = "hub"
	session.state = nil
	publishState(session)
end

return RunSessionModule
