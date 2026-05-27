mouseInput = { pos = { x = 0, y = 0 }, b = 0, wheelX = 0, wheelY = 0 }
rallypoint = { x = 0, y = 0 }
selection = { pos = { x = 0, y = 0 }, w = 1, h = 1}
leftClick = false
rightClick = false

flags = { passable = 0 }

units = {}
selectedUnits = {}
pathAssignQueue = {}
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
			leftClickStart = pixelToMap(mouseInput.pos)
		end
		leftClick = true
		local currentTile = pixelToMap(mouseInput.pos)
		selection.pos = v2make(min(leftClickStart.x, currentTile.x), min(leftClickStart.y, currentTile.y))
		selection.w = max(leftClickStart.x, currentTile.x) - min(leftClickStart.x, currentTile.x) + 1
		selection.h = max(leftClickStart.y, currentTile.y) - min(leftClickStart.y, currentTile.y) + 1
	else
		if leftClick then -- just released left click
			-- deselect all
			selectedUnits = {}
			for u in all(units) do
				u.selected = false
			end
			-- select units
			for col = selection.pos.x, selection.pos.x + selection.w - 1 do
				for row = selection.pos.y, selection.pos.y + selection.h - 1 do
					if inBounds(col, row) then
						if fieldContents[col][row] != nil then
							add(selectedUnits, fieldContents[col][row])
							fieldContents[col][row].selected = true
						end
					end
				end
			end
		end
		leftClick = false
	end
	
	if mouseInput.b == 0x2 then -- right click
		local tile = mget(mouseInput.pos.x \ tileSize, mouseInput.pos.y \ tileSize)
		if fget(tile, flags.passable) then
			rallypoint = snapToGridV2(mouseInput.pos)
		end
		rightClick = true
	else
		if rightClick then
			-- right click was just released, enqueue path assignments for selected units
			local dest = pixelToMap(rallypoint)
			-- reset queue then enqueue
			pathAssignQueue = {}
			for u in all(selectedUnits) do
				add(pathAssignQueue, { u = u, dest = dest })
			end
		end
		rightClick = false
	end

	-- process one path assignment per frame to spread cost
	if #pathAssignQueue > 0 then
		local item = table.remove(pathAssignQueue, 1)
		if item and item.u then
			setPath(item.u, pathToDestination(item.u.pos, item.dest), true)
		end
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
	if (leftClick) rrect(selection.pos.x * tileSize, selection.pos.y * tileSize, selection.w * tileSize, selection.h * tileSize, 0, 22)
	-- mouse
	spr(1, mouseInput.pos.x, mouseInput.pos.y)

	drawCPU()
end

function drawCPU()
	if (frame % 30 == 0) cpuLoad = string.format("%.0f", stat(1) * 100)
	rectfill(436, 0, 480, 10, 1)
	print("CPU:"..cpuLoad.."%", 437, 2, 40)
end