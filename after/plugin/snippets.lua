local luasnip = require('luasnip')

do
    local types = require('luasnip.util.types')
    luasnip.setup({
        update_events = {
            'TextChanged',
            'TextChangedI',
            'TextChangedP',
        },
        ext_opts = {
            -- [types.insertNode] = {
            --     -- these ext_opts are applied when the node is active (e.g. it has been jumped into, and not out yet).
            --     active = { hl_group = "Visual" },
            --     -- these ext_opts are applied when the node is not active, but the snippet still is.
            --     passive = {},
            --     -- visited or unvisited are applied when a node was/was not jumped into.
            --     visited = {},
            --     unvisited = { virt_text = { { "<", "MoreMsg" } }, },
            --     -- and these are applied when both the node and the snippet are inactive.
            --     snippet_passive = {}
            -- },
            -- [types.functionNode] = {},
            -- [types.snippetNode] = {},
            -- [types.choiceNode] = {},
            -- [types.dynamicNode] = {},
            -- [types.snippet] = {},
            [types.exitNode] = {
                unvisited = {
                    virt_text = { { '<', 'Blink' } },
                },
            },
            -- [types.restoreNode] = {},
        },
    })
end

do
    local all_snips = {}
    do
        ----------------------------------------------------------------------------------------------------------------
        -- Dated todo comments -----------------------------------------------------------------------------------------
        ----------------------------------------------------------------------------------------------------------------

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
        ----------------------------------------------------------------------------------------------------------------
        -- ODD named Odin fields ---------------------------------------------------------------------------------------
        ----------------------------------------------------------------------------------------------------------------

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
        ----------------------------------------------------------------------------------------------------------------
        -- Section comments (Like this one) ----------------------------------------------------------------------------
        ----------------------------------------------------------------------------------------------------------------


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
                    -- TODO 18/11/26 HSU: Maybe properly handle `textwidth` instead of just setting it to 120? 150 makes more sense for my current setup.
                    -- return math.max(vim.bo.textwidth, 150)
                    return vim.bo.textwidth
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
end
