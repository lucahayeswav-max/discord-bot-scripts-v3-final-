-- sniffer.lua
local CommF = game:GetService("ReplicatedStorage"):WaitForChild("CommF_")

local old_namecall
old_namecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if method == "FireServer" and self == CommF then
        local args = {...}
        local parts = {}
        for i, v in ipairs(args) do
            parts[i] = tostring(v)
        end
        print("[CommF] " .. table.concat(parts, " | "))
    end
    return old_namecall(self, ...)
end)

print("[sniffer] hooked. open a trade.")