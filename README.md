# just-jump.nvim

A small, multi-window jump plugin for Neovim. Type to filter visible text, press a label to jump.

Derived from [yorickpeterse/nvim-jump](https://github.com/yorickpeterse/nvim-jump). The original is single-window and ~150 LOC; this fork adds visible-text dimming and jumps across every non-floating window in the current tab.

## Requirements

- Neovim 0.11+ (uses `vim.hl.range`)

## Install

### vim.pack (built-in)

```lua
vim.pack.add({ 'https://github.com/themastersheep/just-jump.nvim' })
```

The plugin auto-registers `:JustJump` and `<Plug>(JustJumpStart)` on load — no `setup()` call required unless you want to override defaults.

## Usage

Run `:JustJump`, or map it:

```lua
vim.keymap.set({ 'n', 'x', 'o' }, '<leader>j', '<cmd>JustJump<cr>')
-- or
vim.keymap.set({ 'n', 'x', 'o' }, '<leader>j', '<Plug>(JustJumpStart)')
```

Then type one or more characters. Each match in any visible window gets a single-letter label. Press the label to jump. `<Esc>` cancels, `<BS>` deletes the last typed character.

Search is case-insensitive. Floating windows are skipped.

## Configuration

Defaults shown:

```lua
require('just-jump').setup({
  search    = 'Search',     -- highlight group for the matched text
  label     = 'IncSearch',  -- highlight group for the label letter
  dim       = true,         -- dim visible text while picking
  dim_color = '#666666',    -- foreground colour for the JustJumpDim group
})
```

## License

[Mozilla Public License 2.0](LICENSE). The MPL is file-level copyleft: modifications to MPL-covered files must remain MPL-licensed and ship with source.
