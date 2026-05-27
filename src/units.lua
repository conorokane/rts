stuckTimeout = 5 * 60 -- 5 seconds

function initUnits()
	for i = 1, 10 do
		for j = 7, 9 do
			local newUnit = { 
				pos = { x = 2 + i, y = j},
				moveSpeed = 10,
				path = {},
				-- track sidestep and stuck state (allow multiple sidesteps)
				sidestepCount = 0,
				lastPos = { x = 2 + i, y = j },
				stuckFrames = 0,
				initialPushCount = 3,
				selected = false
			}
			newUnit.pushCount = newUnit.initialPushCount
			fieldContents[newUnit.pos.x][newUnit.pos.y] = newUnit
			add(units, newUnit)
		end
	end
end

function updateUnits()
	for unit in all(units) do
		-- check if stuck
		if unit.lastPos == nil then
			unit.lastPos = v2copy(unit.pos)
			unit.stuckFrames = 0
		end
		if v2equals(unit.pos, unit.lastPos) then
			unit.stuckFrames += 1
		else
			unit.stuckFrames = 0
			unit.lastPos = v2copy(unit.pos)
		end
		-- if stuck for more than 120 frames, clear path
		if unit.stuckFrames > stuckTimeout then
			unit.path = {}
		end
		if frame % unit.moveSpeed == 0 then
			if unit.path[1] != nil then
				if tileIsEmpty(unit.path[1].x, unit.path[1].y) then
					fieldContents[unit.pos.x][unit.pos.y] = nil -- erase vacant tile
					unit.pos = unit.path[1]
					fieldContents[unit.pos.x][unit.pos.y] = unit -- save new position
					del(unit.path, unit.path[1])
				else
					if #fieldContents[unit.path[1].x][unit.path[1].y].path == 0
					or fieldContents[unit.path[1].x][unit.path[1].y].pushCount == 0 then -- if the target is idle or out of pushes
						if unit.pushCount > 0 then -- and I have pushes left
							unit.pushCount -= 1
							push(unit.path[1], unit.pos, 0) -- then PUSH! (start depth=0)
						else
							sideStep(unit)
						end
					end
				end
			end
		end
	end
end

function drawUnits()
	for u in all(units) do
		local sprite = 3
		if (u.selected) sprite = 4
		spr(sprite, u.pos.x * 16, u.pos.y * 16)
		-- if (#u.path == 0) pset(u.pos.x * 16, u.pos.y * 16, 7) -- idle indicator
	end
end

-- push a unit out of the 'to' square, from the 'from' direction
function push(to, from, depth)
	-- depth: how many chained pushes have occurred so far; limit to prevent stack overflow
	depth = depth or 0
	if depth >= 5 then
		return
	end
	-- calculate left and right relative to pusher facing the pushed unit
	local backward = v2sub(from, to)
	local forward = v2sub(to, from)
	local left = v2make(-forward.y, forward.x)
	local right = v2make(forward.y, -forward.x)
	-- try directions in order: left, right, then forward
	local directions = { left, right, forward }
	local validPushDirection = false
	local pushVector = {}
	local pushDestination = {}
	
	for pushVector in all(directions) do
		pushDestination = v2add(to, pushVector)
		if inBounds(pushDestination.x, pushDestination.y) then
			if isPassable(pushDestination.x, pushDestination.y) and pushVector != backward then
				validPushDirection = true
				break
			end
		end
	end
	
	if validPushDirection == false then -- no valid push space found, give up
		return
	end
	-- check if target space is empty
	if tileIsEmpty(pushDestination.x, pushDestination.y) then
		-- move the pushed unit
		fieldContents[to.x][to.y].pos = pushDestination
		fieldContents[pushDestination.x][pushDestination.y] = fieldContents[to.x][to.y]
		fieldContents[to.x][to.y] = nil
	else
		-- push the next guy if he's idle
		if #fieldContents[pushDestination.x][pushDestination.y].path == 0 then
			-- it has no remaining spaces in its path, so it is idle
					push(pushDestination, to, depth + 1)
		end
	end
end

function sideStep(unit)
	-- only allow one sidestep per assigned destination
	if unit.path[1] == nil then
		return
	end
	-- allow up to 2 sidesteps per assigned destination
	if unit.sidestepCount >= 2 then
		return
	end
	
	local nextWaypoint = unit.path[1]
	local forward = v2sub(nextWaypoint, unit.pos)
	local left = v2make(-forward.y, forward.x)
	local right = v2make(forward.y, -forward.x)
	
	-- try left first, then right
	local newPos = v2add(unit.pos, left)
	if not (inBounds(newPos.x, newPos.y) and isPassable(newPos.x, newPos.y) and tileIsEmpty(newPos.x, newPos.y)) then
		newPos = v2add(unit.pos, right)
	end
	
	-- if we found a valid side step, move and recalculate path
	if inBounds(newPos.x, newPos.y) and isPassable(newPos.x, newPos.y) and tileIsEmpty(newPos.x, newPos.y) then
		fieldContents[unit.pos.x][unit.pos.y] = nil
		unit.pos = newPos
		fieldContents[unit.pos.x][unit.pos.y] = unit
		setPath(unit, pathToDestination(unit.pos, unit.path[#unit.path]), false) -- set path without resetting counters
		-- increment sidestep counter for this assigned destination
		unit.sidestepCount += 1
	end
end

function setPath(unit, path, reset)
	unit.path = path
	if reset then
		unit.pushCount = unit.initialPushCount
		unit.sidestepCount = 0
		unit.stuckFrames = 0
	end
end