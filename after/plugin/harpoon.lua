local harpoon = require('harpoon')
harpoon:setup()

vim.keymap.set('n', '<leader>hma', function() harpoon:list():add() end)
vim.keymap.set('n', '<leader>hmm', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)

vim.keymap.set('n', '<leader>hn', function() harpoon:list():prev() end)
vim.keymap.set('n', '<leader>hp', function() harpoon:list():next() end)

local harpoon_alphabet = "hjkl;'asdfg"
for i = 1, harpoon_alphabet:len(), 1 do
    local c = harpoon_alphabet:sub(i, i)
    vim.keymap.set('n', '<leader>h' .. c, function() harpoon:list():select(i) end)
end
