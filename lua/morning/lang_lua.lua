local M = {}

---@class Emmy_Lua_Code_Style_Opts
--- NOTE 18/11/26 HSU: Every value is a string (Lua.format.defaultConfig is Hash(String, String)).
---@field indent_style                                 'space'|'tab'                                              (default 'space')
---@field indent_size                                  string                                                     (default '4'; integer)
---@field tab_width                                    string                                                     (default '4'; integer)
---@field quote_style                                  'none'|'single'|'double'                                   (default 'none')
---@field continuation_indent                          string                                                     (default '4'; integer)
---@field max_line_length                              'unset'|string                                             (default '120'; integer or 'unset')
---@field end_of_line                                  'crlf'|'lf'|'cr'|'auto'|'unset'                            (default 'auto')
---@field detect_end_of_line                           'true'|'false'                                             (default 'false')
---@field insert_final_newline                         'true'|'false'                                             (default 'true')
---@field table_separator_style                        'none'|'comma'|'semicolon'|'only_kv_colon'                 (default 'none')
---@field trailing_table_separator                     'keep'|'never'|'always'|'smart'                            (default 'keep')
---@field call_arg_parentheses                         'keep'|'remove'|'remove_table_only'|'remove_string_only'   (default 'keep')
---@field space_around_table_field_list                'true'|'false'                                             (default 'true')
---@field space_before_attribute                       'true'|'false'                                             (default 'true')
---@field space_before_function_open_parenthesis       'true'|'false'                                             (default 'false')
---@field space_before_function_call_open_parenthesis  'true'|'false'                                             (default 'false')
---@field space_before_closure_open_parenthesis        'true'|'false'                                             (default 'true')
---@field space_before_function_call_single_arg        'always'|'only_string'|'only_table'|'none'|'true'|'false'  (default 'true')
---@field space_before_open_square_bracket             'true'|'false'                                             (default 'false')
---@field space_inside_function_call_parentheses       'true'|'false'                                             (default 'false')
---@field space_inside_function_param_list_parentheses 'true'|'false'                                             (default 'false')
---@field space_inside_square_brackets                 'true'|'false'                                             (default 'false')
---@field space_around_table_append_operator           'true'|'false'                                             (default 'false')
---@field ignore_spaces_inside_function_call           'true'|'false'                                             (default 'false')
---@field space_before_inline_comment                  'keep'|string                                              (default '1'; integer or 'keep')
---@field space_after_comment_dash                     'true'|'false'                                             (default 'false')
---@field space_around_math_operator                   'true'|'false'                                             (default 'true')
---@field space_after_comma                            'true'|'false'                                             (default 'true')
---@field space_after_comma_in_for_statement           'true'|'false'                                             (default 'true')
---@field space_around_concat_operator                 'true'|'false'|'none'|'always'|'no_space_asym'             (default 'true')
---@field space_around_logical_operator                'true'|'false'                                             (default 'true')
---@field space_around_assign_operator                 'true'|'false'|'none'|'always'|'no_space_asym'             (default 'true')
---@field align_call_args                              'true'|'false'                                             (default 'false')
---@field align_function_params                        'true'|'false'                                             (default 'true')
---@field align_continuous_assign_statement            'true'|'false'|'always'                                    (default 'true')
---@field align_continuous_rect_table_field            'true'|'false'                                             (default 'true')
---@field align_continuous_line_space                  string                                                     (default '2'; integer)
---@field align_if_branch                              'true'|'false'                                             (default 'false')
---@field align_array_table                            'true'|'false'|'none'|'always'|'contain_curly'             (default 'true')
---@field align_continuous_similar_call_args           'true'|'false'                                             (default 'false')
---@field align_continuous_inline_comment              'true'|'false'                                             (default 'true')
---@field align_chain_expr                             'none'|'always'|'only_call_stmt'                           (default 'none')
---@field never_indent_before_if_condition             'true'|'false'                                             (default 'false')
---@field never_indent_comment_on_if_branch            'true'|'false'                                             (default 'false')
---@field keep_indents_on_empty_lines                  'true'|'false'                                             (default 'false')
---@field allow_non_indented_comments                  'true'|'false'                                             (default 'false')
---@field line_space_after_if_statement                'keep'|string                                              (default 'keep')
---@field line_space_after_do_statement                'keep'|string                                              (default 'keep')
---@field line_space_after_while_statement             'keep'|string                                              (default 'keep')
---@field line_space_after_repeat_statement            'keep'|string                                              (default 'keep')
---@field line_space_after_for_statement               'keep'|string                                              (default 'keep')
---@field line_space_after_local_or_assign_statement   'keep'|string                                              (default 'keep')
---@field line_space_after_function_statement          string                                                     (default 'fixed(2)')
---@field line_space_after_expression_statement        'keep'|string                                              (default 'keep')
---@field line_space_after_comment                     'keep'|string                                              (default 'keep')
---@field line_space_around_block                      string                                                     (default 'fixed(1)')
---@field break_all_list_when_line_exceed              'true'|'false'                                             (default 'false')
---@field auto_collapse_lines                          'true'|'false'                                             (default 'false')
---@field break_before_braces                          'true'|'false'                                             (default 'false')
---@field ignore_space_after_colon                     'true'|'false'                                             (default 'false')
---@field remove_call_expression_list_finish_comma     'true'|'false'                                             (default 'false')
---@field end_statement_with_semicolon                 'keep'|'always'|'same_line'|'replace_with_newline'|'never' (default 'keep')
---@type Emmy_Lua_Code_Style_Opts

---@return Emmy_Lua_Code_Style_Opts
M.get_lua_ls_options = function()
    return {
        -- indent / basic
        indent_style                                 = 'space',
        indent_size                                  = '4',
        tab_width                                    = '4',
        quote_style                                  = 'single',
        continuation_indent                          = '4',
        max_line_length                              = '152',
        end_of_line                                  = 'auto',
        detect_end_of_line                           = 'false',
        insert_final_newline                         = 'true',
        table_separator_style                        = 'none',
        trailing_table_separator                     = 'smart',
        call_arg_parentheses                         = 'keep',
        -- spacing
        space_around_table_field_list                = 'true',
        space_before_attribute                       = 'true',
        space_before_function_open_parenthesis       = 'false',
        space_before_function_call_open_parenthesis  = 'false',
        space_before_closure_open_parenthesis        = 'false',
        space_before_function_call_single_arg        = 'false',
        space_before_open_square_bracket             = 'false',
        space_inside_function_call_parentheses       = 'false',
        space_inside_function_param_list_parentheses = 'false',
        space_inside_square_brackets                 = 'false',
        space_around_table_append_operator           = 'false',
        ignore_spaces_inside_function_call           = 'false',
        space_before_inline_comment                  = '1',
        space_after_comment_dash                     = 'false',
        -- operator spacing
        space_around_math_operator                   = 'true',
        space_after_comma                            = 'true',
        space_after_comma_in_for_statement           = 'true',
        space_around_concat_operator                 = 'true',
        space_around_logical_operator                = 'true',
        space_around_assign_operator                 = 'true',
        -- alignment
        align_call_args                              = 'false',
        align_function_params                        = 'true',
        align_continuous_assign_statement            = 'true',
        align_continuous_rect_table_field            = 'true',
        align_continuous_line_space                  = '2',
        align_if_branch                              = 'false',
        align_array_table                            = 'true',
        align_continuous_similar_call_args           = 'false',
        align_continuous_inline_comment              = 'true',
        align_chain_expr                             = 'none',
        -- indent behaviour
        never_indent_before_if_condition             = 'false',
        never_indent_comment_on_if_branch            = 'false',
        keep_indents_on_empty_lines                  = 'false',
        allow_non_indented_comments                  = 'false',
        -- line spacing
        line_space_after_if_statement                = 'keep',
        line_space_after_do_statement                = 'keep',
        line_space_after_while_statement             = 'keep',
        line_space_after_repeat_statement            = 'keep',
        line_space_after_for_statement               = 'keep',
        line_space_after_local_or_assign_statement   = 'keep',
        line_space_after_function_statement          = 'fixed(2)',
        line_space_after_expression_statement        = 'keep',
        line_space_after_comment                     = 'keep',
        line_space_around_block                      = 'fixed(1)',
        -- line breaking / preferences
        break_all_list_when_line_exceed              = 'false',
        auto_collapse_lines                          = 'false',
        break_before_braces                          = 'false',
        ignore_space_after_colon                     = 'false',
        remove_call_expression_list_finish_comma     = 'false',
        end_statement_with_semicolon                 = 'keep',
    }
end

return M
