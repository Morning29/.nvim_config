local M = {}

---@param request string
---@param opts? {timeout: integer; callback: fun(resp: string): boolean?; ui: table<string, any>}
M.request_term_sequence = function(request, opts)
    opts = opts or {}
    local ui = opts.ui or vim.api.nvim_list_uis()[1]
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
        ['n']  = ' n', -- 'NORMAL',
        ['no'] = 'no', -- 'NORMAL (OPERATOR PENDING)',
        ['v']  = ' v', -- 'VISUAL',
        [vb]   = '^V', -- "VISUAL BLOCK",
        ['V']  = ' V', -- 'VISUAL LINE',
        ['s']  = ' s', -- 'SELECT',
        [sb]   = '^S', -- "SELECT BLOCK",
        ['S']  = ' S', -- 'SELECT LINE',
        ['i']  = ' i', -- 'INSERT',
        ['ic'] = 'ic', -- 'INSERT (COMPLETION)',
        ['R']  = ' R', -- 'REPLACE',
        ['Rv'] = 'Rv', -- 'VISUAL REPLACE',
        ['c']  = ' c', -- 'COMMAND',
        ['cv'] = 'cv', -- 'VIM EX',
        ['ce'] = 'ce', -- 'EX',
        ['r']  = ' r', -- 'PROMPT',
        ['rm'] = 'rm', -- 'MORE',
        ['r?'] = 'r?', -- 'CONFIRM',
        ['!']  = ' !', -- 'SHELL',
        ['t']  = ' t', -- 'TERMINAL',
    }
    local current_mode = vim.api.nvim_get_mode().mode
    current_mode = modes[current_mode] or current_mode
    if current_mode:len() == 1 then
        current_mode = ' ' .. current_mode
    end
    return ('%%#%s#%%$%s$%s%%##'):format('StatuslineNC', 'Comment', current_mode)
end

return M
