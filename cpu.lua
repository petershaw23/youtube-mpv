local mp = require 'mp'

-- Eigenes Overlay: überschreibt keine anderen OSD-Meldungen
-- (Lautstärke, Spulen, Untertitel usw.)
local overlay = mp.create_osd_overlay("ass-events")
local last_total, last_idle

-- CPU-Last in Prozent seit dem letzten Aufruf, nil wenn (noch) unbekannt
local function read_cpu()
    local f = io.open("/proc/stat", "r")
    if not f then return end

    local line = f:read("*l")
    f:close()

    if not line then return end

    -- user nice system idle iowait irq softirq steal
    -- (guest-Werte sind bereits in user enthalten)
    local values = {}
    for n in line:gmatch("%d+") do
        values[#values + 1] = tonumber(n)
        if #values == 8 then break end
    end

    if #values < 5 then return end

    local idle = values[4] + values[5]
    local total = 0

    for _, v in ipairs(values) do
        total = total + v
    end

    local usage
    if last_total and total > last_total then
        local dt = total - last_total
        usage = math.floor((dt - (idle - last_idle)) * 100 / dt + 0.5)
        usage = math.max(0, math.min(100, usage))
    end

    last_total, last_idle = total, idle
    return usage
end

local function update()
    local cpu = read_cpu()
    local fps = mp.get_property_number("estimated-vf-fps")
        or mp.get_property_number("container-fps")
        or 0

    overlay.data = string.format(
        "{\\an9\\fs22\\bord1.5}CPU: %s%%  |  FPS: %.0f",
        cpu or "--",
        fps
    )
    overlay:update()
end

update()
mp.add_periodic_timer(1, update)
