-- One Heartbeat connection for periodic, non-yielding callbacks.
-- No connection remains when the last job is removed.
local Scheduler = {}
Scheduler.__index = Scheduler

function Scheduler.new(runService)
    return setmetatable({ runService = runService, jobs = {}, connection = nil, closed = false }, Scheduler)
end

function Scheduler:_sync()
    if self.closed or next(self.jobs) == nil then
        if self.connection then self.connection:Disconnect(); self.connection = nil end
        return
    end
    if self.connection then return end
    self.connection = self.runService.Heartbeat:Connect(function(dt)
        for name, job in pairs(self.jobs) do
            job.elapsed = job.elapsed + dt
            if job.elapsed >= job.interval then
                -- Do not replay missed ticks after a slow frame.
                job.elapsed = job.elapsed % job.interval
                local ok, err = pcall(job.callback)
                if not ok then
                    warn("[Scheduler] " .. name .. ": " .. tostring(err))
                    if self.jobs[name] == job then self.jobs[name] = nil end
                end
            end
        end
        self:_sync()
    end)
end

function Scheduler:Add(name, interval, callback)
    assert(not self.closed, "Scheduler closed")
    assert(type(name) == "string" and type(callback) == "function", "Invalid job")
    assert(type(interval) == "number" and interval >= 0.05 and interval < math.huge, "Invalid interval")
    self.jobs[name] = { interval = interval, elapsed = 0, callback = callback }
    self:_sync()
end

function Scheduler:Remove(name)
    self.jobs[name] = nil
    self:_sync()
end

function Scheduler:Destroy()
    if self.closed then return end
    self.closed = true
    self.jobs = {}
    self:_sync()
end

return Scheduler

