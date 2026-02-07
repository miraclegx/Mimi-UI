local buttonLib = require('button')

function  love.load()
	img = love.graphics.newImage('img.jpeg')
	testButton = buttonLib:newCircleButton(100,100,10)
	testButton2 = buttonLib:newRectangleButton(200,200,100,20)
	testButton3 = buttonLib:newImageButton(300,300,img)
	testButton2.bindToClick = testBind
end

function testBind()
	testButton2.color = {1,0,1}
end

function love.update(dt)
  local mouseX,mouseY = love.mouse.getPosition()
	if love.keyboard.isDown('a') then
		testButton2.x = testButton2.x +1
	end

	testButton:update(dt)
	testButton2:update(dt)
	testButton3:update(dt)
	--testButton2.color = {1,1,0}
	--[[if testButton2.isHovered then
		testButton2.color = {1,0,1,1}
	else testButton2.color = {1,1,1,1} end]]
end

function love.draw()
	testButton:draw()
	testButton2:draw()
	testButton3:draw()
	--love.graphics.draw(img,100,100)
	--love.graphics.print()
end

function love.mousepressed()

end