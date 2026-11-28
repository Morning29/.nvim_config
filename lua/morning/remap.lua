vim.g.mapleader = ' '

do --- @format disable
    -- IJKL
    vim.keymap.set('', 'i', 'k', { noremap = true, silent = true })
    vim.keymap.set('', 'j', 'h', { noremap = true, silent = true })
    vim.keymap.set('', 'k', 'j', { noremap = true, silent = true })
    vim.keymap.set('', 'h', 'i', { noremap = true, silent = true })

    -- <C-h> != backspace
    vim.keymap.set({ 'n', 'i', 'v' }, '<C-h>', '<nop>', { desc = 'Clear <C-H> being backspace' })

    -- Escape from terminal mode
    vim.keymap.set('t', '<esc>', '<C-\\><C-n>', { noremap = true, silent = true })

    -- Clear search
    vim.keymap.set({'i', 'n'}, '<esc>', '<cmd>noh<cr><esc>', { noremap = true, silent = true, desc = 'Clear search hl' })

    -- Put the good jump to mark on the easy-to-reach key and the useless one on the carpal-tunnel-syndrome-ass key
    vim.keymap.set({ 'n' }, "'", '`', { noremap = true, silent = true })
    vim.keymap.set({ 'n' }, '`', "'", { noremap = true, silent = true })

    vim.keymap.set('n', '<C-n>', '<C-i>', { noremap = true, silent = true, desc = 'Jump list newer (was tag stack)' })
    vim.keymap.set('n', '<C-t>', '<C-o>', { noremap = true, silent = true, desc = 'Jump list older (was tag stack)' })

    vim.keymap.set('n', '<C-]>', 'g<C-]>', { noremap = true, silent = true, desc = 'Jump to tags without prompt' })

    vim.keymap.set('n', '<leader><C-t>', ':b#<cr>', { noremap = true, silent = true, desc = 'Jump to prev buffer' })

    -- tpope plugins use 'h' in place of 'i':
    -- https://github.com/tpope/vim-fugitive/issues/1425#issuecomment-995106715
    vim.g.nremap = { i = 'h' }
    vim.g.xremap = { i = 'h' }
    vim.g.oremap = { i = 'h' }
    -- NOTE 28/11/26 HSU: Configure terminal to send <F14> on <C-I>
    vim.keymap.set('n', '<C-J>', '<C-W>h', { noremap = true, silent = true, desc = 'Move to window on the left'      })
    vim.keymap.set('n', '<C-L>', '<C-W>l', { noremap = true, silent = true, desc = 'Move to window on the right'     })
    vim.keymap.set('n', '<F14>', '<C-W>k', { noremap = true, silent = true, desc = 'Move to window above (F14->C-i)' })
    vim.keymap.set('n', '<C-K>', '<C-W>j', { noremap = true, silent = true, desc = 'Move to window below'            })

    vim.keymap.set('n', 'J', 'mzJ`z', { noremap = true, silent = true, desc = 'J, but stay' })

    vim.keymap.set('n', '<leader>0', '<C-w>=', { desc = 'Equalize window sizes' })

    vim.keymap.set('n', '<F3>', '<cmd>cwindow<cr><cmd>crewind<cr>', { desc = 'Open quickfix/jump prev, close if no errs' })
    vim.keymap.set('n', '<F4>', '<cmd>cwindow<cr><cmd>cnext<cr>',   { desc = 'Open quickfix/jump next, close if no errs' })

    vim.keymap.set('n', '<leader>s', [[:%s/\V\<<C-r>=escape(expand("<cword>"),"\\")<CR>\>/<C-r>=escape(expand("<cword>"),"\/&")<CR>/gI<Left><Left><Left>]], { desc = 'Search/replace cword' })

    vim.keymap.set({ 'n', 'x' }, '<leader>a', '<Plug>(EasyAlign)')
end

do
    -------------------------
    -- Increment/decrement --
    -------------------------

    ---@param cmd string
    local function toggle_bool(cmd)
        local cword = vim.fn.expand('<cword>')
        local escape_escaped = vim.api.nvim_replace_termcodes('<esc>', true, false, true)
        if cword == 'true' then
            vim.api.nvim_feedkeys('ciwfalse' .. escape_escaped, 'in', false)
        elseif cword == 'false' then
            vim.api.nvim_feedkeys('ciwtrue' .. escape_escaped, 'in', false)
        elseif cword == 'True' then
            vim.api.nvim_feedkeys('ciwFalse' .. escape_escaped, 'in', false)
        elseif cword == 'False' then
            vim.api.nvim_feedkeys('ciwTrue' .. escape_escaped, 'in', false)
        else
            vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(cmd, true, false, true), 'n', false)
        end
    end

    -- TODO 28/11/26 HSU: Also if cword starts with #, treat is as if it started with 0x.
    vim.keymap.set({ 'n' }, '<C-A>',
        function() toggle_bool('<C-A>') end,
        { noremap = true, desc = 'Increment/toggle' }
    )
    vim.keymap.set({ 'n' }, '<C-X>',
        function() toggle_bool('<C-X>') end,
        { noremap = true, desc = 'Decrement/toggle' }
    )
end

do
    -----------------
    -- Multicursor --
    -----------------

    if vim.fn.has('nvim-0.13') == 0 then
        vim.keymap.set('n', 'Q', '<nop>', { noremap = true, silent = true })
    else --- @format disable
        local clear_cursors_cmd = [[<Cmd>nohlsearch|diffupdate|call nvim_buf_clear_namespace(0,nvim_create_namespace("nvim.multicursor"),0,-1)|normal! <C-L><CR>]]

        vim.keymap.set({ "n", "x" }, "<leader><C-Q>", clear_cursors_cmd, { noremap = true,  silent = true, desc = "Clear mcursors"                    })
        vim.keymap.set({ "n", "x" }, "<C-Q>",         "Q",               { noremap = true,  silent = true, desc = "Place mcursor"                     })
        vim.keymap.set({ "n",     }, "<leader>qq",    "zq",              { noremap = true,  silent = true, desc = "Place mcursor at motion"           })
        vim.keymap.set({ "x",     }, "<leader>qq",    "zq",              { noremap = true,  silent = true, desc = "Place mcursor at motion"           })
        vim.keymap.set({ "n", "x" }, "<leader>qr",    "gQ",              { noremap = false, silent = true, desc = "Restore prev mcursors"             })
        vim.keymap.set({ "n", "x" }, "<leader><C-a>", "g<C-a>",          { noremap = true,  silent = true, desc = "Insert ascending nums at mcursors" })
    end
end

do --- @format disable
    -----------------
    -- Up and Down --
    -----------------

    local ins_move_up = "<esc><cmd>m .-2<cr>==gi"

    vim.keymap.set("n", "<M-i>", "<cmd>m .-2<cr>==",        { desc = "Move line up"   })
    vim.keymap.set("n", "<M-k>", "<cmd>m .+1<cr>==",        { desc = "Move line down" })

    vim.keymap.set("i", "<M-i>", ins_move_up,               { desc = "Move line up"   })
    vim.keymap.set("i", "<M-k>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })

    vim.keymap.set("v", "<M-k>", ":m '>+1<cr>gv=gv",        { desc = "Move line down" })
    vim.keymap.set("v", "<M-i>", ":m '<-2<cr>gv=gv",        { desc = "Move line up"   })

    local fo_rem = function(fo, cmd) return "<cmd>set formatoptions-=" .. fo .. "<cr>" .. cmd end
    local fo_add = function(fo, cmd) return "<cmd>set formatoptions+=" .. fo .. "<cr>" .. cmd .. fo_rem(fo, "") end

    -- NOTE: Configure terminal to send <F15> on <C-CR>, <C-F15> on <C-S-CR>, and <F17> on <C-S-o>.
    vim.keymap.set("n", "o",       fo_rem("o", "o"),                 { noremap = true, silent = true, desc = "Enter insert below (no cmt char)"               })
    vim.keymap.set("n", "O",       fo_rem("o", "O"),                 { noremap = true, silent = true, desc = "Enter insert above (no cmt char)"               })
    vim.keymap.set("n", "<C-o>",   fo_add("o", "o"),                 { noremap = true, silent = true, desc = "Enter insert below (with cmt char)"             })
    vim.keymap.set("n", "<F17>",   fo_add("o", "O"),                 { noremap = true, silent = true, desc = "Enter insert above (with cmt char, F17->C-S-o)" })
    vim.keymap.set("i", "<CR>",    fo_rem("r", "<CR>"),              { noremap = true, silent = true, desc = "Insert below (no cmt char)"                     })
    vim.keymap.set("i", "<S-CR>",  fo_rem("r", "<CR>"..ins_move_up), { noremap = true, silent = true, desc = "Insert above (with cmt char)"                   })
    vim.keymap.set("i", "<F15>",   fo_add("r", "<CR>"),              { noremap = true, silent = true, desc = "Insert below (no cmt char, F15->C-CR)"          })
    vim.keymap.set("i", "<C-F15>", fo_add("r", "<CR>"..ins_move_up), { noremap = true, silent = true, desc = "Insert above (with cmt char, C-F15->C-S-CR)"    })
end

do
    ----------------------------
    -- Inner node text object --
    ----------------------------

    vim.keymap.set({ 'x', 'o' }, 'in', '<nop>')
    vim.keymap.del({ 'x', 'o' }, 'in')
    vim.keymap.set({ 'x', 'o' }, 'hn',
        function()
            if vim.treesitter.get_parser(nil, nil, { error = false }) then
                require('vim.treesitter._select').select_child(vim.v.count1)
            else
                vim.lsp.buf.selection_range(-vim.v.count1)
            end
        end,
        { desc = 'Select child (inner) node' }
    )
end

do --- @format disable
    ---------------
    -- Registers --
    ---------------

    vim.keymap.set({ 'n', 'i', 'x' }, '<M-y>', '"*y', { noremap = true, silent = true, desc = 'Yank to system clipboard'    })
    vim.keymap.set({ 'n', 'i', 'x' }, '<M-p>', '"*p', { noremap = true, silent = true, desc = 'Paste from system clipboard' })

    vim.keymap.set({ 'n', 'v' },  'd',  '"_d', { noremap = true, silent = true, desc = 'Delete to black hole'        })
    vim.keymap.set({ 'n', 'v' },  'D',  '"_D', { noremap = true, silent = true, desc = 'Delete to EOL to black hole' })
    vim.keymap.set({ 'n',     }, 'dd', '"_dd', { noremap = true, silent = true, desc = 'Delete line to black hole'   })

    vim.keymap.set({ 'n', 'v' },  'c',  '"_c', { noremap = true, silent = true, desc = 'Change to black hole'        })
    vim.keymap.set({ 'n', 'v' },  'C',  '"_C', { noremap = true, silent = true, desc = 'Change to EOL to black hole' })
    vim.keymap.set({ 'n',     }, 'cc', '"_cc', { noremap = true, silent = true, desc = 'Change line to black hole'   })

    vim.keymap.set({ 'n',     }, 's', '"_s',   { noremap = true, silent = true, desc = 'Substitute to black hole'    })
    vim.keymap.set({ 'n',     }, 'S', '"_S',   { noremap = true, silent = true, desc = 'Change line to black hole'   })

    vim.keymap.set({ 'x',     }, 'p', '"_dP',  { silent = true, desc = 'Replace visual paste (to black hole)' })

    vim.keymap.set({ 'n', 'v' },  'x',  '"+d', { silent = true, desc = 'Cut'        })
    vim.keymap.set({ 'n', 'v' },  'X',  '"+D', { silent = true, desc = 'Cut to EOL' })
    vim.keymap.set({ 'n',     }, 'xx', '"+dd', { silent = true, desc = 'Cut line'   })

    -- TODO 28/11/26 HSU: gp/gP puts the replaced test in the wrong register.
end

do
    ---------------
    -- Repeating --
    ---------------

    local last ---@type vim.event.cmdatom.data?
    vim.api.nvim_create_autocmd('CmdAtom', {
        callback = function(ev)
            local is_redo_or_undo = ev.data.changed and (ev.data.undoseq or 0) <= (vim.b[ev.buf].maxseq or 0)
            vim.b[ev.buf].maxseq = math.max(vim.b[ev.buf].maxseq or 0, ev.data.undoseq or 0)
            if ev.data.changed and not is_redo_or_undo and ev.data.lhs ~= '.' then
                last = ev.data
            end
        end,
    })
    vim.keymap.set('n', '.', function()
        -- TODO 28/11/26 HSU: Since these are very WIP, this might change
        -- Multicursors: degrade to builtin "." (cascades).
        local mc = vim.api.nvim_create_namespace('nvim.multicursor')
        if #vim.api.nvim_buf_get_extmarks(0, mc, 0, -1, { limit = 1 }) > 0 then
            vim.api.nvim_feedkeys('.', 'n', false)
            return
        end
        vim.schedule(function()
            if last then
                vim.api.nvim_feedkeys(last.keys or last.lhs, last.keys and 'n' or 'm', false)
            end
        end)
    end, { desc = 'Enhanced nvim-0.13 repeat' })
end

do
    -------------------
    -- Convert cases --
    -------------------

    ---@param case morning.util.Case
    ---@param delim morning.util.Delim
    ---@return string
    local function conv_str(case, delim)
        return "mzviw:<cr>:lua require('morning.util').convert_case_action(vim.fn.expand('<cword>')," .. case .. ',' .. delim .. ')<cr>`z:<cr>'
    end

    local delim = require('morning.util').delim
    local case = require('morning.util').case

    --- @format disable
    vim.keymap.set('n', '<leader>cts', conv_str(case.lower_case,       delim.UNDERSCORE), { desc = 'cword->snake_case'      })
    vim.keymap.set('n', '<leader>cta', conv_str(case.Capitalized_Case, delim.UNDERSCORE), { desc = 'cword->Ada_Case'        })
    vim.keymap.set('n', '<leader>ctS', conv_str(case.SCREAMING_CASE,   delim.UNDERSCORE), { desc = 'cword->SCREAMING_SNAKE' })
    vim.keymap.set('n', '<leader>ctk', conv_str(case.lower_case,       delim.HYPHEN),     { desc = 'cword->kebab-case'      })
    vim.keymap.set('n', '<leader>ctK', conv_str(case.SCREAMING_CASE,   delim.HYPHEN),     { desc = 'cword->SCREAMING-KEBAB' })
    vim.keymap.set('n', '<leader>ctc', conv_str(case.camel_Case,       delim.NONE),       { desc = 'cword->camelCase'       })
    vim.keymap.set('n', '<leader>ctp', conv_str(case.Capitalized_Case, delim.NONE),       { desc = 'cword->PascalCase'      })
    vim.keymap.set('n', '<leader>ctt', conv_str(case.lower_case,       delim.SPACE),      { desc = 'cword->lower case text' })
    vim.keymap.set('n', '<leader>ctT', conv_str(case.SCREAMING_CASE,   delim.SPACE),      { desc = 'cword->UPPER CASE TEXT' })
end

do
    --------------
    -- Building --
    --------------

    vim.keymap.set('n', '<leader>mm', '<cmd>make<cr>')
    -- TODO 07/05/26 HSU: Make these local to vk_odin/projects containing such files.
    vim.keymap.set('n', '<leader>mss', [[:w | :!pwsh.exe compile_shaders.ps1 -all %<CR>]])
    vim.keymap.set('n', '<leader>msS', [[:w | :!pwsh.exe compile_shaders.ps1 %<CR>]])

    vim.keymap.set('n', '<leader>mso', [[:w | :!pwsh.exe compile_shaders.ps1 -opt -all %<CR>]])
    vim.keymap.set('n', '<leader>msO', [[:w | :!pwsh.exe compile_shaders.ps1 -opt %<CR>]])

    -- TODO 03/11/26 HSU: Make this an odin filetype autocmd.
    local build_script_name = [[pwsh.exe build.ps1]]
    local build_cmd = [[:w | :!]] .. build_script_name

    vim.keymap.set('n', '<leader>muu', build_cmd .. [[ ui -time]] .. [[<CR>]])
    vim.keymap.set('n', '<leader>muo', build_cmd .. [[ ui -time -release]] .. [[<CR>]])
end

do
    -----------------------
    -- Comment-yank-dupe --
    -----------------------

    local hl_yank_ms = 500
    vim.api.nvim_create_autocmd('TextYankPost', {
        group = vim.api.nvim_create_augroup('highlight_on_yank', { clear = true }),
        --- @param _ vim.api.keyset.create_autocmd.callback_args
        callback = function(_)
            vim.hl.hl_op({ higroup = 'Visual', timeout = 500 })
        end,
    })

    local cmt_yank_ns = vim.api.nvim_create_namespace('nvim.hlyank')

    ---@param yank boolean
    ---@param duplicate boolean
    ---@param above boolean
    local cmt_yank_dupe = function(yank, duplicate, above)
        ---@param mode string?
        ---|"'line'"
        ---|"'char'"
        ---|"'block'"
        _G.cmt_yank_dupe_operator = function(mode)
            if mode == nil then
                vim.o.operatorfunc = 'v:lua.cmt_yank_dupe_operator'
                return 'g@'
            end

            local cursor = vim.api.nvim_win_get_cursor(0)

            local mark_from, mark_to = "'[", "']"
            local lnum_from, col_from = vim.fn.line(mark_from), vim.fn.col(mark_from)
            local lnum_to, col_to = vim.fn.line(mark_to), vim.fn.col(mark_to)
            local hl_from, hl_to = lnum_from - 1, lnum_to

            local is_empty_text_object = (lnum_from > lnum_to) or (lnum_from == lnum_to and col_from > col_to)
            if is_empty_text_object then
                return false
            end

            local lines = duplicate and vim.api.nvim_buf_get_lines(0, lnum_from - 1, lnum_to, false) or {}

            if yank then
                vim.cmd(':' .. lnum_from .. ',' .. lnum_to .. 'y')
            end

            require('vim._comment').toggle_lines(lnum_from, lnum_to, cursor)

            if duplicate then
                local set_lines_at = above and duplicate and lnum_to or lnum_from - 1
                vim.api.nvim_buf_set_lines(0, set_lines_at, set_lines_at, false, lines)
                if above then
                    hl_to = 2 * hl_to - hl_from
                    hl_from = lnum_to
                    -- TODO 21/11/26 HSU: If the lines in question are already commented, then this should not be set.
                    cursor[1] = lnum_to + 1
                end
            end

            vim.hl.range(0, cmt_yank_ns, 'Visual', { hl_from, 0 }, { hl_to, 0 }, { timeout = hl_yank_ms })
            vim.api.nvim_win_set_cursor(0, cursor)

            _G.cmt_yank_dupe_operator = nil
            return ''
        end

        return _G.cmt_yank_dupe_operator()
    end


    --- @format disable
    vim.keymap.set({ 'n', 'x' }, 'gyc', function() return cmt_yank_dupe(true,  false, false) end, { expr = true, desc = 'Yank lines and then comment them out'       })
    vim.keymap.set({ 'n', 'x' }, 'gdc', function() return cmt_yank_dupe(false, true,  false) end, { expr = true, desc = 'Yank lines and paste commented dupes below' })
    vim.keymap.set({ 'n', 'x' }, 'gdC', function() return cmt_yank_dupe(false, true,  true ) end, { expr = true, desc = 'Yank lines and paste commented dupes above' })

    vim.keymap.set({ 'n' }, 'gycc', ':exe "normal gycl"<cr>', { desc = 'Yank line and then comment it out'          })
    vim.keymap.set({ 'n' }, 'gdcc', ':exe "normal gdcl"<cr>', { desc = 'Yank line and paste a commented dupe below' })
    vim.keymap.set({ 'n' }, 'gdCC', ':exe "normal gdCl"<cr>', { desc = 'Yank line and paste a commented dupe above' })
end
