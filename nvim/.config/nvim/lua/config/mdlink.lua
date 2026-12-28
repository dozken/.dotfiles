-- Follow the Markdown link on the current line, without a language server.
local M = {}

---@param line string
---@param col integer 1-based cursor column
---@return string?
local function link_at(line, col)
  local links = {} ---@type {from: integer, to: integer, target: string}[]
  local function add(pattern)
    local init = 1
    while true do
      local from, to, target = line:find(pattern, init)
      if not from then
        return
      end
      links[#links + 1] = { from = from, to = to, target = target }
      init = to + 1
    end
  end
  add("%[[^%]]*%]%(<([^>]+)>[^%)]*%)") -- [text](<path with spaces>)
  add("%[[^%]]*%]%(([^%s<>%)]+)[^%)]*%)") -- [text](path "title")
  add("<(https?://[^>]+)>")
  add("%f[%S]@([%w%._~/-]+%.%w+)") -- @docs/FILE.md, as in CLAUDE.md
  table.sort(links, function(a, b)
    return a.from < b.from
  end)
  for _, link in ipairs(links) do
    if col >= link.from and col <= link.to then
      return link.target
    end
  end
  -- not on a link: a path or URL under the cursor, then the next link on the line
  local word = vim.fn.expand("<cfile>")
  if word:find("^https?://") or (word:find("[/.]") and M.resolve(word)) then
    return word
  end
  for _, link in ipairs(links) do
    if link.from > col then
      return link.target
    end
  end
  return links[1] and links[1].target
end

-- Look next to the current file first, then from the project root.
---@param path string
---@return string?
function M.resolve(path)
  path = path:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end)
  if path:find("^~/") then
    path = vim.fs.normalize(path)
    return vim.uv.fs_stat(path) and path or nil
  end
  local tries = { vim.fs.joinpath(vim.fn.expand("%:p:h"), path) }
  local root = vim.fs.root(0, ".git")
  if root then
    tries[2] = vim.fs.joinpath(root, path)
  end
  if path:sub(1, 1) == "/" then
    tries[#tries + 1] = path
  end
  for _, try in ipairs(tries) do
    if vim.uv.fs_stat(try) then
      return vim.fs.normalize(try)
    end
  end
end

---@param anchor string
local function goto_heading(anchor)
  anchor = anchor:lower()
  for i, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local title = line:match("^#+%s+(.-)%s*$")
    if title then
      local slug = title:lower():gsub("[^%w%s_\128-\255-]", ""):gsub("%s", "-")
      if slug == anchor then
        vim.api.nvim_win_set_cursor(0, { i, 0 })
        return
      end
    end
  end
  vim.notify("Heading not found: #" .. anchor, vim.log.levels.WARN)
end

function M.follow()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local target = link_at(vim.api.nvim_get_current_line(), col)
  if not target then
    return vim.notify("No link on this line")
  end
  if target:find("^%a[%w+.-]*:") then
    return vim.ui.open(target)
  end
  local path, anchor = target:match("^([^#]*)#?(.*)$")
  if path ~= "" then
    local file = M.resolve(path)
    if not file then
      return vim.notify("File not found: " .. path, vim.log.levels.WARN)
    end
    vim.cmd("normal! m'") -- so <C-o> comes back here
    vim.cmd.edit(vim.fn.fnameescape(file))
  else
    vim.cmd("normal! m'")
  end
  if anchor ~= "" then
    goto_heading(anchor)
  end
end

return M
