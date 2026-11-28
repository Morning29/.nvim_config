vim.keymap.set({ 'n', 'v', 'o' }, '<leader>zg', 'zg', { desc = 'Add word to spellfile' })
vim.keymap.set({ 'n', 'v', 'o' }, '<leader>zz', ':set invspell<cr>', { silent = true, desc = 'Toggle spell' })
vim.keymap.set({ 'n', 'v', 'o' }, '<leader>zs', function()
    vim.opt_local.spell = true
    if package.loaded['cmp'] == nil then
        vim.api.nvim_feedkeys('z=', 'n', false)
        return
    end
    vim.api.nvim_feedkeys('el:startinsert\r', 'in', true)
    vim.schedule(function()
        require('cmp').complete({ config = { sources = { { name = 'spell', option = { keep_all_entries = true } } } } })
    end)
end, { silent = true, desc = 'Spell suggestions' })
