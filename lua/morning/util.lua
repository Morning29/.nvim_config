local M = {}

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

local test_ns = vim.api.nvim_create_namespace('morning.test')
---comment
---@param cword string
---@param case morning.util.Case
---@param delim morning.util.Delim
function M.convert_case_action(cword, case, delim)
    local lmark = vim.api.nvim_buf_get_mark(0, '<')
    local rmark = vim.api.nvim_buf_get_mark(0, '>')
    local start_row, start_col = lmark[1], lmark[2]
    local end_row, end_col = rmark[1], rmark[2]
    local converted = M.convert_case(cword, case, delim)

    vim.api.nvim_buf_set_text(0, start_row - 1, start_col, end_row - 1, end_col + 1, { converted })
    vim.hl.range(0, test_ns, 'Visual', { start_row - 1, start_col }, { end_row - 1, end_col + 1 }, { timeout = 500 })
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

return M
