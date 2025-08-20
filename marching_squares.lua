marching_squares = {}

local polygon_table = {
    {},
    { 0, 7, 4 },
    { 1, 4, 5 },
    { 0, 7, 5, 1 },
    { 2, 6, 5 },
    { 0, 7, 6, 2, 5, 4 },
    { 1, 4, 6, 2 },
    { 0, 7, 6, 2, 1 },
    { 3, 7, 6 },
    { 0, 3, 6, 4 },
    { 1, 4, 7, 3, 6, 5 },
    { 0, 1, 5, 6, 3 },
    { 2, 3, 7, 5 },
    { 0, 4, 5, 2, 3 },
    { 1, 2, 3, 7, 4 },
    { 0, 1, 2, 3 }
}

local function new_node(x, y, weight)
    return {
        x = x,
        y = y,
        weight = weight,
        color = { 0, 0, 0 }
    }
end

local function new_anti_node(n1, n2)
    return {
        node1 = n1,
        node2 = n2,
    }
end

local function compute_cost(square)
    local cost = 0

    if square.nodes[1].weight > 1 then
        cost = cost + 1
    end

    if square.nodes[2].weight > 1 then
        cost = cost + 2
    end

    if square.nodes[3].weight > 1 then
        cost = cost + 4
    end

    if square.nodes[4].weight > 1 then
        cost = cost + 8
    end

    return cost
end

local function compute_anti_node(anti_nodes)
    local n1, n2 = anti_nodes.node1, anti_nodes.node2

    local x, y = (n1.x + n2.x) / 2, (n1.y + n2.y) / 2

    -- local t = ((1 - n1.weight) / (n2.weight - n1.weight))
    --
    -- local x = n1.x + (n2.x - n1.x) * t
    -- local y = n1.y + (n2.y - n1.y) * t
    return x, y
end

function marching_squares.setup(resolution)
    squares = {}
    nodes = {}

    cell_size = windowWidth / resolution

    cell_count_x = math.ceil(windowWidth / cell_size)
    cell_count_y = math.ceil(windowHeight / cell_size)

    for i = 1, cell_count_x + 1 do
        nodes[i] = {}
        squares[i] = {}

        local x = (i - 1) * cell_size
        for j = 1, cell_count_y + 1 do
            local y = (j - 1) * cell_size
            nodes[i][j] = new_node(x, y, 0)

            if i > 1 and j > 1 then
                local n0 = nodes[i - 1][j]
                local n1 = nodes[i][j]
                local n2 = nodes[i][j - 1]
                local n3 = nodes[i - 1][j - 1]

                squares[i - 1][j - 1] = {
                    x = n0.x,
                    y = n0.y,
                    nodes = { n0, n1, n2, n3 },
                    anti_nodes = {
                        new_anti_node(n0, n1),
                        new_anti_node(n1, n2),
                        new_anti_node(n2, n3),
                        new_anti_node(n3, n0)
                    }
                }
            end
        end
    end
end

function marching_squares.update(dt, balls)
    for i = 1, cell_count_x + 1 do
        for j = 1, cell_count_y + 1 do
            local node = nodes[i][j]
            node.weight = 0
            node.color = { 0, 0, 0 }

            for _, ball in ipairs(balls) do
                local w = (ball.r * ball.r) / (((node.x - ball.x) * (node.x - ball.x)) + ((node.y - ball.y) * (node.y - ball.y)))
                node.weight = node.weight + w

                w = math.min(w, 1)

                for i = 1, 3 do
                    node.color[i] = node.color[i] + ball.color[i] * w
                end
            end
        end
    end
end

function marching_squares.draw(draw_grid, draw_nodes)
    for i = 1, cell_count_x do
        for j = 1, cell_count_y do
            local square = squares[i][j]
            local cost = compute_cost(square)
            local polygon = polygon_table[cost + 1]
            local points = {}

            local color = { 0, 0, 0 }
            local influences = 0

            if polygon and #polygon > 0 then
                for i = 1, #polygon do
                    local p = polygon[i]

                    if p < 4 then
                        local node = square.nodes[p + 1]

                        table.insert(points, node.x)
                        table.insert(points, node.y)

                        influences = influences + 1
                        for i = 1, 3 do
                            color[i] = color[i] + node.color[i]
                        end
                    else
                        local anti_node = square.anti_nodes[(p - 4) + 1]
                        local x, y = compute_anti_node(anti_node)

                        table.insert(points, x)
                        table.insert(points, y)
                    end
                end

                for i = 1, 3 do
                    color[i] = color[i] / influences
                end

                love.graphics.push("all")
                love.graphics.setColor(color)
                love.graphics.polygon("fill", unpack(points))
                love.graphics.pop()
            end

            if draw_grid then
                love.graphics.rectangle('line', square.x, square.y, cell_size, cell_size)
            end
        end
    end

    if draw_nodes then
        for i = 1, cell_count_x + 1 do
            for j = 1, cell_count_y + 1 do
                love.graphics.push("all")

                local node = nodes[i][j]
                love.graphics.setColor(node.weight, 0, (1 - node.weight))
                love.graphics.circle('fill', node.x, node.y, 2.5)

                love.graphics.pop()
            end
        end
    end
end

return marching_squares
