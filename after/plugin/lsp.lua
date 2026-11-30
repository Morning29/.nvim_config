vim.api.nvim_create_autocmd('LspAttach', {

    -- NOTE 03/11/26 HSU: Handled by telescope, not here:
    --     go to references
    --     go to definitions
    --     go to implementations
    --     go to type definitions
    --     go to symbols
    --     go to in-/outgoing calls

    callback = function(args)
        local bufnr = args.buf
        local client = vim.lsp.get_client_by_id(args.data.client_id) or error('Invalid client on LspAttach')

        do
            local format_cmd = '<cmd>lua vim.lsp.buf.format({async = false})<cr>'

            -- Gofmt uses tabs. Don't care! I am right, and they are wrong.
            if client.name == 'gopls' then
                format_cmd = format_cmd .. '<cmd>retab<cr>'
            end

            vim.keymap.set('n', '<M-C-l>', format_cmd, { buffer = bufnr, desc = 'Format file'      })
            vim.keymap.set('x', '<M-C-l>', format_cmd, { buffer = bufnr, desc = 'Format selection' })
        end
        do
            vim.keymap.set({ 'n', 'x' }, '<A-CR>', '<cmd>lua vim.lsp.buf.code_action()<cr>', { desc = 'LSP code action' })

            --- @format disable
            vim.keymap.set('n', 'K',          '<cmd>lua vim.lsp.buf.hover()<cr>',                                   { desc = 'LSP Hover'             })
            vim.keymap.set('n', '<leader>gD', '<cmd>lua vim.lsp.buf.declaration()<cr>',                             { desc = 'LSP declaration'       })
            vim.keymap.set('n', '<leader>gt', '<cmd>lua vim.lsp.buf.type_definition()<cr>',                         { desc = 'LSP type def'          })
            vim.keymap.set('n', '<C-p>',      '<cmd>lua vim.lsp.buf.signature_help()<cr>',                          { desc = 'LSP signature help'    })
            vim.keymap.set('n', '<F6>',       '<cmd>lua vim.lsp.buf.rename()<cr>',                                  { desc = 'LSP rename'            })
            vim.keymap.set('n', '<leader>gl', '<cmd>lua vim.diagnostic.open_float()<cr>',                           { desc = 'Diag float'            })
            vim.keymap.set('n', '<F1>',       '<cmd>lua vim.diagnostic.jump({count = 1})<cr>',                      { desc = 'Next diagnostic'       })
            vim.keymap.set('n', '<F2>',       '<cmd>lua vim.diagnostic.jump({count = 1, severity = "ERROR"})<cr>',  { desc = 'Next diagnostic error' })
            vim.keymap.set('n', '<F25>',      '<cmd>lua vim.diagnostic.jump({count = -1})<cr>',                     { desc = 'Prev diagnostic'       })
            vim.keymap.set('n', '<F26>',      '<cmd>lua vim.diagnostic.jump({count = -1, severity = "ERROR"})<cr>', { desc = 'Prev diagnostic error' })
        end

        -- Visual mode code actions
        if vim.lsp.buf.range_code_action then
            vim.keymap.set('x', '<A-CR>', '<cmd>lua vim.lsp.buf.range_code_action()<cr>', { desc = 'LSP visual range code action' })
        end

        -- NOTE 18/11/26 HSU: slang lsp semantic tokens are terrible.
        if client.name == 'slangd' then
            client.server_capabilities.semanticTokensProvider = nil
        end
        -- -- NOTE 18/11/26 HSU: lua_ls semantic tokens can be INSANELY slow. They do provide formatting of luadoc
        -- -- comments, though, which is nice.
        -- if client.name == 'lua_ls' then
        --     client.server_capabilities.semanticTokensProvider = nil
        -- end

        -- TODO 20/11/26 HSU: This gives you format-selection functionality for any formatter. I should do this for
        -- Odin and/or other langs.
        -- if client.name == "slangd" then
        --     vim.keymap.set('n', '<M-C-l>',
        --         function()
        --             require("conform").format({ async = true })
        --         end,
        --         { buffer = bufnr })
        --     vim.keymap.set('x', '<M-C-l>',
        --         function()
        --             require("conform").format({ async = true }, function(err)
        --                 if not err then
        --                     local mode = vim.api.nvim_get_mode().mode
        --                     if vim.startswith(string.lower(mode), "v") then
        --                         vim.api.nvim_feedkeys(
        --                             vim.api.nvim_replace_termcodes("<Esc>", true, false, true),
        --                             "n",
        --                             true
        --                         )
        --                     end
        --                 end
        --             end)
        --         end,
        --         { buffer = bufnr })
        -- end
    end,
})

local cmp_capabilities = require('cmp_nvim_lsp').default_capabilities()

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Servers not managed by Mason ------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    vim.lsp.config('shader-language-server', {
        capabilities = cmp_capabilities,
        cmd = { 'C:/tools/shader-language-server/shader-language-server.exe' },
        filetypes = { 'glsl' },
    })
    vim.lsp.enable('shader-language-server')

    vim.lsp.config('ols', {
        capabilities = cmp_capabilities,
        init_options = require('morning.lang_odin').get_ols_options(),
    })
    vim.lsp.enable('ols')
end

-- TODO 11/04/26 HSU: Move out of this file and into an odin file. Have separate files for large language-specific configs.
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('morning_make', { clear = true }),
    callback = function(opts)
        local buf_opts = vim.bo[opts.buf]
        local ft = buf_opts.filetype
        -- TODO 20/11/26 HSU: Use build script if available. Maybe add something like 'build.ps1 -getmakecmd', which
        -- would return the build cmd(s), and then this would set makeprg according to that? Could be neat.
        if buf_opts.filetype == 'odin' then
            buf_opts.makeprg = 'odin build src -debug'
            buf_opts.errorformat = [[%f(%l:%c)\ %m]]
        elseif ft == 'glsl' or ft == 'shaderslang' then
            buf_opts.makeprg = [[pwsh compile_shaders.ps1 ]] .. opts.file
            buf_opts.errorformat = [[ERROR: %f:%l:\ %m]]
        end
    end,
})

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- conform.nvim ----------------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    require('conform').setup({
        formatters_by_ft = {
            shaderslang = { 'clang-format' },
        },
    })
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Mason -----------------------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    require('mason').setup({
        ui = {
            icons = {
                package_installed   = '●',
                package_pending     = '●',
                package_uninstalled = '●',
            },
            keymaps = {
                install_package = 'h',
            },
        },
    })
    require('mason-lspconfig').setup({
        ensure_installed = { 'lua_ls', 'pylsp', 'powershell_es', 'jsonls', 'slangd', 'rust_analyzer' }, -- "gopls", "marksman",
        handlers = { function(server_name)
            vim.lsp.config(server_name, {
                capabilities = cmp_capabilities,
            })
            vim.lsp.enable(server_name)
        end,
        },
    })
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Mason managed servers -------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    vim.lsp.config('lua_ls', {
        settings = {
            Lua = {
                -- WARNING 18/11/26 HSU: These can be overridden by project .editorconfig.
                format = {
                    defaultConfig = require('morning.lang_lua').get_lua_ls_options(),
                },
            },
        },
    })

    vim.lsp.config('powershell_es', {
        bundle_path = 'C:/tools/PowerShellEditorServices',
        shell = 'pwsh.exe',
        settings = {
            powershell = {
                codeFormatting = {
                    Preset = 'OTBS',
                },
            },
        },
    })

    vim.lsp.config('pylsp', {
        settings = {
            pylsp = {
                plugins = {
                    pycodestyle = {
                        ignore = { 'W391' },
                        maxLineLength = 1000,
                    },
                },
            },
        },
    })
    vim.lsp.config('clangd', {
        capabilities = cmp_capabilities,
        cmd = {
            'C:/tools/llvm/bin/clangd.exe',
            '--background-index',
            '--completion-style=detailed',
            '--header-insertion=never',
            '--limit-results=100',
        },
    })
    vim.lsp.enable('clangd')
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Semantic token priorities ---------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    ---@class (private) SemanticTokenModifiers
    ---@field declaration boolean?
    ---@field documentation boolean?
    ---@field global boolean?

    ---@class (private) SemanticToken
    ---@field line number
    ---@field start_col number
    ---@field end_col number
    ---@field marked boolean
    ---@field type string
    ---@field modifiers SemanticTokenModifiers
    vim.api.nvim_create_autocmd('LspTokenUpdate', {
        ---@param args vim.api.keyset.create_autocmd.callback_args
        callback = function(args)
            ---@type vim.event.lsptokenupdate.data
            local data = args.data

            ---@type SemanticToken
            local token = data.token

            if token.type == 'function' then
                vim.lsp.semantic_tokens.highlight_token(
                    token, args.buf, args.data.client_id, 'Function', { priority = 150 }
                )
            end
            if token.type == 'enum' then
                vim.lsp.semantic_tokens.highlight_token(
                    token, args.buf, args.data.client_id, 'Type', { priority = 141 }
                )
            end
        end,
    })
end
