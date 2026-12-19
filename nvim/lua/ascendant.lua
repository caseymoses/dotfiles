local M = {}
local runs = {}

local function run(root, action)
	if action == "stop" then
		if runs[root] then
			vim.fn.jobstop(runs[root])
		end
		return
	end
	if runs[root] then
		vim.notify("Ascendant is running. Use <leader>rs to stop it first.")
		return
	end
	if vim.fn.executable("ascendant-dev") == 0 then
		vim.notify("Run ~/dotfiles/ascendant/install.sh first", vim.log.levels.ERROR)
		return
	end
	if vim.b.ascendant_terminal then
		vim.cmd.enew()
	else
		vim.cmd("botright " .. math.floor(vim.o.columns * 0.4) .. "vnew")
	end
	local job = vim.fn.jobstart({ "ascendant-dev", action }, {
		cwd = root,
		term = true,
		on_exit = function()
			runs[root] = nil
		end,
	})
	if job > 0 then
		runs[root] = job
		vim.bo.bufhidden = "wipe"
		vim.b.ascendant_terminal = true
		M.map(0, root)
	end
end

function M.map(buf, root)
	for key, action in pairs({ rp = "serve", rt = "test", rb = "build", rc = "check", rs = "stop" }) do
		vim.keymap.set("n", "<leader>" .. key, function()
			run(root, action)
		end, { buffer = buf, desc = "Ascendant " .. action })
	end
end

function M.setup()
	vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
		group = vim.api.nvim_create_augroup("ascendant-game", { clear = true }),
		pattern = "*/game/*",
		callback = function(event)
			local root = vim.fs.root(event.buf, ".git")
			if
				not root
				or not vim.uv.fs_stat(root .. "/harness/game/game_checks.py")
				or not vim.startswith(vim.api.nvim_buf_get_name(event.buf), root .. "/game/")
			then
				return
			end
			vim.b[event.buf].ascendant_game = true
			M.map(event.buf, root)
		end,
	})
end

return M
