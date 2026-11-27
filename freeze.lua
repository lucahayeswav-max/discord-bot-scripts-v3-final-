-- freeze.lua
local CommF = game:GetService("ReplicatedStorage"):WaitForChild("CommF_")
local trade_id = "REPLACE_ME"

task.spawn(function()
    while task.wait(0.01) do
        pcall(function() CommF:FireServer("Trade", "Update", trade_id) end)
    end
end)

task.delay(28, function()
    for i = 1, 10 do
        pcall(function() CommF:FireServer("Trade", "Accept", trade_id) end)
        task.wait(0.02)
    end
end)

print("[freeze] running. trade_id=" .. trade_id)