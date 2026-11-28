require('todo-comments').setup({
    signs = false, -- show icons in the signs column
    colors = {
        todo = { 'Todo', '#ff00ff' },
        errr = { 'DiagnosticError', 'ErrorMsg', '#ff00ff' },
        warn = { 'DiagnosticWarn', 'WarningMsg', '#ff00ff' },
        info = { 'DiagnosticInfo', '#ff00ff' },
        hint = { '#749cae', '#ff00ff' },
        edit = { 'Question', '#ff00ff' },
    },
    -- NOTE 28/11/26 HSU: asfasdf
    -- TODO 27/11/26 HSU: Maybe make snippets with choice nodes for the variants? Maybe also give the choice to prepend
    -- 'PLEASE ' where it makes sense, to indicate that I REALLY want something done. Problem with just defining them
    -- straight up is that the non-PLEASE keyword gets matched first, and the PLEASE isn't highlighted.
    keywords = {
        NOCOMMIT = { icon = '  ', color = 'errr', alt = { 'NOCOMMIT', 'NOCHECKIN' } },
        FIX      = { icon = '  ', color = 'warn', alt = { 'FIXME', 'BUG' } },
        PERF     = { icon = '  ', color = 'edit', alt = { 'PERFORMANCE', 'OPTIMIZE' } },
        WARN     = { icon = '  ', color = 'warn', alt = { 'WARNING' } },
        NOTE     = { icon = '  ', color = 'hint', alt = { 'INFO' } },
        TODO     = { icon = '  ', color = 'todo', alt = {} },
        HACK     = { icon = '  ', color = 'edit', alt = {} },
        RESUME   = { icon = '  ', color = 'edit', alt = {} },
    },
    highlight = {
        multiline         = false,
        multiline_pattern = '^.', -- lua pattern to match the next multiline from the start of the matched keyword
        multiline_context = 10,   -- extra lines that will be re-evaluated when changing a line
        before            = '',   -- "fg" or "bg" or empty
        keyword           = 'fg', -- "fg", "bg", "wide", "wide_bg", "wide_fg" or empty. (wide and wide_bg is the same as bg, but will also highlight surrounding characters, wide_fg acts accordingly but with fg)
        after             = '',   -- "fg" or "bg" or empty
        pattern           = [[.*<((KEYWORDS)(:|(\s((:|[0-9]*/*)*\sHSU:)|\s)))]],
        comments_only     = true, -- uses treesitter to match keywords in comments only
        max_line_len      = 400,  -- ignore lines longer than this
        exclude           = {},   -- list of file types to exclude highlighting
    },
})
