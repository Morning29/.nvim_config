vim.g.clipboard = nil
vim.cmd('colorscheme simplerdarcula')

-------------
-- vim.opt --
-------------

vim.opt.rnu           = true
vim.opt.nu            = true
vim.opt.mouse         = 'nvi'

vim.opt.conceallevel  = 0
vim.opt.cursorline    = true
vim.opt.guicursor     = 'n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20'

vim.opt.ignorecase    = true
vim.opt.inccommand    = 'nosplit'

vim.opt.tabstop       = 4
vim.opt.softtabstop   = 4
vim.opt.shiftwidth    = 4
vim.opt.expandtab     = true

vim.opt.smartindent   = true
vim.opt.wrap          = false
vim.opt.swapfile      = false
vim.opt.backup        = false
vim.opt.undofile      = true
vim.opt.hlsearch      = true
vim.opt.incsearch     = true
vim.opt.termguicolors = true
vim.opt.scrolloff     = 4

vim.opt.more          = true
vim.opt.signcolumn    = 'yes'
vim.opt.updatetime    = 500
vim.opt.list          = true

vim.opt.foldenable    = false

vim.opt.pumheight     = 30
vim.opt.pumwidth      = 60
vim.opt.textwidth     = 120

-- NOTE 18/11/26 HSU: Comments wrap (gw etc.) at `textwidth`, regardless of filetype.
-- TODO 18/11/26 HSU: Make this filetype dependent?.
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('morning_ft_opts_group', { clear = true }),
    pattern = '*',
    callback = function(args)
        vim.opt_local.textwidth = 120
        vim.opt_local.formatoptions:append('c')
        vim.opt_local.formatoptions:remove('t') -- Keeps regular code from wrapping
    end,
})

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

-- Default: "ltToOCF"
vim.opt.shortmess      = vim.opt.shortmess + {
    a = true, -- l+m+r+w ("1 lines, 2 bytes" -> "1L, 2B", "[Modified]" -> "[+]", "[readonly]" -> "[RO]", "written" -> "[w]", "appended" -> "[a]")
    W = true, -- don't give "written" or "[w]" when writing a file
    I = true, -- don't give the intro message when starting Vim
    c = true, -- don't give |ins-completion-menu| messages ("-- XXX completion (YYY)", "match 1 of 2", "The only match", "Pattern not found", "Back at original", etc.)
    C = true, -- don't give messages while scanning for ins-completion items, for instance "scanning tags"
    t = true, -- truncate file message at the start if it is too long to fit on the command-line, "<" will appear in the left most column; ignored in Ex mode
}
-- Default: "tcqj"
vim.opt.formatoptions  = vim.opt.formatoptions + {
    j = true,  -- Attempt to remove comment char(s) when joining comment lines with 'J'
    c = true,  -- Autowrap comments when reaching 'textwidth'
    r = false, -- Automatically insert comment char(s) when pressing <Enter> in insert mode
    o = false, -- Automatically insert comment char(s) when using 'o' and 'O'
    q = true,  -- Allow formatting of comments with 'gq'
    l = true,  -- Don't format long lines in insert mode
}

vim.opt.cmdheight      = 1
vim.opt.autowrite      = true
vim.opt.laststatus     = 2
vim.opt.shiftround     = true
vim.opt.showmode       = false

vim.opt.sessionoptions = { 'buffers', 'curdir', 'tabpages', 'winsize', 'help', 'globals', 'skiprtp', 'folds' }

vim.opt.sidescrolloff  = 1
vim.opt.smoothscroll   = true

vim.opt.smartcase      = true

vim.opt.splitkeep      = 'screen'

vim.opt.virtualedit    = 'block,onemore'
vim.opt.wildmode       = 'longest:full,full'

vim.opt.fillchars      = {
    foldopen = 'V',
    foldclose = '>',
    fold = ' ',
    foldsep = ' ',
    diff = '╱',
    eob = ' ',
}

-- TODO 03/11/26 HSU: I remember adding these, but I don't remember why.
-- vim.opt.path:append(",**/include")
-- vim.opt.isfname:remove("#'")

do
    --------------
    -- Platform --
    --------------

    -- NOTE 18/11/26 HSU: vim.fn.has() returns a number, and 0 is true in Lua...
    if vim.fn.has('win32') == 1 then
        vim.g.python3_host_prog = [[C:\Python315\python.exe]]
    elseif vim.fn.has('wsl') == 1 then
        -- This doesn't work well, consider simply never using wsl again.
        local wsl_paste = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))'
        vim.g.clipboard = {
            name = 'WSL Clipboard',
            copy = { ['+'] = 'clip.exe', ['*'] = 'clip.exe' },
            paste = { ['+'] = wsl_paste, ['*'] = wsl_paste },
            cache_enabled = true,
        }
    elseif vim.fn.has('unix') == 1 then
        -- 'unix' is also true for WSL, so remember to check for 'wsl' before it.
        -- TODO 20/11/26 HSU: The 'wsl' block would probably want to falltrough into this block. Although, when that
        -- becomes relevant I've ditched Windows, and I never have to worry about wsl ever again anyway.
    end
end

do
    --------------------------------------------------------------------------------------------------------------------
    -- nvim 0.13 -------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------

    -- NOTE 20/11/26 HSU: Any version greater than 0.13 also `vim.fn.has` 0.13.
    local nvim_013_or_greater = vim.fn.has('nvim-0.13') == 1

    if not nvim_013_or_greater then
        require('vim._core.ui2').enable({
            enable = true,
            msg = {
                ---@type 'cmd'|'msg' Default message target, either in the cmdline or in a separate ephemeral message window.
                ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target or table mapping |ui-messages| kinds and triggers to a target.
                targets = 'cmd',
                cmd = {
                    height = 0.5, -- Maximum height while expanded for messages beyond 'cmdheight'.
                },
                dialog = {
                    height = 0.5,
                },
                msg = {
                    height = 0.5,
                    timeout = 4000, -- Time a message is visible in the message window.
                },
                pager = {
                    height = 1,
                },
            },
        })
    end

    -- NOTE 18/11/26 HSU: msg.cmd.height and msg.timeout moved to 'messagesopt' in 0.13 and ui2 errors if they are
    -- passed there (vim/_core/ui2.lua `validate_old_cfg`).
    if nvim_013_or_greater then
        require('vim._core.ui2').enable({
            enable = true,
            msg = {
                ---@type 'cmd'|'msg' Default message target, either in the cmdline or in a separate ephemeral message window.
                ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target or table mapping |ui-messages| kinds and triggers to a target.
                targets = 'cmd',
                cmd = { -- Options related to messages in the cmdline window.
                },
                dialog = {
                    height = 0.5, -- Maximum height.
                },
                msg = {
                    height = 0.5, -- Maximum height.
                },
                pager = {
                    height = 0.999, -- Maximum height.
                },
            },
        })

        -- default "hit-enter,history:500,progress:c"
        vim.opt.messagesopt = vim.opt.messagesopt + {
            'hit-enter',
            'history:2000',
            'progress:c',
            'maxheight:50',
            'pager:<CR>',
            'timeout:4000',
        }
    end
end


do
    --------------------------------------------------------------------------------------------------------------------
    -- Statusline ------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------

    -- NOTE 20/11/26 HSU: Neovim default:
    -- [[\~
    --    %<%f %h%w%m%r %{% \~
    --        v:lua.require('vim._core.util').term_exitcode() \~
    --    %}%=%{% \~
    --        luaeval('(package.loaded[''vim.ui''] and vim.api.nvim_get_current_win() == tonumber(vim.g.actual_curwin or -1) and vim.ui.progress_status()) or '''' ')\~
    --    %}%{% \~
    --        &showcmdloc == 'statusline' ? '%-10.S ' : '' \~
    --    %}%{% \~
    --        exists('b:keymap_name') ? '<'..b:keymap_name..'> ' : '' \~
    --    %}%{% \~
    --        &busy > 0 ? '◐ ' : '' \~
    --    %}%{% \~
    --        luaeval('(package.loaded[''vim.diagnostic''] and next(vim.diagnostic.count()) and vim.diagnostic.status() .. '' '') or '''' ') \~
    --    %}%{% \~
    --        &ruler ? ( &rulerformat == '' ? '%-14.(%l,%c%V%) %P' : &rulerformat ) : '' \~
    --    %} \~
    -- ]]

    local custom_statusline =
        [[%{% v:lua.require('morning.util').status_line_mode() %}]] ..
        [[ %<%f %#StatuslineNC#%h%w%m%r ]] ..
        [[%{% v:lua.require('vim._core.util').term_exitcode() %}]] ..
        -----------------------------------------------------------------------------
        [[%=]] ..
        -----------------------------------------------------------------------------
        [[%{% luaeval('(package.loaded[''vim.ui''] and vim.api.nvim_get_current_win() == tonumber(vim.g.actual_curwin or -1) and vim.ui.progress_status()) or '''' ')%}]] ..
        [[%{% &showcmdloc == 'statusline' ? '%-10.S ' : '' %} ]] ..
        [[%{% exists('b:keymap_name') ? '<'..b:keymap_name..'> ' : '' %}]] ..
        [[%{% &busy > 0 ? '[BUSY] ' : '' %}]] ..
        [[%{% luaeval('(package.loaded[''vim.diagnostic''] and next(vim.diagnostic.count()) and vim.diagnostic.status() .. '' '') or '''' ') %} ]] ..
        [[%{% &ruler ? ( &rulerformat == '' ? '%-14.(%y %l,%c%V%) %P' : &rulerformat ) : '' %} ]]

    vim.opt.statusline = custom_statusline
end

do
    --------------------
    -- vim.diagnostic --
    --------------------

    local status = {}
    -- if false then
    --     local hl_map = {
    --         [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
    --         [vim.diagnostic.severity.WARN]  = 'DiagnosticSignWarn',
    --         [vim.diagnostic.severity.INFO]  = 'DiagnosticSignInfo',
    --         [vim.diagnostic.severity.HINT]  = 'DiagnosticSignHint',
    --     }
    --     local signs = {
    --         [vim.diagnostic.severity.ERROR] = 'E',
    --         [vim.diagnostic.severity.WARN]  = 'W',
    --         [vim.diagnostic.severity.INFO]  = 'I',
    --         [vim.diagnostic.severity.HINT]  = 'H',
    --     }
    --
    --     status = {
    --         --- @param counts table<vim.diagnostic.Severity,integer>
    --         --- @return string
    --         format = function(counts)
    --             if next(counts) == nil then
    --                 return ""
    --             end
    --             local items = {}
    --             for level, _ in ipairs(vim.diagnostic.severity) do
    --                 local count = counts[level] or 0
    --                 if count > 0 then
    --                     -- table.insert(items, ("%%#%s#%s%%##:%s"):format(hl_map[level], signs[level], count))
    --                     table.insert(items, ("%%#%s#%s%%##%s"):format(hl_map[level], signs[level], count))
    --                 end
    --             end
    --             return table.concat(items, " ")
    --         end
    --     }
    -- end

    vim.diagnostic.config({
        update_in_insert = false,
        jump = {
            -- float = true,
            on_jump = function(_, bufnr)
                vim.diagnostic.open_float({
                    bufnr = bufnr,
                    scope = 'cursor',
                    focus = false,
                })
            end,
        },
        signs = {
            text = {
                [vim.diagnostic.severity.ERROR] = 'E',
                [vim.diagnostic.severity.WARN]  = 'W',
                [vim.diagnostic.severity.INFO]  = 'I',
                [vim.diagnostic.severity.HINT]  = 'H',
            },
        },
        status = status,
    })
end
