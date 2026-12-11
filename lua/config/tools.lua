local M = {}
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

function M.java_tool(name)
  local command = vim.fn.exepath(name)
  if vim.env.JAVA_HOME then
    local executable = vim.fs.joinpath(vim.env.JAVA_HOME, 'bin', name)
    return vim.fn.executable(executable) == 1 and executable or nil
  end
  return command ~= '' and command or nil
end

function M.python_root(path)
  return vim.fs.root(path, { 'pyrightconfig.json', 'pyproject.toml', '.venv', '.git' }) or vim.fs.dirname(path)
end

function M.python(path)
  local root = M.python_root(path)
  for _, env in ipairs({ vim.env.VIRTUAL_ENV or '', vim.fs.joinpath(root, '.venv') }) do
    if env ~= '' then
      local interpreter = vim.fs.joinpath(env, 'bin', 'python')
      if vim.fn.executable(interpreter) == 1 then
        return interpreter
      end
    end
  end
  local executable = vim.fn.exepath('python3')
  return executable ~= '' and executable or nil
end

local gcc
function M.gnu_compiler(filetype)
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
