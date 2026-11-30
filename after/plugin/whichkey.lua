require('which-key').setup({
    triggers = {},
    preset = 'classic',
    plugins = {
        marks = true,         -- shows a list of your marks on ' and `
        registers = true,     -- shows your registers on " in NORMAL or <C-r> in INSERT mode
        spelling = {
            enabled = true,   -- enabling this will show WhichKey when pressing z= to select spelling suggestions
            suggestions = 20, -- how many suggestions should be shown in the list?
        },
        presets = {
            operators = true,    -- adds help for operators like d, y, ...
            motions = true,      -- adds help for motions
            text_objects = true, -- help for text objects triggered after entering an operator
            windows = true,      -- default bindings on <c-w>
            nav = true,          -- misc bindings to work with windows
            z = true,            -- bindings for folds, spelling and others prefixed with z
            g = true,            -- bindings for prefixed with g
        },
    },
    icons = {
        breadcrumb = '>', -- symbol used in the command line area that shows your active key combo
        separator = '→', -- symbol used between a key and it's label
        group = '+', -- symbol prepended to a group
        ellipsis = '…',
        mappings = false, -- disable all mapping icons, both those explicitly added in a mapping and those from rules
        rules = false, -- disable keymap icons from rules
        colors = false, -- Use the highlights from mini.icons. When `false`, it will use `WhichKeyIcon` instead
        keys = {
            Up              = '<Up>',
            Down            = '<Down>',
            Left            = '<Left>',
            Right           = '<Right>',
            C               = '<C>',
            M               = '<M>',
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
            F14             = '<F14|S-i>',
            F15             = '<F15|C-CR>',
            F16             = '<F16|C-[>',
            F17             = '<F17|C-S-o>',
            F25             = '<F25|C-F1>',
            F26             = '<F26|C-F2>',
        },
    },
    win = {
        padding = { 1, 1 }, -- { top/bottom, right/left }
        no_overlap = false,
        height = { min = 8, max = 40 },
        col = 0,
        row = math.huge,
        wo = {
            winblend = 0,
        },
    },
    layout = {
        width = { min = 20 }, -- { min, max } width of columns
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
    { '<leader>gc', group = 'calls' },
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
    { '<leader>/',  group = 'which-key' },
})
do
    require('which-key.plugins.registers').mappings = {
        plugin = 'registers',
        { '<leader>"', mode = { 'n', 'x' }, desc = 'registers' },
        { '<c-r>',     mode = { 'i', 'c' }, desc = 'registers' },
    }
    vim.keymap.set({ 'i', 'n', 'x', 'c' }, { '<C-/>', '<C-_>' }, function()
        require('which-key').show()
    end, { silent = true, desc = 'Open which-key' })
end
