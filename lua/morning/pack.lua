if vim.g.pack_loaded then
    return
end

if vim.pack == nil then
    vim.notify(
        'vim.pack is not available. This config needs nvim-0.12+',
        vim.log.levels.ERROR
    )
    return
end

vim.api.nvim_create_autocmd('PackChanged', {
    group = vim.api.nvim_create_augroup('morning_pack', { clear = true }),
    --- @param ev vim.api.keyset.create_autocmd.callback_args
    callback = function(ev)
        --- @type vim.event.packchanged.data
        local data = ev.data
        if data.spec.name ~= 'nvim-treesitter' then
            return
        end
        if data.kind == 'install' or data.kind == 'update' then
            vim.cmd('TSUpdate')
        end
    end,
})

-- TODO 19/11/26 HSU: Get rid of friendly-snippets? It provides 9999999 useless snippets for useless languages and
-- about 3 useful snippets for real languages. I guess it's nice for when I have to write a few lines of a language
-- I never use for some reason?
-- TODO 19/11/26 HSU: Stretch goal: Replace LuaSnip with a plugin written by someone who isn't the must deranged
-- programmer of all time. Preferably someting that has even remotely readable docs.
-- TODO 19/11/26 HSU: Switch off my forks in case oil.nvim async fix/oil-lsp-diagnostics windows fixes are
-- implemented. ('stevearc/oil.nvim', 'JezerM/oil-lsp-diagnostics.nvim')

-- NOTE 20/11/26 HSU: Plugins are stored at 'nvim_data/site/pack/core/opt'.
local gh = function(repo) return 'https://github.com/' .. repo end
vim.pack.add({
    -- NOTE 19/11/26 HSU: vim.pack has no `depends`. Order of this list is the load order.
    gh'nvim-treesitter/nvim-treesitter',
    gh'nvim-lua/plenary.nvim',
    gh'nvim-telescope/telescope.nvim',                        -- plenary.nvim
    { src = gh'ThePrimeagen/harpoon', version = 'harpoon2' }, -- plenary.nvim, nvim-treesitter if creating a harpoon picker
    -- nvim-cmp
    gh'L3MON4D3/LuaSnip',
    gh'rafamadriz/friendly-snippets',
    gh'saadparwaiz1/cmp_luasnip',
    gh'hrsh7th/cmp-nvim-lsp',
    gh'hrsh7th/cmp-cmdline',
    gh'hrsh7th/cmp-path',
    gh'f3fora/cmp-spell',
    gh'hrsh7th/nvim-cmp',
    -- oil
    gh'Morning29/oil-async-ft-fix.nvim',
    gh'malewicz1337/oil-git.nvim',                      -- oil.nvim
    gh'Morning29/oil-lsp-diagnostics-windows-fix.nvim', -- oil.nvim
    -- mini
    gh'nvim-mini/mini.nvim',
    gh'echasnovski/mini.indentscope', -- mini.nvim
    gh'echasnovski/mini.cursorword',  -- mini.nvim
    -- lsp
    gh'neovim/nvim-lspconfig',
    gh'williamboman/mason.nvim',
    gh'williamboman/mason-lspconfig.nvim', -- mason.nvim, nvim-lspconfig
    --
    gh'DrKJeff16/wezterm-types',
    gh'folke/lazydev.nvim',
    --
    gh'folke/flash.nvim',
    gh'folke/todo-comments.nvim',
    gh'junegunn/vim-easy-align',
    gh'kylechui/nvim-surround',
    gh'lewis6991/gitsigns.nvim',
    gh'mbbill/undotree',
    gh'rafcamlet/nvim-luapad',
    gh'stevearc/conform.nvim',
    gh'tpope/vim-obsession',
    gh'tpope/vim-repeat',
}, { confirm = false })

vim.g.pack_loaded = true
