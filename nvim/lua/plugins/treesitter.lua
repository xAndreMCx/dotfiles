-- nvim-treesitter `main` branch: the plugin only installs parsers/queries.
-- Highlighting and indentation are enabled per buffer by the FileType autocmd below.
-- Requires the `tree-sitter` CLI (pacman: tree-sitter-cli).
return {
  'nvim-treesitter/nvim-treesitter',
  name = 'treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    -- No-op for parsers that are already installed
    require('nvim-treesitter').install({
      'asm',
      'bash',
      'c',
      'cpp',
      'css',
      'csv',
      'diff',
      'doxygen',
      'fish',
      'html',
      'hyprlang',
      'lua',
      'luadoc',
      'make',
      'markdown',
      'markdown_inline',
      'python',
      'qmljs',
      'scss',
      'toml',
      'typst',
      'vim',
      'vimdoc',
    })

    local no_indent = { ruby = true }

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      desc = 'Enable treesitter highlighting and indentation',
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if not lang or not pcall(vim.treesitter.start, event.buf, lang) then
          return -- no parser installed for this filetype
        end
        if not no_indent[lang] and vim.treesitter.query.get(lang, 'indents') then
          vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
  -- There are additional nvim-treesitter modules that you can use to interact
  -- with nvim-treesitter. You should go explore a few and see what interests you:
  --
  --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
  --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
}
