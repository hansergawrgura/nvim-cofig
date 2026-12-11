return {
  cmd = { 'clangd' },
  filetypes = { 'c', 'cpp' },
  root_dir = function(buf, on_dir)
    local file = vim.api.nvim_buf_get_name(buf)
    if file ~= '' then
      on_dir(vim.fs.root(file, { 'compile_commands.json', 'compile_flags.txt', '.clangd', '.git' })
        or vim.fs.dirname(file))
    end
  end,
}
