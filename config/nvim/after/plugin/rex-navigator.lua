local block = vim.env.REX_BLOCK
if not block or block == "" then
    return
end

-- Newer Rex shells provide a block ID but no session ID. Rex accepts the
-- block ID as a session selector, which keeps the handoff scoped to this pane.
if not vim.env.REX_SESSION or vim.env.REX_SESSION == "" then
    vim.env.REX_SESSION = block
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
