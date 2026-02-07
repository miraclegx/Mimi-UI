local Button = {}
Button.__index = Button 

--- shared initialization for all button types
local function initButton(button)
    button.isVisible = true
    button.isHovered = false
    button.isClicked = false
    button.color = {1, 1, 1, 1}
    button.hoverColor = button.color
    button.currentColor = button.color
    button.clickSound = nil
    button.clickCount = 0
    button.lastClickTime = 0
    button.clickDelay = 0.3 -- Seconds allowed between clicks
    button.shakeTimer = 0
    -- function callbacks
    button.bindToClick = function() print('Button was clicked,you have not binded a function yet :)') end
    button.onReleased = function() print('Button was released, you have not binded a function yet :)') end
    
    return setmetatable(button, Button)
end

function Button:update(dt)
    if self.isVisible == false then return end

    local mouseX, mouseY = love.mouse.getPosition()
    local hover = false -- why create anoda variable for hover? when we could roll with self.isHovered

    -- 1. Collision Detection
    if self.type == 'circle' then
        local dx, dy = mouseX - self.x, mouseY - self.y
        self.isHovered = (dx*dx + dy*dy <= self.radius*self.radius)
    else-- yes an ai wrote dis and i'm lost
        local w = self.type == 'image' and (self.width * self.scaleX) or self.width
        local h = self.type == 'image' and (self.height * self.scaleY) or self.height
        if mouseX > self.x and mouseX < self.x + w and mouseY > self.y and mouseY < self.y + h then
            self.isHovered = true -- hol am first
        else self.isHovered = false
        end
    end

    -- 2. Shake and Hover State
    --self.isHovered = hover
    if self.isHovered then
        self.shakeTimer = self.shakeTimer + dt
        self.hoverColor = {self.currentColor[1],self.currentColor[2],self.currentColor[3],.8}
        self.currentColor = self.hoverColor
    else
        self.shakeTimer = 0
        self.currentColor = self.color
    end

     --click sht  
    if self.isHovered and love.mouse.isDown(1) and not self.isClicked then
        self.isClicked = true

        if self.clickSound then love.audio.play(self.clickSound) end
        self.bindToClick()
        --multi-click sht
        --[[local currentTime = love.timer.getTime()
        if currentTime - self.lastClickTime < self.clickDelay then
            self.clickCount = self.clickCount + 1
        else
            self.clickCount = 1
        end
        self.lastClickTime = currentTime]]
        
    end
    -- button released sht
    if love.mouse.isDown == false and self.isClicked then
        self.isClicked = false
        if self.isHovered then
            self.onReleased()
        end
    end
end

function Button:draw()
    if not self.isVisible then return end

    -- Calculate Shake Offset (only if hovered)
    local ox, oy = 0, 0
    if self.isHovered then
        -- math.sin(time * speed) * intensity
        ox = math.sin(self.shakeTimer * 60) * 2
        oy = math.cos(self.shakeTimer * 45) * 2
    end

    love.graphics.setColor(self.currentColor)

    if self.type == 'circle' then
        love.graphics.circle('fill', self.x + ox, self.y + oy, self.radius)
    elseif self.type == 'rectangle' then
        love.graphics.rectangle('fill', self.x + ox, self.y + oy, self.width, self.height)
    elseif self.type == 'image' then
        love.graphics.draw(self.image, self.x + ox, self.y + oy, self.angle or 0, self.scaleX, self.scaleY)
    end

    love.graphics.setColor(1, 1, 1, 1)
end

-- fuckers :)
function Button:newCircleButton(x, y, radius)
    return initButton({
        type = 'circle',
        x = x, y = y, radius = radius
    })
end

function Button:newRectangleButton(x, y, width, height)
    return initButton({
        type = 'rectangle',
        x = x, y = y, width = width, height = height
    })
end

function Button:newImageButton(x, y, image)
    return initButton({
        type = 'image',
        x = x, y = y,
        image = image,
        scaleX = 1, scaleY = 1,
        width = image:getWidth(),
        height = image:getHeight()
    })
end

return Button