" Public API for hymt.vim.

function! hymt#TranslateRange(line1, line2, raw_lang) abort
  let l:text = join(getline(a:line1, a:line2), "\n")
  let l:translation = s:TranslateText(l:text, a:raw_lang)
  if l:translation is# v:null
    return
  endif
  call s:ReplaceLineRange(a:line1, a:line2, l:translation)
endfunction

function! hymt#TranslateLine(raw_lang) abort
  call hymt#TranslateRange(line('.'), line('.'), a:raw_lang)
endfunction

function! hymt#TranslateVisual(raw_lang) abort
  let l:selection = s:GetVisualSelection()
  let l:translation = s:TranslateText(l:selection.text, a:raw_lang)
  if l:translation is# v:null
    return
  endif

  if l:selection.mode ==# 'char'
    call s:ReplaceCharRange(l:selection, l:translation)
  else
    call s:ReplaceLineRange(l:selection.start_line, l:selection.end_line, l:translation)
  endif
endfunction

function! hymt#TranslateWord(raw_lang) abort
  let l:word = s:GetCurrentWord()
  if empty(l:word.text)
    call s:Warn('hymt: no word under cursor')
    return
  endif

  let l:translation = s:TranslateText(l:word.text, a:raw_lang)
  if l:translation is# v:null
    return
  endif

  let l:line = getline('.')
  let l:new_line = strpart(l:line, 0, l:word.start_col - 1)
        \ . l:translation
        \ . strpart(l:line, l:word.end_col - 1)
  call setline('.', l:new_line)
endfunction

function! s:TranslateText(text, raw_lang) abort
  if empty(trim(a:text))
    call s:Warn('hymt: no text selected')
    return v:null
  endif

  let l:to = empty(a:raw_lang) ? get(g:, 'hymt_default_to', '中文') : a:raw_lang
  let l:command = get(g:, 'hymt_command', 'hymt')
  let l:cmd = shellescape(l:command) . ' --to ' . shellescape(l:to)
  let l:output = system(l:cmd, a:text)

  if v:shell_error != 0
    echohl ErrorMsg
    echomsg 'hymt: translation failed'
    for l:line in split(l:output, "\n")
      if !empty(l:line)
        echomsg l:line
      endif
    endfor
    echohl None
    return v:null
  endif

  return substitute(l:output, '\n\%$', '', '')
endfunction

function! s:GetVisualSelection() abort
  let [l:start_line, l:start_col, l:end_line, l:end_col] = s:VisualBounds()
  let l:mode = visualmode() ==# 'v' ? 'char' : 'line'

  if l:mode !=# 'char'
    return {
          \ 'mode': 'line',
          \ 'start_line': l:start_line,
          \ 'end_line': l:end_line,
          \ 'text': join(getline(l:start_line, l:end_line), "\n"),
          \ }
  endif

  let l:start_char = s:CharIndex(l:start_line, l:start_col)
  let l:end_char = s:CharIndex(l:end_line, l:end_col)
  if l:start_line == l:end_line
    let l:text = strcharpart(getline(l:start_line), l:start_char, l:end_char - l:start_char + 1)
  else
    let l:lines = getline(l:start_line, l:end_line)
    let l:lines[0] = strcharpart(l:lines[0], l:start_char)
    let l:lines[-1] = strcharpart(l:lines[-1], 0, l:end_char + 1)
    let l:text = join(l:lines, "\n")
  endif

  return {
        \ 'mode': 'char',
        \ 'start_line': l:start_line,
        \ 'start_col': l:start_col,
        \ 'start_char': l:start_char,
        \ 'end_line': l:end_line,
        \ 'end_col': l:end_col,
        \ 'end_char': l:end_char,
        \ 'text': l:text,
        \ }
endfunction

function! s:GetCurrentWord() abort
  let l:line = getline('.')
  let l:cursor_col = col('.') - 1
  let l:start = match(strpart(l:line, 0, l:cursor_col + 1), '\k*$')
  if l:start < 0
    return {'text': ''}
  endif

  let l:end = matchend(l:line, '\k*', l:start)
  let l:text = strpart(l:line, l:start, l:end - l:start)
  return {
        \ 'text': l:text,
        \ 'start_col': l:start + 1,
        \ 'end_col': l:end + 1,
        \ }
endfunction

function! s:ReplaceLineRange(line1, line2, translation) abort
  let l:replacement = split(a:translation, "\n", 1)
  if empty(l:replacement)
    let l:replacement = ['']
  endif

  call setline(a:line1, l:replacement[0])
  if a:line2 > a:line1
    execute (a:line1 + 1) . ',' . a:line2 . 'delete _'
  endif
  if len(l:replacement) > 1
    call append(a:line1, l:replacement[1:])
  endif
endfunction

function! s:ReplaceCharRange(selection, translation) abort
  let l:replacement = split(a:translation, "\n", 1)
  if empty(l:replacement)
    let l:replacement = ['']
  endif

  let l:prefix = strcharpart(getline(a:selection.start_line), 0, a:selection.start_char)
  let l:suffix = strcharpart(getline(a:selection.end_line), a:selection.end_char + 1)

  let l:new_lines = copy(l:replacement)
  let l:new_lines[0] = l:prefix . l:new_lines[0]
  let l:new_lines[-1] = l:new_lines[-1] . l:suffix

  call setline(a:selection.start_line, l:new_lines[0])
  if a:selection.end_line > a:selection.start_line
    execute (a:selection.start_line + 1) . ',' . a:selection.end_line . 'delete _'
  endif
  if len(l:new_lines) > 1
    call append(a:selection.start_line, l:new_lines[1:])
  endif
endfunction

function! s:VisualBounds() abort
  let l:start = getpos("'<")
  let l:end = getpos("'>")
  let l:start_line = l:start[1]
  let l:start_col = l:start[2]
  let l:end_line = l:end[1]
  let l:end_col = l:end[2]

  if l:start_line > l:end_line || (l:start_line == l:end_line && l:start_col > l:end_col)
    return [l:end_line, l:end_col, l:start_line, l:start_col]
  endif
  return [l:start_line, l:start_col, l:end_line, l:end_col]
endfunction

function! s:CharIndex(line, col) abort
  return strchars(strpart(getline(a:line), 0, a:col - 1))
endfunction

function! s:Warn(message) abort
  echohl WarningMsg
  echomsg a:message
  echohl None
endfunction
