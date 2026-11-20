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

            vim.keymap.set('n', '<M-C-l>', format_cmd, { buffer = bufnr }) -- Format file
            vim.keymap.set('x', '<M-C-l>', format_cmd, { buffer = bufnr }) -- Format selection
        end
        do
            --- @format disable
            vim.keymap.set('n', 'K',          '<cmd>lua vim.lsp.buf.hover()<cr>')
            vim.keymap.set('n', '<leader>gD', '<cmd>lua vim.lsp.buf.declaration()<cr>')
            vim.keymap.set('n', '<leader>gt', '<cmd>lua vim.lsp.buf.type_definition()<cr>')
            vim.keymap.set('n', '<C-p>',      '<cmd>lua vim.lsp.buf.signature_help()<cr>')
            vim.keymap.set('n', '<F6>',       '<cmd>lua vim.lsp.buf.rename()<cr>')
            vim.keymap.set('n', '<leader>gl', '<cmd>lua vim.diagnostic.open_float()<cr>')
            vim.keymap.set('n', '<F1>',       '<cmd>lua vim.diagnostic.jump({count = 1})<cr>')
            vim.keymap.set('n', '<F2>',       '<cmd>lua vim.diagnostic.jump({count = 1, severity = "ERROR"})<cr>')
            vim.keymap.set('n', '<F25>',      '<cmd>lua vim.diagnostic.jump({count = -1})<cr>')
            vim.keymap.set('n', '<F26>',      '<cmd>lua vim.diagnostic.jump({count = -1, severity = "ERROR"})<cr>')
            vim.keymap.set('n', '<A-CR>',     '<cmd>lua vim.lsp.buf.code_action()<cr>')
        end

        -- Visual mode code actions
        if vim.lsp.buf.range_code_action then
            vim.keymap.set('x', '<A-CR>', '<cmd>lua vim.lsp.buf.range_code_action()<cr>')
        else
            vim.keymap.set('x', '<A-CR>', '<cmd>lua vim.lsp.buf.code_action()<cr>')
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

require('conform').setup({
    formatters_by_ft = {
        shaderslang = { 'clang-format' },
    },
})

local cmp_capabilities = require('cmp_nvim_lsp').default_capabilities()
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

vim.lsp.config('slangd', {
    -- cmd = { 'C:/tools/Slang/bin/slangd.exe' },
    capabilities = cmp_capabilities,
    settings = {
        slang = {
            -- predefinedMacros = {"MY_VALUE_MACRO=1"},
            -- inlayHints = {
            --     deducedTypes = true,
            --     parameterNames = true,
            -- }
        },
    },
})
-- vim.lsp.enable('slangd')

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

vim.lsp.config('shader-language-server', {
    capabilities = cmp_capabilities,
    cmd = { 'C:/tools/shader-language-server/shader-language-server.exe' },
    filetypes = { 'glsl' },
})
vim.lsp.enable('shader-language-server')

-- TODO 11/04/26 HSU: Move out of this file and into an odin file. Have separate files for large language-specific configs.
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('make', { clear = true }),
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
        callback = function(args)
            --- @type SemanticToken
            local token = args.data.token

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



do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- OLS -------------------------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    ---@class (private) Ols_Profile
    ---@field name string  (required)
    ---@field checker_path string[]  (required)
    ---@field os string?
    ---@field arch string?
    ---@field exclude_path string[]?
    ---@field defines table<string, string>?

    ---@class (private) Ols_Init_Options
    --- (required for indexing)
    ---@field collections { name: string, path: string }[]?
    --- ?
    ---@field thread_pool_count integer?
    --- Turns on formatting with odinfmt. (Enabled by default)
    ---@field enable_format boolean?
    --- Enables hover feature. (Enabled by default)
    ---@field enable_hover boolean?
    --- Show the memory layout (size, alignment, field offsets and padding) of types on hover. Computed by ols from the
    --- resolved types, for the configured `profile` arch. This feature is experimental and the reported layout may not
    --- always match the compiler. (Disabled by default)
    ---@field enable_hover_layout boolean?
    --- Turns on outline of all your global declarations in your document. (Enabled by default)
    ---@field enable_document_symbols boolean?
    --- Turn on fake methods completion. This is currently highly experimental and requires client snippet support.
    ---@field enable_fake_methods boolean?
    --- Enable go-to-definition to resolve overloaded procedures from procedure groups based on call arguments.
    ---@field enable_overload_resolution boolean?
    --- Turns on finding references for a symbol. (Enabled by default)
    ---@field enable_references boolean?
    --- Turns on highlighting of symbol references in file. (Enabled by default)
    ---@field enable_document_highlights boolean?
    --- Follow links when opening documentation. This is usually done via <ctrl+click> and will open the documentation
    --- in a browser (or similar). (Enabled by default)
    ---@field enable_document_links boolean?
    --- Enables completion results. (Enabled by default)
    ---@field enable_completions boolean?
    --- Attempt to match types and pointers when passing arguments to procedures. (Enabled by default)
    ---@field enable_completion_matching boolean?
    --- Turn on reporting of unused imported packages. (Enabled by default)
    ---@field enable_unused_imports_reporting boolean?
    --- Report unused imported packages after each document change. This can slow editing in large files. (Disabled by default)
    ---@field enable_unused_imports_on_change boolean?
    --- Turn on inlay hints for (non-default) parameters. (default false)
    ---@field enable_inlay_hints_params boolean?
    --- Turn on inlay hints for default parameters. (default false)
    ---@field enable_inlay_hints_default_params boolean?
    --- Turn on inlay hints for implicit return values. (default false)
    ---@field enable_inlay_hints_implicit_return boolean?
    --- Adds inlay hints for unhandled optional result value. (#optional_ok and #optional_allocator_error) (default false)
    ---@field enable_inlay_hints_optional_result boolean?
    --- Turns on syntax highlighting.
    ---@field enable_semantic_tokens boolean?
    --- Turns on builtin snippets
    ---@field enable_snippets boolean?
    --- Use snippets when completing procedures—adds parenthesis after the name. This requires client snippet support.
    --- (Enabled by default)
    ---@field enable_procedure_snippet boolean?
    --- ?
    ---@field enable_procedure_context boolean?
    --- Turns on only calling the checker on the package being saved. (Enabled by default)
    ---@field enable_checker_only_saved boolean?
    --- Enables compiler semantics for reporting type information. This is currently experimental and under active
    --- development. Needs an `odin` with `-export-semantics`. (default false)
    ---@field enable_compiler_semantics boolean?
    --- Turns on calling the checker on the package being edited once typing pauses for `checker_on_change_delay`, with
    --- the unsaved text of the open documents. Needs an `odin` with `-overlay`. (default false)
    ---@field enable_checker_on_change boolean?
    --- How long typing must pause, in milliseconds, before `enable_checker_on_change` calls the checker. (Defaults to 400)
    ---@field checker_on_change_delay integer?
    --- Fades the branches of `when` statements that the checker did not take. Needs an `odin` with `-export-semantics`.
    --- (Enabled by default)
    ---@field enable_fade_untaken_when_branches boolean?
    --- Turns on running all workspace diagnostics using odin check. This is currently experimental and may cause
    --- problems. A better option is using the `checker_path` feature to explicity tell `ols` the projects that it
    --- should check. (experimental).
    ---@field enable_checker_workspace_diagnostics boolean?
    --- Automatically import packages that are not in your import on completion.
    ---@field enable_auto_import boolean?
    --- Skip hidden directories when discovering packages for auto-import. (Enabled by default)
    ---@field enable_auto_import_skip_hidden_paths boolean?
    --- Provide signature help for comp lits such as when instantiating structs. Will not display correctly on some
    --- editors such as vscode. (default false)
    ---@field enable_comp_lit_signature_help boolean?
    --- Put signature help for comp lits in the documentation. This will allow it to be rendered nicely using markdown
    --- in editors that render the label without colour on one line. (default false)
    ---@field enable_comp_lit_signature_help_use_docs boolean?
    --- Enables a code action to invert if statements. (default false)
    ---@field enable_code_action_invert_if boolean?
    --- Controls visibility of struct fields starting with `_`:
    --- - `""` (default): no hiding, all fields are visible
    --- - `"file"`: hide fields when accessed from outside the declaring file
    --- - `"package"`: hide fields when accessed from outside the declaring package
    ---@field struct_fields_underscore_visibility ''|'file'|'package'?
    --- Enable real-time diagnostics from `core:odin/parser`. (Enabled by default)
    ---@field enable_parser_errors boolean?
    --- Enable real-time diagnostics from the lsp. (Enabled by default)
    ---@field enable_diagnostics boolean?
    --- Specify the location to your Odin executable, rather than relying on the environment path.
    ---@field odin_command string?
    --- Allows you to specify a custom ODIN_ROOT that ols will use to look for odin core libraries when implementing
    --- custom runtimes.
    ---@field odin_root_override string?
    --- Pass custom arguments to odin check.
    ---@field checker_args string?
    --- Paths to packages that should not be checked by odin check.
    ---@field checker_skip_packages string[]?
    --- Filter procedures that include the provided attributes from completions. For example `@(test)`.
    ---@field completion_exclude_attributes string[]?
    --- Logs warnings instead of just errors.
    ---@field verbose boolean?
    --- ?
    ---@field file_log boolean?
    --- What profile to currently use.
    ---@field profile string?
    --- List of different profiles that describe the environment ols is running under. This allows you to define
    --- different operating systems, architectures and defines for ols to use during development, easily switching
    --- between them using the profile configuration.
    ---@field profiles Ols_Profile[]?

    ---@type Ols_Init_Options
    local ols_init_options = {
        enable_format                           = true,
        enable_hover                            = true,
        enable_hover_layout                     = true,
        enable_document_symbols                 = true,
        enable_fake_methods                     = false,
        enable_overload_resolution              = true,
        enable_references                       = true,
        enable_document_highlights              = true,
        enable_document_links                   = true,
        enable_completions                      = true,
        enable_completion_matching              = true,
        enable_unused_imports_reporting         = true,
        enable_unused_imports_on_change         = false,
        enable_inlay_hints_params               = true,
        enable_inlay_hints_default_params       = true,
        enable_inlay_hints_implicit_return      = true,
        enable_inlay_hints_optional_result      = true,
        enable_semantic_tokens                  = true,
        enable_snippets                         = false,
        enable_procedure_snippet                = false,
        enable_checker_only_saved               = true,
        enable_compiler_semantics               = true, -- TODO 17/10/26 HSU: Understand what this does.
        enable_checker_on_change                = true,
        checker_on_change_delay                 = 1000,
        enable_fade_untaken_when_branches       = true,
        enable_checker_workspace_diagnostics    = false,
        enable_auto_import                      = true,
        enable_auto_import_skip_hidden_paths    = true,
        enable_comp_lit_signature_help          = true,
        enable_comp_lit_signature_help_use_docs = true,
        enable_code_action_invert_if            = true,
        struct_fields_underscore_visibility     = '',
        enable_parser_errors                    = true,
        enable_diagnostics                      = true,
        -- TODO 03/11/26 HSU: -max-error-count:64 was broken the last time I tried using it. Might work again whenever updating OLS.
        checker_args                            = '-debug -vet-shadowing -vet-style -vet-cast -vet-nil-deref -vet-atomic-access -vet-when-shadowing',
        checker_skip_packages                   = { 'old_imgui', 'new_imgui', 'imgui', 'vma', 'tracy', 'shaderc' },
        completion_exclude_attributes           = {},
        verbose                                 = false,
        collections                             = {
            { name = 'builtin',    path = 'C:/tools/Odin/base/builtin' },
            { name = 'intrinsics', path = 'C:/tools/Odin/base/intrinsics' },
            { name = 'runtime',    path = 'C:/tools/Odin/base/runtime' },
            { name = 'sanitizer',  path = 'C:/tools/Odin/base/sanitizer' },
            { name = 'shared',     path = 'C:/tools/Odin/shared' },
            { name = 'vendor',     path = 'C:/tools/Odin/vendor' },
        },
        -- thread_pool_count = ?,
        -- enable_procedure_context = ?,
        -- odin_command = ?,
        -- odin_root_override = ?,
        -- file_log = false,
        -- profile = "?",
        -- profiles = { ... },
    }

    vim.lsp.config('ols', {
        capabilities = cmp_capabilities,
        init_options = ols_init_options,
    })
    vim.lsp.enable('ols')

    vim.api.nvim_create_user_command('Odin', function(cmd)
            cmd = vim.list_extend(
                vim.list_extend({ 'odin' }, cmd.fargs), {
                    '-terse-errors',
                    '-vet-shadowing',
                    '-vet-style',
                    '-vet-cast',
                    '-vet-nil-deref',
                    '-vet-atomic-access',
                    '-vet-when-shadowing',
                    -- '-vet-unused-imports',
                    -- '-vet-packages:main',
                    -- '-vet-unused-procedures',
                    -- '-vet-unused',
                }
            )

            local command_res = vim.system(cmd):wait()

            if command_res.stdout == '' then command_res.stdout = nil end
            if command_res.stderr == '' then command_res.stderr = nil end

            vim.notify(vim.inspect(command_res))

            if command_res.code == 0 and command_res.stdout ~= nil then
                vim.fn.setqflist({})
                vim.cmd([[ cwindow ]])
                return
            end

            if command_res.stderr == nil then
                vim.fn.setqflist({})
                vim.cmd([[ cwindow ]])
                return
            end

            local err_lines = vim.split(command_res.stderr, '\n',
                { plain = true, trimempty = true })

            vim.fn.setqflist({}, 'r', {
                efm = [[%f(%l:%c)\ %m]],
                lines = err_lines,
            })
        end,
        { nargs = '+' }
    )


    vim.api.nvim_create_autocmd('BufWritePost', {
        group = vim.api.nvim_create_augroup('morning_odin_check', { clear = true }),
        callback = function(opts)
            if vim.bo[opts.buf].filetype == 'odin' then
                -- HACK 25/02/25 HSU: Won't work in odin projects without /src.
                -- vim.cmd([[ silent! Odin check src -debug ]])
                vim.cmd([[ silent! Odin check src src_hot_reload_ui -workspace -debug ]])
            end
        end,
    })
end


do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- lua_ls ----------------------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------

    ---@class (private) Emmy_Lua_Code_Style_Opts
    --- NOTE 18/11/26 HSU: Every value is a string (Lua.format.defaultConfig is Hash(String, String)).
    ---@field indent_style                                 'space'|'tab'                                              (default 'space')
    ---@field indent_size                                  string                                                     (default '4'; integer)
    ---@field tab_width                                    string                                                     (default '4'; integer)
    ---@field quote_style                                  'none'|'single'|'double'                                   (default 'none')
    ---@field continuation_indent                          string                                                     (default '4'; integer)
    ---@field max_line_length                              'unset'|string                                             (default '120'; integer or 'unset')
    ---@field end_of_line                                  'crlf'|'lf'|'cr'|'auto'|'unset'                            (default 'auto')
    ---@field detect_end_of_line                           'true'|'false'                                             (default 'false')
    ---@field insert_final_newline                         'true'|'false'                                             (default 'true')
    ---@field table_separator_style                        'none'|'comma'|'semicolon'|'only_kv_colon'                 (default 'none')
    ---@field trailing_table_separator                     'keep'|'never'|'always'|'smart'                            (default 'keep')
    ---@field call_arg_parentheses                         'keep'|'remove'|'remove_table_only'|'remove_string_only'   (default 'keep')
    ---@field space_around_table_field_list                'true'|'false'                                             (default 'true')
    ---@field space_before_attribute                       'true'|'false'                                             (default 'true')
    ---@field space_before_function_open_parenthesis       'true'|'false'                                             (default 'false')
    ---@field space_before_function_call_open_parenthesis  'true'|'false'                                             (default 'false')
    ---@field space_before_closure_open_parenthesis        'true'|'false'                                             (default 'true')
    ---@field space_before_function_call_single_arg        'always'|'only_string'|'only_table'|'none'|'true'|'false'  (default 'true')
    ---@field space_before_open_square_bracket             'true'|'false'                                             (default 'false')
    ---@field space_inside_function_call_parentheses       'true'|'false'                                             (default 'false')
    ---@field space_inside_function_param_list_parentheses 'true'|'false'                                             (default 'false')
    ---@field space_inside_square_brackets                 'true'|'false'                                             (default 'false')
    ---@field space_around_table_append_operator           'true'|'false'                                             (default 'false')
    ---@field ignore_spaces_inside_function_call           'true'|'false'                                             (default 'false')
    ---@field space_before_inline_comment                  'keep'|string                                              (default '1'; integer or 'keep')
    ---@field space_after_comment_dash                     'true'|'false'                                             (default 'false')
    ---@field space_around_math_operator                   'true'|'false'                                             (default 'true')
    ---@field space_after_comma                            'true'|'false'                                             (default 'true')
    ---@field space_after_comma_in_for_statement           'true'|'false'                                             (default 'true')
    ---@field space_around_concat_operator                 'true'|'false'|'none'|'always'|'no_space_asym'             (default 'true')
    ---@field space_around_logical_operator                'true'|'false'                                             (default 'true')
    ---@field space_around_assign_operator                 'true'|'false'|'none'|'always'|'no_space_asym'             (default 'true')
    ---@field align_call_args                              'true'|'false'                                             (default 'false')
    ---@field align_function_params                        'true'|'false'                                             (default 'true')
    ---@field align_continuous_assign_statement            'true'|'false'|'always'                                    (default 'true')
    ---@field align_continuous_rect_table_field            'true'|'false'                                             (default 'true')
    ---@field align_continuous_line_space                  string                                                     (default '2'; integer)
    ---@field align_if_branch                              'true'|'false'                                             (default 'false')
    ---@field align_array_table                            'true'|'false'|'none'|'always'|'contain_curly'             (default 'true')
    ---@field align_continuous_similar_call_args           'true'|'false'                                             (default 'false')
    ---@field align_continuous_inline_comment              'true'|'false'                                             (default 'true')
    ---@field align_chain_expr                             'none'|'always'|'only_call_stmt'                           (default 'none')
    ---@field never_indent_before_if_condition             'true'|'false'                                             (default 'false')
    ---@field never_indent_comment_on_if_branch            'true'|'false'                                             (default 'false')
    ---@field keep_indents_on_empty_lines                  'true'|'false'                                             (default 'false')
    ---@field allow_non_indented_comments                  'true'|'false'                                             (default 'false')
    ---@field line_space_after_if_statement                'keep'|string                                              (default 'keep')
    ---@field line_space_after_do_statement                'keep'|string                                              (default 'keep')
    ---@field line_space_after_while_statement             'keep'|string                                              (default 'keep')
    ---@field line_space_after_repeat_statement            'keep'|string                                              (default 'keep')
    ---@field line_space_after_for_statement               'keep'|string                                              (default 'keep')
    ---@field line_space_after_local_or_assign_statement   'keep'|string                                              (default 'keep')
    ---@field line_space_after_function_statement          string                                                     (default 'fixed(2)')
    ---@field line_space_after_expression_statement        'keep'|string                                              (default 'keep')
    ---@field line_space_after_comment                     'keep'|string                                              (default 'keep')
    ---@field line_space_around_block                      string                                                     (default 'fixed(1)')
    ---@field break_all_list_when_line_exceed              'true'|'false'                                             (default 'false')
    ---@field auto_collapse_lines                          'true'|'false'                                             (default 'false')
    ---@field break_before_braces                          'true'|'false'                                             (default 'false')
    ---@field ignore_space_after_colon                     'true'|'false'                                             (default 'false')
    ---@field remove_call_expression_list_finish_comma     'true'|'false'                                             (default 'false')
    ---@field end_statement_with_semicolon                 'keep'|'always'|'same_line'|'replace_with_newline'|'never' (default 'keep')
    ---@type Emmy_Lua_Code_Style_Opts
    local lua_ls_default_format_config = {
        -- indent / basic
        indent_style                                 = 'space',
        indent_size                                  = '4',
        tab_width                                    = '4',
        quote_style                                  = 'single',
        continuation_indent                          = '4',
        max_line_length                              = '152',
        end_of_line                                  = 'auto',
        detect_end_of_line                           = 'false',
        insert_final_newline                         = 'true',
        table_separator_style                        = 'none',
        trailing_table_separator                     = 'smart',
        call_arg_parentheses                         = 'keep',
        -- spacing
        space_around_table_field_list                = 'true',
        space_before_attribute                       = 'true',
        space_before_function_open_parenthesis       = 'false',
        space_before_function_call_open_parenthesis  = 'false',
        space_before_closure_open_parenthesis        = 'false',
        space_before_function_call_single_arg        = 'false',
        space_before_open_square_bracket             = 'false',
        space_inside_function_call_parentheses       = 'false',
        space_inside_function_param_list_parentheses = 'false',
        space_inside_square_brackets                 = 'false',
        space_around_table_append_operator           = 'false',
        ignore_spaces_inside_function_call           = 'false',
        space_before_inline_comment                  = '1',
        space_after_comment_dash                     = 'false',
        -- operator spacing
        space_around_math_operator                   = 'true',
        space_after_comma                            = 'true',
        space_after_comma_in_for_statement           = 'true',
        space_around_concat_operator                 = 'true',
        space_around_logical_operator                = 'true',
        space_around_assign_operator                 = 'true',
        -- alignment
        align_call_args                              = 'false',
        align_function_params                        = 'true',
        align_continuous_assign_statement            = 'true',
        align_continuous_rect_table_field            = 'true',
        align_continuous_line_space                  = '2',
        align_if_branch                              = 'false',
        align_array_table                            = 'true',
        align_continuous_similar_call_args           = 'false',
        align_continuous_inline_comment              = 'true',
        align_chain_expr                             = 'none',
        -- indent behaviour
        never_indent_before_if_condition             = 'false',
        never_indent_comment_on_if_branch            = 'false',
        keep_indents_on_empty_lines                  = 'false',
        allow_non_indented_comments                  = 'false',
        -- line spacing
        line_space_after_if_statement                = 'keep',
        line_space_after_do_statement                = 'keep',
        line_space_after_while_statement             = 'keep',
        line_space_after_repeat_statement            = 'keep',
        line_space_after_for_statement               = 'keep',
        line_space_after_local_or_assign_statement   = 'keep',
        line_space_after_function_statement          = 'fixed(2)',
        line_space_after_expression_statement        = 'keep',
        line_space_after_comment                     = 'keep',
        line_space_around_block                      = 'fixed(1)',
        -- line breaking / preferences
        break_all_list_when_line_exceed              = 'false',
        auto_collapse_lines                          = 'false',
        break_before_braces                          = 'false',
        ignore_space_after_colon                     = 'false',
        remove_call_expression_list_finish_comma     = 'false',
        end_statement_with_semicolon                 = 'keep',
    }

    -- WARNING 18/11/26 HSU: These will be overriden by project .editorconfig.
    vim.lsp.config('lua_ls', {
        settings = {
            Lua = {
                format = {
                    defaultConfig = lua_ls_default_format_config,
                },
            },
        },
    })
end
