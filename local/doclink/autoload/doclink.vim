" doclink: follow path/to/file.md#heading-anchor links in any filetype.

" GitHub-style heading slug: lowercase, drop punctuation, spaces to dashes.
function! s:Slug(s) abort
  let s = tolower(trim(a:s))
  let s = substitute(s, '[^[:alnum:] _-]', '', 'g')
  return substitute(s, ' ', '-', 'g')
endfunction

" Return the link target under the cursor: the (...) of a markdown link
" [text](target) if the cursor is inside one, else the bare WORD.
function! s:LinkTarget() abort
  let line = getline('.')
  let idx = col('.') - 1
  let start = 0
  while 1
    let [m, s, e] = matchstrpos(line, '\[[^\]]*\]([^)]\+)', start)
    if s < 0
      break
    endif
    if s <= idx && idx < e
      let t = matchlist(m, '](\([^)]\+\))')[1]
      let t = substitute(t, '\s.*$', '', '')          " drop "title"
      return substitute(t, '^<\|>$', '', 'g')
    endif
    let start = e
  endwhile

  let w = expand('<cWORD>')
  let w = substitute(w, '^[^[:alnum:]./~_#-]\+', '', '')
  return substitute(w, '[^[:alnum:]_/-]\+$', '', '')
endfunction

function! doclink#Follow() abort
  let target = s:LinkTarget()
  let hash = stridx(target, '#')
  let path = hash < 0 ? target : strpart(target, 0, hash)
  let anchor = hash < 0 ? '' : strpart(target, hash + 1)

  if path ==# '' && anchor !=# ''
    " Same-file anchor: (#some-heading)
    let file = expand('%:p')
  else
    " Try relative to the current file, then relative to the working directory
    let file = ''
    for base in [expand('%:p:h'), getcwd()]
      if path !=# '' && filereadable(base . '/' . path)
        let file = base . '/' . path
        break
      endif
    endfor
  endif

  if file ==# ''
    " Not a link: fall back to the built-in `ge`
    normal! ge
    return
  endif

  normal! m'
  if file !=# expand('%:p')
    execute 'edit' fnameescape(file)
  endif
  if anchor !=# ''
    for lnum in range(1, line('$'))
      let l = getline(lnum)
      if l =~# '^#\+\s' && s:Slug(substitute(l, '^#\+\s*', '', '')) ==# tolower(anchor)
        call cursor(lnum, 1)
        normal! zz
        return
      endif
    endfor
    echohl WarningMsg | echo 'Anchor not found: #' . anchor | echohl None
  endif
endfunction
