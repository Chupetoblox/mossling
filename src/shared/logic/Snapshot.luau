--!strict
-- Posiciones de entidades empaquetadas para UnreliableRemoteEvent.
-- Cabecera: f32 tiempo, u16 cantidad. Por entidad: u16 id, i16 x, i16 z.

export type Position = {
	id: number,
	x: number,
	z: number,
}

local HEADER_BYTES = 6
local ENTRY_BYTES = 6
-- 1/16 de stud de precisión y alcance de ±2048 studs alrededor del origen.
local PRECISION = 16

local Snapshot = {}

-- Entra holgado en el límite de tamaño de un remote no confiable.
Snapshot.maxPerPacket = 140

local function quantize(value: number): number
	return math.clamp(math.floor(value * PRECISION + 0.5), -32768, 32767)
end

local function encodePacket(time: number, positions: { Position }, first: number): buffer
	local count = math.min(Snapshot.maxPerPacket, #positions - first + 1)
	local packet = buffer.create(HEADER_BYTES + count * ENTRY_BYTES)
	buffer.writef32(packet, 0, time)
	buffer.writeu16(packet, 4, count)
	for index = 0, count - 1 do
		local position = positions[first + index]
		local offset = HEADER_BYTES + index * ENTRY_BYTES
		buffer.writeu16(packet, offset, position.id)
		buffer.writei16(packet, offset + 2, quantize(position.x))
		buffer.writei16(packet, offset + 4, quantize(position.z))
	end
	return packet
end

function Snapshot.encode(time: number, positions: { Position }): { buffer }
	local packets = {}
	for first = 1, #positions, Snapshot.maxPerPacket do
		table.insert(packets, encodePacket(time, positions, first))
	end
	return packets
end

function Snapshot.decode(packet: buffer): (number, { Position })
	local time = buffer.readf32(packet, 0)
	local positions = {}
	for index = 0, buffer.readu16(packet, 4) - 1 do
		local offset = HEADER_BYTES + index * ENTRY_BYTES
		table.insert(positions, {
			id = buffer.readu16(packet, offset),
			x = buffer.readi16(packet, offset + 2) / PRECISION,
			z = buffer.readi16(packet, offset + 4) / PRECISION,
		})
	end
	return time, positions
end

return Snapshot
