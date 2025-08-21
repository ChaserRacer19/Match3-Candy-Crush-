Tile = Class{}

selectBricks = {
    [1] = 6, -- red brick
    [2] = 12, -- orange
    [3] = 1, -- yellow
    [4] = 9, --green
    [5] = 13, -- blue
    [6] = 17 -- purple

 }

 colorPalette = {
    [1] = {
        ['r'] = 215,
        ['g'] = 123,
        ['b'] = 186
    }, -- red 
    [2] = {
        ['r'] = 238,
        ['g'] = 195,
        ['b'] = 154
    }, -- orange
    [3] = {
        ['r'] = 255,
        ['g'] = 255,
        ['b'] = 255
    }, -- yellow
    [4] = {
        ['r'] = 153,
        ['g'] = 229,
        ['b'] = 80
    }, --green
    [5] = {
        ['r'] = 99,
        ['g'] = 155,
        ['b'] = 255
    }, -- blue
    [6] = {
        ['r'] = 215,
        ['g'] = 123,
        ['b'] = 186
    } -- purple
 }

function Tile:init(x,y,color,type,level)
    self.gridX = x
    self.gridY = y

    self.color = color

    --self.isShape = false

    self.level = level

    if self.level > 1 then
        if math.random(self.level,10) == 10 then
            self.type = type
        else
            self.type = 1
        end

    else
        self.type = 1
    end

    

    self.x = (self.gridX-1)*32
    self.y = (self.gridY-1)*32

    self.pSystem = love.graphics.newParticleSystem(love.graphics.newImage('graphics/particle.png'),64)

    self.pSystem:setParticleLifetime(0.5, 1)

    self.pSystem:setLinearAcceleration(0,80,0,100)

    self.pSystem:setEmissionArea('normal', 10, 10)

    self.shiney = false

    if math.random(96) == 1 then
        self.shiney = true
    end

    --self.pSystem:setEmissionRate(20)

end

function Tile:update(dt)
    self.pSystem:update(dt)

    self.pSystem:emit(1)
end

function Tile:render(x,y)
    love.graphics.setColor(0, 0, 0, 255)
    love.graphics.draw(gTextures['main'], gFrames['tiles'][self.color][self.type],self.x + x + 2, self.y + y + 2)

    if self.shiney then
        self.pSystem:setColors(
        colorPalette[self.color].r / 255,
        colorPalette[self.color].g / 255,
        colorPalette[self.color].b / 255,
        55/255,
        colorPalette[self.color].r / 255,
        colorPalette[self.color].g / 255,
        colorPalette[self.color].b / 255,
        0
    )


        love.graphics.setColor(255, 255, 255, 255)
        love.graphics.draw(gTextures['main'], gFrames['tiles'][selectBricks[self.color]][self.type],self.x + x, self.y + y)
    else
        love.graphics.setColor(255, 255, 255, 255)
        love.graphics.draw(gTextures['main'], gFrames['tiles'][selectBricks[self.color]][self.type],self.x + x, self.y + y)
    end


    --love.graphics.print(tostring(self.level),self.x + x + 16,self.y + y +16)
end

function Tile:renderParticles(x,y)
    love.graphics.draw(self.pSystem,self.x + x + 16 ,self.y + y +16)
    
end