-- Radial Vocalizer Blocker
-- Radial Menu Vocalizer makes the player's character "say" any game sound
-- (alarms, Bain, cops, civilians, music) through the vanilla "say" unit RPC,
-- which only carries a sound event id. In the base game a player unit only
-- ever says heister voice lines, so we drop every id from the mod's list
-- (lua/ids.lua, heister lines left out) when it comes from another player.

RadialVocalizerBlocker = RadialVocalizerBlocker or {}
local RVB = RadialVocalizerBlocker

RVB.mod_path = RVB.mod_path or ModPath
RVB.log_file = RVB.mod_path .. "logs/blocked.log"
RVB._logged = RVB._logged or {}   -- peer name .. id -> true (one log line per sound per player per session)

function RVB:log(line)
	if not self._log_dir_checked then
		self._log_dir_checked = true
		local dir = self.mod_path .. "logs/"
		if file and file.DirectoryExists and file.CreateDirectory and not file.DirectoryExists(dir) then
			pcall(file.CreateDirectory, dir)
		end
	end
	local f = io.open(self.log_file, "a")
	if f then
		f:write(os.date("%Y-%m-%d %H:%M:%S") .. "  " .. line .. "\n")
		f:close()
	end
end

-- Built on first use: id (as tostring, the way BeardLib keys sound ids) -> sound name.
function RVB:blocked()
	if self._blocked then
		return self._blocked
	end
	self._blocked = {}
	-- SuperBLT's dofile does not return the chunk's value, so read and compile it ourselves.
	local ok, names = false, "file not found"
	local f = io.open(self.mod_path .. "lua/ids.lua", "r")
	if f then
		local src = f:read("*all")
		f:close()
		local chunk, err = loadstring(src, "ids.lua")
		if chunk then
			ok, names = pcall(chunk)
		else
			names = err
		end
	end
	if not ok or type(names) ~= "table" then
		self:log("could not load lua/ids.lua: " .. tostring(names))
		return self._blocked
	end
	local count = 0
	for _, name in ipairs(names) do
		local hok, id = pcall(SoundDevice.string_to_id, SoundDevice, name)
		if hok and id ~= nil then
			self._blocked[tostring(id)] = name
			count = count + 1
		end
	end
	self:log(string.format("loaded %d blocked sounds", count))
	return self._blocked
end

-- Returns the peer when the unit is another human player, else nil.
function RVB:remote_peer(unit)
	local session = managers.network and managers.network:session()
	if not session or not alive(unit) then
		return nil
	end
	local peer = session:peer_by_unit(unit)
	if peer and peer ~= session:local_peer() then
		return peer
	end
	return nil
end

local orig_say = UnitNetworkHandler.say
function UnitNetworkHandler:say(unit, event_id, sender, ...)
	local peer = RVB:remote_peer(unit)
	if peer then
		local name = RVB:blocked()[tostring(event_id)]
		if name then
			local key = tostring(peer:name()) .. "|" .. name
			if not RVB._logged[key] then
				RVB._logged[key] = true
				RVB:log(string.format("blocked %s from %s", name, tostring(peer:name())))
			end
			return
		end
	end
	return orig_say(self, unit, event_id, sender, ...)
end
