return {
  {
    -- Detect tabstop and shiftwidth automatically
    'tpope/vim-sleuth',
    name = 'sleuth',
  },

  {
    -- Detect tabstop and shiftwidth automatically
    'tpope/vim-fugitive',
    name = 'fugitive',
  },

  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    -- blink.cmp adds `(` after accepting a function itself (completion.accept.auto_brackets)
    opts = {},
  },

  {
    -- Collection of various small independent plugins/modules
    'echasnovski/mini.nvim',
    config = function()
      -- Better Around/Inside textobjects
      --
      -- Examples:
      --  - va)  - [V]isually select [A]round [)]paren
      --  - yinq - [Y]ank [I]nside [N]ext [Q]uote
      --  - ci'  - [C]hange [I]nside [']quote
      require('mini.ai').setup({ n_lines = 500 })

      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      --
      -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
      -- - sd'   - [S]urround [D]elete [']quotes
      -- - sr)'  - [S]urround [R]eplace [)] [']
      require('mini.surround').setup()
    end,
  },
}
