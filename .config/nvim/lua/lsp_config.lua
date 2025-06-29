vim.lsp.config['cpp-clangd'] = {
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
}
vim.lsp.enable('cpp-clangd')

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

vim.lsp.config['pyrefly'] = {
  cmd = { 'pyrefly', 'lsp' },
  filetypes = { 'python' },
  root_markers = {
    'pyrefly.toml',
    'pyproject.toml',
    'setup.py',
    'setup.cfg',
    'requirements.txt',
    'Pipfile',
    '.git',
  },
}

vim.lsp.config['pyright'] = {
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
    vim.api.nvim_buf_create_user_command(bufnr, 'LspPyrightOrganizeImports', function()
      client:exec_cmd({
        command = 'pyright.organizeimports',
        arguments = { vim.uri_from_bufnr(bufnr) },
      })
    end, {
      desc = 'Organize Imports',
    })
    vim.api.nvim_buf_create_user_command(bufnr, 'LspPyrightSetPythonPath', set_python_path, {
      desc = 'Reconfigure pyright with the provided python path',
      nargs = 1,
      complete = 'file',
    })
    venv = vim.env.VIRTUAL_ENV
    if venv then
        set_python_path(venv .. '/bin/python')
    end
  end,
}

vim.lsp.enable('pyrefly')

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

