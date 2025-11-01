local M = {}
local state = require('adventure-log.state')

local buf = nil
local win = nil
local current_line = 1

function M.create_window()
	current_line = 1

	buf = vim.api.nvim_create_buf(false, true)

	local width = 80
	local height = 30
	local ui = vim.api.nvim_list_uis()[1]
	local col = (ui.width - width) / 2
	local row = (ui.height - height) / 2

	local opts = {
		relative = 'editor',
		width = width,
		height = height,
		col = col,
		row = row,
		style = 'minimal',
		border = 'rounded',
		title = ' Adventure Log ',
		title_pos = 'center',
	}

	win = vim.api.nvim_open_win(buf, true, opts)

	vim.api.nvim_buf_set_option(buf, 'modifiable', false)
	vim.api.nvim_buf_set_option(buf, 'bufhidden', 'wipe')

	local keymaps = {
		['q'] = M.close_window,
		['<Esc>'] = M.close_window,
		['j'] = M.move_down,
		['k'] = M.move_up,
		['a'] = M.prompt_add_todo,
		['d'] = M.delete_current_todo,
	}

	for key, func in pairs(keymaps) do
		vim.api.nvim_buf_set_keymap(buf, 'n', key, '', {
			nowait = true,
			noremap = true,
			silent = true,
			callback = func
		})
	end

	M.render()
end

function M.render()
	if not buf or not vim.api.nvim_buf_is_valid(buf) then
		return
	end

	local todos = state.get_todos()
	local lines = {}

	for i, todo in ipairs(todos) do
		local prefix = i == current_line and "> " or "  "
		table.insert(lines, string.format("%s%d. %s", prefix, i, todo.text))
	end

	vim.api.nvim_buf_set_option(buf, 'modifiable', true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.api.nvim_buf_set_option(buf, 'modifiable', false)

	if #todos > 0 then
		current_line = math.max(1, math.min(current_line, #todos))
	else
		current_line = 1
	end

	if win and vim.api.nvim_win_is_valid(win) and #todos > 0 then
		vim.api.nvim_win_set_cursor(win, { current_line, 0 })
	end
end

function M.move_down()
	local todos = state.get_todos()
	if #todos == 0 then
		return
	end

	if current_line < #todos then
		current_line = current_line + 1
		M.render()
	end
end

function M.move_up()
	local todos = state.get_todos()
	if #todos == 0 then
		return
	end

	if current_line > 1 then
		current_line = current_line - 1
		M.render()
	end
end

function M.prompt_add_todo()
	vim.ui.input({ prompt = 'Enter quest: ' }, function(input)
		if input and input ~= "" then
			state.add_todo(input)
			M.render()
			vim.notify("quest added!", vim.log.levels.INFO)
		end
	end)
end

function M.delete_current_todo()
	local todos = state.get_todos()
	if #todos == 0 then
		vim.notify("No quests to delete", vim.log.levels.WARN)
		return
	end

	state.delete_todo(current_line)
	M.render()
	vim.notify("quest deleted!", vim.log.levels.INFO)
end

function M.close_window()
	if win and vim.api.nvim_win_is_valid(win) then
		vim.api.nvim_win_close(win, true)
	end
	win = nil
	buf = nil
	current_line = 1
end

function M.toggle()
	if win and vim.api.nvim_win_is_valid(win) then
		M.close_window()
	else
		M.create_window()
	end
end

return M
