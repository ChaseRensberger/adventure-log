local M = {}

M.config = {}

function M.setup(opts)
	M.config = vim.tbl_deep_extend('force', M.config, opts or {})

	vim.api.nvim_create_user_command('AdventureLog', function()
		require('adventure-log.api').show()
	end, {})

	vim.api.nvim_create_user_command('AdventureLogAdd', function(args)
		require('adventure-log.api').add(args.args)
	end, { nargs = 1 })

	vim.api.nvim_create_user_command('AdventureLogDelete', function(args)
		local index = tonumber(args.args)
		require('adventure-log.api').delete(index)
	end, { nargs = 1 })
end

return M
