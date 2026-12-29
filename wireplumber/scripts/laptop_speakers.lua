-- Turns the speaker tuning off while headphones are in the jack

cards = ObjectManager({
	Interest({ type = "device", Constraint({ "device.name", "=", "alsa_card.pci-0000_00_1f.3" }) }),
})
filters = ObjectManager({
	Interest({ type = "node", Constraint({ "node.name", "=", "laptop_speakers_tuning" }) }),
})
settings = ObjectManager({
	Interest({ type = "metadata", Constraint({ "metadata.name", "=", "filters" }) }),
})

function headphones_in()
	local card = cards:lookup()
	if not card then
		return false
	end

	for route in card:iterate_params("Route") do
		local r = route:parse().properties
		if r.direction == "Output" and r.name:find("headphones") then
			return true
		end
	end
	return false
end

function update()
	local filter = filters:lookup()
	local metadata = settings:lookup()
	if not filter or not metadata then
		return
	end

	local off = headphones_in()
	metadata:set(filter["bound-id"], "filter.smart.disabled", "Spa:String:JSON", tostring(off))
	print("Speaker tuning is " .. (off and "off" or "on"))
end

cards:connect("object-added", function(_, card)
	card:connect("params-changed", function(_, name)
		if name == "Route" then
			update()
		end
	end)
	update()
end)
filters:connect("object-added", update)
settings:connect("object-added", update)

cards:activate()
filters:activate()
settings:activate()
