
local mp = require 'mp'

local cpu_usage = 0
local last_total = nil
local last_idle = nil

local function read_cpu()
    local f = io.open("/proc/stat", "r")
    if not f then return end

    local line = f:read("*l")
    f:close()

    if not line then return end

    local values = {}
    for n in line:gmatch("%d+") do
        table.insert(values, tonumber(n))
    end

    if #values < 5 then return end

    local idle = values[4] + (values[5] or 0)
    local total = 0

    for _, v in ipairs(values) do
        total = total + v
    end

    if last_total then
        local dt = total - last_total
        local di = idle - last_idle

        if dt > 0 then
            cpu_usage = math.floor((dt - di) * 100 / dt + 0.5)
        end
    end

    last_total = total
    last_idle = idle
end

mp.add_periodic_timer(1, read_cpu)
read_cpu()

local function update_display()
    local fps = mp.get_property_number("estimated-vf-fps")
        or mp.get_property_number("container-fps")
        or 0

    mp.osd_message(string.format(
        "CPU: %d%%  |  FPS: %.0f",
        cpu_usage,
        fps
    ), 0.15)
end

mp.add_periodic_timer(0.033, update_display)
