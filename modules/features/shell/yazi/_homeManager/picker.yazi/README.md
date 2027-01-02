# picker.yazi

Pick something in a popup over [yazi](https://yazi-rs.github.io): type to
filter, with a preview of the selected item. Yazi draws the popup itself, so
nothing takes over the terminal and no fuzzy finder is needed.

It needs yazi 26.9.1 or later. The design follows
[snacks.picker](https://github.com/folke/snacks.nvim/blob/main/docs/picker.md).

## Setup

Load it in `~/.config/yazi/init.lua`:

```lua
require("picker")
```

Bind the sources in `~/.config/yazi/keymap.toml`:

```toml
[[mgr.prepend_keymap]]
on = "z"
run = "plugin picker files"
desc = "Find a file"
```

| Source   | Lists                               | Enter                   | Needs    |
| -------- | ----------------------------------- | ----------------------- | -------- |
| `files`  | files below the current directory   | reveals the file        | `fd`     |
| `text`   | lines that match what is typed      | opens the line (`edit`) | `rg`     |
| `zoxide` | directories, the most visited first | goes to the directory   | `zoxide` |

Previews use `bat` and `eza` if they are installed.

In the popup, the arrow keys select an item, Enter accepts it and `Ctrl+C`
closes the popup.

## Matching

Every word has to match. Best first: a name that is the word, a name that
starts with it, a name that contains it, a path that contains it, and last a
fuzzy match (`pknix` for `picker.nix`). Within one kind the finder's order is
kept. A word with a capital letter is case-sensitive.

## Options

```lua
require("picker"):setup {
  -- Share of the terminal. Below 120 columns the preview goes under the list.
  width = 0.9,
  height = 0.9,

  sources = {
    -- Change a built-in source: the other fields stay
    files = { finder = "fd -t f -H" },

    -- Add one, for `plugin picker branches`
    branches = {
      title = "Branches",
      finder = "git branch --format='%(refname:short)'",
      preview = 'git log --oneline --color=always -n 100 "$1"',
      confirm = function(item, ctx)
        Command("git"):arg({ "switch", item.text }):cwd(ctx.cwd):output()
      end,
    },
  },
}
```

A source has these fields:

| Field       | Value                                                                                                                                                      |
| ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `title`     | Shown above the input. Defaults to the name.                                                                                                               |
| `finder`    | A shell command that prints one item per line, or a function of `ctx` that returns such a string or a list of lines and items.                             |
| `transform` | How to read a line: `"file"` (a path, a directory if it ends in `/`), `"grep"` (`path:line:content`), or a function that returns an item or nil to skip it. |
| `preview`   | A shell command that gets the path (or the text) as `$1` and the line as `$2`, or a function of `item` and `ctx`. Defaults to the file or directory.        |
| `confirm`   | What Enter does: `"reveal"`, `"cd"`, `"edit"`, or a function of `item` and `ctx`.                                                                            |
| `live`      | Run the finder again on every key, with what is typed as `$1`, instead of filtering its items. What the finder colors is highlighted.                      |

An item is a table with `text`, and `file`, `line` and `dir` if it is a path.
`ctx` has `cwd` and `query`.

## Colors

They come from the theme. Override them in `theme.toml`:

```toml
[picker]
border = { fg = "blue" }
```

The names are `border`, `title`, `prompt`, `input`, `count`, `dir`, `match` and
`selected`.
