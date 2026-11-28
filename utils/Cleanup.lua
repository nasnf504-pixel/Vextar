-- Owns connections and other disposable resources.
local Cleanup = {}
Cleanup.__index = Cleanup

local function dispose(item)
    local kind = typeof(item)
    if kind == "RBXScriptConnection" then
        item:Disconnect()
    elseif kind == "Instance" then
        item:Destroy()
    elseif kind == "function" then
        item()
    elseif kind == "thread" then
        if coroutine.status(item) ~= "dead" then task.cancel(item) end
    elseif kind == "table" and type(item.Destroy) == "function" then
        item:Destroy()
    else
        error("Unsupported cleanup resource: " .. tostring(kind))
    end
end

function Cleanup.new()
    return setmetatable({ items = {}, closed = false }, Cleanup)
end

function Cleanup:Give(item)
    if self.closed then
        local ok, err = pcall(dispose, item)
        if not ok then warn("[Cleanup] " .. tostring(err)) end
    else
        self.items[#self.items + 1] = item
    end
    return item
end

function Cleanup:Destroy()
    if self.closed then return end
    self.closed = true
    for i = #self.items, 1, -1 do
        local item = self.items[i]
        self.items[i] = nil
        local ok, err = pcall(dispose, item)
        if not ok then warn("[Cleanup] " .. tostring(err)) end
    end
end

return Cleanup

