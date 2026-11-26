local bu1 = require 'buf1_ops'
local bu2 = require 'buf2_proj'
local bu3 = require 'buf3_payload'
local bu4 = require 'buf4_interpret'

local M = {}

local slot_keys = { 'j', 'k', 'l', 'u', 'i', 'o' }

---@return string projecthash
---@return string root_dir
local function current_project()
  local bufname = vim.bo[0].buftype == '' and vim.api.nvim_buf_get_name(0) or ''
  local root = bu1.get_project_root(bufname)
  local hash = vim.fn.sha256(root):sub(1, 16)
  return hash, root
end

---@param slot integer 1..6
M.mark_file = function(slot)
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then return end

  local hash, root = current_project()
  bu2.add_project(root)
  bu3.set_payload(hash, slot, { ty = 'file', path = path })
  bu3.write_payload(hash, slot)
end

---@param slot integer 1..6
M.nav_file = function(slot)
  local hash = current_project()
  if not bu3.get_payload(hash, slot) then bu3.read_payload(hash, slot) end
  bu4.exec(hash, slot)
end

---@param slot integer 1..6
M.goto_term = function(slot)
  local term_slot = slot + 6
  local hash, root = current_project()
  if not bu3.get_payload(hash, term_slot) then
    if bu3.read_payload(hash, term_slot) ~= 0 then
      bu2.add_project(root)
      bu3.set_payload(hash, term_slot, { ty = 'cmd', cwd = root })
      bu3.write_payload(hash, term_slot)
    end
  end
  bu4.exec(hash, term_slot)
end

M.setup = function()
  local opts = { silent = true }
  for slot, key in ipairs(slot_keys) do
    vim.keymap.set('n', '<leader>' .. key, function() M.nav_file(slot) end, opts)
    vim.keymap.set('n', '<leader>m' .. key, function() M.mark_file(slot) end, opts)
    vim.keymap.set('n', '<leader>c' .. key, function() M.goto_term(slot) end, opts)
  end
end

return M
