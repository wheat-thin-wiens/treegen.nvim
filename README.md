# `treegen.nvim`

Generate tree-like structure diagrams in Neovim.

![Demo](assets/screens.gif)

**Disclaimer -** This plugin was written in cooperation with Gemini Neon

## Installation

```lua
return {
  "wheat-thin-wiens/treegen.nvim",
  dependencies = {
    "nvim-telescope/telescope-ui-select.nvim",
  },
  opts = {
    filetypes = { "markdown" },
    branch_length = 2,
  }
}
```

- The `opts` listed above reflect the default settings.
- Currently, `treegen.nvim` only supports markdown files. The option exists for future compatibility.
- It is highly recommended that you use `telescope-ui-select.nvim` as it enables live previews of `treegen.nvim` output.

## Usage

`treegen.nvim` allows you to create tree structures in code blocks in markdown files. 

- `:Treegen add` - Adds tree structure to code block under cursor
- `:Treegen add ui` - Presents UI for selecting which code blocks receive tree structure
- `:Treegen remove` - Removes tree structure from code block under cursor
- `:Treegen remove ui` - Presents UI for selecting which code blocks to remove tree from

## Acknowledgements

- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) for the tree branch characters

## License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.
