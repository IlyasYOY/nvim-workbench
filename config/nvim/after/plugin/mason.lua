local mason = require "mason"

mason.setup {
    PATH = "append",
    ui = {
        icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
        },
    },
}

vim.defer_fn(function()
    require("mason-tool-installer").setup {
        ensure_installed = {
            "buf",
            "golangci-lint",
            "mdsf",
            "protolint",
        },
        run_on_start = not vim.g.ilyasyoy_runtime_check,
        start_delay = 0,
    }
end, 0)
