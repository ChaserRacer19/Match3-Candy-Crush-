PlayState = Class{__includes = BaseState}


function PlayState:init()

    self.transitionAlpha = 1

    self.boardHighlightX = 0
    self.boardHighlightY = 0

    self.rectHighlighted = false

    self.highlightedTile = nil

    self.score = 0
    self.timer = 60

    self.canInput = true


    Timer.every(1,function()
        self.timer = self.timer - 1
    end)
end

function PlayState:enter(params)
 
    self.level = params.level

    self.board = params.board or Board(VIRTUAL_WIDTH - 272, 16,self.level)

    self.score = params.score or 0

    self.scoreGoal = self.level * 1.25 * 1000
end

function PlayState:update(dt)

    self.board:update(dt)

    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    if self.timer <= 0 then
        
        -- clear timers from prior PlayStates
        Timer.clear()
        
        gSounds['game-over']:play()

        gStateMachine:change('game-over', {
            score = self.score
        })
    end

    if self.canInput then
        
        if love.keyboard.wasPressed('w') then 
            self.boardHighlightY = math.max(0,self.boardHighlightY-1)
            gSounds['select']:play()
        elseif love.keyboard.wasPressed('s') then 
            gSounds['select']:play()
            self.boardHighlightY = math.min(7,self.boardHighlightY+1)
        elseif love.keyboard.wasPressed('d') then 
            gSounds['select']:play()
            self.boardHighlightX = math.min(7,self.boardHighlightX+1)
        elseif love.keyboard.wasPressed('a') then 
            self.boardHighlightX= math.max(0,self.boardHighlightX-1)
            gSounds['select']:play()
        end

        if love.keyboard.wasPressed('space') then

            local x = self.boardHighlightX + 1
            local y = self.boardHighlightY + 1

            if not self.highlightedTile then
                gSounds['select']:play()

                self.highlightedTile = self.board.tiles[y][x]
            elseif self.highlightedTile == self.board.tiles[y][x] then
                self.highlightedTile = nil

            elseif math.abs(self.highlightedTile.gridX - x) + math.abs(self.highlightedTile.gridY - y) > 1 then
                gSounds['error']:play()
                self.highlightedTile = nil
            else
                gSounds['select']:play()

                local tile1 = self.highlightedTile
                local tile2 = self.board.tiles[y][x]

                local tempX = tile1.x
                local tempY = tile1.y

                local tempGridX = tile1.gridX
                local tempGridY = tile1.gridY

                tile1.gridX = tile2.gridX
                tile1.gridY = tile2.gridY
                tile2.gridX = tempGridX
                tile2.gridY = tempGridY

                self.board.tiles[tile1.gridY][tile1.gridX] = tile1
                self.board.tiles[tile2.gridY][tile2.gridX] = tile2

                Timer.tween(0.1, {
                    [tile1] = {x = tile2.x, y = tile2.y},
                    [tile2] = {x = tempX, y = tempY}
                })

        
                :finish(function()
                    self:calculateMatches({
                        tile1 = tile1,
                        tile2 = tile2,
                        matched = false
                    })
                end)
            end

        end
    end

    

    Timer.update(dt)
end

function PlayState:calculateMatches(params)
    local tile1 = params.tile1
    local tile2 = params.tile2
    local matched = params.matched

    self.highlightedTile = nil

    local matches = self.board:calculateMatches()

    if matches then 
        gSounds['match']:stop()
        gSounds['match']:play()

        local numShapes = 0

        for k, match in pairs(matches) do
            for i, tiles in pairs(match) do
                if tiles.type > 1 then
                    numShapes = numShapes+1
                end
            end
            self.score = self.score + #match * 50 + numShapes*50
            self.timer = self.timer + #match
        end



        self.board:removeMatches()

        if self.score >= self.scoreGoal then

            Timer.clear()

            gSounds['next-level']:play()

            gStateMachine:change('begin',{
                score = self.score,
                level = self.level + 1
            })
        end

        local tilesToFall = self.board:getFallingTiles()

        Timer.tween(0.25, tilesToFall):finish(function()
            
                --matched = true
                self:calculateMatches({
                    matched = true
                })
            end)
    else
        self.canInput = true

        if matched == false then
            local tempX = tile1.x
            local tempY = tile1.y

            local tempGridX = tile1.gridX
            local tempGridY = tile1.gridY

            tile1.gridX = tile2.gridX
            tile1.gridY = tile2.gridY
            tile2.gridX = tempGridX
            tile2.gridY = tempGridY

            self.board.tiles[tile1.gridY][tile1.gridX] = tile1
            self.board.tiles[tile2.gridY][tile2.gridX] = tile2

            Timer.tween(0.1, {
                [tile1] = {x = tile2.x, y = tile2.y},
                [tile2] = {x = tempX, y = tempY}
            })
        end
    end
end

function PlayState:render()


    self.board:render()

    

    if self.highlightedTile then
        love.graphics.setBlendMode('add')

        love.graphics.setColor(1, 1, 1, 96/255)
        love.graphics.rectangle('fill', (self.highlightedTile.gridX - 1) * 32 + (VIRTUAL_WIDTH - 272),
            (self.highlightedTile.gridY - 1) * 32 + 16, 32, 32, 4)

        love.graphics.setBlendMode('alpha')

        love.graphics.setColor(217/255, 87/255, 99/255, 1)

    end

    if self.rectHighlighted then
        love.graphics.setColor(217/255, 87/255, 99/255, 1)
    else
        love.graphics.setColor(172/255, 50/255, 50/255, 1)
    end

    love.graphics.setLineWidth(4)
    love.graphics.rectangle('line', self.boardHighlightX * 32 + (VIRTUAL_WIDTH - 272), self.boardHighlightY * 32 + 16, 32, 32, 4)

    love.graphics.setColor(0,0,0,128/255)
    love.graphics.rectangle('fill',16, 16, 186, 116, 4)


    love.graphics.setColor(99/255, 155/255, 1, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf('Level: ' .. tostring(self.level), 20, 24, 182, 'center')
    love.graphics.printf('Score: ' .. tostring(self.score), 20, 52, 182, 'center')
    love.graphics.printf('Goal : ' .. tostring(self.scoreGoal), 20, 80, 182, 'center')
    love.graphics.printf('Timer: ' .. tostring(self.timer), 20, 108, 182, 'center')
end