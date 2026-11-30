local M = {}

M.esc_map_rhs = '<cmd>noh<cr><esc>'

--- @class (private) Conf_File
--- @field name string
--- @field time integer

--- @class (private) Conf_Dir
--- @field path string
--- @field files Conf_File[]

local config_root = vim.fn.stdpath('config')
local config_after = vim.fs.joinpath(config_root, '/after/')
local config_lua = vim.fs.joinpath(config_root, '/lua/')

--- @class (private) Conf_Dirs
--- @field lua    table<string, Conf_Dir>
--- @field after  table<string, Conf_Dir>
--- @field colors Conf_Dir
--- @field spell  Conf_Dir
M.config_dirs = {
    lua = {
        morning = { path = vim.fs.joinpath(config_lua, '/morning/'), files = {} },
    },
    after = {
        queries  = { path = vim.fs.joinpath(config_after, '/plugin/'), files = {} },
        plugin   = { path = vim.fs.joinpath(config_after, '/plugin/'), files = {} },
        ftplugin = { path = vim.fs.joinpath(config_after, '/ftplugin/'), files = {} },
    },
    colors = {
        path = vim.fs.joinpath(config_root, '/colors/'), files = {},
    },
    spell = {
        path = vim.fs.joinpath(config_root, '/spell/'), files = {},
    },
}

local this_file = M.config_dirs.lua.morning.path .. 'util.lua'

---@param input vim.api.keyset.create_user_command.command_args
---@param do_reload boolean
function M.reload_config(input, do_reload)
    if do_reload and package.loaded['morning.util'] ~= nil then
        package.loaded['morning.util'] = nil
        vim.cmd('source ' .. this_file)

        vim.schedule(function()
            require('morning.util').reload_config(input, false)
        end)
        return
    end

    M.debug = input.args:lower():match('debug') ~= nil

    local verbose = (input.mods .. input.args):lower():match('verbose') ~= nil
    local my_config_dir = M.config_dirs.lua.morning.path


    vim.print(my_config_dir)
    local dir_info = vim.uv.fs_stat(my_config_dir)
    if not dir_info then
        vim.notify(([[Config "%s" dir doesn't exist.]]):format(my_config_dir), vim.log.levels.ERROR)
        return
    elseif verbose then
        vim.notify(
            ('[VERBOSE] Scanning config dir "%s." (%ds, %dns)'):format(my_config_dir, dir_info.mtime.sec, dir_info.mtime.nsec),
            vim.log.levels.INFO)
    end

    for item_name, item_type in vim.fs.dir(my_config_dir) do
        if item_type == 'file' and item_name:match('%.lua$') then
            local file_path = vim.fs.joinpath(my_config_dir, item_name)
            local file_info = vim.uv.fs_stat(file_path)

            if not file_info then
                vim.notify(([[Couldn't open config file "%s".]]):format(file_path), vim.log.levels.ERROR)
                goto continue
            end
            local num_files = #M.config_dirs.lua.morning.files

            local m_time = file_info.mtime
            local mtime_ns = m_time.sec * 1000000000 + m_time.nsec
            M.config_dirs.lua.morning.files[num_files + 1] = {
                name = item_name,
                time = mtime_ns,
            }
            vim.cmd('source ' .. file_path)
            if verbose then
                vim.notify(('[VERBOSE] Sourcing file "%s. (%d)"'):format(file_path, mtime_ns), vim.log.levels.INFO)
            end
        end
        ::continue::
    end

    if verbose then
        vim.print(M.config_dirs)
    end

    -- TODO 30/11/26 HSU: Just use :restart.
    -- local after_config_dir = vim.fs.joinpath(nvim_config_dir, 'after', 'plugins')
    -- for item_name, item_type in vim.fs.dir(after_config_dir) do
    --     if item_type == "file" and vim.fs.ext(item_name) == "lua" then
    --         local file_path = vim.fs.joinpath(my_config_dir, item_name)
    --         vim.cmd('source ' .. file_path)
    --         if verbose then
    --             vim.notify(('[VERBOSE] Sourcing file "%s."'):format(file_path), vim.log.levels.INFO)
    --         end
    --     end
    -- end
end

vim.api.nvim_create_user_command('ReloadConfig',
    function(input)
        M.reload_config(input, true)
    end,
    {
        nargs = '*',
        force = true,
        complete = function() return { 'verbose', 'debug' } end,
        bang = true,
    }
)

--- @enum morning.util.Case
M.case = {
    lower_case = 1,       -- snake_case, kebab-case
    SCREAMING_CASE = 2,   -- SCREAMING_SNAKE_CASE, SCREAMING-KEBAB-CASE
    camel_Case = 3,       -- camelCase, whatever_This_Is, what-Ever
    Capitalized_Case = 4, -- PascalCase, Ada_Case, This-One-Also
}

--- @enum morning.util.Delim
M.delim = {
    NONE = 1,       -- camelCase, PascalCase, THISIGUESS, andalsomaybe
    UNDERSCORE = 2, -- snake_case, Ada_Case, SCREAM_ING
    HYPHEN = 3,     -- kebab-case, This-Shit, CREAM-ING
    SPACE = 4,      -- Text like in a book, YELLING AT SOMETHING
}

M.delims = {
    [M.delim.NONE] = '',
    [M.delim.UNDERSCORE] = '_',
    [M.delim.HYPHEN] = '-',
    [M.delim.SPACE] = ' ',
}

---@param in_str string
---@param case morning.util.Case
---@param delim morning.util.Delim
---@return string
function M.convert_case(in_str, case, delim)
    local out_str = in_str

    out_str = out_str:gsub('[ -]', '_')
    out_str = out_str:gsub('(%l)(%u)', '%1_%2')
    out_str = out_str:gsub('(%u)(%u)(%l)', '%1_%2%3')
    out_str = out_str:lower()

    if case ~= M.case.lower_case then
        out_str = out_str:gsub('_%l', string.upper)
        if case == M.case.Capitalized_Case then
            out_str = out_str:gsub('^%l', string.upper)
        elseif case == M.case.SCREAMING_CASE then
            out_str = out_str:upper()
        end
    end

    local delim_str = M.delims[delim]
    out_str = out_str:gsub('_', delim_str)
    return out_str
end

local case_ns = vim.api.nvim_create_namespace('morning_case')

---@param cword string
---@param case morning.util.Case
---@param delim morning.util.Delim
function M.convert_case_action(cword, case, delim)
    -- TODO 30/11/26 HSU: Put this in a helper function.
    local lmark = vim.api.nvim_buf_get_mark(0, '<')
    local rmark = vim.api.nvim_buf_get_mark(0, '>')
    local start_row, start_col = lmark[1] - 1, lmark[2]
    local end_row, end_col = rmark[1] - 1, rmark[2] + 1
    local converted = M.convert_case(cword, case, delim)

    vim.api.nvim_buf_set_text(0, start_row, start_col, end_row, end_col, { converted })
    vim.hl.range(0, case_ns, 'Visual', { start_row, start_col }, { end_row, start_col + #converted }, { timeout = 500 })
    -- vim.hl.range(0, test_ns, 'Visual', { start_row - 1, start_col }, { end_row - 1, end_col + 1 }, { timeout = 500 })
end

---@param request string
---@param opts? {timeout: integer; callback: fun(resp: string): boolean?; ui: table<string, any>}
M.request_term_sequence = function(request, opts)
    opts = opts or {}
    local ui = opts.ui or vim.api.nvim_list_uis()[1]
    if not ui then
        return
    end
    vim.tty.request(request, {
        chan = ui.chan,
        timeout = opts.timeout or 400,
        on_timeout = function()
        end,
    }, function(resp)
        if opts.callback then
            opts.callback(resp)
        end
        return true
    end)
end

M.status_line_mode = function()
    if not vim.opt.showmode or not vim.opt.showmode:get() then
        return ''
    end
    local vb, sb = '', ''
    local modes = {
        ['n']  = ' n', -- normal
        ['no'] = 'no', -- normal (operator pending)
        ['v']  = ' v', -- visual
        [vb]   = '^V', -- visual block
        ['V']  = ' V', -- visual line
        ['s']  = ' s', -- select
        [sb]   = '^S', -- select block
        ['S']  = ' S', -- select line
        ['i']  = ' i', -- insert
        ['ic'] = 'ic', -- insert (completion)
        ['R']  = ' R', -- replace
        ['Rv'] = 'Rv', -- visual replace
        ['c']  = ' c', -- command
        ['cv'] = 'cv', -- vim ex
        ['ce'] = 'ce', -- ex
        ['r']  = ' r', -- prompt
        ['rm'] = 'rm', -- more
        ['r?'] = 'r?', -- confirm
        ['!']  = ' !', -- shell
        ['t']  = ' t', -- terminal
    }
    local current_mode = vim.api.nvim_get_mode().mode
    current_mode = modes[current_mode] or current_mode
    if current_mode:len() == 1 then
        current_mode = ' ' .. current_mode
    end
    return ('%%#%s#%%$%s$%s%%##'):format('StatuslineNC', 'Comment', current_mode)
end

do
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- Colors ----------------------------------------------------------------------------------------------------------------------------------------
    --------------------------------------------------------------------------------------------------------------------------------------------------
    -- TODO 30/11/26 HSU: Move this back into colorscheme, and made the colorscheme a package instead.

    local fg_normal = '#e0e2ea'
    local fg_keyword = '#fcd3af'
    local fg_comment = '#747474'
    M.colors = {
        NONE            = 'none',

        fg_normal       = fg_normal,
        fg_normal_sbar  = fg_comment,
        fg_float_sbar   = fg_comment,
        fg_punctuation  = fg_normal,
        fg_string       = '#91b3d8',
        fg_number       = '#FFFFFF',
        fg_type         = '#b4b4b4',
        fg_builtintype  = fg_keyword,
        fg_special      = fg_keyword,
        fg_operator     = fg_normal,
        fg_border       = '#343434', -- buffer separator
        fg_comment      = fg_comment,
        fg_keyword      = fg_keyword,
        fg_keyword_dim  = '#907964',
        fg_cursorlinenr = fg_comment,
        fg_whitespace   = '#343434',
        fg_gutter       = '#4b4b4b',
        fg_sidebar      = '#ff00ff',
        fg_variable     = '#e0e2ea',
        fg_function     = '#d09b6e',
        fg_field        = fg_normal,
        fg_macro        = '#907964',
        fg_statement    = fg_keyword,
        fg_identifier   = fg_normal,
        fg_todo         = '#a6c43d',
        fg_unused       = fg_comment,
        fg_constant     = fg_normal,
        fg_editor       = '#ff9e64',
        fg_editor_dim   = '#915a39',
        fg_motion_label = '#dd0070',

        bg_normal       = '#282828',
        bg_normal_sbar  = '#343434',
        bg_faint        = '#2c2c2c',
        bg_light        = '#343434',
        bg_dark         = '#262626',
        bg_border       = '#242424',
        bg_float        = '#464646',
        bg_float_sbar   = '#4a4a4a',
        bg_cursorline   = '#2f2f2f',
        bg_visual       = '#4c3a27',
        bg_visual_nos   = '#592b3c',
        bg_search       = '#2d4c9d',
        bg_incsearch    = '#2e58c1',
        bg_cursearch    = '#0B4966',
        bg_sidebar      = '#282828',
        bg_statusline   = '#343434',
        bg_editor       = '#ff9e64',

        diag            = {
            fg_error             = '#e26a75',
            fg_warning           = '#ffc739',
            fg_info              = '#d0d0d0',
            fg_hint              = '#44798A',
            fg_ok                = '#b8db87',
            fg_unnecessary       = '#707070',

            fg_vtext_error       = '#893038',
            fg_vtext_warning     = '#463B12',
            fg_vtext_info        = '#404040',
            fg_vtext_hint        = '#404040',
            fg_vtext_ok          = '#455430',

            fg_vtext_unnecessary = '#707070',
            sp_deprecated        = '#ffc739',
        },

        diff            = {
            add           = '#b8db87',
            change        = '#7ca1f2',
            delete        = '#e26a75',
            ignore        = '#ffc739',
            text          = '#545c7e',
            add_gutter    = '#384C38',
            change_gutter = '#374752',
            delete_gutter = '#A64141',
        },
    }
end

return M
