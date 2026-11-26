local constants = require 'overseer.constants'
-- local overseer = require "overseer"

---@param task_list table
---@param task_name string
---@return integer
local find_index_task = function(task_list, task_name)
  local j = -1
  for i = 1, #task_list do
    if task_list[i].name == task_name then
      j = i
      break
    end
  end
  return j
end

return {
  desc = 'Create and execute derived task to validate result',
  params = { -- parameters passed to component
    type = 'string', -- task name as dependency
  },
  editable = false, -- editing disallowed
  serializable = true, -- serializing disabled
  constructor = function(params)
    return {
      on_init = function(self, task)
        local task_list = require('overseer').list_tasks()
        local fin_i = find_index_task(task_list, params[1])
        if fin_i == -1 then
          -- idea: add things to result of job
          task:finalize(constants.STATUS.FAILURE)
        else
          task.name = 'validate' .. task.name
          local fin_task = task_list[fin_i]
          if fin_task then
            task.cmd = fin_task.cmd
            task.cwd = fin_task.cwd
            task.env = fin_task.env
            self.expected_output = fin_task.result
            self.expected_exitcode = fin_task.exit_code
          end
        end
      end,
      ---@return nil|boolean
      on_reset = function(self, task) -- reset => task runs again
        local _ = task
        local task_list = require('overseer').list_tasks()
        local fin_i = find_index_task(task_list, params[1])
        if fin_i == -1 then
          task:finalize(constants.STATUS.FAILURE)
        else
          local fin_task = task_list[fin_i]
          assert(fin_task ~= nil)
          if self.expected_output ~= fin_task.result then
            -- idea how to provide reason for exit failure?
            task:finalize(constants.STATUS.FAILURE)
          end
          if self.expected_exitcode ~= fin_task.exit_code then task:finalize(constants.STATUS.FAILURE) end
        end
      end,
      ---@param code number The process exit code
      on_exit = function(self, task, code)
        if self.expected_exitcode == code then
          task:finalize(constants.STATUS.SUCCESS)
        else
          task:finalize(constants.STATUS.FAILURE)
        end
      end,
    }
  end,
}
