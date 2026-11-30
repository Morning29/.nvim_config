--- NOTE 28/11/26 HSU: Neovim enables syntax by default, and setting `syntax` can lead to nvim sourcing various
--- `syntax/<ft>.vim` for <ft>-s that I never use, which in turn leads to defining hundreds of garbage language groups.
--- Enabling ts_highlight before that happens tricks nvim into not putting a big skid mark in my :hi output. Buffers of
--- the following filetypes might get no highlighting at all, unless they're handled in treesitter.lua.
---@type table<string, true>
local unused_filetypes = {
    javascript = true,
    javascriptreact = true,
    typescript = true,
    typescriptreact = true,
    odin = true,
}

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('morning_syntax_hack', { clear = true }),
    callback = function(event)
        local buffer = event.buf
        if vim.b[buffer].ts_highlight then
            return
        end
        local filetype = vim.bo[buffer].filetype
        if unused_filetypes[filetype] then
            vim.b[buffer].ts_highlight = true
            return
        end
        for name in filetype:gmatch('[^%.]+') do
            if unused_filetypes[name] then
                vim.b[buffer].ts_highlight = true
                return
            end
        end
    end,
})
