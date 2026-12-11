" Public API for hymt.vim.

let s:default_system_prompt = 'Translate faithfully and naturally. Preserve formatting. Preserve every documentation comment delimiter and XML tag exactly, including the opening and closing lines. Keep XML attributes and code identifiers unchanged. Output only the translation.'

function! hymt#TranslateRange(line1, line2, raw_lang) abort
  let l:text = join(getline(a:line1, a:line2), "\n")
  let l:translation = s:TranslateReplacement(l:text, a:raw_lang, '')
  if l:translation is# v:null
    return
  endif
  call s:ReplaceLines(a:line1, a:line2, split(l:translation, "\n", 1))
endfunction

function! hymt#TranslateLine(raw_lang) abort
  call hymt#TranslateRange(line('.'), line('.'), a:raw_lang)
endfunction

function! hymt#TranslateVisual(raw_lang) abort
  let l:selection = s:GetVisualSelection()
  let l:translation = s:TranslateReplacement(l:selection.text, a:raw_lang, '')
  if l:translation is# v:null
    return
  endif
  call s:ReplaceSelection(l:selection, l:translation)
endfunction

function! hymt#TranslateWord(raw_lang) abort
  let l:word = s:GetCurrentWord()
  if empty(l:word.text)
    call s:Warn('hymt: no word under cursor')
    return
  endif

  let l:translation = s:TranslateReplacement(l:word.text, a:raw_lang, '')
  if l:translation is# v:null
    return
  endif

  let l:line = getline('.')
  let l:new_line = strpart(l:line, 0, l:word.start_col - 1)
        \ . l:translation
        \ . strpart(l:line, l:word.end_col - 1)
  call s:ReplaceLines(line('.'), line('.'), split(l:new_line, "\n", 1))
endfunction

function! hymt#PreviewRange(line1, line2, raw_lang) abort
  call s:PreviewText(join(getline(a:line1, a:line2), "\n"), a:raw_lang)
endfunction

function! hymt#PreviewWord(raw_lang) abort
  call s:PreviewText(s:GetCurrentWord().text, a:raw_lang)
endfunction

function! hymt#PreviewVisual(raw_lang) abort
  call s:PreviewText(s:GetVisualText(), a:raw_lang)
endfunction

function! hymt#TranslateMapped(scope, action, reverse) abort
  let [l:from, l:to] = s:LanguagePair()
  if a:reverse
    let [l:from, l:to] = [l:to, l:from]
  endif
  if empty(l:from) || empty(l:to) || l:to ==? 'auto'
    call s:Warn('hymt: configure a source and target language for this direction')
    return
  endif

  if a:action ==# 'replace'
    if a:scope ==# 'visual'
      let l:selection = s:GetVisualSelection()
      let l:translation = s:TranslateReplacement(l:selection.text, l:to, l:from)
      if l:translation isnot# v:null
        call s:ReplaceSelection(l:selection, l:translation)
      endif
    else
      let l:translation = s:TranslateReplacement(getline('.'), l:to, l:from)
      if l:translation isnot# v:null
        call s:ReplaceLines(line('.'), line('.'), split(l:translation, "\n", 1))
      endif
    endif
    return
  endif

  if a:scope ==# 'visual'
    let l:text = s:GetVisualText()
  elseif a:scope ==# 'word'
    let l:text = s:GetCurrentWord().text
  else
    let l:text = getline('.')
  endif

  if a:action ==# 'popup'
    call s:PreviewText(l:text, l:to, l:from)
  else
    call s:EchoTranslation(l:text, l:to, l:from)
  endif
endfunction

function! s:GetVisualText() abort
  if empty(visualmode()) || line("'<") == 0 || line("'>") == 0
    return ''
  endif
  if exists('*getregion')
    let l:lines = getregion(getpos("'<"), getpos("'>"), {'type': visualmode()})
    return join(l:lines, "\n")
  endif
  return s:GetVisualSelection().text
endfunction

let s:preview_popup = 0

function! s:PreviewText(text, raw_lang, ...) abort
  if !has('popupwin')
    call s:Warn('hymt: translation preview requires Vim with +popupwin')
    return
  endif

  if s:preview_popup
    call popup_close(s:preview_popup)
    let s:preview_popup = 0
  endif

  let l:translation = s:TranslateNonempty(a:text, a:raw_lang, get(a:000, 0, ''))
  if l:translation is# v:null
    return
  endif

  let l:width = min([72, max([2, &columns - 5])])
  let s:preview_popup = popup_atcursor(s:PreviewLines(l:translation, l:width), {
        \ 'border': [],
        \ 'padding': [0, 1, 0, 1],
        \ 'maxwidth': l:width,
        \ 'maxheight': min([12, max([1, (&lines - 4) / 2])]),
        \ 'moved': 'any',
        \ 'wrap': 0,
        \ 'filter': function('s:PreviewFilter'),
        \ })
endfunction

function! s:EchoTranslation(text, to, from) abort
  let l:translation = s:TranslateNonempty(a:text, a:to, a:from)
  if l:translation is# v:null
    return
  endif
  let l:copied = s:CopyToClipboard(l:translation)
  for l:line in split(l:translation, "\n", 1)
    echomsg l:line
  endfor
  if !l:copied
    call s:Warn('hymt: could not copy to the system clipboard')
  endif
endfunction

function! s:CopyToClipboard(text) abort
  if has('clipboard_working') || (exists('v:clipmethod') && v:clipmethod !=# 'none')
    let l:register = has('unnamedplus') ? '+' : '*'
    if setreg(l:register, a:text, 'v') == 0
      return 1
    endif
  endif

  if !empty($WAYLAND_DISPLAY) && executable('wl-copy')
    call system('wl-copy > /dev/null 2>&1', a:text)
    if v:shell_error == 0
      return 1
    endif
  endif
  if !empty($DISPLAY)
    for l:command in ['xclip -selection clipboard -in', 'xsel --clipboard --input']
      if executable(split(l:command)[0])
        call system(l:command . ' > /dev/null 2>&1', a:text)
        if v:shell_error == 0
          return 1
        endif
      endif
    endfor
  endif
  if has('mac') && executable('pbcopy')
    call system('pbcopy', a:text)
    return v:shell_error == 0
  endif
  return 0
endfunction

function! s:LanguagePair() abort
  let l:languages = {'from': 'English', 'to': '中文'}
  let l:config_home = exists('$XDG_CONFIG_HOME') ? $XDG_CONFIG_HOME : expand('~/.config')
  let l:config = empty(l:config_home) ? 'hymt/config.toml' : l:config_home . '/hymt/config.toml'
  let l:escapes = {'n': "\n", 'r': "\r", 't': "\t", '"': '"', '\': '\'}
  if filereadable(l:config)
    for l:line in readfile(l:config)
      " Read the language settings using the same quoted strings as the CLI.
      let l:entry = matchlist(l:line, '^\s*\(from\|to\)\s*=\s*\(.*\)$')
      if empty(l:entry)
        continue
      endif
      let l:quoted = matchlist(l:entry[2], '^"\(\%([^"\\]\|\\.\)*\)"')
      let l:languages[l:entry[1]] = empty(l:quoted)
            \ ? trim(matchstr(l:entry[2], '^[^#]*'))
            \ : substitute(l:quoted[1], '\\\(.\)', '\=get(l:escapes, submatch(1), submatch(0))', 'g')
    endfor
  endif
  return [get(g:, 'hymt_default_from', exists('$HYMT_FROM') ? $HYMT_FROM : l:languages.from),
        \ get(g:, 'hymt_default_to', exists('$HYMT_TO') ? $HYMT_TO : l:languages.to)]
endfunction

function! s:TranslateNonempty(text, to, from) abort
  let l:translation = s:TranslateText(a:text, a:to, a:from)
  if l:translation isnot# v:null && empty(trim(l:translation))
    call s:Warn('hymt: no translation returned')
    return v:null
  endif
  return l:translation
endfunction

function! s:PreviewLines(translation, width) abort
  let l:lines = []
  for l:line in split(a:translation, "\n", 1)
    " Give long paragraphs separate buffer lines for Vim's popup scrollbar.
    let l:row = ''
    for l:char in split(l:line, '\zs')
      if !empty(l:row) && strdisplaywidth(l:row . l:char) > a:width
        let l:break = match(l:row, '\s\+\S*$')
        if l:break > 0
          call add(l:lines, strpart(l:row, 0, l:break))
          let l:row = substitute(strpart(l:row, l:break), '^\s\+', '', '')
        else
          call add(l:lines, l:row)
          let l:row = ''
        endif
      endif
      let l:row .= l:char
    endfor
    call add(l:lines, l:row)
  endfor
  return l:lines
endfunction

function! s:PreviewFilter(id, key) abort
  if a:key ==# "\<Esc>"
    call popup_close(a:id)
    return 1
  endif
  if a:key ==# "\<PageDown>" || a:key ==# "\<PageUp>"
    let l:view = popup_getpos(a:id)
    let l:last = len(getbufline(winbufnr(a:id), 1, '$')) - l:view.core_height + 1
    if l:last > 1
      let l:step = a:key ==# "\<PageDown>" ? l:view.core_height : -l:view.core_height
      let l:first = min([l:last, max([1, l:view.firstline + l:step])])
      call popup_setoptions(a:id, {'firstline': l:first})
      return 1
    endif
  endif
  return 0
endfunction

function! s:TranslateText(text, raw_lang, ...) abort
  if empty(trim(a:text))
    call s:Warn('hymt: no text selected')
    return v:null
  endif

  let l:to = empty(a:raw_lang) ? get(g:, 'hymt_default_to', '中文') : a:raw_lang
  let l:command = get(g:, 'hymt_command', 'hymt')
  let l:prompt = get(g:, 'hymt_system_prompt', s:default_system_prompt)
  let l:cmd = shellescape(l:command) . ' --to ' . shellescape(l:to)
        \ . ' --system-prompt ' . shellescape(l:prompt)
  let l:from = get(a:000, 0, '')
  if !empty(l:from)
    let l:cmd .= ' --from ' . shellescape(l:from)
  endif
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

function! s:TranslateReplacement(text, to, from) abort
  let l:source = split(a:text, "\n", 1)
  let l:input = join(map(copy(l:source), {_, line -> trim(line, " \t")}), "\n")
  let l:translation = s:TranslateNonempty(l:input, a:to, a:from)
  if l:translation is# v:null
    return v:null
  endif
  let l:lines = map(split(l:translation, "\n", 1), {_, line -> trim(line, " \t\r")})
  let l:result = filter(copy(l:lines), {_, line -> !empty(line)})
  let l:slots = filter(range(len(l:source)), {_, i -> !empty(trim(l:source[i], " \t"))})
  if len(l:slots) != len(l:result)
    let l:indent = matchstr(l:source[0], '^[ \t]*')
    let l:lines = map(l:lines, {_, line -> empty(line) ? '' : l:indent . line})
    let l:lines[-1] .= matchstr(l:source[-1], '[ \t]*$')
    return join(l:lines, "\n")
  endif
  for l:i in range(len(l:slots))
    let l:index = l:slots[l:i]
    let l:line = l:source[l:index]
    let l:source[l:index] = matchstr(l:line, '^[ \t]*') . l:result[l:i]
          \ . matchstr(l:line, '[ \t]*$')
  endfor
  return join(l:source, "\n")
endfunction

function! s:ReplaceLines(line1, line2, replacement) abort
  let l:overlap = min([a:line2 - a:line1 + 1, len(a:replacement)])
  let l:head = a:replacement[: l:overlap - 1]
  let l:changed = getline(a:line1, a:line1 + l:overlap - 1) !=# l:head
  if l:changed
    call setline(a:line1, l:head)
  endif
  if l:changed && (len(a:replacement) > l:overlap || a:line1 + l:overlap <= a:line2)
    undojoin
  endif
  if len(a:replacement) > l:overlap
    call append(a:line2, a:replacement[l:overlap :])
  elseif a:line1 + l:overlap <= a:line2
    execute (a:line1 + l:overlap) . ',' . a:line2 . 'delete _'
  endif
endfunction

function! s:ReplaceSelection(selection, translation) abort
  if a:selection.mode ==# 'char'
    call s:ReplaceCharRange(a:selection, a:translation)
  else
    call s:ReplaceLines(a:selection.start_line, a:selection.end_line, split(a:translation, "\n", 1))
  endif
endfunction

function! s:ReplaceCharRange(selection, translation) abort
  let l:prefix = strcharpart(getline(a:selection.start_line), 0, a:selection.start_char)
  let l:suffix = strcharpart(getline(a:selection.end_line), a:selection.end_char + 1)
  let l:new_lines = split(a:translation, "\n", 1)
  let l:new_lines[0] = l:prefix . l:new_lines[0]
  let l:new_lines[-1] .= l:suffix
  call s:ReplaceLines(a:selection.start_line, a:selection.end_line, l:new_lines)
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
