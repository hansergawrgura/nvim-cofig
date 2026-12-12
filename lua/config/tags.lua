local M = {}
local tools = require('config.tools')

local function index_path(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  if file == '' then return end
  local root = vim.fs.root(file, '.git') or vim.fs.dirname(file)
  local directory = vim.fs.joinpath(vim.fn.stdpath('cache'), 'tags')
  return vim.fs.joinpath(directory, vim.fn.sha256(root)), root, directory
end

local function use_index(buf)
  local path = index_path(buf)
  if path then
    vim.bo[buf].tags = vim.fn.escape(path, ' ,;')
  end
end

function M.setup()
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('LocalTags', { clear = true }),
    pattern = { 'c', 'cpp' },
    callback = function(event) use_index(event.buf) end,
  })
  vim.api.nvim_create_user_command('NvimTags', function()
    local buf = vim.api.nvim_get_current_buf()
    if not vim.tbl_contains({ 'c', 'cpp' }, vim.bo[buf].filetype) then
      vim.notify('Open a C or C++ file first', vim.log.levels.WARN)
      return
    end
    local path, root, directory = index_path(buf)
    if not path then return end
    local ctags = vim.fn.exepath(tools.windows and 'ctags.exe' or 'ctags')
    local version = ctags ~= '' and vim.system({ ctags, '--version' }, { text = true }):wait()
    if not version or not (version.stdout or ''):find('Universal Ctags', 1, true) then
      vim.notify(tools.ctags_setup, vim.log.levels.WARN)
      return
    end
    vim.fn.mkdir(directory, 'p')
    local temporary = path .. '.' .. vim.uv.os_getpid() .. '.' .. vim.uv.hrtime()
    vim.system({
      ctags, '--options=NONE', '--languages=C,C++', '--tag-relative=no',
      '--exclude=.git', '--exclude=node_modules', '--exclude=.venv',
      '-R', '-f', temporary, root,
    }, { cwd = root, text = true }, vim.schedule_wrap(function(result)
      local installed, install_error
      if result.code == 0 then installed, install_error = vim.uv.fs_rename(temporary, path) end
      if not installed then
        vim.uv.fs_unlink(temporary)
        vim.notify('Ctags failed: ' .. vim.trim(install_error or result.stderr or ''), vim.log.levels.ERROR)
        return
      end
      if vim.api.nvim_buf_is_valid(buf) then use_index(buf) end
      vim.notify('Ctags index refreshed')
    end))
  end, {})
end

return M
