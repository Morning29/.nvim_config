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


local odin_group = vim.api.nvim_create_augroup('morning_odin_check', { clear = true })
vim.api.nvim_create_autocmd('BufWritePost', {
    group = odin_group,
    callback = function(opts)
        if vim.bo[opts.buf].filetype == 'odin' then
            -- HACK 25/02/25 HSU: Won't work in odin projects without /src.
            -- vim.cmd([[ silent! Odin check src -debug ]])
            vim.cmd([[ silent! Odin check src src_hot_reload_ui -workspace -debug ]])
        end
    end,
})

--------------------------------------------------------------------------------------------------------------------------------------------------
-- OLS -------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------

---@class Ols_Profile
---@field name string  (required)
---@field checker_path string[]  (required)
---@field os string?
---@field arch string?
---@field exclude_path string[]?
---@field defines table<string, string>?

---@class Ols_Init_Options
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

local M = {}

---@return Ols_Init_Options
M.get_ols_options = function()
    return {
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
        collections                             = {},
        -- thread_pool_count = ?,
        -- enable_procedure_context = ?,
        -- odin_command = ?,
        -- odin_root_override = ?,
        -- file_log = false,
        -- profile = "?",
        -- profiles = { ... },
    }
end
return M
