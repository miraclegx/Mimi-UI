local Button = {}
Button.__index = Button 

--- shared initialization for all button types
local function initButton(button)
    button.isVisible = true
    button.isHovered = false
    button.isClicked = false
    button.color = {1, 1, 1, 1}
    button.hoverColor = {1, 1, 1, 0.8}
    button.currentColor = button.color
    button.clickSound = nil
    -- New functionality properties
    button.clickCount = 0
    button.lastClickTime = 0
    button.clickDelay = 0.3 -- Seconds allowed between clicks
    button.shakeTimer = 0
    -- function callbacks
    button.bind = function(count) print('Pressed! Count: ' .. count) end
    button.onReleased = function() end
    
    return setmetatable(button, Button)
end

function Button:update(dt)
    if not self.isVisible then return end

    local mouseX, mouseY = love.mouse.getPosition()
    local hover = false -- why create anoda variable for hover? when we could roll with self.isHovered

    -- 1. Collision Detection
    if self.type == 'circle' then
        local dx, dy = mouseX - self.x, mouseY - self.y
        hover = (dx*dx + dy*dy <= self.radius*self.radius)
    else-- yes an ai wrote dis and i'm lost
        local w = self.type == 'image' and (self.width * self.scaleX) or self.width
        local h = self.type == 'image' and (self.height * self.scaleY) or self.height
        if mouseX > self.x and mouseX < self.x + w and mouseY > self.y and mouseY < self.y + h then
            hover = true
        end
    end

    -- 2. Shake and Hover State
    self.isHovered = hover
    if self.isHovered then
        self.shakeTimer = self.shakeTimer + dt
        self.currentColor = self.hoverColor
    else
        self.shakeTimer = 0
        self.currentColor = self.color
    end

    -- 3. Click Logic (Multiple Clicks)
    local mouseDown = love.mouse.isDown(1) -- and again
    
    if self.isHovered and mouseDown and not self.isClicked then
        self.isClicked = true
        
        -- Multi-click timing logic
        local currentTime = love.timer.getTime()
        if currentTime - self.lastClickTime < self.clickDelay then
            self.clickCount = self.clickCount + 1
        else
            self.clickCount = 1
        end
        self.lastClickTime = currentTime

        if self.clickSound then love.audio.play(self.clickSound) end
        self.bind(self.clickCount) -- Pass count to your function
    end

    -- 4. Release Logic
    if not mouseDown and self.isClicked then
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