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
    ts_enabled = false,
    branch_length = 2,
  }
}
```

- The `opts` listed above reflect the default settings.
- Currently, `treegen.nvim` only supports markdown files. The option exists for future compatibility.
- It is highly recommended that you use `telescope-ui-select.nvim` as it enables live previews of `treegen.nvim` output.

## Usage

`treegen.nvim` allows you to create tree structures in code blocks in markdown files. 

Use the `:Treegen` command and the plugin will search your file for code blocks. 
It will present you with the Telescope Select UI for you to select which code block you would like to generate into a tree.

## Acknowledgements

- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) for the tree branch characters

## License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.
