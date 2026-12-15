# SomewhatOtiose

A horrible neovim config using [lazy.nvim](https://github.com/folke/lazy.nvim)

## Presentation mode

Press `<leader>up` to toggle presentation mode. Use `<leader>ud` to reveal
diagnostics during a demo. Leaving presentation mode restores the previous
settings.

To start a presentation from a shell or a Zellij pane, run

```sh
nvim --cmd 'let g:presentation=1' file.rs
```
