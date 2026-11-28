require('which-key').setup({
    triggers = {},
    preset = 'classic',
    icons = {
        breadcrumb = '>', -- symbol used in the command line area that shows your active key combo
        separator = '→', -- symbol used between a key and it's label
        -- separator = '->', -- symbol used between a key and it's label
        group = '+', -- symbol prepended to a group
        ellipsis = '…',
        -- Set to false to disable all mapping icons, both those explicitly added in a mapping and those from rules
        mappings = false,
        -- Set to `false` to disable keymap icons from rules
        rules = false,
        -- Use the highlights from mini.icons. When `false`, it will use `WhichKeyIcon` instead
        colors = false,
        keys = {
            Up              = '<Up>',
            Down            = '<Down>',
            Left            = '<Left>',
            Right           = '<Right>',
            C               = '<C>',
            M               = '<A>',
            D               = '<D>',
            S               = '<S>',
            CR              = '<CR>',
            Esc             = '<Esc>',
            ScrollWheelDown = '<MWDown>',
            ScrollWheelUp   = '<MWUp>',
            NL              = '<NL>',
            BS              = '<BS>',
            Space           = '<Spc> ',
            Tab             = '<Tab> ',
            F1              = '<F1>',
            F2              = '<F2>',
            F3              = '<F3>',
            F4              = '<F4>',
            F5              = '<F5>',
            F6              = '<F6>',
            F7              = '<F7>',
            F8              = '<F8>',
            F9              = '<F9>',
            F10             = '<F10>',
            F11             = '<F11>',
            F12             = '<F12>',
        },
    },
    win = {
        no_overlap = false,
        wo = {
            winblend = 15, -- value between 0-100 0 for fully opaque and 100 for fully transparent
        },
    },
    layout = {
        width = { min = 20 }, -- min and max width of the columns
        spacing = 1,          -- spacing between columns
    },
    replace = {
        key = {
            function(key)
                local formatted_key = require('which-key.view').format(key)
                formatted_key = formatted_key:gsub('%>%<', '-')
                formatted_key = formatted_key:gsub('(%w)>([^%s])', '%1-%2>')
                return formatted_key
            end,
        },
    },
})

require('which-key').add({
    { '<leader>z',  group = 'spell' },
    { '<leader>p',  group = 'file' },
    { '<leader>f',  group = 'find' },
    { '<leader>g',  group = 'goto' },
    { '<leader>h',  group = 'harpoon' },
    { '<leader>m',  group = 'make' },
    { '<leader>c',  group = 'convert' },
    { '<leader>ct', group = 'case' },
    { '<leader>q',  group = 'multicursor' },
    { '<leader>,',  group = 'flash' },
    { '<leader>v',  group = 'git' },
    { '<leader>vr', group = 'reset' },
    { '<leader>vs', group = 'stage' },
    { '<leader>vp', group = 'preview' },
    { '<leader>vb', group = 'blame' },
    { '<leader>vd', group = 'diff' },
})

vim.keymap.set({ 'n', 'v' }, '<leader>?', function()
    require('which-key').show()
end, { noremap = true, silent = true, desc = 'Open which-key' })
