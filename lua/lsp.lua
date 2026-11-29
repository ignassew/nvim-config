-- LSP config (Neovim 0.11+ native `vim.lsp.config` / `vim.lsp.enable`)

-- Per-server settings, merged on top of nvim-lspconfig's defaults.
-- Servers listed here are also ensured to be installed by mason.
local servers = {
    lua_ls = {
        settings = {
            Lua = {
                workspace = { checkThirdParty = false },
                telemetry = { enable = false },
            },
        },
    },
    rust_analyzer = {
        settings = {
            ["rust-analyzer"] = {
                procMacro = { enable = true },
                diagnostics = {
                    experimental = { enable = false }
                }
            }
        },
    },
    jdtls = {
        root_dir = function(bufnr, on_dir)
            local root = vim.fs.root(bufnr, { '.git', 'pom.xml', 'build.gradle', 'mvnw', 'gradlew' })
            on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
        end,
    }
}

require("mason").setup({
    PATH = "append"
})

-- nvim-cmp supports additional completion capabilities, so broadcast that to all servers
vim.lsp.config("*", {
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

for name, config in pairs(servers) do
    vim.lsp.config(name, config)
end

-- Keymaps, set whenever an LSP attaches to a buffer
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
    callback = function(event)
        local bufnr = event.buf
        local telescope = require("telescope.builtin")

        local nmap = function(keys, func, desc)
            if desc then
                desc = 'LSP: ' .. desc
            end

            vim.keymap.set('n', keys, func, { buffer = bufnr, desc = desc })
        end

        nmap('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
        nmap('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')

        nmap('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
        nmap('gr', telescope.lsp_references, '[G]oto [R]eferences')
        nmap('gI', vim.lsp.buf.implementation, '[G]oto [I]mplementation')
        nmap('<leader>D', vim.lsp.buf.type_definition, 'Type [D]efinition')
        nmap('<leader>ds', telescope.lsp_document_symbols, '[D]ocument [S]ymbols')
        nmap('<leader>ws', telescope.lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

        -- See `:help K` for why this keymap
        nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
        nmap('<C-K>', vim.lsp.buf.signature_help, 'Signature Documentation')

        nmap('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

        nmap('<leader>f', vim.lsp.buf.format, "Format current buffer")
    end,
})

-- Ensure the servers above are installed; every mason-installed server
-- is enabled automatically (`automatic_enable` defaults to true).
require("mason-lspconfig").setup({
    ensure_installed = vim.tbl_keys(servers),
})
