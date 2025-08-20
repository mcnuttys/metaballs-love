function index2Dto1D(x, y, width)
    return y * width + x + 1
end

function love.load()
    windowWidth, windowHeight, windowFlags = 1080 / 2, 1920 / 2, {
        vsync = false
    }
    love.window.setMode(windowWidth, windowHeight, windowFlags)

    marching_squares = require("marching_squares")
    marching_squares.setup(32)

    balls = {}
    for i = 1, 8, 1 do
        local r = love.math.random(10, 100)
        local x, y = love.math.random(r, windowWidth - r), love.math.random(r, windowHeight - r)
        table.insert(balls, new_circle_shape(x, y, r, random_color()))
    end
end

function new_circle_shape(x, y, r, color)
    local new_circle = {
        x = x,
        y = y,
        r = r,
        color = color,

        vx = love.math.random(-100, 100),
        vy = love.math.random(-100, 100),
    }

    return new_circle
end

function random_color()
    return {
        love.math.random(),
        love.math.random(),
        love.math.random(),
    }
end

function love.update(dt)
    for _, ball in ipairs(balls) do
        if ball.x <= ball.r and ball.vx < 0 then
            ball.vx = -ball.vx
        end

        if ball.x >= windowWidth - ball.r and ball.vx > 0 then
            ball.vx = -ball.vx
        end

        if ball.y <= ball.r and ball.vy < 0 then
            ball.vy = -ball.vy
        end

        if ball.y >= windowHeight - ball.r and ball.vy > 0 then
            ball.vy = -ball.vy
        end

        ball.x = ball.x + ball.vx * dt
        ball.y = ball.y + ball.vy * dt
    end

    marching_squares.update(dt, balls)
end

function love.draw()
    -- love.graphics.scale(0.95)
    -- love.graphics.translate(10, 10)
    marching_squares.draw(false, false)

    -- for _, ball in ipairs(balls) do
    --     love.graphics.push("all")
    --     love.graphics.setColor(ball.color)
    --     love.graphics.circle("line", ball.x, ball.y, ball.r)
    --     love.graphics.pop()
    -- end
end
