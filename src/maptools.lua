mapWidth = 30
mapHeight = 14
fieldContents = {} -- 2d array, stores what unit is on every map tile

function initMap()
	for col = 0, mapWidth - 1 do
		fieldContents[col] = {} -- initialize columns
		for row = 0, mapHeight - 1 do
			fieldContents[col][row] = nil -- initialize cells
		end
	end
end

function snapToGridV2(vector2)
	return v2make(vector2.x - vector2.x % 16, vector2.y - vector2.y % 16)
end

function snapToGrid(value)
	return value - (value % 16)
end

function pixelToMap(pixelPos)
	return v2make(pixelPos.x \ 16, pixelPos.y \ 16)
end

function mapToPixel(mapPos)
	return v2scale(mapPos, 16)
end

function isPassable(x, y)
	local tile = mget(x, y)
	return fget(tile, flags.passable)
end

function inBounds(x, y)
	return x >= 0 and x < mapWidth and y >= 0 and y < mapHeight
end

-- returns true if the tile has no units in it
function tileIsEmpty(pos)
	empty = true
	for u in all(units) do
		if u.pos.x == pos.x and u.pos.y == pos.y then
			empty = false
			break
		end
	end
	return empty
end