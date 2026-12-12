local M = {}
local host = vim.uv.os_uname().sysname
M.windows = host == 'Windows_NT'

local function executable(name)
  local path = vim.fn.exepath(name)
  return path ~= '' and path or nil
end

local function regular_file(path)
  local stat = vim.uv.fs_stat(path)
  return stat and stat.type == 'file'
end

M.gcc_setup = ({
  Darwin = 'Install Homebrew GCC: brew install gcc',
  Linux = 'Install GNU GCC and G++ (Ubuntu: sudo apt install build-essential)',
  Windows_NT = 'Install MSYS2 UCRT64 GCC and add its bin directory to Windows PATH',
})[host] or 'Install GNU GCC and G++'

M.ctags_setup = ({
  Darwin = 'Install Universal Ctags: brew install universal-ctags',
  Linux = 'Install Universal Ctags (Ubuntu: sudo apt install universal-ctags)',
  Windows_NT = 'Install Universal Ctags and add ctags.exe to Windows PATH',
})[host] or 'Install Universal Ctags'
local reserved = {}
for word in ([[
  abstract assert boolean break byte case catch char class const continue default do double
  else enum extends final finally float for goto if implements import instanceof int interface
  long native new package private protected public return short static strictfp super switch
  synchronized this throw throws transient try void volatile while true false null _ var yield
  record sealed permits
]]):gmatch('%S+') do
  reserved[word] = true
end

function M.java_class(path)
  local name = vim.fn.fnamemodify(path, ':t:r')
  if name:match('^[a-zA-Z_][a-zA-Z_0-9]*$') and not reserved[name] then
    return name
  end
end

function M.java_pair()
  local suffix = M.windows and '.exe' or ''
  if vim.env.JAVA_HOME and vim.env.JAVA_HOME ~= '' then
    local bin = vim.fs.joinpath(vim.env.JAVA_HOME, 'bin')
    local java = executable(vim.fs.joinpath(bin, 'java' .. suffix))
    local javac = executable(vim.fs.joinpath(bin, 'javac' .. suffix))
    if java and javac then return java, javac end
  end
  local java, javac = executable('java' .. suffix), executable('javac' .. suffix)
  if java and javac then return java, javac end
end

function M.python_root(path)
  return vim.fs.root(path, { 'pyrightconfig.json', 'pyproject.toml', '.venv', '.git' }) or vim.fs.dirname(path)
end

local function windows_python()
  for _, argv in ipairs({ { 'python.exe' }, { 'python3.exe' }, { 'py.exe', '-3' } }) do
    local command = executable(argv[1])
    if command then
      argv[1] = command
      vim.list_extend(argv, { '-c', 'import sys; print(sys.executable)' })
      local ok, result = pcall(function()
        return vim.system(argv, { text = true, env = { PYTHONIOENCODING = 'utf-8' } }):wait(3000)
      end)
      if ok and result.code == 0 then
        local path = executable(vim.trim(result.stdout or ''))
        if path then return path end
      end
    end
  end
end

function M.python(path)
  local root = M.python_root(path)
  local venv_bin = M.windows and 'Scripts/python.exe' or 'bin/python'
  for _, env in ipairs({ vim.env.VIRTUAL_ENV or '', vim.fs.joinpath(root, '.venv') }) do
    if env ~= '' then
      local interpreter = executable(vim.fs.joinpath(env, venv_bin))
      if interpreter then return interpreter end
    end
  end
  if M.windows then return windows_python() end
  return executable('python3')
end

function M.pyright_command()
  if M.windows then
    local node = executable('node.exe')
    local shim = executable('pyright-langserver.cmd')
    if node and shim then
      local entry = vim.fs.joinpath(vim.fs.dirname(shim), 'node_modules', 'pyright', 'langserver.index.js')
      if regular_file(entry) then return { node, entry, '--stdio' } end
    end
    local native = executable('pyright-langserver.exe')
    if native then return { native, '--stdio' } end
    return
  end
  local command = executable('pyright-langserver')
  if command then return { command, '--stdio' } end
end

function M.jdtls_command()
  local java = M.java_pair()
  if vim.env.JDTLS_HOME and vim.env.JDTLS_HOME ~= '' then
    local bin = vim.fs.joinpath(vim.env.JDTLS_HOME, 'bin')
    local python = M.windows and windows_python() or executable('python3')
    local script = vim.fs.joinpath(bin, 'jdtls')
    if java and python and regular_file(script) then return { python, script, '--java-executable', java } end
  end
  local command = executable(M.windows and 'jdtls.exe' or 'jdtls')
  if command then return { command } end
end

local gcc
function M.gnu_compiler(filetype)
  if not gcc and host ~= 'Darwin' then
    local suffix = M.windows and '.exe' or ''
    local c, cpp = executable('gcc' .. suffix), executable('g++' .. suffix)
    if not c or not cpp then return end
    for _, compiler in ipairs({ c, cpp }) do
      local ok, result = pcall(function()
        return vim.system({ compiler, '--version' }, { text = true, env = { LC_ALL = 'C' } }):wait(3000)
      end)
      if not ok or result.code ~= 0 or not (result.stdout or ''):find('Free Software Foundation', 1, true) then
        return
      end
    end
    gcc = { c = c, cpp = cpp }
  end
  if not gcc then
    local brew = vim.fn.exepath('brew')
    if brew == '' then return end
    local result = vim.system({ brew, '--prefix', 'gcc' }, { text = true }):wait()
    if result.code ~= 0 then return end
    local bin = vim.fs.joinpath(vim.trim(result.stdout), 'bin')
    if not vim.uv.fs_stat(bin) then return end
    local best = 0
    for name in vim.fs.dir(bin) do
      local version = tonumber(name:match('^gcc%-(%d+)$'))
      if version and version > best then
        local c = vim.fs.joinpath(bin, name)
        local cpp = vim.fs.joinpath(bin, 'g++-' .. version)
        if vim.fn.executable(c) == 1 and vim.fn.executable(cpp) == 1 then
          best, gcc = version, { c = c, cpp = cpp }
        end
      end
    end
  end
  return gcc and gcc[filetype]
end

return M
