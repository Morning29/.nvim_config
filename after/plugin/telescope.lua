do
    local default_get_status_text = function(self, opts)
        local strings = require('plenary.strings')

        local multi_select_cnt = #(self:get_multi_selection())
        local showing_cnt = (self.stats.processed or 0) - (self.stats.filtered or 0)
        local total_cnt = self.stats.processed or 0

        local status_icon = ''
        local status_text
        if opts and not opts.completed then
            status_icon = '*'
        end

        if showing_cnt == 0 and total_cnt == 0 then
            status_text = status_icon
        elseif multi_select_cnt == 0 then
            status_text = string.format('%s %s / %s', status_icon, showing_cnt, total_cnt)
        else
            status_text = string.format('%s %s / %s / %s', status_icon, multi_select_cnt, showing_cnt, total_cnt)
        end

        -- quick workaround for extmark right_align side-scrolling limitation
        -- https://github.com/nvim-telescope/telescope.nvim/issues/2929
        local prompt_width = vim.api.nvim_win_get_width(self.prompt_win)
        local cursor_col = vim.api.nvim_win_get_cursor(self.prompt_win)[2]
        local prefix_display_width = strings.strdisplaywidth(self.prompt_prefix) --[[@as integer]]
        local prefix_width = #self.prompt_prefix
        local prefix_shift = 0
        if prefix_display_width ~= prefix_width then
            prefix_shift = prefix_display_width
        end

        if cursor_col == prefix_width then
            local hint_text = '  i:<C-/>  n:?'
            local padding = string.rep(' ', prompt_width - #hint_text - prefix_display_width - #status_text)
            status_text = hint_text .. padding .. status_text
        end

        local cursor_occluded = (prompt_width - cursor_col - #status_text + prefix_shift) < 0
        if cursor_occluded then
            return ''
        else
            return status_text
        end
    end

    local action_generate = require('telescope.actions.generate')

    ---@diagnostic disable: missing-fields
    ---@type telescope.actions.generate.which_key.opts
    local which_key_action_opts = {
        separator = ' → ',
        close_with_action = false,
        column_padding = ' ',
        line_padding = 1,
        mode_width = 1,
        column_indent = 4,
        keybind_width = 12,
        name_width = 48,
    }
    require('telescope').setup({
        defaults = {
            prompt_prefix         = '> ',
            mappings              = {
                i = {
                    ['<C-/>'] = action_generate.which_key(which_key_action_opts),
                    ['<C-_>'] = action_generate.which_key(which_key_action_opts),
                },
                n = {
                    ['?'] = action_generate.which_key(which_key_action_opts),
                    ['<C-/>'] = action_generate.which_key(which_key_action_opts),
                    ['<C-_>'] = action_generate.which_key(which_key_action_opts),
                },
            },
            color_devicons        = false,
            get_status_text       = default_get_status_text,
            layout_strategy       = 'vertical',
            layout_config         = {
                vertical = {
                    height = 0.9,
                    preview_cutoff = 40,
                    prompt_position = 'bottom',
                    width = 0.8,
                },
                horizontal = {
                    height = 0.9,
                    preview_cutoff = 190,
                    prompt_position = 'bottom',
                    width = 0.8,
                },
            },
            dynamic_preview_title = true,
            results_title         = false,
            preview_title         = false,
            --                         t    r    b    l   tl   tr   br   bl
            --                      { '─', '│', '─', '│', '┌', '┐', '┘', '└' },
            borderchars           = { ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ' },
            selection_caret       = '  ',
            file_ignore_patterns  = {
                '[\\/]nvidia_samples[\\/]', -- TODO 12/05/26 HSU: Somehow make these local to the relevant projects.
                '^%.git[\\/]',
                '[\\/]%.git[\\/]',
                '^%.cache[\\/]',
                '[\\/]%.cache[\\/]',
                '^%.vs[\\/]',
                '[\\/]%.vs[\\/]',
                '^%bin[\\/]',
                '[\\/]%bin[\\/]',
                '[\\/]%clangd[\\/]',
                '%.bin$',
                '%.dds$',
                '%.exe$',
                '%.ggb$',
                '%.glb$',
                '%.gltf$',
                '%.lib$',
                '%.dll$',
                '%.exp$',
                '%.log$',
                '%.mtl$',
                '%.obj$',
                '%.pdb$',
                '%.png$',
                '%.jpg$',
                '%.bmp$',
                '%.rad$',
                '%.rdi$',
                '%.spv$',
                '%.spv%-asm$',
                '%.tracy$',
                '%.ttf$',
                '%.zip$',
                '%.7z$',
            },
        },
        pickers = {
            ---@diagnostic disable: missing-fields
            ---@type telescope.builtin.find_files.opts
            find_files = {
                hidden = true,
            },
            ---@type telescope.builtin.diagnostics.opts
            diagnostics = {
            },
            ---@type telescope.builtin.buffers.opts
            buffers = {
                select_current = true,
                mappings = {
                    i = {
                        ['<M-d>'] = false,
                        ['<Del>'] = require('telescope.actions').delete_buffer,
                    },
                    n = {
                        ['<M-d>'] = false,
                        ['<Del>'] = require('telescope.actions').delete_buffer,
                    },
                },
            },
        },
    })
end

local builtin = require('telescope.builtin')
-- local a = require('telescope.builtin.__internal').buffers

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Keymaps ---------------------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    local document_symbols  = function() builtin.lsp_document_symbols({ symbol_width = 120 }) end
    local workspace_symbols = function() builtin.lsp_dynamic_workspace_symbols({ fname_width = 40, symbol_width = 80 }) end
    local find_files        = function() builtin.find_files({ no_ignore = true }) end

    --- @format disable
    vim.keymap.set('n', '<leader>fs',  document_symbols,             { desc = 'Tele document symbols'  })
    vim.keymap.set('n', '<leader>fS',  workspace_symbols,            { desc = 'Tele workspace symbols' })
    vim.keymap.set('n', '<leader>ff',  find_files,                   { desc = 'Tele files'             })
    vim.keymap.set('n', '<leader>fF',  builtin.git_files,            { desc = 'Tele git files'         })
    vim.keymap.set('n', '<leader>fc',  builtin.git_status,           { desc = 'Tele git status'        })
    vim.keymap.set('n', '<leader>fg',  builtin.live_grep,            { desc = 'Tele grep'              })
    vim.keymap.set('n', '<leader>fb',  builtin.buffers,              { desc = 'Tele buffers'           })
    vim.keymap.set('n', '<leader>fh',  builtin.help_tags,            { desc = 'Tele help'              })
    vim.keymap.set('n', '<leader>gi',  builtin.lsp_implementations,  { desc = 'Tele implementations'   })
    vim.keymap.set('n', '<leader>gr',  builtin.lsp_references,       { desc = 'Tele references'        })
    vim.keymap.set('n', '<leader>gd',  builtin.lsp_definitions,      { desc = 'Tele definitions'       })
    vim.keymap.set('n', '<leader>gt',  builtin.lsp_type_definitions, { desc = 'Tele type definitions'  })
    vim.keymap.set('n', '<leader>gci', builtin.lsp_incoming_calls,   { desc = 'Tele incoming calls'    })
    vim.keymap.set('n', '<leader>gco', builtin.lsp_outgoing_calls,   { desc = 'Tele outgoing calls'    })
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Diagnosic keymaps -----------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    --- NOTE 20/11/26 HSU: Treat selecting a diagnostic as a vim.diagnostic.jump, which will execute on_jump etc.
    ---@param workspace? boolean
    ---@param bufnr? integer
    ---@param severity_limit? vim.diagnostic.Severity
    local pick_diags_and_jump_to_selection = function(workspace, bufnr, severity_limit)
        local opts = {
            workspace = workspace or false,
            bufnr = bufnr or nil,
            severity_limit = severity_limit or nil,
            attach_mappings = function(prompt_bufnr, map)
                local select_and_jump = function()
                    require('telescope.actions.set').select(prompt_bufnr, 'default')
                    local selection = require('telescope.actions.state').get_selected_entry()
                    if not selection then
                        return
                    end

                    local diags = vim.diagnostic.get(selection.value.bufnr, { lnum = selection.lnum - 1 })
                    if #diags < 1 then
                        return
                    end

                    local diag = diags[1]
                    for _, line_diag in ipairs(diags) do
                        -- NOTE 03/11/26 HSU: vim.diagnostic and telescope have different views on column numbers...
                        if line_diag.col == selection.col - 1 then
                            -- NOTE 03/11/26 HSU: As far as I can tell, vim.diagnostic merges diagnostics at the same location.
                            -- But, in case of multiple diagnostics at the same position, this wouldn't actually necessarily
                            -- match the jumped to diagnostic with the selected one. It would just chooses the highest severity
                            -- diagnostic at the selected location.
                            if diag.col ~= line_diag.col or line_diag.severity < diag.severity then
                                diag = line_diag
                            end
                        end
                    end
                    if diag then
                        vim.schedule(function() vim.diagnostic.jump({ diagnostic = diag }) end)
                    end
                end

                map('i', '<CR>', select_and_jump)
                map('n', '<CR>', select_and_jump)

                return true
            end,
        }

        builtin.diagnostics(opts)
    end

    local WARN = vim.diagnostic.severity.WARN
    --- @format disable
    vim.keymap.set('n', '<leader><F1>', function() pick_diags_and_jump_to_selection(false, 0,   nil ) end, { desc = 'Tele buffer diagnostics'               })
    vim.keymap.set('n', '<leader><F2>', function() pick_diags_and_jump_to_selection(false, 0,   WARN) end, { desc = 'Tele buffer diagnostics (WARN+)' })
    vim.keymap.set('n', '<leader><F3>', function() pick_diags_and_jump_to_selection(true,  nil, nil ) end, { desc = 'Tele workspace diagnostics'            })
    vim.keymap.set('n', '<leader><F4>', function() pick_diags_and_jump_to_selection(true,  nil, WARN) end, { desc = 'Tele workspace diagnostics (WARN+)' })
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Haropoon Picker -------------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    -- TODO 20/11/26 HSU: I have not used this once in my freaking life.
    local function open_harpoon_picker(harpoon_files)
        local conf = require('telescope.config').values
        local file_paths = {}
        for _, item in ipairs(harpoon_files.items) do
            table.insert(file_paths, item.value)
        end

        require('telescope.pickers').new({}, {
            prompt_title = 'Harpoon',
            finder = require('telescope.finders').new_table({ results = file_paths }),
            previewer = conf.file_previewer({}),
            sorter = conf.generic_sorter({}),
        }):find()
    end

    vim.keymap.set('n', '<leader>hmt', function()
        local harpoon_ok, harpoon = pcall(require, 'harpoon')
        if not harpoon_ok then
            vim.notify('Harpoon not available. Add it, or remove this mapping (<leader>hmt).', vim.log.levels.ERROR)
            return
        end
        open_harpoon_picker(harpoon:list())
    end)
end
