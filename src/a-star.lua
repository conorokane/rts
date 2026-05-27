
-- A-Star pathing
function pathToDestination(current, destination)
	local highCostPath = 1000000
	local start = current
	local goal = destination

	local function heuristic(a, b)
		return abs(a.x - b.x) + abs(a.y - b.y)
	end

	local function validTile(x, y)
		return inBounds(x, y) and isPassable(x, y)
	end

	if start.x == goal.x and start.y == goal.y then
		return {}
	end

	if not validTile(goal.x, goal.y) then
		return nil
	end

	local openList = {}
	local openSet = {}
	local closedSet = {}
	local gScore = {}
	local fScore = {}
	local cameFrom = {}

	local function getScore(scoreTable, point)
		return (scoreTable[point.x] and scoreTable[point.x][point.y]) or highCostPath
	end

	local function setScore(scoreTable, point, value)
		scoreTable[point.x] = scoreTable[point.x] or {}
		scoreTable[point.x][point.y] = value
	end

	local function setOpen(point)
		openSet[point.x] = openSet[point.x] or {}
		openSet[point.x][point.y] = true
	end

	local function isOpen(point)
		return openSet[point.x] and openSet[point.x][point.y]
	end

	local function setClosed(point)
		closedSet[point.x] = closedSet[point.x] or {}
		closedSet[point.x][point.y] = true
	end

	local function isClosed(point)
		return closedSet[point.x] and closedSet[point.x][point.y]
	end

	local function setCameFrom(point, parent)
		cameFrom[point.x] = cameFrom[point.x] or {}
		cameFrom[point.x][point.y] = parent
	end

	local function getCameFrom(point)
		return cameFrom[point.x] and cameFrom[point.x][point.y]
	end

	local function addOpen(x, y)
		local node = v2make(x, y)
		if not isOpen(node) then
			add(openList, node)
			setOpen(node)
		end
	end

	local function popLowestF()
		local bestIdx = 1
		for i = 2, #openList do
			local node = openList[i]
			local best = openList[bestIdx]
			if getScore(fScore, node) < getScore(fScore, best) then
				bestIdx = i
			end
		end
		local node = openList[bestIdx]
		del(openList, node)
		openSet[node.x][node.y] = nil
		return node
	end

	setScore(gScore, start, 0)
	setScore(fScore, start, heuristic(start, goal))
	addOpen(start.x, start.y)

	while #openList > 0 do
		local currentNode = popLowestF()
		if currentNode.x == goal.x and currentNode.y == goal.y then
			local path = {}
			local node = currentNode
			while node and not (node.x == start.x and node.y == start.y) do
				add(path, node)
				node = getCameFrom(node)
			end
			local reversed = {}
			for i = #path, 1, -1 do
				add(reversed, path[i])
			end
			return reversed
		end

		setClosed(currentNode)

		for dir in all(v2directions) do
			local nx = currentNode.x + dir.x
			local ny = currentNode.y + dir.y
			local neighbor = v2make(nx, ny)

			if not isClosed(neighbor) and validTile(nx, ny) then
				local tentativeG = getScore(gScore, currentNode) + 1
				if tentativeG < getScore(gScore, neighbor) then
					setCameFrom(neighbor, currentNode)
					setScore(gScore, neighbor, tentativeG)
					setScore(fScore, neighbor, tentativeG + heuristic(neighbor, goal))
					addOpen(nx, ny)
				end
			end
		end
	end

	return nil
end