local config = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2))))
local templates = {
  cpp = { vim.fs.joinpath(config, 'templates', 'template.cpp') },
  py = { vim.fs.joinpath(config, 'templates', 'main.py'), 2 },
  java = { vim.fs.joinpath(config, 'templates', 'Main.java'), 3 },
}

vim.api.nvim_create_autocmd('BufNewFile', {
  group = vim.api.nvim_create_augroup('LocalTemplates', { clear = true }),
  pattern = { '*.cpp', '*.py', '*.java' },
  callback = function(event)
    local buf = event.buf
    if vim.api.nvim_buf_line_count(buf) ~= 1 or vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] ~= '' then
      return
    end
    local extension = vim.fn.fnamemodify(event.file, ':e')
    local template = templates[extension]
    local ok, lines = pcall(vim.fn.readfile, template[1])
    if not ok then
      vim.notify('Cannot read template: ' .. template[1], vim.log.levels.WARN)
      return
    end
    if extension == 'java' then
      local class = require('config.tools').java_class(event.file)
      if not class then
        vim.notify('Use a valid Java class name for this file', vim.log.levels.WARN)
        return
      end
      lines[1] = lines[1]:gsub('CLASS_NAME', class)
    end
    local entry = template[2]
    if extension == 'cpp' then
      for row, line in ipairs(lines) do
        if line:match('^int main%(') then
          entry = row + 1
          if lines[entry] == '' then
            lines[entry] = (lines[entry + 1] or ''):match('^%s*')
          end
          break
        end
      end
    end
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modified = true
    local window = vim.api.nvim_get_current_win()
    if entry and lines[entry] and vim.api.nvim_win_get_buf(window) == buf then
      local column = #(lines[entry]:match('^%s*') or '')
      vim.api.nvim_win_set_cursor(window, { entry, column })
      if extension == 'cpp' then
        vim.cmd.startinsert({ bang = true })
      end
    end
  end,
})
