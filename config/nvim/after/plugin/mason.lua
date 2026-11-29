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
        start_delay = 0,
    }
end, 0)
