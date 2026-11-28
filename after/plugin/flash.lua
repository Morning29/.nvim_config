require('flash').setup{
    jump = {
        autojump = true, -- automatically jump when there is only one match
    },
    label = {
        after = false,
        before = true,
    },
    modes = {
        char = {
            enabled = true, -- Use flash for `f`, `F`, `t`, `T`, `;`, and `,` (if I hadn't remapped it).
        },
    },
    prompt = {
        prefix = { { '> ', 'FlashPromptIcon' } },
        win_config = {
            relative = 'editor',
            width = 70, -- when <=1 it's a percentage of the editor width
            height = 1,
            row = -1,   -- when negative it's an offset from the bottom
            col = 0,    -- when negative it's an offset from the right
            zindex = 1000,
        },
    },
}

vim.keymap.set({ 'n', 'x' }, ',', function() require('flash').jump() end, { desc = 'Flash search' })
vim.keymap.set({ 'o' }, ',', function() require('flash').remote() end, { desc = 'Flash search motion' })

vim.keymap.set({ 'n', 'x', 'o' }, '<F5>', function()
    require('flash').treesitter({
        actions = {
            [']'] = 'next',
            ['<F5>'] = 'next',
            ['['] = 'prev',
        },
    })
end, { desc = 'Flash treesitter incremental select' })


vim.keymap.set('n', '<leader>,s', function()
    require('flash').jump({
        pattern = vim.fn.expand('<cword>'),
    })
end, { desc = 'Flash search cword' })

-- TODO 28/11/26 HSU: Maybe put this on a better map? Is this useful?
vim.keymap.set('n', '<leader>,d', function()
    require('flash').jump({
        ---@param win number
        matcher = function(win)
            ---@param diag vim.Diagnostic
            return vim.tbl_map(function(diag)
                return {
                    pos = { diag.lnum + 1, diag.col },
                    end_pos = { diag.end_lnum + 1, diag.end_col - 1 },
                }
            end, vim.diagnostic.get(vim.api.nvim_win_get_buf(win)))
        end,
        action = function(match, state)
            vim.api.nvim_win_call(match.win, function()
                vim.api.nvim_win_set_cursor(match.win, match.pos)
                vim.diagnostic.open_float()
            end)
            state:restore()
        end,
    })
end, { desc = 'Flash diagnostics' })
