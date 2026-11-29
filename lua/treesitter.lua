-- Treesitter config (nvim-treesitter `main` branch)
local ts = require("nvim-treesitter")

ts.install({ "c", "cpp", "go", "lua", "python", "rust", "typescript", "vimdoc", "vim" })

local max_filesize = 100 * 1024 -- 100 KB
local no_indent = { python = true }

local function attach(buf, lang)
    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
    if ok and stats and stats.size > max_filesize then
        return
    end
    if not pcall(vim.treesitter.start, buf, lang) then
        return
    end
    -- Only use treesitter indent when the language ships an indent query;
    -- otherwise keep Vim's filetype indent (indent/<ft>.vim).
    if not no_indent[lang] and vim.treesitter.query.get(lang, "indents") then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
    callback = function(args)
        local buf = args.buf
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
            return
        end
        local managed = vim.tbl_contains(ts.get_available(), lang)
        if not managed or vim.tbl_contains(ts.get_installed(), lang) then
            -- Installed by nvim-treesitter, or bundled with Neovim (if at all)
            if vim.treesitter.language.add(lang) then
                attach(buf, lang)
            end
        else
            -- auto_install: fetch the missing parser, then attach
            ts.install(lang):await(function()
                if vim.api.nvim_buf_is_valid(buf) then
                    attach(buf, lang)
                end
            end)
        end
    end,
})
