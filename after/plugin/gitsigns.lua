require('gitsigns').setup({
    signs                        = {
        add          = { text = '┃' },
        change       = { text = '┃' },
        delete       = { text = '_' },
        topdelete    = { text = '‾' },
        changedelete = { text = '~' },
        untracked    = { text = '┆' },
    },
    signcolumn                   = true,  -- Toggle with `:Gitsigns toggle_signs`
    numhl                        = false, -- Toggle with `:Gitsigns toggle_numhl`
    linehl                       = false, -- Toggle with `:Gitsigns toggle_linehl`
    word_diff                    = false, -- Toggle with `:Gitsigns toggle_word_diff`
    watch_gitdir                 = {
        follow_files = true,
    },
    auto_attach                  = true,
    attach_to_untracked          = false,
    current_line_blame           = false,
    current_line_blame_opts      = {
        virt_text = true,
        virt_text_pos = 'eol',
        delay = 1000,
        ignore_whitespace = false,
        virt_text_priority = 100,
    },
    current_line_blame_formatter = '<author>|<author_time:%Y-%m-%d %H:%M> (<author_time:%R>)|<summary>',
    sign_priority                = 6,
    update_debounce              = 100,
    status_formatter             = nil,   -- Use default
    max_file_length              = 40000, -- Disable if file is longer than this (in lines)
    preview_config               = {
        -- Options passed to nvim_open_win
        border = 'single',
        style = 'minimal',
        relative = 'cursor',
        row = 0,
        col = 1,
    },
    on_attach                    = function(bufnr)
        if vim.bo.filetype == 'oil' then
            return false
        end

        local gitsigns = require('gitsigns')

        local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
        end

        map('n', ']c', function()
            if vim.wo.diff then
                vim.cmd.normal({ ']c', bang = true })
            else
                gitsigns.nav_hunk('next')
            end
        end)

        map('n', '[c', function()
            if vim.wo.diff then
                vim.cmd.normal({ '[c', bang = true })
            else
                gitsigns.nav_hunk('prev')
            end
        end)

        map({ 'o', 'x' }, 'hgh', ':<C-U>Gitsigns select_hunk<CR>', { desc = 'Git hunk text object' })

        --- @format disable
        local visual_reset_hunk = function() gitsigns.reset_hunk{ vim.fn.line('.'), vim.fn.line('v') } end
        map('n', '<leader>vrh', gitsigns.reset_hunk,                               { desc = 'Git reset hunk'          })
        map('v', '<leader>vrh', visual_reset_hunk,                                 { desc = 'Visual git reset hunk'   })
        map('n', '<leader>vrb', gitsigns.reset_buffer,                             { desc = 'Git reset buffer'        })
        map('n', '<leader>vss', gitsigns.stage_buffer,                             { desc = 'Git stage buffer'        })
        map('n', '<leader>vsh', gitsigns.stage_hunk,                               { desc = 'Git stage hunk'          })
        map('n', '<leader>vph', gitsigns.preview_hunk,                             { desc = 'Git preview hunk'        })
        map('n', '<leader>vpi', gitsigns.preview_hunk_inline,                      { desc = 'Git preview hunk inline' })
        map('n', '<leader>vbb', function() gitsigns.blame_line{ full = true } end, { desc = 'Git blame line hunk'     })
        map('n', '<leader>vbt', gitsigns.toggle_current_line_blame,                { desc = 'Git current linke blame' })
        map('n', '<leader>vdd', gitsigns.diffthis,                                 { desc = 'Git diff against index'  })
        map('n', '<leader>vdi', gitsigns.toggle_word_diff,                         { desc = 'Git diff inline'  })
        map('n', '<leader>vdD', function() gitsigns.diffthis('~') end,             { desc = 'Git diff'                })
    end,
})
