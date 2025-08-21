function GenerateTileQuads(atlas)
    local tiles = {}

    local counter = 1

    local x=0
    local y=0

    for row =1,9 do
        for i=  1,2 do
            tiles[counter] = {}

            for col = 1,6 do
                table.insert(tiles[counter],love.graphics.newQuad(x,y,32,32,atlas:getDimensions()))
                x=x+32
            end
            counter = counter +1
        end
        x=0
        y=y+32
    end
    return tiles
end