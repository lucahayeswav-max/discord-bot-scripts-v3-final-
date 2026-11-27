-- blox-trade.lua
local CommF = game:GetService("ReplicatedStorage"):WaitForChild("CommF_")
local g = getgenv()

-- state: g.blox_trade_id, g.blox_mode
g.blox_trade_id = g.blox_trade_id or nil
g.blox_mode = g.blox_mode or "sniff"

local function sniff()
    local old_namecall
    old_namecall = hookmetamethod(game, "__namecall", function(self, ...)
        if getnamecallmethod() == "FireServer" and self == CommF then
            local args = {...}
            local parts = {}
            for i, v in ipairs(args) do parts[i] = tostring(v) end
            local line = table.concat(parts, " | ")
            print("[CommF] " .. line)
            -- grab trade id from the accept/decline call
            if args[1] == "Trade" and (args[2] == "Accept" or args[2] == "Decline") then
                g.blox_trade_id = tostring(args[3])
                print("[sniffer] captured trade_id = " .. g.blox_trade_id)
            end
        end
        return old_namecall(self, ...)
    end)
    print("[sniffer] hooked. open a trade, accept once. id will auto-capture.")
end

local function freeze()
    if not g.blox_trade_id then
        warn("[freeze] no trade_id. run sniffer + trade first in same session.")
        return
    end
    local id = g.blox_trade_id
    print("[freeze] running with trade_id = " .. id)

    task.spawn(function()
        while task.wait(0.01) do
            pcall(function() CommF:FireServer("Trade", "Update", id) end)
        end
    end)

    task.delay(28, function()
        for i = 1, 10 do
            pcall(function() CommF:FireServer("Trade", "Accept", id) end)
            task.wait(0.02)
        end
    end)
end

if g.blox_mode == "sniff" then
    sniff()
elseif g.blox_mode == "freeze" then
    freeze()
else
    warn("[blox-trade] mode must be 'sniff' or 'freeze'")
end