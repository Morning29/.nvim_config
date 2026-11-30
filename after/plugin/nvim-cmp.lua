local cmp = require('cmp')
local luasnip = require('luasnip')
local compare = require('cmp.config.compare')

require('luasnip.loaders.from_vscode').lazy_load()

cmp.setup({
    view = {
        entries = 'custom', -- "custom", "wildmenu" or "native"
    },
    sources = {
        {
            name = 'nvim_lsp',
            ---@param entry cmp.Entry
            ---@param _ cmp.Context
            ---@return boolean
            entry_filter = function(entry, _)
                local kind = require('cmp.types').lsp.CompletionItemKind[entry:get_kind()]
                return kind ~= 'Text'
            end,
        },
        { name = 'luasnip', option = { show_autosnippets = true } },
        { name = 'path' },
        {
            name = 'spell',
            option = {
                keep_all_entries = false,
                enable_in_context = function(params)
                    return require('cmp.config.context').in_treesitter_capture('spell')
                end,
                preselect_correct_word = true,
            },
        },
        {
            name = 'lazydev',
            group_index = 0, -- set group index to 0 to skip loading LuaLS completions
        },
    },
    ---
    experimental = {
        ghost_text = false,
    },
    ---
    window = {
        completion = {
            winblend = 20,
            max_height = 80,
        },
        documentation = {
            winblend = 0,
            max_height = 120,
        },
    },
    ---
    sorting = {
        priority_weight = 2,
        comparators = {
            compare.offset,
            compare.exact,
            -- compare.scopes,
            compare.score,
            compare.recently_used,
            compare.length,
            compare.locality,
            compare.kind,
            compare.sort_text,
            -- compare.length,
            compare.order,
        },
    },
    ---
    performance = {
        debounce                 = 60,
        throttle                 = 30,
        fetching_timeout         = 500,
        filtering_context_budget = 3,
        confirm_resolve_timeout  = 80,
        async_budget             = 1,
        max_view_entries         = 100,
    },
    ---
    formatting = {
        format = function(entry, item)
            item.menu = (({
                lazydev  = '[lzy]',
                nvim_lsp = '[lsp]',
                path     = '[pth]',
                luasnip  = '[snp]',
                spell    = '[spl]',
            })[entry.source.name] or '[?]  ')
            local max_abbr_len = 65
            if string.len(item.abbr) >= max_abbr_len then
                item.abbr = string.sub(item.abbr, 1, max_abbr_len - 1) .. '…'
            end

            return item
        end,
    },
    ---
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },
    ---
    mapping = {
        ['<Down>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
            else
                fallback()
            end
        end, { 'i' }),
        ['<Up>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
            else
                fallback()
            end
        end, { 'i' }),
        ['<CR>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                if cmp.get_active_entry() then
                    cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })
                elseif luasnip.expandable() then
                    luasnip.expand()
                else
                    fallback()
                end
            else
                fallback()
            end
        end, { 'i', 's' }),
        ['<Tab>'] = cmp.mapping(function(fallback)
            if luasnip.locally_jumpable(1) then
                luasnip.jump(1)
            elseif cmp.visible() then
                local entry = cmp.get_selected_entry()
                if not entry then
                    cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
                end
                cmp.confirm()
            else
                fallback()
            end
        end, { 'i', 's' }),
        ['<S-Tab>'] = cmp.mapping(function(fallback)
            if luasnip.locally_jumpable(-1) then
                luasnip.jump(-1)
            elseif cmp.visible() then
                local entry = cmp.get_selected_entry()
                if not entry then
                    cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
                end
                cmp.confirm()
            else
                fallback()
            end
        end, { 'i', 's' }),
    },
})

cmp.setup.cmdline(':', {
    view = {
        entries = 'custom', -- "custom", "wildmenu" or "native"
    },
    matching = { disallow_symbol_nonprefix_matching = false },
    sources = cmp.config.sources(
        { { name = 'path' } },
        { { name = 'cmdline' } }
    ),
    formatting = {
        format = function(entry, item)
            item.menu = ({ cmdline = '[cmd]', path = '[pth]' })[entry.source.name] or '[?]'
            local max_abbr_len = 65
            if string.len(item.abbr) >= max_abbr_len then
                item.abbr = string.sub(item.abbr, 1, max_abbr_len - 1) .. '…'
            end

            return item
        end,
    },
    window = {
        completion = {
            winblend = 20,
            max_height = 80,
        },
        documentation = {
            winblend = 0,
            max_height = 120,
        },
    },
    performance = {
        debounce                 = 10,
        throttle                 = 30,
        fetching_timeout         = 500,
        filtering_context_budget = 3,
        confirm_resolve_timeout  = 80,
        async_budget             = 1,
        max_view_entries         = 100,
    },
    preselect = cmp.PreselectMode.None,
    mapping = {
        ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
            else
                fallback()
            end
        end, { 'c' }),
        ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
            else
                fallback()
            end
        end, { 'c' }),
        ['<CR>'] = cmp.mapping({
            i = function(fallback)
                if cmp.visible() and cmp.get_selected_entry() then
                    cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })
                else
                    fallback()
                end
            end,
            s = cmp.mapping.confirm({ select = true }),
            c = cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false }),
        }),
    },
})
