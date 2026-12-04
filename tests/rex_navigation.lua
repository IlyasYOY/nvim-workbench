local config = vim.fn.stdpath "config" .. "/after/plugin/rex-navigator.lua"
local function press(key)
    vim.api.nvim_feedkeys(vim.keycode(key), "mx", false)
end

-- Start with the same mappings a non-Rex session would have.
local control = {}
for _, key in ipairs { "h", "j", "k", "l" } do
    control[key] = vim.fn.maparg("<C-" .. key .. ">", "n")
end
vim.env.REX_SESSION, vim.env.REX_BLOCK = "session:unscoped", nil
dofile(config)
for _, name in ipairs { "Left", "Down", "Up", "Right" } do
    assert(not vim.fn.maparg("<D-M-" .. name .. ">", "n"):find "RexNavigate")
end

-- Rex can launch a shell with only REX_BLOCK, as on the current Mac client.
vim.env.REX_SESSION, vim.env.REX_BLOCK = nil, "block:test"
dofile(config)
assert(vim.env.REX_SESSION == vim.env.REX_BLOCK)
for _, name in ipairs { "Left", "Down", "Up", "Right" } do
    for _, mode in ipairs { "n", "t" } do
        local previous_key = "<M-S-" .. name .. ">"
        assert(not vim.fn.maparg(previous_key, mode):find "RexNavigate")
    end
end
local calls = {}
local system = vim.system
vim.system = function(argv)
    assert(argv[2] == "--autostart=false")
    assert(argv[7] == vim.env.REX_SESSION and argv[9] == vim.env.REX_BLOCK)
    assert(argv[13] == "wrap=false")
    table.insert(calls, argv[12])
    return {
        wait = function()
            return { code = 0 }
        end,
    }
end

for _, axis in ipairs { { "vsplit", "Left", "Right" }, { "split", "Up", "Down" } } do
    vim.cmd "only!"
    vim.cmd(axis[1])
    local near = "<D-M-" .. axis[2] .. ">"
    local far = "<D-M-" .. axis[3] .. ">"
    vim.cmd.wincmd(axis[2] == "Left" and "H" or "K")
    local first = vim.api.nvim_get_current_win()
    press(far)
    assert(vim.api.nvim_get_current_win() ~= first and #calls == 0)
    press(far)
    assert(#calls == 1 and calls[1] == "direction=" .. axis[3]:lower())
    press(near)
    assert(vim.api.nvim_get_current_win() == first and #calls == 1)
    press(near)
    assert(#calls == 2 and calls[2] == "direction=" .. axis[2]:lower())
    calls = {}
end
for key, before in pairs(control) do
    assert(vim.fn.maparg("<C-" .. key .. ">", "n") == before)
end
vim.system = system

vim.env.REX_SESSION = "session:explicit"
dofile(config)
assert(vim.env.REX_SESSION == "session:explicit")
print "Rex split navigation passed"
