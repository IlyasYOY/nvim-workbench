assert(vim.v.errmsg == "", "Neovim startup failed: " .. vim.v.errmsg)

for _, command in ipairs {
    "AgentReview",
    "SpellFix",
    "DapContinue",
    "DBUI",
    "ObsNvimNewNote",
} do
    assert(vim.fn.exists(":" .. command) == 0, command .. " is still available")
end

local retired_plugins = {
    "agent-review.nvim",
    "obs.nvim",
    "spellfix.nvim",
    "nvim-dap",
    "nvim-dap-go",
    "nvim-dap-python",
    "nvim-dap-ui",
    "nvim-dap-virtual-text",
    "nvim-jdtls",
    "nvim-nio",
    "plenary.nvim",
    "nvim-lspconfig",
    "test-toggle.nvim",
    "vim-dadbod",
    "vim-dadbod-completion",
    "vim-dadbod-ui",
}
for _, path in ipairs(vim.api.nvim_list_runtime_paths()) do
    for _, name in ipairs(retired_plugins) do
        assert(
            vim.fs.basename(path) ~= name,
            name .. " is still on runtimepath"
        )
    end
end

local core = require "ilyasyoy.functions.core"
assert(
    vim.fn.filereadable(
        core.resolve_relative_to_workbench "config/.golangci.yml"
    ) == 1
)

for _, server in ipairs {
    "bashls",
    "basedpyright",
    "gopls",
    "jdtls",
    "kotlin_lsp",
    "lua_ls",
    "tinymist",
    "tsgo",
} do
    assert(not vim.lsp.is_enabled(server), server .. " is still enabled")
end

local function open_filetype(filetype)
    vim.api.nvim_set_current_buf(vim.api.nvim_create_buf(true, false))
    vim.bo.filetype = filetype
end

for filetype, prefix in pairs {
    go = "Go",
    java = "Java",
    javascript = "JS",
    lua = "Lua",
    python = "Python",
    typescript = "TS",
    typescriptreact = "TSX",
} do
    open_filetype(filetype)
    assert(vim.fn.exists(":" .. prefix .. "ToggleTest") == 0)
    assert(vim.fn.maparg("<localleader>ot", "n") == "")
end

open_filetype "go"
assert(vim.fn.exists ":GoTestFunction" == 2)
assert(vim.fn.exists ":Monotask" == 2)
assert(vim.fn.exists ":QfStore" == 2)

if vim.treesitter.language.add "go" then
    vim.api.nvim_buf_set_lines(
        0,
        0,
        -1,
        false,
        { "package check", "", "func example() {}" }
    )
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
    vim.cmd "normal ]f"
    assert(vim.fn.line "." == 3, "Tree-sitter did not jump to the Go function")
    vim.bo.modified = false
else
    assert(vim.fn.maparg("]f", "n") == "", "Go navigation requires a parser")
end

assert(vim.g.db_ui_save_location == nil)
assert(vim.fn.isdirectory(vim.fn.getcwd() .. "/sql") == 0)
open_filetype "sql"
assert(vim.bo.omnifunc ~= "vim_dadbod_completion#omni")
-- A fresh headless run has no downloaded dictionary for Russian.
vim.api.nvim_clear_autocmds {
    event = "SpellFileMissing",
    group = "nvim.spellfile",
}
open_filetype "markdown"
assert(vim.fn.maparg("<leader>nn", "n") == "")
assert(vim.fn.exists ":ObsNvimNewNote" == 0)
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "# First", "", "## Second" })
vim.cmd "normal gO"
assert(vim.bo.filetype == "qf", "Markdown outline did not open quickfix")
assert(#vim.fn.getloclist(0) == 2, "Markdown outline lost its headings")
vim.cmd "lclose"
vim.cmd "enew!"

assert(vim.fn.maparg("[c", "n") == "", "[c must retain native diff navigation")

dofile(core.resolve_relative_to_workbench "tests/fugitive_oil.lua")
dofile(core.resolve_relative_to_workbench "tests/rex_navigation.lua")
assert(vim.v.errmsg == "", "Neovim runtime reported an error: " .. vim.v.errmsg)
