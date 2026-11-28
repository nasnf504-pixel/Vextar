-- Opt-in timings for synchronous, non-yielding UI callbacks.
local Profiler = {}
Profiler.__index = Profiler

function Profiler.new()
    return setmetatable({ enabled = false, samples = {} }, Profiler)
end

function Profiler:SetEnabled(enabled)
    self.enabled = enabled == true
end

function Profiler:Measure(name, callback, ...)
    if not self.enabled then return callback(...) end
    local start = os.clock()
    local markers = type(debug.profilebegin) == "function" and type(debug.profileend) == "function"
    if markers then debug.profilebegin(name) end
    local result = table.pack(pcall(callback, ...))
    if markers then debug.profileend() end
    local ms = (os.clock() - start) * 1000
    local item = self.samples[name]
    if not item then
        item = { count = 0, total = 0, peak = 0 }
        self.samples[name] = item
    end
    item.count = item.count + 1
    item.total = item.total + ms
    item.peak = math.max(item.peak, ms)
    if not result[1] then error(result[2], 0) end
    return table.unpack(result, 2, result.n)
end

function Profiler:Snapshot(reset)
    local rows = {}
    for name, item in pairs(self.samples) do
        rows[#rows + 1] = { name = name, count = item.count,
            totalMs = item.total, averageMs = item.total / item.count, peakMs = item.peak }
    end
    table.sort(rows, function(a, b) return a.totalMs > b.totalMs end)
    if reset then self.samples = {} end
    return rows
end

function Profiler:Report(reset)
    for _, row in ipairs(self:Snapshot(reset)) do
        print(string.format("[Profiler] %s | calls=%d | total=%.3f ms | avg=%.3f ms | peak=%.3f ms",
            row.name, row.count, row.totalMs, row.averageMs, row.peakMs))
    end
end

return Profiler

