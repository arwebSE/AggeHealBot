local H = dofile("tests/support.lua")
local s, a = H.start()
local function piece(host, asset)
    for _, child in ipairs(s.frames) do
        if child.parent == host then
            for _, region in ipairs(child.regions) do
                if region.texture and region.texture:match(asset .. "$") then return region, child end
            end
        end
    end
end

local playerArc, playerGlow = piece(PlayerFrame, "PlayerGlowArc")
local targetArc, targetGlow = piece(a.targetButton, "TargetGlowArc")
assert(playerArc and targetArc and playerArc.point[1] == "TOPLEFT" and targetArc.point[1] == "TOPRIGHT")
assert(playerGlow.animation:IsPlaying() and targetGlow.animation:IsPlaying())
local function forbidden() error("portrait glow must not read screen coordinates") end
PlayerFrame.healthbar.GetRight = forbidden
TargetFrame.healthbar.GetLeft = forbidden
PlayerFrame.portrait.GetHeight = function() return H.restricted end
local lastWidth = playerArc:GetWidth()
a.UpdateBuffIndicator(PlayerFrame, "Thorns", 467)
a.UpdateBuffIndicator(a.targetButton, "Thorns", 467)
assert(playerArc:GetWidth() == lastWidth and targetArc:IsShown())
a.UpdateBuffIndicator(PlayerFrame, "Thorns", 467, nil, "Too far")
assert(not playerArc:IsShown() and not playerGlow.animation:IsPlaying())
assert(PlayerFrame.regions[2]:IsShown() and PlayerFrame.regions[2].alpha == 0.4)
a.UpdateBuffIndicator(PlayerFrame, "Thorns", 467)
assert(playerArc:IsShown() and playerGlow.animation:IsPlaying())
a.HideBuffIndicators()
assert(not PlayerFrame.regions[2]:IsShown() and not targetGlow.animation:IsPlaying())

local rounded = a.CreateGlow(s.party, s.party, true)
assert(#rounded == 8 and rounded[5].texture.texture:match("FrameGlowCorner$"))
a.SetGlow(rounded, {1, 0.3, 0.25}, true)
assert(rounded[5].texture:IsShown() and rounded[5].pulse:IsPlaying())
a.SetGlow(rounded, {}, false)
assert(not rounded[5].texture:IsShown() and not rounded[5].pulse:IsPlaying())
print("PASS: mirrored portrait glows, secret geometry, badge availability and rounded pulse lifecycle")

s, a = H.start({db = {customFrames = true}})
for _, unit in ipairs({"player", "targettarget", "partypet1", "raidpet1"}) do
    if unit == "raidpet1" then
        s.raid = true
        s:Event("GROUP_ROSTER_UPDATE")
    end
    local frame = a.CustomFrameForUnit(unit)
    a.UpdateBuffIndicator(frame, "Thorns", 467)
    local badge = frame.indicatorLayer.regions[1]
    local barTop = frame:GetHeight() - frame.healthBar:GetHeight() - frame.healthBar.point[5]
    assert(badge.point[1] == "TOPRIGHT" and badge:GetHeight() - badge.point[5] < barTop)
end
print("PASS: custom watcher badges clear the health bars")
