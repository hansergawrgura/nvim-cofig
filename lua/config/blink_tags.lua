local source = {}

function source.new()
  return setmetatable({}, { __index = source })
end

function source:get_completions(context, callback)
  local prefix = context.line:sub(1, context.cursor[2]):match('[%w_]+$')
  local items, seen = {}, {}
  if prefix and #prefix >= 2 then
    for _, tag in ipairs(vim.fn.taglist('^' .. prefix)) do
      if not seen[tag.name] then
        seen[tag.name] = true
        items[#items + 1] = { label = tag.name, detail = vim.fs.basename(tag.filename) }
      end
      if #items >= 100 then break end
    end
  end
  callback({ items = items, is_incomplete_forward = true, is_incomplete_backward = true })
end

return source
