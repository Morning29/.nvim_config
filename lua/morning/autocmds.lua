do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Comments wrap at `textwidth` regardless of filetype-specific options --------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('morning_ft_opts_group', { clear = true }),
        pattern = '*',
        --- @param _ vim.api.keyset.create_autocmd.callback_args
        callback = function(_)
            vim.opt_local.textwidth = 120
            vim.opt_local.formatoptions:append('c')
            vim.opt_local.formatoptions:remove('t') -- Keeps regular code from wrapping
        end,
    })
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Wezterm tab title -----------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    -- NOTE 20/11/26 HSU: Wezterm tab title
    vim.api.nvim_create_autocmd('BufEnter', {
        group = vim.api.nvim_create_augroup('morning_buf_opts_group', { clear = true }),
        callback = vim.schedule_wrap(function()
            require('morning.util').request_term_sequence(('\x1b]1;$$NVIM:%s\x1b\\'):format(vim.bo.filetype))

            -- TODO 20/11/26 HSU: This is bugged with kitty multiple cursors protocol...
            -- req_sequence('\x1b[>q', {
            --     ui = ui,
            --     callback = function(resp)
            --         if resp:lower():find('wezterm') then
            --             req_sequence(('\x1b]1;$$NVIM:%s\x1b\\'):format(vim.bo.filetype), { ui = ui })
            --             return true
            --         end
            --     end,
            -- })
        end),
    })
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Always know when recording a macro ------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    local recording_group = vim.api.nvim_create_augroup('morning_recording', { clear = true })

    local colors = require('morning.util').colors
    vim.api.nvim_create_autocmd('RecordingEnter', {
        desc = 'Change cursor shape when recording macro.',
        group = recording_group,
        ---@param _ vim.api.keyset.create_autocmd.callback_args
        callback = function(_)
            vim.opt.guicursor = 'n-v-c-sm:block-blinkon200-blinkoff200,i-ci-ve:ver25-blinkon200-blinkoff200,r-cr-o:hor20-blinkon200-blinkoff200'
            vim.api.nvim_set_hl(0, 'CursorLine', { bg = colors.fg_editor_dim, update = true })
            vim.api.nvim_set_hl(0, 'Statusline', { fg = colors.fg_editor, blink = true, update = true })
            vim.api.nvim_set_hl(0, 'StatuslineNC', { fg = colors.fg_editor, update = true })
        end,
    })
    vim.api.nvim_create_autocmd('RecordingLeave', {
        desc = 'Revert cursor shape when no longer recording macro.',
        group = recording_group,
        ---@param _ vim.api.keyset.create_autocmd.callback_args
        callback = function(_)
            vim.api.nvim_set_hl(0, 'CursorLine', { bg = colors.bg_cursorline, update = true })
            vim.api.nvim_set_hl(0, 'Statusline', { fg = colors.NONE, blink = false, update = true })
            vim.api.nvim_set_hl(0, 'StatuslineNC', { fg = colors.NONE, update = true })
            vim.opt.guicursor = 'n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20'
        end,
    })
end
