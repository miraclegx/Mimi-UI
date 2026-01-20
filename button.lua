local Button = {}
Button.__index = Button 

function Button:update(dt)
	local mouseX,mouseY = love.mouse.getPosition()
	
	if self.type == 'rectangle' then
		if mouseX > self.x and mouseX < self.width + self.x and mouseY > self.y and mouseY < self.height + self.y then
			self.isHovered = true
			self.currentColor = self.hoverColor
		else 
			self.isHovered = false
			self.currentColor = self.color
		 end
	elseif self.type == 'image' then
		local width = self.width*self.scaleX
		local height = self.height*self.scaleY

		if mouseX > self.x and mouseX < width + self.x and mouseY > self.y and mouseY < height + self.y then
			self.isHovered = true
			self.currentColor = self.hoverColor
		else 
			self.isHovered = false
			self.currentColor = self.color
		end
	elseif self.type == 'circle' then
		--- do circle shit
		local dx = mouseX - self.x
	local dy = mouseY - self.y
	if dx*dx + dy*dy <= self.radius*self.radius then
    	self.isHovered = true
    	self.currentColor = self.hoverColor
	else
    	self.isHovered = false
    	self.currentColor = self.color
	end

	end

	if self.isHovered and love.mouse.isDown(1) and not self.isClicked then
		if self.clickSound then love.audio.play(self.clickSound) end
		self.bind()
		self.isClicked = true
	end
	-- reset the click and sht
	if not love.mouse.isDown(1) then
		self.isClicked = false
	end
end 	

function Button:draw()
	if self.isVisible then
		if self.type == 'circle' then
			love.graphics.setColor(self.currentColor)
			love.graphics.circle('fill',self.x,self.y,self.radius)
			love.graphics.setColor(1,1,1,1)
		elseif self.type == 'rectangle' then
			love.graphics.setColor(self.currentColor)
			love.graphics.rectangle('fill',self.x,self.y,self.width,self.height)
			love.graphics.setColor(1,1,1,1)
		elseif self.type == 'image' then
			love.graphics.setColor(self.currentColor)
			love.graphics.draw(self.image,self.x,self.y,self.angle,self.scaleX,self.scaleY)
			love.graphics.setColor(1,1,1,1)
		end
	end
end

function Button:newCircleButton(x,y,radius) --creates a new circle button
	local button = setmetatable({},Button)

	button.type = 'circle'
	button.x = x
	button.y = y
	button.radius = radius
	button.isVisible = true
	button.isHovered = false
	button.color = {1,1,1,1}
	button.hoverColor = {1,1,1,.3}
	button.currentColor = button.color
	button.clickSound = false
	button.isClicked = false
	button.bind = function() print('No binded function') end

	return button
end

function Button:newRectangleButton(x,y,width,height) --creates a new rectangle button
	local button = setmetatable({},Button)

	button.type = 'rectangle'
	button.x = x
	button.y = y
	button.width = width
	button.height = height
	button.isVisible = true
	button.isHovered = false
	button.color = {1,1,1,1}
	button.hoverColor = {1,1,1,.3}
	button.currentColor = button.color
	button.clickSound = false
	button.isClicked = false
	button.bind = function() print('No binded function') end

	return button
end

function Button:newImageButton(x,y,image)
	local button = setmetatable({},Button)

	button.type = 'image'
	button.x = x
	button.y = y
	button.image = image
	button.scaleX = 1
	button.scaleY = 1
	button.width = image:getWidth()
	button.height =image:getHeight()
	button.angle = 0
	button.isVisible = true
	button.isHovered = false
	button.color = {1,1,1,1}
	button.hoverColor = {1,1,1,.3}
	button.currentColor = button.color
	button.clickSound = false
	button.isClicked = false
	button.bind = function() print('No binded function') end

	return button
end


return Button