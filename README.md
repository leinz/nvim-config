# Neovim configuration

## Install

Start Neovim once. `lazy.nvim` will bootstrap itself and install plugins.
No language servers are downloaded until you ask Mason to install them.

Then install language tools inside Neovim:

```vim
:Mason
```

Install syntax parsers explicitly (requires the `tree-sitter` CLI and a C compiler on `PATH`):

```vim
:TSInstall bash go gomod gosum java json lua markdown markdown_inline python rust toml vim vimdoc yaml
```

You can also run:

```vim
:MasonToolsInstall
```

## Update plugins

Automatic update checks are disabled, so updates only happen when you run them.

Update all plugins and write the new versions to `lazy-lock.json`:

```vim
:Lazy update
```

To update a single plugin, run `:Lazy`, move the cursor to the plugin, and
press `u`. Commit `lazy-lock.json` after checking that everything works.

If an update breaks something, revert to the versions in `lazy-lock.json`:

```vim
:Lazy restore
```

Update language tools and syntax parsers separately:

```vim
:MasonToolsUpdate
:TSUpdate
```

You can also open `:Mason` and press `U` to update all installed tools.

## Useful keys

- `<leader>ff`: find files
- `<leader>fg`: search text
- `<leader>f`: format
- `<leader>mp`: present the current markdown file with vimdeck.nvim
- `gd`: go to definition
- `gr`: references
- `<leader>ca`: code action
- `<leader>rn`: rename
- `-`: file browser

## Markdown presentations

Markdown presentations use `vimdeck.nvim` and run inside Neovim.
Figlet headers are disabled by default so presentations do not need the
external `figlet` command.
Headers use underline styling, and vertical centering is disabled to avoid a
vimdeck.nvim header highlight offset issue.
Markdown tables are padded during rendering so column bars align.

Open a markdown file and run:

```vim
:Vimdeck
```

You can also use `<leader>mp` from a markdown buffer.

To present a specific markdown file:

```vim
:VimdeckFile path/to/slides.md
```

If a deck has frontmatter, keep `use_figlet: false` there too unless you have
installed `figlet` locally:

```markdown
---
use_figlet: false
header_style: underline
center_vertical: false
---
```
