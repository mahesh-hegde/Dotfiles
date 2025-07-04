local function set_python_path(path)
  local clients = vim.lsp.get_clients {
    bufnr = vim.api.nvim_get_current_buf(),
    name = 'pyright',
  }
  for _, client in ipairs(clients) do
    if client.settings then
      client.settings.python = vim.tbl_deep_extend('force', client.settings.python, { pythonPath = path })
    else
      client.config.settings = vim.tbl_deep_extend('force', client.config.settings, { python = { pythonPath = path } })
    end
    client.notify('workspace/didChangeConfiguration', { settings = nil })
  end
end

lsp_configs = {
  clangd = {
      enabled = true,
      cmd = {'clangd', '--background-index', '--offset-encoding=utf-8', "--header-insertion=iwyu", "--completion-style=detailed", "--function-arg-placeholders"},
      root_markers = {'compile_commands.json', '.git'},
      filetypes = {'c++', 'c', 'cpp'},
      capabilities = {
          textDocument = {
              editsNearCursor = true,
              semanticTokens = {
                  multilineTokenSupport = true,
              },
          }
      },
  },
  pyright = {
      enabled = false,
      cmd = { 'pyright-langserver', '--stdio' },
      filetypes = { 'python' },
      root_markers = {
          'pyproject.toml',
          'setup.py',
          'setup.cfg',
          'requirements.txt',
          'Pipfile',
          'pyrightconfig.json',
          '.git',
      },
      settings = {
          python = {
              analysis = {
                  autoSearchPaths = true,
                  useLibraryCodeForTypes = true,
                  diagnosticMode = 'openFilesOnly',
              },
          },
      },
      on_attach = function(client, bufnr)
          vim.api.nvim_buf_create_user_command(bufnr, 'LspPyrightOrganizeImports', function ()
              client:exec_cmd({
                  command = 'pyright.organizeimports',
                  arguments = { vim.uri_from_bufnr(bufnr) },
              })
            end, {desc = 'Organize Imports'})
          
          vim.api.nvim_buf_create_user_command(bufnr, 'LspPyrightSetPythonPath', set_python_path, {
              desc = 'Reconfigure pyright with the provided python path',
              nargs = 1,
              complete = 'file',
          })

          -- setup venv if set in environment
          venv = vim.env.VIRTUAL_ENV
          if venv then
              set_python_path(venv .. '/bin/python')
          end
      end,
  },
  pyrefly = {
      enabled = true,
      cmd = { 'pyrefly', 'lsp' },
      filetypes = { 'python' },
      root_markers = {'pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', '.git'}
  },
  bash = {
	  enabled = true,
	  cmd = {'bash-language-server', 'start'},
	  filetypes = {'sh', 'bash'},
	  -- root_markers = {'.git'}
  },
  gopls =  {
	  enabled = true,
	  cmd = {'gopls', 'serve'},
	  filetypes = {'go'},
  }
  -- 'yaml-language-server' = {}
  -- 'nodejs' = {}
  -- 'ruby-language-server' = {}
  -- 'gopls' = {}
  -- 'lua-lsp' = {}
  -- 'powershell-lsp' = {}
}

-- Make it little easier to view diagnostics
vim.keymap.set('n', '<C-d>', vim.diagnostic.open_float, { noremap = true, silent = true })

-- bind tab to omnifunc
vim.api.nvim_set_keymap(
  'i',
  '<Tab>',
  [[pumvisible() ? "\<C-n>" : (col('.') > 1 && getline('.')[col('.') - 2]  !~ '\s' ? "\<C-x>\<C-o>" : "\<Tab>")]],
  { noremap = true, expr = true, silent = true }
)

-- Inline diagnostics
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = true, -- false?
})

if vim.lsp and vim.lsp.config ~= nil then
    for name, conf in pairs(lsp_configs) do
        if conf.enabled then
            vim.lsp.config[name] = conf
        end
    end
else
    -- Older versions of neovim
    for name, conf in pairs(lsp_configs) do
        if conf.enabled then
            vim.api.nvim_create_autocmd('FileType', {
                pattern = conf.filetypes,
                callback = function()
                    vim.lsp.start(lsp_configs[name])
                    vim.bo.omnifunc = 'v:lua.vim.lsp.omnifunc'
                end,
            })
        end
    end
    -- From the docs: set LSP attach hooks for completion, hover etc...
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(args)
        local bufnr = args.buf
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client.server_capabilities.completionProvider then
          vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"
        end
        if client.server_capabilities.definitionProvider then
          vim.bo[bufnr].tagfunc = "v:lua.vim.lsp.tagfunc"
        end
      end,
    })
    vim.api.nvim_create_autocmd('LspAttach', {
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client.server_capabilities.hoverProvider then
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = args.buf })
        end
      end,
    })
end
