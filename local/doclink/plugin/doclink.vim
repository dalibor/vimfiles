" doclink: map `ge` to follow doc links (path/to/file.md#anchor) in any filetype.
if exists('g:loaded_doclink')
  finish
endif
let g:loaded_doclink = 1

nnoremap <silent> ge :call doclink#Follow()<CR>
