function initUnits()
	for i=1, 10 do
		local newUnit = { 
			pos = { x = 2 + i, y = 7},
			life = 0,
			moveSpeed = 10,
			path = {},
			initialPushCount = 3
		}
		newUnit.pushCount = newUnit.initialPushCount
		fieldContents[newUnit.pos.x][newUnit.pos.y] = newUnit
		add(units, newUnit)
	end
end

function updateUnits()
	for unit in all(units) do
		unit.life += 1
		if unit.life % unit.moveSpeed == 0 then
			if unit.path[1] != nil then
				if tileIsEmpty(unit.path[1]) then
					fieldContents[unit.pos.x][unit.pos.y] = nil -- erase vacant tile
					unit.pos = unit.path[1]
					fieldContents[unit.pos.x][unit.pos.y] = unit -- save new position
					del(unit.path, unit.path[1])
				else
					if #fieldContents[unit.path[1].x][unit.path[1].y].path == 0
					or fieldContents[unit.path[1].x][unit.path[1].y].pushCount == 0 then -- if the target is idle or out of pushes
						if unit.pushCount > 0 then -- and I have pushes left
							unit.pushCount -= 1
							push(unit.path[1], unit.pos) -- then PUSH!
						end
					end
				end
			end
		end
	end
end

function drawUnits()
	for u in all(units) do
		local sprite = 4
		if (u.pushCount == 0) sprite = 3
		spr(sprite, u.pos.x * 16, u.pos.y * 16)
		-- if (#u.path == 0) pset(u.pos.x * 16, u.pos.y * 16, 7) -- idle indicator
	end
end

-- push a unit out of the 'to' square, from the 'from' direction
function push(to, from)
	local pushSource = v2sub(to, from)
	-- pick a random direction to push into, that's not back towards the push source
	local validPushDirection = false
	local pushVector = {}
	local pushDestination = {}
	attempts = 10
	while validPushDirection == false and attempts > 0 do
		pushVector = v2randomcardinal()
		attempts -= 1
		pushDestination = v2add(to, pushVector)
		if inBounds(pushDestination.x, pushDestination.y) and pushVector != pushSource and isPassable(pushDestination.x, pushDestination.y) then
			validPushDirection = true
		end
	end
	if attempts == 0 then -- no valid push space found, give up
		return
	end
	-- check if target space is empty
	if tileIsEmpty(pushDestination) then
		-- move the pushed unit
		fieldContents[to.x][to.y].pos = pushDestination
		fieldContents[pushDestination.x][pushDestination.y] = fieldContents[to.x][to.y]
		fieldContents[to.x][to.y] = nil
	else
		-- push the next guy if he's idle
		if #fieldContents[pushDestination.x][pushDestination.y].path == 0 then
			-- it has no remaining spaces in its path, so it is idle
			push(pushDestination, to)
		end
	end
end