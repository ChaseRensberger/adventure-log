local M = {}

M.todos = {}

function M.add_todo(text)
	table.insert(M.todos, {
		id = #M.todos + 1,
		text = text,
		created_at = os.time()
	})
end

function M.delete_todo(index)
	table.remove(M.todos, index)
end

function M.get_todos()
	return M.todos
end

return M
