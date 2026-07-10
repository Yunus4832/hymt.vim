" hymt.vim - translate Vim text objects with the hymt command.

if exists('g:loaded_hymt')
  finish
endif
let g:loaded_hymt = 1

if !exists('g:hymt_command')
  let g:hymt_command = 'hymt'
endif

if !exists('g:hymt_default_to')
  let g:hymt_default_to = '中文'
endif

command! -range -nargs=* Hymt call hymt#TranslateRange(<line1>, <line2>, <q-args>)
command! -nargs=* HymtLine call hymt#TranslateLine(<q-args>)
command! -nargs=* HymtWord call hymt#TranslateWord(<q-args>)
command! -nargs=* HymtVisual call hymt#TranslateVisual(<q-args>)

nnoremap <silent> <Plug>(hymt-line) :<C-U>HymtLine<CR>
nnoremap <silent> <Plug>(hymt-line-to-english) :<C-U>HymtLine English<CR>
nnoremap <silent> <Plug>(hymt-line-to-chinese) :<C-U>HymtLine 中文<CR>
nnoremap <silent> <Plug>(hymt-word) :<C-U>HymtWord<CR>
nnoremap <silent> <Plug>(hymt-word-to-english) :<C-U>HymtWord English<CR>
nnoremap <silent> <Plug>(hymt-word-to-chinese) :<C-U>HymtWord 中文<CR>

xnoremap <silent> <Plug>(hymt-visual) :<C-U>HymtVisual<CR>
xnoremap <silent> <Plug>(hymt-visual-to-english) :<C-U>HymtVisual English<CR>
xnoremap <silent> <Plug>(hymt-visual-to-chinese) :<C-U>HymtVisual 中文<CR>

if !exists('g:hymt_no_default_mappings') || !g:hymt_no_default_mappings
  if empty(maparg('<leader>ht', 'n'))
    nmap <silent> <leader>ht <Plug>(hymt-line)
  endif
  if empty(maparg('<leader>hl', 'n'))
    nmap <silent> <leader>hl <Plug>(hymt-line)
  endif
  if empty(maparg('<leader>hL', 'n'))
    nmap <silent> <leader>hL <Plug>(hymt-line-to-english)
  endif
  if empty(maparg('<leader>hw', 'n'))
    nmap <silent> <leader>hw <Plug>(hymt-word)
  endif
  if empty(maparg('<leader>hW', 'n'))
    nmap <silent> <leader>hW <Plug>(hymt-word-to-english)
  endif
  if empty(maparg('<leader>hc', 'n'))
    nmap <silent> <leader>hc <Plug>(hymt-line-to-chinese)
  endif
  if empty(maparg('<leader>he', 'n'))
    nmap <silent> <leader>he <Plug>(hymt-line-to-english)
  endif

  if empty(maparg('<leader>ht', 'x'))
    xmap <silent> <leader>ht <Plug>(hymt-visual)
  endif
  if empty(maparg('<leader>hs', 'x'))
    xmap <silent> <leader>hs <Plug>(hymt-visual)
  endif
  if empty(maparg('<leader>hc', 'x'))
    xmap <silent> <leader>hc <Plug>(hymt-visual-to-chinese)
  endif
  if empty(maparg('<leader>he', 'x'))
    xmap <silent> <leader>he <Plug>(hymt-visual-to-english)
  endif
endif
