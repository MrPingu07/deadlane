local parameters = {}

local function loadSettings()
    local data = love.filesystem.read("settings.ini")

    if not data then
        return
    end

    local section = nil

    for line in data:gmatch("[^\r\n]+") do
        line = line:match("^%s*(.-)%s*$")

        if line:match("^%[.+%]$") then
            section = line:match("^%[(.+)%]$")

        else
            local key, value =
                line:match("^([^=]+)=(.+)$")

            if key and value and section then
                key = key:match("^%s*(.-)%s*$")
                value = value:match("^%s*(.-)%s*$")

                if section == "display" then
                    if key == "width" then
                        parameters.width = tonumber(value)

                    elseif key == "height" then
                        parameters.height = tonumber(value)

                    elseif key == "stripHeight" then
                        parameters.stripHeight = tonumber(value)
                    end
                end
            end
        end
    end
end

parameters.width = 800
parameters.height = 450
parameters.stripHeight = 40

loadSettings()

return parameters
