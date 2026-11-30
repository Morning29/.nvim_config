require('oil').setup({
    default_file_explorer = true,
    buf_options = {
        buflisted = false,
        bufhidden = 'hide',
    },
    win_options = {
        wrap          = false,
        signcolumn    = 'auto',
        cursorcolumn  = false,
        foldcolumn    = '0',
        spell         = false,
        list          = false,
        conceallevel  = 3,
        concealcursor = 'nvic',
    },
    skip_confirm_for_simple_edits = false,  -- :h oil.skip_confirm_for_simple_edits
    prompt_save_on_select_new_entry = true, -- :h oil.prompt_save_on_select_new_entry
    delete_to_trash = true,                 -- :h oil-trash
    cleanup_delay_ms = 2000,
    lsp_file_methods = {
        enabled          = true,
        timeout_ms       = 1000,
        autosave_changes = true,
    },
    constrain_cursor = 'editable',
    watch_for_changes = true, -- Watch the file system and reload oil on changes
    keymaps = {
        ['gp']    = { 'actions.preview', opts = { desc = 'Oil toggle preview', horizontal = true } },
        ['-']     = { 'actions.parent', opts = { desc = 'Oil parent' }, mode = 'n' },
        ['<C-c>'] = { 'actions.close', opts = { desc = 'Oil close' }, mode = 'n' },
        ['=']     = { 'actions.open_cwd', opts = { desc = 'Oil open cwd' }, mode = 'n' },
        ['`']     = { 'actions.cd', opts = { desc = 'Oil cd' }, mode = 'n' },
        ['g.']    = { 'actions.toggle_hidden', opts = { desc = 'Oil toggle hidden' }, mode = 'n' },
        ['g?']    = { 'actions.show_help', opts = { desc = 'Oil help' }, mode = 'n' },
        ['gs']    = { 'actions.change_sort', opts = { desc = 'Oil change sort' }, mode = 'n' },
        ['<CR>']  = { 'actions.select', opts = { desc = 'Oil select' } },
        ['<F5>']  = { 'actions.refresh', opts = { desc = 'Oil refresh' } },
        ['gx']    = { 'actions.open_external', opts = { desc = 'Oil open external' } },
    },
    use_default_keymaps = false,
    view_options = {
        show_hidden      = true,
        natural_order    = 'fast',
        case_insensitive = true,
        sort             = {
            { 'type', 'asc' },
            { 'name', 'asc' },
        },
    },
    -- EXPERIMENTAL support for performing file operations with git
    git = {
        add = function(path) return false end,
        mv  = function(src_path, dest_path) return false end,
        rm  = function(path) return false end,
    },
    float = {
        padding       = 2,
        max_width     = 0.8,
        max_height    = 0.9,
        -- border     = { '┌', '─', '┐', '│', '┘', '─', '└', '│' },
        border        = { ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ' },
        win_options   = {
            winblend     = 0,
            winhighlight = 'EndOfBuffer:,SignColumn:,NormalFloat:MsgArea,FloatBorder:Comment,FloatTitle:SpecialKey',
        },
        get_win_title = nil, -- fun(winid: integer): string
        preview_split = 'below',
        ---@param conf vim.api.keyset.win_config
        ---@return vim.api.keyset.win_config
        override      = function(conf)
            -- conf.style = 'minimal'
            return conf
        end, -- TODO 20/11/26 HSU: Could fix highlights/layout with this. return conf
    },
    preview_win = {
        update_on_cursor_moved = true,
        preview_method         = 'scratch',
        ---@param _ string (filename)
        ---@return boolean
        disable_preview        = function(_) return false end,
        -- border              = { '┌', '─', '┐', '│', '┘', '─', '└', '│' },
        border                 = { ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ' },
        win_options            = {
            winblend = 0,
            winhighlight = 'EndOfBuffer:,SignColumn:,NormalFloat:MsgArea,FloatBorder:Comment,FloatTitle:SpecialKey',
        },
    },
    -- Configuration for the floating action confirmation window
    confirmation = {
        max_width   = 0.9,
        min_width   = { 20, 0.2 }, -- max(20 cols, 20% of total)
        width       = nil,         -- Set width directly
        max_height  = 0.9,
        min_height  = { 5, 0.1 },  -- max(5 rows, 10% of total)
        height      = nil,
        border      = nil,
        win_options = { winblend = 0 },
    },
    -- Configuration for the floating progress window
    progress = {
        max_width        = 0.9,
        min_width        = { 40, 0.4 },
        width            = nil,
        max_height       = { 10, 0.9 },
        min_height       = { 5, 0.1 },
        height           = nil,
        border           = nil,
        minimized_border = 'none',
        win_options      = { winblend = 0 },
    },
    ssh = { border = nil },
    keymaps_help = { border = nil }, -- g?
})

require('oil-git').setup({
    debounce_ms               = 50,
    show_file_highlights      = true,
    show_directory_highlights = false,
    show_file_symbols         = true,
    show_directory_symbols    = true,
    show_ignored_files        = true,           -- Show ignored file status
    show_ignored_directories  = true,           -- Show ignored directory status
    show_branch               = false,          -- Show current Git branch in oil buffers
    branch_format             = ' branch: %s ', -- Format string for branch display
    symbol_position           = 'signcolumn',   -- "eol", "signcolumn", or "none"
    ignore_gitsigns_update    = true,           -- Ignore GitSignsUpdate events (fallback for flickering)
    debug                     = false,          -- false, "minimal", or "verbose"
    symbols                   = {
        file      = { added = '+', modified = ' ', renamed = 'R', deleted = 'D', copied = 'C', conflict = '!', untracked = '?', ignored = ' ' },
        directory = { added = '+', modified = '~', renamed = '*', deleted = '-', copied = '*', conflict = '~', untracked = '?', ignored = ' ' },
    },
    can_use_signcolumn        = function(_) return true end, -- Optional callback(bufnr): nil|bool|string
})

require('oil-lsp-diagnostics').setup({
    count = true,
    parent_dirs = true,
    diagnostic_colors = {
        error = 'DiagnosticError',
        warn  = 'DiagnosticWarn',
        info  = 'DiagnosticInfo',
        hint  = 'DiagnosticHint',
    },
    -- TODO 24/10/26 HSU: Maybe use the actual symbols from vim.diagnostics?
    diagnostic_symbols = { error = '', warn = '', info = '', hint = '' },
})

vim.keymap.set('n', '<leader>pv', function() require('oil').open() end, { desc = 'Oil window' })
vim.keymap.set('n', '<leader>pf', function() require('oil').open_float() end, { desc = 'Oil float' })
