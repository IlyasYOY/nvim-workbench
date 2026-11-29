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

for filetype, prefix in pairs {
    go = "Go",
    java = "Java",
    javascript = "JS",
    lua = "Lua",
    python = "Python",
    typescript = "TS",
    typescriptreact = "TSX",
} do
    vim.cmd.enew()
    vim.bo.filetype = filetype
    assert(vim.fn.exists(":" .. prefix .. "ToggleTest") == 0)
    assert(vim.fn.maparg("<localleader>ot", "n") == "")
end

vim.cmd.enew()
vim.bo.filetype = "go"
assert(vim.fn.exists ":GoTestFunction" == 2)
assert(vim.fn.exists ":Monotask" == 2)
assert(vim.fn.exists ":QfStore" == 2)

assert(vim.g.db_ui_save_location == nil)
assert(vim.fn.isdirectory(vim.fn.getcwd() .. "/sql") == 0)
vim.cmd.enew()
vim.bo.filetype = "sql"
assert(vim.bo.omnifunc ~= "vim_dadbod_completion#omni")
vim.cmd.enew()
-- A fresh headless run has no downloaded dictionary for Russian.
vim.api.nvim_clear_autocmds {
    event = "SpellFileMissing",
    group = "nvim.spellfile",
}
vim.bo.filetype = "markdown"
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
