require('lazydev').setup({
    library = {
        vim.fn.stdpath('config'),
        { path = 'wezterm-types', mods = { 'wezterm' } },
    },
})
