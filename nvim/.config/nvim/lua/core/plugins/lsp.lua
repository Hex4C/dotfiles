return {
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    -- BUG: This is currently causing a lot of spam due to buffer being updated.
    -- Hopefully this will be fixed sooon but since I don't write much in the lua files
    -- I'll leave it as is...
    'folke/lazydev.nvim',
    lazy = true,
    event = 'BufReadPre',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        { path = 'snacks.nvim', words = { 'Snacks' } },
      },
    },
  },
  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    lazy = true,
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      -- Mason must be loaded before its dependents so we need to set it up here.
      -- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`
      { 'mason-org/mason.nvim', opts = {} },
      -- Maps LSP server names between nvim-lspconfig and Mason package names.
      { 'mason-org/mason-lspconfig.nvim' },
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      {
        'j-hui/fidget.nvim',
        opts = {
          progress = {
            display = {
              render_limit = 16,
              progress_icon = { pattern = 'dots', period = 1 },
              done_icon = '✓',
              progress_style = 'WarningMsg',
              done_style = 'Constant',
              group_style = 'Title',
              icon_style = 'Question',
            },
          },
          notification = {
            window = {
              winblend = 0,
              border = 'none',
            },
          },
        },
      },
    },
    config = function()
      -- Brief aside: **What is LSP?**
      --
      -- LSP is an initialism you've probably heard, but might not understand what it is.
      --
      -- LSP stands for Language Server Protocol. It's a protocol that helps editors
      -- and language tooling communicate in a standardized fashion.
      --
      -- In general, you have a "server" which is some tool built to understand a particular
      -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
      -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
      -- processes that communicate with some "client" - in this case, Neovim!
      --
      -- LSP provides Neovim with features like:
      --  - Go to definition
      --  - Find references
      --  - Autocompletion
      --  - Symbol Search
      --  - and more!
      --
      -- Thus, Language Servers are external tools that must be installed separately from
      -- Neovim. This is where `mason` and related plugins come into play.
      --
      -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
      -- and elegantly composed help section, `:help lsp-vs-treesitter`

      --  This function gets run when an LSP attaches to a particular buffer.
      --    That is to say, every time a new file is opened that is associated with
      --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
      --    function will be executed to configure the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- NOTE: Remember that Lua is a real programming language, and as such it is possible
          -- to define small helper and utility functions so you don't have to repeat yourself.
          --
          -- In this case, we create a function that lets us more easily define mappings specific
          -- for LSP related items. It sets the mode, buffer and description for us each time.
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          local telescope = require 'telescope.builtin'
          map('gd', telescope.lsp_definitions, '[G]oto [D]efinition')
          map('gr', telescope.lsp_references, '[G]oto [R]eferences')
          map('gI', telescope.lsp_implementations, '[G]oto [I]mplementation')
          map('<leader>D', telescope.lsp_type_definitions, 'Type [D]efinition')
          map('<leader>ds', telescope.lsp_document_symbols, '[D]ocument [S]ymbols')
          map('<leader>ws', telescope.lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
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
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Change diagnostic symbols in the sign column (gutter)
      if vim.g.have_nerd_font then
        local signs = { Error = '', Warn = '', Hint = '', Info = '' }
        for type, icon in pairs(signs) do
          local hl = 'DiagnosticSign' .. type
          vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
        end
      end

      local vue_language_server_path = vim.fn.stdpath 'data'
        .. '/mason/packages/vue-language-server/node_modules/@vue/language-server/node_modules/@vue/typescript-plugin'
      local vue_plugin = {
        name = '@vue/typescript-plugin',
        location = vue_language_server_path,
        languages = { 'vue' },
        configNamespace = 'typescript',
      }

      local servers = {
        clangd = {
          -- cmd = {
          --   'clangd',
          --   '--background-index',
          --   '--clang-tidy',
          --   '--header-insertion=iwyu',
          --   '--completion-style=detailed',
          --   '--function-arg-placeholders',
          --   '--fallback-style=llvm',
          -- },
          -- root_markers = { '.clangd', 'compile_commands.json' },
        },
        gopls = {},
        -- jdtls = {
        --   settings = {
        --     java = {
        --       format = { enabled = true },
        --       project = {
        --         sourcePaths = { 'src', 'test' },
        --         referencedLibraries = { 'lib/*.jar' },
        --       },
        --       completion = {
        --         filteredTypes = {
        --           -- jdtls defaults (setting this list replaces them, so keep them)
        --           'java.awt.*',
        --           'com.sun.*',
        --           'sun.*',
        --           'jdk.*',
        --           'org.graalvm.*',
        --           'io.micrometer.shaded.*',
        --           -- JUnit 4 types
        --           'org.junit.Test',
        --           'org.junit.Assert',
        --           'org.junit.Before',
        --           'org.junit.After',
        --           'org.junit.BeforeClass',
        --           'org.junit.AfterClass',
        --           'org.junit.Ignore',
        --         },
        --       },
        --     },
        --     redhat = { telemetry = { enabled = false } },
        --   },
        -- },
        ruff = {
          -- root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' },
          init_options = {
            settings = {
              configurationPreference = 'filesystemFirst',
              lint = {
                select = { 'E', 'F', 'B', 'UP', 'W', 'N' },
                -- Ignore unused variable (f841) basedpyright takes care of it
                ignore = { 'F841' },
              },
            },
          },
          ty = {},
          -- A more robust LSP for perhaps larger code bases?
          -- pyrefly = {},
          -- Capabilities for ruff to play nice with basedpyright, default is utf-8 for ruff
          capabilities = {
            general = {
              positionEncodings = { 'utf-16' },
            },
          },
        },
        -- basedpyright = {
        --   settings = {
        --     basedpyright = {
        --       disableOrganizeImports = true, -- Let Ruff handle import sorting
        --       analysis = {
        --         -- diagnosticMode = 'openFilesOnly',
        --         -- Severity overrides: disable everything Ruff already covers
        --         -- to avoid duplicate diagnostics
        --         autoFormatStrings = false,
        --         -- typeCheckingMode = 'basic',
        --         -- typeCheckingMode = 'recommended',
        --         diagnosticSeverityOverrides = {
        --           -- reportPrivateImportUsage = true,
        --           -- reportAny = false,
        --           -- Unused variables / imports (Ruff: F841, F401)
        --           reportUnusedVariable = 'hint',
        --           reportUnusedImport = false,
        --           -- Unused function params / self (Ruff: ARG)
        --           reportUnusedParameter = false,
        --           -- Unused classes, functions, expressions (Ruff: B018, F811)
        --           reportUnusedClass = false,
        --           reportUnusedFunction = false,
        --           reportUnusedExpression = false,
        --           reportUnusedExceptHandler = false,
        --           -- Star imports & wildcard (Ruff: F403, F405)
        --           reportWildcardImportFromLibrary = false,
        --           -- Duplicate imports (Ruff: E501, F811)
        --           reportDuplicateImport = false,
        --           -- Undefined variables / names (Ruff: F821)
        --           reportUndefinedVariable = 'error',
        --           -- Shadowing (Ruff: A001, A002, A003)
        --           reportShadowedImports = false,
        --           -- Type-ignore comments — let Ruff manage these (PGH003)
        --           enableTypeIgnoreComments = false,
        --           -- Missing return type / param type — Ruff has ANN rules
        --           reportMissingParameterType = false,
        --           reportMissingTypeArgument = false,
        --           -- Assert usage (Ruff: S101, B011)
        --           reportAssertAlwaysTrue = false,
        --           -- Deprecated usage (Ruff: UP, PYI)
        --           reportDeprecated = false,
        --         },
        --       },
        --     },
        --   },
        -- },
        lua_ls = {
          settings = {
            Lua = {
              workspace = {
                checkThirdParty = false,
              },
              completion = {
                callSnippet = 'Replace',
              },
              diagnostics = {
                disable = { 'missing-fields' },
                globals = { 'vim', 'rex' },
              },
            },
          },
        },
        -- Web development
        -- Since all of these are using default settings it's overkill to have them here
        html = {},
        tailwindcss = {},
        cssls = {},
        -- Maybe replace this typescript ls with the typescript-tools.nvim
        -- plugin if it gets slow, or if I want more tools.
        vtsls = {
          settings = {
            vtsls = {
              tsserver = {
                globalPlugins = {
                  vue_plugin,
                },
              },
            },
          },
          filetypes = { 'typescript', 'javascript', 'javascriptreact', 'typescriptreact', 'vue' },
        },
        jsonls = {},
        -- vue_ls = {},
        svelte = {},
        emmet_language_server = {},
      }

      -- Ensure the servers and tools above are installed
      --  To check the current status of installed tools and/or manually install
      --  other tools, you can run
      --    :Mason
      --
      --  You can press `g?` for help in this menu.

      -- You can add other tools here that you want Mason to install
      -- for you, so that they are available from within Neovim.
      --
      -- This row combines servers with ensure_installed
      local ensure_installed = vim.tbl_keys(servers or {})
      -- local ensure_installed = {}
      vim.list_extend(ensure_installed, {
        'stylua', -- Used to format Lua code
        'ruff', -- Used to format python code (changed from black)
        'markdownlint', -- Markdownformatter
        'prettier',
        'clang-format',
        'rust_analyzer',
      })

      -- BUG: At the moment of writing this it doesn't entirely work when being lazy loaded.
      -- Run :MasonToolsInstall instead
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- Setup mason-lspconfig with default settings and automatic installation disabled
      require('mason-lspconfig').setup {
        automatic_enable = {
          exclude = {
            'rust_analyzer',
          },
        },
        ensure_installed = {},
      }

      -- TODO: Maybe add this code along with the uncommented line in the for loop
      -- later in the future...

      -- local capabilities = vim.lsp.protocol.make_client_capabilities()
      -- capabilities.general = capabilities.general or {}
      -- capabilities.general.positionEncodings = { 'utf-8', 'utf-16' }

      -- Much better solution for enabling lsp servers
      for server_name, config in pairs(servers) do
        -- config.capabilities = vim.tbl_deep_extend('force', capabilities, config.capabilities or {})
        vim.lsp.config(server_name, config)
        vim.lsp.enable(server_name)
      end
    end,
  },
}
