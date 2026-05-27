mapWidth = 40
mapHeight = 20
tileSize = 12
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
	return v2make(vector2.x - vector2.x % tileSize, vector2.y - vector2.y % tileSize)
end

function snapToGrid(value)
	return value - (value % tileSize)
end

function pixelToMap(pixelPos)
	return v2make(pixelPos.x \ tileSize, pixelPos.y \ tileSize)
end

function mapToPixel(mapPos)
	return v2scale(mapPos, tileSize)
end

function isPassable(x, y)
	local tile = mget(x, y)
	return fget(tile, flags.passable)
end

function inBounds(x, y)
	return x >= 0 and x < mapWidth and y >= 0 and y < mapHeight
end

function tileIsEmpty(x, y)
	return fieldContents[x][y] == nil
end