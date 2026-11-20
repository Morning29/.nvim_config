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

