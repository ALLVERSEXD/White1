local success, err = pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/ALLVERSEXD/White1/refs/heads/main/Celestial_SpaceX_Update_v21.luaDone"))()
end)

if not success then
    warn("Failed to execute external script: " .. tostring(err))
end
