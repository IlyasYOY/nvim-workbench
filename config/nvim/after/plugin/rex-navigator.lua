if not vim.env.REX_SESSION or vim.env.REX_SESSION == "" then
    return
end

local ok, err = pcall(function()
    vim.pack.add({ "https://github.com/baggiponte/rex-navigator.nvim" }, {
        confirm = not vim.g.ilyasyoy_runtime_check,
    })
    require("rex-navigator").setup { mappings = false, wrap = false }
end)
if not ok then
    vim.notify(
        "Rex navigation unavailable: " .. tostring(err),
        vim.log.levels.WARN
    )
    return
end

for _, direction in ipairs { "Left", "Down", "Up", "Right" } do
    local key = "<D-M-" .. direction .. ">"
    local command = "<Cmd>RexNavigate" .. direction .. "<CR>"
    vim.keymap.set("n", key, command, { silent = true })
    vim.keymap.set("t", key, "<C-\\><C-n>" .. command, { silent = true })
end
