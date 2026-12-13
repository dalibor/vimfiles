" taglink: follow flow tags t:<scope>.<file>.<function> to the code.
"
" Same convention as bin/flows: <file> lives in a directory named <scope>
" (anywhere below it), has an optional numeric prefix (01-name.go) and any
" extension. The function is a Go func or method, a closure (name :=) or a
" shell function.

function! s:Warn(msg) abort
  echohl WarningMsg | echo 'taglink: ' . a:msg | echohl None
endfunction

" Return [scope, file, function] for the tag under the cursor, or [].
function! s:TagUnderCursor() abort
  let line = getline('.')
  let idx = col('.') - 1
  let start = 0
  while 1
    let [m, s, e] = matchstrpos(line,
          \ '\<t:[A-Za-z0-9_-]\+\.[A-Za-z0-9_-]\+\.[A-Za-z0-9_]\+', start)
    if s < 0
      return []
    endif
    if s <= idx && idx < e
      return split(m[2:], '\.')
    endif
    let start = e
  endwhile
endfunction

" Root of the git repository containing the current file ('' if none).
function! s:Root() abort
  let dir = expand('%:p:h')
  if dir ==# '' || !isdirectory(dir)
    let dir = getcwd()
  endif
  let out = systemlist('git -C ' . shellescape(dir) . ' rev-parse --show-toplevel')
  return v:shell_error || empty(out) ? '' : out[0]
endfunction

function! taglink#Follow() abort
  let tag = s:TagUnderCursor()
  if empty(tag)
    " Not on a tag: behave like the built-in `gd`
    normal! gd
    return
  endif
  let [scope, file, fn] = tag

  let root = s:Root()
  if root ==# ''
    return s:Warn('not in a git repository')
  endif

  " Tracked and untracked-but-not-ignored files, like bin/flows
  let files = systemlist('git -C ' . shellescape(root) .
        \ ' ls-files --cached --others --exclude-standard')
  let pat = '\C\v(^|/)' . scope . '/(.*/)?([0-9]+-)?' . file . '\.[a-z]+$'
  let paths = []
  for f in files
    if f =~# pat && f !~# '_test\.go$'
      call add(paths, f)
    endif
  endfor
  if empty(paths)
    return s:Warn('no file ' . scope . '/' . file . ' for t:' . join(tag, '.'))
  endif

  " Several files can match (admin.go, admin.css): first one defining it wins
  let def = '\C\v(func (\(.*\) )?|^)' . fn . '\(|\s' . fn . ' :\='
  for f in paths
    let lnum = match(readfile(root . '/' . f), def) + 1
    if lnum > 0
      normal! m'
      execute 'edit' fnameescape(root . '/' . f)
      call cursor(lnum, 1)
      let col = stridx(getline('.'), fn) + 1
      call cursor(lnum, col > 0 ? col : 1)
      normal! zz
      return
    endif
  endfor
  call s:Warn('no ' . fn . ' in ' . join(paths, ', '))
endfunction
