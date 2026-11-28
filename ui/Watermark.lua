-- Updates existing labels only; does not create or restyle UI objects.
local Watermark = {}

local function setText(label, value)
    if label.Text ~= value then label.Text = value end
end

function Watermark.attach(options)
    local state = options.state
    local labels = options.labels
    local runService = options.runService
    local stats = options.stats
    local scheduler = options.scheduler
    local profiler = options.profiler
    local fpsConnection, pingActive, pingItem = nil, false, nil
    local frames, elapsed, closed = 0, 0, false
    local controller = {}

    local function stopFps()
        if fpsConnection then fpsConnection:Disconnect(); fpsConnection = nil end
        frames, elapsed = 0, 0
    end

    local function startFps()
        if fpsConnection then return end
        fpsConnection = runService.RenderStepped:Connect(function(dt)
            frames = frames + 1
            elapsed = elapsed + dt
            -- Zero on the existing slider means automatic, not per-frame text layout.
            local interval = math.max(state.refresh or 0, 0.25)
            if elapsed < interval then return end
            if elapsed > 0 then
                setText(labels.fps, "FPS: " .. math.floor(frames / elapsed + 0.5))
            end
            frames, elapsed = 0, 0
        end)
    end

    local function readPing()
        if not pingItem or not pingItem.Parent then
            local network = stats:FindFirstChild("Network")
            local server = network and network:FindFirstChild("ServerStatsItem")
            pingItem = server and server:FindFirstChild("Data Ping")
        end
        if not pingItem then return nil end
        local ok, value = pcall(pingItem.GetValue, pingItem)
        if not ok then pingItem = nil; return nil end
        if type(value) == "number" and value == value and value >= 0 and value < math.huge then
            return math.floor(value + 0.5)
        end
    end

    local function updatePing()
        local value
        if profiler then value = profiler:Measure("UI.Watermark.Ping", readPing)
        else value = readPing() end
        setText(labels.ping, "Ping: " .. tostring(value or "--"))
    end

    function controller:Sync()
        if closed then return end
        local visible = state.watermark == true
        local fps = visible and state.fps == true
        local ping = visible and state.ping == true
        labels.root.Visible = visible
        labels.fps.Visible = fps
        labels.ping.Visible = ping
        labels.sep2.Visible = fps or ping
        labels.sep3.Visible = fps and ping
        if fps then startFps() else stopFps(); setText(labels.fps, "FPS: --") end
        if ping and not pingActive then
            pingActive = true
            updatePing()
            scheduler:Add("UI.Watermark.Ping", 1, updatePing)
        elseif not ping and pingActive then
            pingActive = false
            scheduler:Remove("UI.Watermark.Ping")
            pingItem = nil
            setText(labels.ping, "Ping: --")
        end
    end

    function controller:Destroy()
        if closed then return end
        closed = true
        stopFps()
        if pingActive then scheduler:Remove("UI.Watermark.Ping") end
        pingActive, pingItem = false, nil
    end

    controller:Sync()
    return controller
end

return Watermark

