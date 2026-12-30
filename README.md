# Obsidian UI Library
**Documentation:** https://docs.mspaint.cc/obsidian

**Source code to documentation site:** https://github.com/mspaint-cc/docs.mspaint.cc/tree/main/src/content/obsidian

## Separate configs by game mode

After `SaveManager:SetFolder(...)`, replace the usual `SaveManager:BuildConfigSection(...)` call with the first three lines below. Keep the existing autoload call at the end of setup.

```lua
local SeparateConfigs = loadstring(game:HttpGet(repo .. "addons/SeparateConfigs.lua"))()
local mode = game.PlaceId == 123456789 and "Lobby" or "Game"
SeparateConfigs:BuildConfigSection(SaveManager, Tabs.Settings, mode)

SaveManager:LoadAutoloadConfig()
```

Replace 123456789 with your lobby place ID. For modes that share a place, pass the mode from your script when it builds the UI. The mode stays fixed for that run.

The Configuration panel shows the active mode. Each mode has its own list and autoload choices, so both can use a config named Default. This Account takes priority over All Accounts within that mode. Existing configs stay in their original folder. The add-on uses the manager's subfolder slot and stores Lobby under `settings/modes/mode-lobby`.
