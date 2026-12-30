-- Build once per script run, after SetFolder and before LoadAutoloadConfig.
local SeparateConfigs = {}

function SeparateConfigs:BuildConfigSection(Manager, Tab, Mode: string, IconName: string?)
    assert(type(Mode) == "string" and Mode:match("^[%w][%w _%-]*$") and not Mode:find("%s$") and #Mode <= 32,
        "Use a mode name of 1-32 letters, digits, spaces, underscores or hyphens starting with a letter or digit")

    Manager:SetSubFolder("modes/mode-" .. Mode:lower())
    Manager:GetAutoloadConfig()
    local Box = Manager:BuildConfigSection(Tab, IconName)
    Box:SetDescription("Mode: " .. Mode)
    return Box
end

return SeparateConfigs
