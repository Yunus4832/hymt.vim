" hymt.vim - translate Vim text objects with the hymt command.

if exists('g:loaded_hymt')
  finish
endif
let g:loaded_hymt = 1

if !exists('g:hymt_command')
  let g:hymt_command = 'hymt'
endif

command! -range -nargs=* Hymt call hymt#TranslateRange(<line1>, <line2>, <q-args>)
command! -nargs=* HymtLine call hymt#TranslateLine(<q-args>)
command! -nargs=* HymtWord call hymt#TranslateWord(<q-args>)
command! -nargs=* HymtVisual call hymt#TranslateVisual(<q-args>)
command! -range -nargs=* HymtPreview call hymt#PreviewRange(<line1>, <line2>, <q-args>)
command! -nargs=* HymtPreviewWord call hymt#PreviewWord(<q-args>)
command! -nargs=* HymtPreviewVisual call hymt#PreviewVisual(<q-args>)

nnoremap <silent> <Plug>(hymt-line) :<C-U>HymtLine<CR>
nnoremap <silent> <Plug>(hymt-line-to-english) :<C-U>HymtLine English<CR>
nnoremap <silent> <Plug>(hymt-line-to-chinese) :<C-U>HymtLine 中文<CR>
nnoremap <silent> <Plug>(hymt-word) :<C-U>HymtWord<CR>
nnoremap <silent> <Plug>(hymt-word-to-english) :<C-U>HymtWord English<CR>
nnoremap <silent> <Plug>(hymt-word-to-chinese) :<C-U>HymtWord 中文<CR>
nnoremap <silent> <Plug>(hymt-preview) :<C-U>HymtPreview<CR>
nnoremap <silent> <Plug>(hymt-preview-word) :<C-U>HymtPreviewWord<CR>

xnoremap <silent> <Plug>(hymt-visual) :<C-U>HymtVisual<CR>
xnoremap <silent> <Plug>(hymt-visual-to-english) :<C-U>HymtVisual English<CR>
xnoremap <silent> <Plug>(hymt-visual-to-chinese) :<C-U>HymtVisual 中文<CR>
xnoremap <silent> <Plug>(hymt-preview-visual) :<C-U>HymtPreviewVisual<CR>

nnoremap <silent> <Plug>(hymt-preview-forward) :<C-U>call hymt#TranslateMapped('line', 'popup', 0)<CR>
nnoremap <silent> <Plug>(hymt-preview-reverse) :<C-U>call hymt#TranslateMapped('line', 'popup', 1)<CR>
nnoremap <silent> <Plug>(hymt-preview-word-forward) :<C-U>call hymt#TranslateMapped('word', 'popup', 0)<CR>
nnoremap <silent> <Plug>(hymt-preview-word-reverse) :<C-U>call hymt#TranslateMapped('word', 'popup', 1)<CR>
nnoremap <silent> <Plug>(hymt-copy-forward) :<C-U>call hymt#TranslateMapped('line', 'copy', 0)<CR>
nnoremap <silent> <Plug>(hymt-copy-reverse) :<C-U>call hymt#TranslateMapped('line', 'copy', 1)<CR>
nnoremap <silent> <Plug>(hymt-replace-forward) :<C-U>call hymt#TranslateMapped('line', 'replace', 0)<CR>
nnoremap <silent> <Plug>(hymt-replace-reverse) :<C-U>call hymt#TranslateMapped('line', 'replace', 1)<CR>
xnoremap <silent> <Plug>(hymt-preview-forward) :<C-U>call hymt#TranslateMapped('visual', 'popup', 0)<CR>
xnoremap <silent> <Plug>(hymt-preview-reverse) :<C-U>call hymt#TranslateMapped('visual', 'popup', 1)<CR>
xnoremap <silent> <Plug>(hymt-copy-forward) :<C-U>call hymt#TranslateMapped('visual', 'copy', 0)<CR>
xnoremap <silent> <Plug>(hymt-copy-reverse) :<C-U>call hymt#TranslateMapped('visual', 'copy', 1)<CR>
xnoremap <silent> <Plug>(hymt-replace-forward) :<C-U>call hymt#TranslateMapped('visual', 'replace', 0)<CR>
xnoremap <silent> <Plug>(hymt-replace-reverse) :<C-U>call hymt#TranslateMapped('visual', 'replace', 1)<CR>

if !get(g:, 'hymt_no_default_mappings', 0)
  if empty(maparg('<leader>hl', 'n'))
    nmap <silent> <leader>hl <Plug>(hymt-preview-forward)
  endif
  if empty(maparg('<leader>hL', 'n'))
    nmap <silent> <leader>hL <Plug>(hymt-preview-reverse)
  endif
  if empty(maparg('<leader>hw', 'n'))
    nmap <silent> <leader>hw <Plug>(hymt-preview-word-forward)
  endif
  if empty(maparg('<leader>hW', 'n'))
    nmap <silent> <leader>hW <Plug>(hymt-preview-word-reverse)
  endif
  if empty(maparg('<leader>hy', 'n'))
    nmap <silent> <leader>hy <Plug>(hymt-copy-forward)
  endif
  if empty(maparg('<leader>hY', 'n'))
    nmap <silent> <leader>hY <Plug>(hymt-copy-reverse)
  endif
  if empty(maparg('<leader>hr', 'n'))
    nmap <silent> <leader>hr <Plug>(hymt-replace-forward)
  endif
  if empty(maparg('<leader>hR', 'n'))
    nmap <silent> <leader>hR <Plug>(hymt-replace-reverse)
  endif
  if empty(maparg('<leader>hl', 'x'))
    xmap <silent> <leader>hl <Plug>(hymt-preview-forward)
  endif
  if empty(maparg('<leader>hL', 'x'))
    xmap <silent> <leader>hL <Plug>(hymt-preview-reverse)
  endif
  if empty(maparg('<leader>hy', 'x'))
    xmap <silent> <leader>hy <Plug>(hymt-copy-forward)
  endif
  if empty(maparg('<leader>hY', 'x'))
    xmap <silent> <leader>hY <Plug>(hymt-copy-reverse)
  endif
  if empty(maparg('<leader>hr', 'x'))
    xmap <silent> <leader>hr <Plug>(hymt-replace-forward)
  endif
  if empty(maparg('<leader>hR', 'x'))
    xmap <silent> <leader>hR <Plug>(hymt-replace-reverse)
  endif
endif
