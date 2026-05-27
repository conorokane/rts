mouseInput = { pos = { x = 0, y = 0 }, b = 0, wheelX = 0, wheelY = 0 }
rallypoint = { x = 0, y = 0 }
selection = { pos = { x = 0, y = 0 }, w = 1, h = 1}
leftClick = false
rightClick = false

flags = { passable = 0 }

units = {}
selectedUnits = {}
frame = 0
cpuLoad = "0"

dotPatternThick = 0x1040
dotPatternMedium = 0x5A5A
dotPatternThin = 0xFFFE

function _init()
	window{cursor = 0}
	initMap()
	initUnits()
end

function _update()
	frame += 1
	mouseInput.pos.x, mouseInput.pos.y, mouseInput.b, mouseInput.wheelX, mouseInput.wheelY = mouse()
	
	if mouseInput.b == 0x1 then -- left click
		if not leftClick then
			-- first frame of click
			leftClickStart = v2copy(selection.pos)
		end
		leftClick = true
		local offsetX = 0
		local offsetY = 0
		if (mouseInput.pos.x > leftClickStart.x) offsetX = 16
		if (mouseInput.pos.y > leftClickStart.y) offsetY = 16
		selection.w = snapToGrid(mouseInput.pos.x + offsetX - leftClickStart.x)
		selection.h = snapToGrid(mouseInput.pos.y + offsetY - leftClickStart.y)
	else
		leftClick = false
		selection.pos = snapToGridV2(mouseInput.pos)
		selection.w = 16
		selection.h = 16
	end
	
	if mouseInput.b == 0x2 then -- right click
		local tile = mget(mouseInput.pos.x \ 16, mouseInput.pos.y \ 16)
		if fget(tile, flags.passable) then
			rallypoint = snapToGridV2(mouseInput.pos)
		end
		rightClick = true
	else
		if rightClick then
			-- right click was just released, path all units
			for u in all(units) do
				u.path = pathToDestination(u.pos, pixelToMap(rallypoint))
				u.pushCount = u.initialPushCount -- after too many pushes they give up pushing
			end
		end
		rightClick = false
	end

	updateUnits()
end

function _draw()
	cls(1)
	map()
	-- rally point
	spr(2, rallypoint.x, rallypoint.y)
	drawUnits()
	-- selection box
	if (leftClick) rect(selection.pos.x, selection.pos.y, selection.pos.x + selection.w, selection.pos.y + selection.h, 22)
	-- mouse
	spr(1, mouseInput.pos.x, mouseInput.pos.y)

	drawCPU()
end

function drawCPU()
	if (frame % 30 == 0) cpuLoad = string.format("%.0f", stat(1) * 100)
	rectfill(436, 0, 480, 10, 1)
	print("CPU:"..cpuLoad.."%", 437, 2, 40)
end