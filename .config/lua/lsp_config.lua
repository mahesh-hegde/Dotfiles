lsp_clangd = {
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

lsp_pyrefly = {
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

lsp_pyright = {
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
    vim.lsp.config['cpp-clangd'] = lsp_clangd
    vim.lsp.enable('cpp-clangd')

    vim.lsp.config['pyright'] = lsp_pyright
    -- not enabling pyright cause it requires installing nodejs package

    vim.lsp.config['pyrefly'] = lsp_pyrefly
    vim.lsp.enable('pyrefly')
else
    -- TODO: Use old neovim API (vim.lsp.start based on filetype)
    vim.api.nvim_create_autocmd('FileType', {
      pattern = { 'c', 'cpp', 'c++' },
      callback = function()
        vim.lsp.start(lsp_clangd)
        vim.bo.omnifunc = 'v:lua.vim.lsp.omnifunc'
      end,
    })

    vim.api.nvim_create_autocmd('FileType', {
      pattern = { 'python' },
      callback = function()
        vim.lsp.start(lsp_pyrefly)
        vim.bo.omnifunc = 'v:lua.vim.lsp.omnifunc'
      end,
    })

    -- End language-specific LSP configuration
    -- From the docs: set LSP attach hook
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
end
