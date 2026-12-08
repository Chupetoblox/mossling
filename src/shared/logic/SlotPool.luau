--!strict
-- Reparte a cada run un lugar propio y lo recicla al terminar.

export type SlotPool = {
	acquire: () -> number,
	release: (slot: number) -> (),
}

local function new(): SlotPool
	local used: { [number]: boolean } = {}

	local function acquire(): number
		local slot = 1
		while used[slot] do
			slot += 1
		end
		used[slot] = true
		return slot
	end

	local function release(slot: number)
		used[slot] = nil
	end

	return { acquire = acquire, release = release }
end

return { new = new }
