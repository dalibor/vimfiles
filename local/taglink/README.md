# taglink

Press `gd` on a flow tag in a markdown file and jump to the code it names.

```markdown
2. Import it. `t:workers.pmta.importPMTA`
```

With the cursor on the tag, `gd` opens `workers/pmta/pmta.go` at
`func (p *PMTA) importPMTA(`.

## Tag format

`t:<scope>.<file>.<function>`

- `scope` is a directory name. The file may sit anywhere below a directory with
  that name.
- `file` has no extension and no numeric prefix, so `messages` matches
  `messages.go` and `01-messages.go`.
- `function` is a Go func or method, a closure (`name :=`) or a shell function.

`t:api.messages.createMessage` is `createMessage` in `web/api/messages.go`.

This is the same convention that `bin/flows` checks in the repo. The lookup uses
the same rules:

- Files come from `git ls-files --cached --others --exclude-standard`, run in
  the repository of the current file, so the working directory doesn't matter.
- `_test.go` files are ignored.
- When several files match (`admin.go`, `admin.css`), the first one that defines
  the function wins.

If the cursor isn't on a tag, `gd` runs Vim's built-in `gd`. A tag that doesn't
resolve shows a warning (`no file ...` or `no <function> in ...`) and stays
where it is. Use `` ` ` `` or `Ctrl-O` to jump back.

## Installation

Load it with pathogen from `local/`:

```vim
execute pathogen#infect('bundle/{}', 'local/{}')
```

The plugin defines no mappings. Map `gd` in the filetypes you want, such as
markdown only, because `gd` already does other work in `.go` files:

```vim
augroup taglink_markdown
  autocmd!
  autocmd FileType markdown nnoremap <buffer> <silent> gd :call taglink#Follow()<CR>
augroup END
```

## Files

- `autoload/taglink.vim`: tag parsing, file lookup and `taglink#Follow()`
