local luasnip = require('luasnip')
local types = require('luasnip.util.types')

luasnip.setup({
    update_events = {
        'TextChanged',
        'TextChangedI',
        'TextChangedP',
    },
    ext_opts = {
        -- [types.restoreNode] = {},
        [types.exitNode] = {
            unvisited = {
                virt_text = { { '<', 'Blink' } },
            },
        },
    },
})

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Snippet Prison Reform and Renovation ----------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    local snippets_group = vim.api.nvim_create_augroup('morning_snippets', { clear = true })

    -- NOTE 21/11/26 HSU: When inserting snippets, especially ones with lots of nodes, entering normal mode will now
    -- grant you pardon, instead of having to Serve Your Time by spamming the jump key.
    vim.api.nvim_create_autocmd('ModeChanged', {
        group = snippets_group,
        desc = 'Press Escape to Escape out of Snippet Prison.',
        pattern = '*[si]:[n]*',
        ---@param args vim.api.keyset.create_autocmd.callback_args
        callback = function(args)
            if luasnip.session.current_nodes[args.buf] and not luasnip.session.jump_active then
                luasnip.unlink_current()
            end
        end,
    })

    -- NOTE 21/11/26 HSU: `vim.opt.guicursor` treats select and visual modes the same. These autocmds make them appear
    -- different. The only common use I have for select mode is for snippets, so I also change the appearance of the
    -- Visual hl group to make stuff clear during snippet insertion.
    local visual_bg = vim.api.nvim_get_hl(0, { name = 'Visual' }).bg
    local editor_fg = vim.api.nvim_get_hl(0, { name = 'SpecialKey' }).fg
    vim.api.nvim_create_autocmd('ColorScheme', {
        group = snippets_group,
        ---@param _ vim.api.keyset.create_autocmd.callback_args
        callback = function(_)
            -- NOTE 20/11/26 HSU: This will turn into a BIG MESS if I start changing visual/specialkey highlights from
            -- elsewhere.
            visual_bg = vim.api.nvim_get_hl(0, { name = 'Visual' }).bg
            editor_fg = vim.api.nvim_get_hl(0, { name = 'SpecialKey' }).fg
        end,
    })
    vim.api.nvim_create_autocmd('ModeChanged', {
        desc = 'Change visual mode (which select mode uses) cursor shape and appearance when entering select mode.',
        group = snippets_group,
        pattern = '*:s*',
        ---@param _ vim.api.keyset.create_autocmd.callback_args
        callback = function(_)
            vim.opt.guicursor = 'n-c-sm:block,i-ci:ver25,r-cr-o:hor20,v-ve:hor20-blinkon200-blinkoff200'
            vim.api.nvim_set_hl(0, 'Visual', { fg = editor_fg, bg = 'none', update = true })
        end,
    })
    vim.api.nvim_create_autocmd('ModeChanged', {
        desc = 'Revert visual mode (which select mode uses) cursor shape and appearance when leaving select mode.',
        group = snippets_group,
        pattern = '*s:*',
        ---@param _ vim.api.keyset.create_autocmd.callback_args
        callback = function(_)
            vim.opt.guicursor = 'n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20'
            vim.api.nvim_set_hl(0, 'Visual', { fg = 'none', bg = visual_bg, update = true })
        end,
    })
end

local all_snips = {}

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- NOTE 21/11/26 HSU: Dated todo comments --------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    -- TODO 27/11/26 HSU: Use the actual keywords from the todo comments plugin.
    local todo_snippet_keywords = {
        ['TODO']     = 9,
        ['NOTE']     = 7,
        ['NOCOMMIT'] = 6,
        ['RESUME']   = 6,
        ['HACK']     = 3,
        ['WARNING']  = 2,
        ['']         = 0, -- 18/11/26 HSU: "todo (Date only)" (like this comment)
        ['PERF']     = 0,
        ['FIXME']    = 0,
    }

    for keyword, priority in pairs(todo_snippet_keywords) do
        local kw_padded = ' ' .. keyword:gsub('%S$', '%0 ')
        table.insert(all_snips,
            luasnip.snippet({
                trig = ('todo ' .. keyword):gsub(' TODO', ''):gsub(' $', ' (Date only)'),
                desc = 'dated' .. kw_padded .. 'comment',
                priority = 1000 + 100 * priority,
            }, {
                luasnip.function_node(function()
                    local date = os.date('%d/%m/%y HSU: ')
                    local cms = vim.bo.cms or ''
                    -- TODO 18/11/26 HSU: This kinda deals with langs where the pattern token is not the last thing
                    -- on the line, e.g. /* %s */, but is still broken:
                    --     /* KEYWORD 18/11/26 HSU:  */<-end up here
                    -- I will care about this once I use a language where this is relevant.
                    local body, replaced = cms:gsub(' *%%s', function()
                        return kw_padded .. date
                    end)
                    if replaced == 0 then
                        return cms .. kw_padded:gsub('^ +', '') .. date
                    end
                    return body
                end, {}),
                luasnip.insert_node(0),
            })
        )
    end
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- ODD named Odin fields -------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    local oddname_types = { 'string', 'cstring', '[]u8', '[]byte', '[]rune' }

    for _, oddname_type in pairs(oddname_types) do
        local base_type, list_matches = oddname_type:gsub('%[%]', '')

        local nodes = { luasnip.text_node('name: ') }
        if list_matches > 0 then
            table.insert(nodes, luasnip.text_node('['))
            table.insert(nodes, luasnip.insert_node(0))
            table.insert(nodes, luasnip.text_node(']'))
        end
        table.insert(nodes, luasnip.text_node(base_type .. ' `odd:"named_by"`,'))

        table.insert(all_snips,
            luasnip.snippet({
                filetype = 'odin',
                trig = ('oddname ' .. oddname_type):gsub('cstring', 'cstr'):gsub(' string', ''),
                desc = 'Odin `' .. oddname_type .. '`-typed name struct field with `odd:\"named_by\"` annotation',
            }, nodes)
        )
    end
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Section commetns (Like this one) --------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    -- TODO 18/11/26 HSU: This doesn't handle/breaks when inserting newlines while typing section comments. That's
    -- not what they're intended for anyway, so I don't care for now.
    --- @param filetype string
    --- @param cmt_str string
    local add_section_comment_snips = function(filetype, cmt_str)
        local cmt_len = cmt_str:len()

        --- @param width integer
        local repeat_comment_to_width = function(width)
            local reps = 1 + math.floor(width / cmt_len)
            return string.rep(cmt_str, reps):sub(1, width)
        end

        -- NOTE 18/11/26 HSU: function-node args are lists of arg nodes, nodes being lists of lines e.g:
        --     `{ { "first line of arg1", "second line of arg1" }, { "single line of arg2"} }`
        local arg_text = function(args)
            return args and args[1] and args[1][1] or ''
        end

        --- @param min_width fun(): integer
        local make_nodes = function(min_width)
            local line_width = function(args)
                local available = min_width() - vim.fn.indent(vim.fn.line('.'))
                return math.max(available, (cmt_len + 1) + arg_text(args):len() + (1 + cmt_len))
            end
            local header_or_footer = function(args)
                return repeat_comment_to_width(line_width(args))
            end
            local right_padding = function(args)
                return ' ' .. repeat_comment_to_width(line_width(args) - ((cmt_len + 1) + arg_text(args):len() + 1))
            end

            return {
                luasnip.function_node(header_or_footer, { 1 }),
                luasnip.text_node({ '', cmt_str .. ' ' }),
                luasnip.insert_node(1),
                luasnip.function_node(right_padding, { 1 }),
                luasnip.text_node({ '', '' }),
                luasnip.function_node(header_or_footer, { 1 }),
                luasnip.text_node({ '', '' }),
            }
        end

        --- @type { trig: string, desc: string, priority: integer, min_width: fun(): integer }[]
        local section_snips = { {
            trig = 'Section Header Comment',
            desc = 'Section header comment (' .. filetype .. ').',
            priority = 1000,
            min_width = function()
                -- TODO 18/11/26 HSU: Maybe properly handle `textwidth` instead of just setting it to 120? 150 makes
                -- more sense for my current setup.
                return math.max(vim.bo.textwidth, 150)
                -- return vim.bo.textwidth
            end,
        }, {
            trig = 'Section Comment',
            desc = 'Section comment (' .. filetype .. ').',
            priority = 100,
            min_width = function()
                return 0
            end,
        } }

        for _, layout in ipairs(section_snips) do
            table.insert(all_snips, luasnip.snippet({
                priority = layout.priority,
                filetype = filetype,
                trig = layout.trig,
                desc = layout.desc,
            }, make_nodes(layout.min_width)))
        end
    end

    -- NOTE 18/11/26 HSU: A bit hacky, but easier than dealing with all the different values `commentstring` can take.
    add_section_comment_snips('odin', '//')
    add_section_comment_snips('slang', '//')
    add_section_comment_snips('c', '//')
    add_section_comment_snips('cpp', '//')
    add_section_comment_snips('lua', '--')
end

luasnip.add_snippets(nil, { all = all_snips })
