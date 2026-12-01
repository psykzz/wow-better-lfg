local events
function CreateFrame()
    events = {
        RegisterEvent = function() end,
        UnregisterEvent = function() end,
        SetScript = function(self, _, handler) self.onEvent = handler end,
    }
    return events
end

function hooksecurefunc(target, method, callback)
    if type(target) == "string" then
        callback = method
        local original = _G[target]
        _G[target] = function(...)
            original(...)
            callback(...)
        end
    else
        local original = target[method]
        target[method] = function(...)
            original(...)
            callback(...)
        end
    end
end

local entry = { hooks = {}, clicks = 0 }
function entry:HookScript(script, handler)
    assert(script == "OnClick")
    self.hooks[#self.hooks + 1] = handler
end

function LFGBrowseSearchEntry_Init(row, data)
    row.resultID = data.resultID
end

local results = {}
C_LFGList = {
    GetSearchResultInfo = function(id) return results[id] end,
}
local shift = false
function IsShiftKeyDown() return shift end
local canInvite = true
local invites = {}
function LFGBrowseUtil_GetInviteActionForResult(id)
    if canInvite then
        local name = results[id].leaderName
        return "Invite", function() invites[#invites + 1] = name end
    end
end

LFGBrowseFrame = {
    UpdateResultList = function()
        LFGBrowseSearchEntry_Init(entry, { resultID = 1 })
    end,
}
LFGBrowseFrameScrollBox = {}
LFGBrowseFrameOptionsButton = {}
Menu = { ModifyMenu = function() end }

assert(loadfile("BetterLFGFilters.lua"))("BetterLFGFilters")
events.onEvent(events, "PLAYER_LOGIN")

local function click(button, shiftDown)
    shift = shiftDown
    entry.clicks = entry.clicks + 1
    for _, hook in ipairs(entry.hooks) do
        hook(entry, button)
    end
end

results[1] = { numMembers = 1, leaderName = "Alice-Realm" }
assert(#entry.hooks == 1)
click("LeftButton", false)
click("RightButton", true)
assert(#invites == 0)
click("LeftButton", true)
assert(#invites == 1 and invites[1] == "Alice-Realm")

LFGBrowseSearchEntry_Init(entry, { resultID = 2 })
results[2] = { numMembers = 1, leaderName = "Bob-Realm" }
assert(#entry.hooks == 1)
click("LeftButton", true)
assert(#invites == 2 and invites[2] == "Bob-Realm")

canInvite = false
click("LeftButton", true)
canInvite = true
results[2].numMembers = 2
click("LeftButton", true)
results[2].numMembers = 1
results[2].hasSelf = true
click("LeftButton", true)
results[2].hasSelf = false
results[2].isDelisted = true
click("LeftButton", true)
results[2] = nil
click("LeftButton", true)
assert(#invites == 2)
assert(entry.clicks == 9)

print("player invite tests passed")
