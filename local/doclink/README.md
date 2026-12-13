# doclink

Press `ge` on a documentation link in any filetype and jump to the file and
heading it points to.

```go
// See docs/powermta.md#the-import for details.
```

With the cursor on `docs/powermta.md#the-import`, `ge` opens `docs/powermta.md`
and jumps to the `## The Import` heading.

## Supported links

- `path/to/file.md#heading-anchor` anywhere in text, such as a code comment
- `[text](path/to/file.md#heading-anchor)` markdown links
- `[text](#heading-anchor)` anchors in the current file

Paths are resolved relative to the current file first, then relative to the
working directory. Anchors are matched GitHub-style: the heading is lowercased,
punctuation is dropped and spaces become `-`. Duplicate headings (`-1` suffixes)
are not handled.

If the text under the cursor isn't a readable file or a same-file anchor, `ge`
falls back to Vim's built-in `ge`. Use `` ` ` `` or `Ctrl-O` to jump back.

## Installation

Load it with pathogen from `local/`:

```vim
execute pathogen#infect('bundle/{}', 'local/{}')
```

vim-markdown maps `ge` buffer-locally, so markdown buffers need an override that
runs after its ftplugin:

```vim
augroup doclink_markdown
  autocmd!
  autocmd FileType markdown nnoremap <buffer> <silent> ge :call doclink#Follow()<CR>
augroup END
```

## Files

- `plugin/doclink.vim`: global `ge` mapping
- `autoload/doclink.vim`: link parsing, anchor slugs and `doclink#Follow()`
