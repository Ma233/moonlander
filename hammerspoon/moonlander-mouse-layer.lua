local overlay = nil
local timer = nil
local radius = 360
local active = false

local function updateMouseLayer(screenFrame)
	local pos = hs.mouse.absolutePosition()
	local center = {
		x = pos.x - screenFrame.x,
		y = pos.y - screenFrame.y,
	}

	overlay[2].center = center
end

function startMouseLayer()
	if active then
		return
	end
	active = true

	local screenFrame = hs.screen.mainScreen():frame()

	overlay = hs.canvas.new(screenFrame)
	overlay:level("overlay")
	overlay:appendElements({
		type = "rectangle",
		action = "fill",
		fillColor = { red = 0, green = 0, blue = 0, alpha = 0.35 },
		frame = { x = 0, y = 0, w = screenFrame.w, h = screenFrame.h },
	}, {
		type = "circle",
		action = "fill",
		compositeRule = "destinationOut",
		fillColor = { red = 1, green = 1, blue = 1, alpha = 1 },
		center = { x = 0, y = 0 },
		radius = radius,
	})
	overlay:show()

	timer = hs.timer.doEvery(0.01, function()
		updateMouseLayer(screenFrame)
	end)
	updateMouseLayer(screenFrame)
end

function stopMouseLayer()
	active = false

	if timer then
		timer:stop()
		timer = nil
	end
	if overlay then
		overlay:delete()
		overlay = nil
	end
end

if mouseLayerKeyWatcher then
	mouseLayerKeyWatcher:stop()
end

mouseLayerKeyWatcher = hs.eventtap
	.new({ hs.eventtap.event.types.keyDown, hs.eventtap.event.types.keyUp }, function(e)
		local keyCode = e:getKeyCode()
		local isF17 = keyCode == hs.keycodes.map.f17
		local isF18 = keyCode == hs.keycodes.map.f18

		if isF17 or isF18 then
			if e:getType() == hs.eventtap.event.types.keyDown then
				if isF17 then
					startMouseLayer()
				else
					stopMouseLayer()
				end
			end

			return true
		end

		return false
	end)
	:start()
