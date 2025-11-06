local M = {}
local state = require('adventure-log.state')
local Popup = require('nui.popup')
local Input = require('nui.input')
local event = require('nui.utils.autocmd').event

local popup = nil
local current_line = 1

function M.create_window()
	current_line = 1

	popup = Popup({
		enter = true,
		focusable = true,
		border = {
			style = 'rounded',
			text = {
				top = ' Adventure Log ',
				top_align = 'center',
			},
		},
		position = '50%',
		size = {
			width = 80,
			height = 30,
		},
		buf_options = {
			modifiable = false,
			readonly = true,
		},
	})

	popup:mount()

	popup:on(event.BufLeave, function()
		M.close_window()
	end)

	local keymaps = {
		['q'] = M.close_window,
		['<Esc>'] = M.close_window,
		['j'] = M.move_down,
		['k'] = M.move_up,
		['a'] = M.prompt_add_todo,
		['d'] = M.delete_current_todo,
	}

	for key, func in pairs(keymaps) do
		popup:map('n', key, function()
			func()
		end, { noremap = true, nowait = true })
	end

	M.render()
end

function M.render()
	if not popup or not popup.bufnr or not vim.api.nvim_buf_is_valid(popup.bufnr) then
		return
	end

	local todos = state.get_todos()
	local lines = {}

	for i, todo in ipairs(todos) do
		local prefix = i == current_line and "> " or "  "
		table.insert(lines, string.format("%s%d. %s", prefix, i, todo.text))
	end

	vim.bo[popup.bufnr].modifiable = true
	vim.api.nvim_buf_set_lines(popup.bufnr, 0, -1, false, lines)
	vim.bo[popup.bufnr].modifiable = false

	if #todos > 0 then
		current_line = math.max(1, math.min(current_line, #todos))
	else
		current_line = 1
	end

	if popup.winid and vim.api.nvim_win_is_valid(popup.winid) and #todos > 0 then
		vim.api.nvim_win_set_cursor(popup.winid, { current_line, 0 })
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
	local input = Input({
		position = '50%',
		size = {
			width = 60,
		},
		border = {
			style = 'rounded',
			text = {
				top = ' Enter quest: ',
				top_align = 'center',
			},
		},
		win_options = {
			winhighlight = 'Normal:Normal,FloatBorder:FloatBorder',
		},
	}, {
		prompt = '> ',
		on_submit = function(value)
			if value and value ~= "" then
				state.add_todo(value)
				M.render()
				vim.notify("quest added!", vim.log.levels.INFO)
			end
		end,
	})

	input:mount()

	input:map('n', '<Esc>', function()
		input:unmount()
	end, { noremap = true })

	input:on(event.BufLeave, function()
		input:unmount()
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
	if popup then
		popup:unmount()
		popup = nil
	end
	current_line = 1
end

function M.toggle()
	if popup and popup.winid and vim.api.nvim_win_is_valid(popup.winid) then
		M.close_window()
	else
		M.create_window()
	end
end

return M
