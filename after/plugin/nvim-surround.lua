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

vim.keymap.set('i', '<F16>', '<Plug>(nvim-surround-insert-line)', {
    desc = 'Add a surrounding pair around the cursor, on new lines (insert mode)',
})
