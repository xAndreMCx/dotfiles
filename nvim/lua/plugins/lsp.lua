-- LSP Plugins
return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = 'luvit-meta/library', words = { 'vim%.uv' } },
      },
    },
  },

  {
    'Bilal2453/luvit-meta',
    lazy = true,
  },

  {
    -- Main LSP Configuration
    -- nvim-lspconfig now only provides default server configs (lsp/*.lua); setup is done
    -- with Neovim's native vim.lsp.config / vim.lsp.enable (0.11+).
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', config = true }, -- NOTE: Must be loaded before dependants
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim', opts = {
        notification = {
          window = { winblend = 0 },
        },
      } },

      -- Provides extra completion capabilities to the language servers
      'saghen/blink.cmp',
    },
    config = function()
      --  This function gets run when an LSP attaches to a particular buffer.
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-t>.
          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

          -- Find references for the word under your cursor.
          map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')

          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')

          -- Fuzzy find all the symbols in your current workspace.
          --  Similar to document symbols, except searches over your entire project.
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

          -- Rename the variable under your cursor.
          --  Most Language Servers support renaming across files, etc.
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')

          -- Execute a code action, usually your cursor needs to be on top of an error
          -- or a suggestion from your LSP for this to activate.
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header.
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- The following two autocommands are used to highlight references of the
          -- word under your cursor when your cursor rests there for a little while.
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds({ group = 'kickstart-lsp-highlight', buffer = event2.buf })
              end,
            })
          end

          -- The following code creates a keymap to toggle inlay hints in your
          -- code, if the language server you are using supports them
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Enable the following language servers
      --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
      --
      --  Each entry is merged on top of nvim-lspconfig's defaults (see `:help lspconfig-all`).
      --  Available keys: cmd, filetypes, root_markers, capabilities, settings, on_attach, before_init, ...
      --  See `:help vim.lsp.Config`.
      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },

        tinymist = {
          cmd = { 'tinymist', 'lsp' },
          filetypes = { 'typst' },
          on_attach = function(client, bufnr)
            vim.keymap.set('n', '<leader>tt', function()
              client:exec_cmd({
                title = 'pin',
                command = 'tinymist.pinMain',
                arguments = { vim.api.nvim_buf_get_name(0) },
              }, { bufnr = bufnr })
            end, { buffer = bufnr, desc = '[T]inymist [P]in' })

            vim.keymap.set('n', '<leader>tu', function()
              client:exec_cmd({
                title = 'unpin',
                command = 'tinymist.pinMain',
                arguments = { vim.v.null },
              }, { bufnr = bufnr })
            end, { buffer = bufnr, desc = '[T]inymist [U]npin' })
          end,
        },

        -- Python: basedpyright for types/completion/hover, ruff for linting/formatting/imports
        basedpyright = {
          settings = {
            basedpyright = {
              disableOrganizeImports = true, -- ruff handles imports
              analysis = {
                typeCheckingMode = 'standard', -- the default ('recommended') is very noisy
                diagnosticMode = 'openFilesOnly',
              },
            },
          },
          -- Point basedpyright at the project's virtualenv:
          -- $VIRTUAL_ENV if one is activated, otherwise .venv/ or venv/ in the project root.
          before_init = function(_, config)
            local venv = os.getenv('VIRTUAL_ENV')
            if not venv and config.root_dir then
              for _, name in ipairs({ '.venv', 'venv' }) do
                local candidate = config.root_dir .. '/' .. name
                if vim.uv.fs_stat(candidate .. '/bin/python') then
                  venv = candidate
                  break
                end
              end
            end
            if venv then
              -- Mutate in place: the client holds a reference to this settings table
              config.settings = config.settings or {}
              config.settings.python = vim.tbl_extend('force', config.settings.python or {}, {
                pythonPath = venv .. '/bin/python',
              })
            end
          end,
        },

        ruff = {
          on_attach = function(client)
            client.server_capabilities.hoverProvider = false -- use basedpyright's hover
          end,
        },
      }

      -- Ensure the servers and tools above are installed
      --  To check the current status of installed tools and/or manually install
      --  other tools, you can run
      --    :Mason
      --
      --  You can press `g?` for help in this menu.
      require('mason').setup()

      -- You can add other tools here that you want Mason to install
      -- for you, so that they are available from within Neovim.
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua', -- Used to format Lua code
      })
      require('mason-tool-installer').setup({ ensure_installed = ensure_installed })

      -- Advertise blink.cmp's completion capabilities to every server
      vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })

      for name, cfg in pairs(servers) do
        -- Run nvim-lspconfig's default on_attach (if any) as well as ours
        local default_on_attach = vim.lsp.config[name] and vim.lsp.config[name].on_attach
        if cfg.on_attach and type(default_on_attach) == 'function' then
          local own_on_attach = cfg.on_attach
          cfg.on_attach = function(client, bufnr)
            default_on_attach(client, bufnr)
            own_on_attach(client, bufnr)
          end
        end
        vim.lsp.config(name, cfg)
      end

      -- qmlls: use the custom qml-language-server binary instead of Mason/Qt's qmlls
      vim.lsp.config('qmlls', {
        cmd = { '/home/andre/go/bin/qml-language-server' },
        filetypes = { 'qml', 'qmljs' },
        root_markers = { 'shell.qml', 'qmldir', '.git' },
      })

      -- mason-lspconfig v2 auto-enables every Mason-installed server.
      -- Exclude qmlls (configured above) and jedi (replaced by basedpyright).
      require('mason-lspconfig').setup({
        automatic_enable = {
          exclude = { 'qmlls', 'jedi_language_server' },
        },
      })

      vim.lsp.enable(vim.list_extend(vim.tbl_keys(servers), { 'qmlls' }))
    end,
  },

  { -- Autoformat
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format({ async = true, lsp_format = 'fallback' })
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        -- Disable "format_on_save lsp_fallback" for languages that don't
        -- have a well standardized coding style. You can add additional
        -- languages here or re-enable it for the disabled ones.
        local disable_filetypes = { c = true, cpp = true }
        local lsp_format_opt
        if disable_filetypes[vim.bo[bufnr].filetype] then
          lsp_format_opt = 'never'
        else
          lsp_format_opt = 'fallback'
        end
        return {
          timeout_ms = 500,
          lsp_format = lsp_format_opt,
        }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        -- Sort imports, then format (lint autofixes are available via <leader>ca)
        python = { 'ruff_organize_imports', 'ruff_format' },
        --
        -- You can use 'stop_after_first' to run the first available formatter from the list
        -- javascript = { "prettierd", "prettier", stop_after_first = true },

        qml = { 'qmlformat' },
      },
    },
  },

  { -- Autocompletion
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*', -- release tags ship a prebuilt Rust fuzzy matcher
    dependencies = {
      -- Snippet Engine
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          -- Build Step is needed for regex support in snippets.
          -- This step is not supported in many windows environments.
          -- Remove the below condition to re-enable on windows.
          if vim.fn.has('win32') == 1 or vim.fn.executable('make') == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          -- `friendly-snippets` contains a variety of premade snippets.
          --    See the README about individual language/framework/plugin snippets:
          --    https://github.com/rafamadriz/friendly-snippets
          -- {
          --   'rafamadriz/friendly-snippets',
          --   config = function()
          --     require('luasnip.loaders.from_vscode').lazy_load()
          --   end,
          -- },
        },
        opts = {},
      },
      'folke/lazydev.nvim',
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      keymap = {
        -- 'default' preset:
        --  <C-y>: accept         <C-space>: open menu / docs
        --  <C-n>/<C-p>: next/prev <C-b>/<C-f>: scroll docs
        --  <C-e>: hide            <C-k>: toggle signature help
        --  <Tab>/<S-Tab>: jump forward/back in a snippet
        -- See `:help blink-cmp-config-keymap`
        preset = 'default',

        -- Move to the right / left of each snippet expansion location
        ['<C-l>'] = { 'snippet_forward', 'fallback' },
        ['<C-h>'] = { 'snippet_backward', 'fallback' },
      },

      appearance = {
        nerd_font_variant = 'mono',
      },

      completion = {
        -- Show documentation for the selected item automatically
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
      },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev' },
        providers = {
          lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
        },
      },

      snippets = { preset = 'luasnip' },

      -- Rust fuzzy matcher, with a Lua fallback (and a warning) if the binary is unavailable
      fuzzy = { implementation = 'prefer_rust_with_warning' },

      -- Show function signature while typing arguments
      signature = { enabled = true },
    },
  },
}
