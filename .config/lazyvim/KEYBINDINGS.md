# Neovim custom keybindings

Custom bindings on top of LazyVim defaults. Leader is `<Space>`; `,` is used as a prefix for the copy-path bindings.

Sources: `lua/config/keymaps.lua`, `lua/plugins/core.lua`.
Run `<leader>sk` (or `:Telescope keymaps`) to browse every binding, including LazyVim's own.

## Completion (blink.cmp) — `lua/plugins/core.lua`

| Key | Mode | Action |
| --- | --- | --- |
| `<Tab>` | insert | Open menu after a word character / select next. Otherwise jump to next snippet placeholder, otherwise insert a tab |
| `<S-Tab>` | insert | Select previous / jump to previous snippet placeholder |
| `<C-n>` | insert | Open the menu anywhere, or select next if already open |
| `<CR>` | insert | Accept the selected item |
| `<C-e>` | insert | Close the menu (blink default) |
| `<C-p>` | insert | Select previous (blink default) |
| `<C-Space>` | insert | Disabled (conflicts with macOS Spotlight) |

## Insert mode

| Key | Action |
| --- | --- |
| `jj` / `hh` | Escape |
| `^1` `^2` `^3` | Insert `()` `[]` `{}` and place cursor inside |
| `^4` | Insert `{` `}` block on separate lines, cursor on the middle line |
| `^q` `^^` `^e` | Insert `''` `""` ` `` ` and place cursor inside |
| `^t` | Insert `<>` and place cursor inside |

(`^` is the literal caret key, then the second character.)

## Visual mode

| Key | Action |
| --- | --- |
| `^1` `^2` `^3` | Wrap selection in `()` `[]` `{}` |
| `^^` `^q` `^e` | Wrap selection in `""` `''` ` `` ` |
| `<M-j>` / `<M-k>` | Move selected lines down / up |
| `aa` / `ia` | Argument text object (outer / inner) via sideways.vim |

## Normal mode

| Key | Action |
| --- | --- |
| `<CR>` | Clear search highlight |
| `n` / `N` | Next / previous match, centered on screen |
| `U` | Redo |
| `<M-Left>` / `<M-Right>` | Previous / next tab |
| `<M-j>` / `<M-k>` | Move line down / up |
| `<M-h>` / `<M-l>` | Move argument left / right (sideways.vim) |
| `dsf` | Delete surrounding function call (`ds)db`) |
| `<Left>` `<Right>` `<Up>` `<Down>` | Disabled, shows "Use h/l/k/j" |
| `<leader>r` | grug-far: search/replace current word in current file |
| `<leader>si` | grug-far: search within selected range (also visual) |
| `<leader>gr` | ReplaceWithRegister operator (e.g. `<leader>griw`) |
| `<leader>wd` | `cd` to the current file's directory |
| `<leader>m` | Set filetype to `messages` (log highlighting) |
| `aa` / `ia` | Argument text object (operator-pending) |

### Copy file path

| Key | Copies |
| --- | --- |
| `,cs` | File name only |
| `,cl` | Absolute path (`*` register) |
| `,cps` | Relative path (`+` register) |
| `,cpl` | Absolute path (`+` register) |
| `,cr` | Absolute path with `:line` |

## Command-line mode

| Key | Action |
| --- | --- |
| `<C-a>` / `<C-e>` | Start / end of line |
| `<C-b>` / `<C-h>` | Back one word |
| `<C-f>` / `<C-l>` | Forward one word |
| `<C-d>` | Delete character under cursor |
| `<C-t>` | Insert current file's directory |
| `<C-n>` | Insert current file's full path |

## macOS Option key

The `Alt`/`Option` bindings (`<M-...>`) are also bound to the characters macOS produces
(e.g. `∆` → `<M-j>`, `˚` → `<M-k>`, `˙` → `<M-h>`, `¬` → `<M-l>`), so they work in
terminals that don't send Option as Meta. Find a character with insert mode, `<C-v>`, then the key.

## Plugins with default bindings

Installed in `lua/plugins/core.lua`: vim-surround (`ys`, `cs`, `ds`), vim-abolish (`crs`, `crc`, ...),
vim-sort-motion (`gs`), vim-repeat, vim-endwise, vim-fugitive (`:Git`).

## Custom commands

`:Vimrc` `:Zshrc` `:Gitconfig` `:GeneratePassword` `:FileStats` `:Format` `:Reverse` `:JSONPretty`
`:JSONtoObject` `:Tailf` `:Code` `:HexDump` `:RHexDump`
