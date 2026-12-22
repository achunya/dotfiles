" ~/.config/nvim/colors/crimson.vim
" Dark plum background, crimson accent, muted everything else
 
set background=dark
highlight clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'crimson'
 
" --- Palette (change colours here) ---
let s:bg      = '#171216'
let s:raised  = '#241a20'
let s:border  = '#3a2a30'
let s:dim     = '#8a777d'
let s:fg      = '#d9cdd0'
let s:bright  = '#f5ecee'
let s:accent  = '#dc143c'
let s:red     = '#e8475f'
let s:pink    = '#e8909c'
let s:select  = '#5c0a1a'
let s:amber   = '#e0a86e'
let s:error   = '#ffb000'
let s:warn    = '#d7c48a'
let s:green   = '#8fb58a'
let s:blue    = '#84a0c6'
let s:rose    = '#c98ba8'
let s:teal    = '#86b3b0'
let s:none    = 'NONE'
 
function! s:hi(group, fg, bg, ...) abort
  let l:style = a:0 ? a:1 : 'NONE'
  execute 'highlight' a:group 'guifg='.a:fg 'guibg='.a:bg 'gui='.l:style 'cterm='.l:style
endfunction
 
" --- Editor ---
call s:hi('Normal',       s:fg,     s:bg)
call s:hi('NormalFloat',  s:fg,     s:raised)
call s:hi('FloatBorder',  s:red,    s:raised)
call s:hi('FloatTitle',   s:red,    s:raised, 'bold')
call s:hi('CursorLine',   s:none,   s:raised)
call s:hi('CursorColumn', s:none,   s:raised)
call s:hi('ColorColumn',  s:none,   s:raised)
call s:hi('LineNr',       '#6e5d63', s:none)
call s:hi('CursorLineNr', s:red,    s:raised, 'bold')
call s:hi('SignColumn',   s:dim,    s:none)
call s:hi('EndOfBuffer',  s:border, s:none)
call s:hi('NonText',      s:border, s:none)
call s:hi('Whitespace',   s:border, s:none)
call s:hi('Folded',       s:dim,    s:raised)
call s:hi('FoldColumn',   s:dim,    s:none)
call s:hi('Conceal',      s:dim,    s:none)
call s:hi('WinSeparator', s:border, s:none)
call s:hi('Visual',       s:none,   s:select)
call s:hi('Search',       s:bright, s:select)
call s:hi('IncSearch',    s:bright, s:accent)
call s:hi('CurSearch',    s:bright, s:accent)
call s:hi('MatchParen',   s:bright, s:select, 'bold')
call s:hi('Directory',    s:blue,   s:none)
call s:hi('Title',        s:red,    s:none, 'bold')
call s:hi('StatusLine',   s:bright, s:border)
call s:hi('StatusLineNC', s:dim,    s:raised)
call s:hi('TabLine',      s:dim,    s:raised)
call s:hi('TabLineFill',  s:dim,    s:raised)
call s:hi('TabLineSel',   s:bright, s:accent)
call s:hi('Pmenu',        s:fg,     s:raised)
call s:hi('PmenuSel',     s:bright, s:select)
call s:hi('PmenuSbar',    s:none,   s:border)
call s:hi('PmenuThumb',   s:none,   s:red)
call s:hi('WildMenu',     s:bright, s:accent)
call s:hi('ModeMsg',      s:red,    s:none, 'bold')
call s:hi('MoreMsg',      s:green,  s:none)
call s:hi('Question',     s:green,  s:none)
call s:hi('ErrorMsg',     s:error,  s:none)
call s:hi('WarningMsg',   s:warn,   s:none)
 
" --- Code ---
call s:hi('Comment',     s:dim,    s:none, 'italic')
call s:hi('Statement',   s:red,    s:none)
call s:hi('Keyword',     s:red,    s:none)
call s:hi('Operator',    s:pink,   s:none)
call s:hi('Function',    s:pink,   s:none)
call s:hi('Identifier',  s:fg,     s:none)
call s:hi('Type',        s:blue,   s:none)
call s:hi('String',      s:green,  s:none)
call s:hi('Constant',    s:amber,  s:none)
call s:hi('Number',      s:amber,  s:none)
call s:hi('PreProc',     s:rose,   s:none)
call s:hi('Special',     s:teal,   s:none)
call s:hi('Delimiter',   s:fg,     s:none)
call s:hi('Underlined',  s:blue,   s:none, 'underline')
call s:hi('Todo',        s:bg,     s:amber, 'bold')
call s:hi('Error',       s:error,  s:none, 'underline')
 
" Tree-sitter and LSP names that need more than the defaults
highlight! link @variable           Identifier
highlight! link @variable.parameter Identifier
highlight! link @variable.member    Identifier
highlight! link @property           Identifier
highlight! link @variable.builtin   PreProc
highlight! link @type.builtin       Type
highlight! link @function.builtin   Function
highlight! link @constructor        Type
highlight! link @module             PreProc
highlight! link @punctuation        Delimiter
 
" --- Git and diffs ---
call s:hi('DiffAdd',    s:none, '#1e2a20')
call s:hi('DiffChange', s:none, '#1f2430')
call s:hi('DiffText',   s:bright, '#34435a')
call s:hi('DiffDelete', s:red,  '#2e141b')
call s:hi('Added',      s:green, s:none)
call s:hi('Changed',    s:blue,  s:none)
call s:hi('Removed',    s:red,   s:none)
highlight! link diffAdded   Added
highlight! link diffChanged Changed
highlight! link diffRemoved Removed
 
" --- Errors and warnings (amber, so they stand out from crimson) ---
call s:hi('DiagnosticError', s:error, s:none)
call s:hi('DiagnosticWarn',  s:warn,  s:none)
call s:hi('DiagnosticInfo',  s:blue,  s:none)
call s:hi('DiagnosticHint',  s:teal,  s:none)
call s:hi('DiagnosticOk',    s:green, s:none)
for [s:name, s:color] in [['Error', s:error], ['Warn', s:warn], ['Info', s:blue], ['Hint', s:teal]]
  execute 'highlight DiagnosticUnderline'.s:name 'gui=undercurl cterm=underline guisp='.s:color
endfor
for [s:name, s:color] in [['Bad', s:error], ['Cap', s:blue], ['Local', s:teal], ['Rare', s:rose]]
  execute 'highlight Spell'.s:name 'guifg=NONE guibg=NONE gui=undercurl cterm=underline guisp='.s:color
endfor
 
" --- CoC ---
highlight! link CocErrorSign        DiagnosticError
highlight! link CocWarningSign      DiagnosticWarn
highlight! link CocInfoSign         DiagnosticInfo
highlight! link CocHintSign         DiagnosticHint
highlight! link CocErrorHighlight   DiagnosticUnderlineError
highlight! link CocWarningHighlight DiagnosticUnderlineWarn
highlight! link CocInfoHighlight    DiagnosticUnderlineInfo
highlight! link CocHintHighlight    DiagnosticUnderlineHint
highlight! link CocFloating         NormalFloat
highlight! link CocMenuSel          PmenuSel
call s:hi('CocSearch',        s:red,  s:none, 'bold')
call s:hi('CocHighlightText', s:none, s:border)
call s:hi('CocInlayHint',     s:dim,  s:none)
 
" --- NERDTree ---
call s:hi('NERDTreeCWD', s:red, s:none, 'bold')
highlight! link NERDTreeDir         Directory
highlight! link NERDTreeDirSlash    Comment
highlight! link NERDTreeOpenable    Statement
highlight! link NERDTreeClosable    Statement
highlight! link NERDTreeFile        Identifier
highlight! link NERDTreeExecFile    String
highlight! link NERDTreeUp          Comment
highlight! link NERDTreeHelp        Comment
 
