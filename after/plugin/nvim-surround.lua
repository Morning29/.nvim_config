require('nvim-surround').setup({
    move_cursor = 'sticky',
    aliases = {
        ['p'] = ')',
        ['<C-p>'] = ')',
        ['<C-8>'] = ')',
        ['<F16>'] = '}',
        ['<C-]>'] = ']',
        ['<C-.>'] = '>',
    },
})

-- TODO 26/11/26 HSU: I don't want:
-- abcd {
--     <-
-- }
-- I want:
-- abcd {<-
-- }
vim.keymap.set('i', '<F16>', '<Plug>(nvim-surround-insert-line)', {
    desc = 'Add a surrounding pair around the cursor, on new lines (insert mode)',
})
