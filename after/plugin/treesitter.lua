do
    local ts = require('nvim-treesitter')
    -- NOTE 18/11/26 HSU: It's a per-language judgement call whether ts indentation is an improvement over the builtin
    -- indent functionality.
    local treesitter_enabled_langs = {
        { lang = 'c',        use_ts_indent = false, ftypes = {} },
        { lang = 'lua',      use_ts_indent = true,  ftypes = {} },
        { lang = 'vim',      use_ts_indent = false, ftypes = {} },
        { lang = 'vimdoc',   use_ts_indent = false, ftypes = { 'help' } },
        { lang = 'query',    use_ts_indent = false, ftypes = {} },
        { lang = 'rust',     use_ts_indent = false, ftypes = {} },
        { lang = 'cpp',      use_ts_indent = false, ftypes = {} },
        { lang = 'zig',      use_ts_indent = false, ftypes = {} },
        { lang = 'odin',     use_ts_indent = true,  ftypes = {} },
        { lang = 'python',   use_ts_indent = false, ftypes = {} },
        { lang = 'glsl',     use_ts_indent = false, ftypes = {} },
        -- NOTE 12/05/26 HSU: ts indentexpr doesn't currently work properly for slang at all.
        { lang = 'slang',    use_ts_indent = false, ftypes = { 'shaderslang' } },
        { lang = 'markdown', use_ts_indent = false, ftypes = {} },
    }

    -- NOTE 18/11/26 HSU: Empty `ftypes` means the filetype is the language name.
    local langs_to_install, filetypes, ft_uses_ts_indent = {}, {}, {}
    for _, entry in ipairs(treesitter_enabled_langs) do
        langs_to_install[#langs_to_install + 1] = entry.lang
        for _, ft in ipairs(#entry.ftypes ~= 0 and entry.ftypes or { entry.lang }) do
            filetypes[#filetypes + 1] = ft
            if entry.use_ts_indent then
                ft_uses_ts_indent[ft] = true
            end
        end
    end

    ts.install(langs_to_install)

    vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('morning_treesitter', { clear = true }),
        pattern = filetypes,
        callback = function()
            vim.treesitter.start()
            if ft_uses_ts_indent[vim.bo.filetype] then
                -- nvim-treesitter indentation
                vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end,
    })
end

