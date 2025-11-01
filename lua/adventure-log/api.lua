local M = {}
local state = require('adventure-log.state')
local ui = require('adventure-log.ui')

function M.add(text)
	if not text or text == "" then
		vim.notify("Please provide quest text", vim.log.levels.WARN)
		return
	end

	state.add_todo(text)

	ui.render()

	vim.notify("quest added!", vim.log.levels.INFO)
end

function M.delete(index)
	local todos = state.get_todos()

	if index < 1 or index > #todos then
		vim.notify("Invalid quest index", vim.log.levels.ERROR)
		return
	end

	state.delete_todo(index)
	ui.render()

	vim.notify("quest deleted!", vim.log.levels.INFO)
end

function M.show()
	ui.toggle()
end

return M
