---@meta

-- Telescope plans to drop plenary dependency as only necessary type workaround
-- once https://github.com/nvim-telescope/telescope.nvim/issues/2552 is closed,
-- remove this file.

---@class Luassert
---@overload fun(v: any, message?: string): any
assert = assert
