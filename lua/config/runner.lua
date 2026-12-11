local tools = require('config.tools')
local active = {}
local cache_dirs = {}

local function report(message)
  vim.notify(message, vim.log.levels.ERROR, { title = 'Build / Run' })
end

local function plan(filetype, file, output, run)
  if filetype == 'c' or filetype == 'cpp' then
    local compiler = tools.gnu_compiler(filetype)
    if not compiler then return nil, nil, 'Install Homebrew GCC: brew install gcc' end
    local binary = vim.fs.joinpath(output, 'program')
    local standard = filetype == 'c' and '-std=c17' or '-std=c++17'
    return { compiler, standard, '-Wall', '-Wextra', file, '-o', binary }, { binary }
  end
  if filetype == 'java' then
    local class = tools.java_class(file)
    if not class then return nil, nil, 'Use a valid Java class name as the filename' end
    local javac, java = tools.java_tool('javac'), tools.java_tool('java')
    if not javac or (run and not java) then return nil, nil, 'Set JAVA_HOME to a JDK' end
    return { javac, '-d', output, file }, { java, '-cp', output, class },
      nil, vim.fs.joinpath(output, class .. '.class')
  end
  local python = tools.python(file)
  if not python then return nil, nil, 'Install Python 3 or activate a virtual environment' end
  if run then return nil, { python, file } end
  return {
    python, '-c', 'import py_compile, sys; py_compile.compile(sys.argv[1], cfile=sys.argv[2], doraise=True)',
    file, vim.fs.joinpath(output, 'checked.pyc'),
  }
end

local function run_terminal(buf, argv, cwd)
  local opened, err = pcall(function()
    vim.cmd('botright new')
    local terminal = vim.api.nvim_get_current_buf()
    vim.bo[terminal].bufhidden = 'hide'
    local job = vim.fn.jobstart(argv, {
      cwd = cwd,
      term = true,
      on_exit = function(_, code)
        active[buf] = nil
        if code ~= 0 then vim.schedule(function() report('Process exited with status ' .. code) end) end
      end,
    })
    if job <= 0 then error('Failed to start ' .. argv[1]) end
    vim.cmd.startinsert()
  end)
  if not opened then
    active[buf] = nil
    report(tostring(err))
  end
end

local function start(run)
  local buf = vim.api.nvim_get_current_buf()
  local filetype = vim.bo[buf].filetype
  local file = vim.api.nvim_buf_get_name(buf)
  if file == '' or vim.bo[buf].buftype ~= '' or not vim.tbl_contains({ 'c', 'cpp', 'java', 'python' }, filetype) then
    report('Open a named C, C++, Java or Python source file')
    return
  end
  if active[buf] then
    report('A task is already running for this buffer')
    return
  end
  local ok, err = pcall(vim.cmd.update)
  if not ok or not vim.uv.fs_stat(file) then
    report(ok and 'Save the source file first' or tostring(err))
    return
  end

  local cwd = vim.fs.dirname(file)
  local build_dir = vim.fs.joinpath(vim.fn.stdpath('cache'), 'build')
  vim.fn.mkdir(build_dir, 'p')
  local output = vim.uv.fs_mkdtemp(vim.fs.joinpath(build_dir, 'task-XXXXXX'))
  if not output then report('Cannot create the build directory'); return end
  cache_dirs[#cache_dirs + 1] = output
  local build, argv, problem, java_class = plan(filetype, file, output, run)
  if problem then report(problem); return end

  active[buf] = true
  if not build then
    run_terminal(buf, argv, cwd)
    return
  end
  local launched, failure = pcall(vim.system, build, { cwd = cwd, text = true }, vim.schedule_wrap(function(result)
    local messages = vim.trim((result.stdout or '') .. '\n' .. (result.stderr or ''))
    if result.code ~= 0 then
      active[buf] = nil
      report(messages ~= '' and messages or ('Build exited with status ' .. result.code))
    elseif java_class and not vim.uv.fs_stat(java_class) then
      active[buf] = nil
      report('Expected a top-level class matching the filename, without a package declaration')
    elseif run then
      if messages ~= '' then vim.notify(messages, vim.log.levels.WARN) end
      run_terminal(buf, argv, cwd)
    else
      active[buf] = nil
      vim.notify(messages ~= '' and messages .. '\nBuild succeeded' or 'Build succeeded')
    end
  end))
  if not launched then
    active[buf] = nil
    report(tostring(failure))
  end
end

vim.api.nvim_create_user_command('LocalBuild', function() start(false) end, {})
vim.api.nvim_create_user_command('LocalRun', function() start(true) end, {})
vim.keymap.set('n', '<leader>b', '<cmd>LocalBuild<cr>', { desc = 'Build current file' })
vim.keymap.set('n', '<leader>r', '<cmd>LocalRun<cr>', { desc = 'Run current file' })
vim.api.nvim_create_autocmd('VimLeavePre', {
  group = vim.api.nvim_create_augroup('LocalBuildCleanup', { clear = true }),
  callback = function()
    if next(active) then return end
    for _, directory in ipairs(cache_dirs) do vim.fn.delete(directory, 'rf') end
  end,
})
