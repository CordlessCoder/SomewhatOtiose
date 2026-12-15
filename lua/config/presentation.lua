local M = {}
local api = vim.api
local hints = vim.lsp.inlay_hint
local saved

local options = {
	number = true,
	relativenumber = false,
	cursorline = true,
	signcolumn = "no",
	statuscolumn = "",
}

local function present(win)
	local buf = api.nvim_win_get_buf(win)
	if vim.bo[buf].buftype ~= "" or api.nvim_win_get_config(win).relative ~= "" then
		return
	end

	local wo = vim.wo[win]
	if not saved.windows[win] then
		local original = {}
		for key in pairs(options) do
			original[key] = wo[key]
		end
		saved.windows[win] = vim.deep_equal(original, options) and saved.parent or original
	end
	for key, value in pairs(options) do
		wo[key] = value
	end

	if saved.hints[buf] == nil then
		saved.hints[buf] = hints.is_enabled({ bufnr = buf })
		hints.enable(false, { bufnr = buf })
	end
end

-- Rust can attach after the presentation has started.
function M.defer_hints(buf)
	if saved then
		saved.hints[buf] = true
		return true
	end
end

local function restore(win)
	local original = saved.windows[win]
	if original and api.nvim_win_is_valid(win) then
		for key, value in pairs(original) do
			vim.wo[win][key] = value
		end
	end
	saved.windows[win] = nil
end

local function enable()
	saved = {
		windows = {},
		hints = {},
		cmp = vim.g.cmp_enabled,
		format = vim.g.autoformat,
		diagnostics = vim.diagnostic.is_enabled(),
		indent = Snacks.indent.enabled,
		guides = require("ibl.config").config.enabled,
		blame = vim.g.gitblame_enabled,
	}
	vim.g.cmp_enabled = false
	vim.g.autoformat = false
	vim.diagnostic.enable(false)
	Snacks.indent.disable()
	require("ibl").update({ enabled = false })
	if saved.blame then
		require("gitblame").disable()
	end
	for _, win in ipairs(api.nvim_list_wins()) do
		present(win)
	end
	saved.event = api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "BufLeave", "WinEnter", "WinLeave" }, {
		callback = function(event)
			local win = api.nvim_get_current_win()
			if event.event == "BufLeave" then
				saved.parent = saved.windows[win]
				restore(win)
			elseif event.event == "BufEnter" then
				for _, visible in ipairs(api.nvim_list_wins()) do
					present(visible)
				end
			elseif event.event == "WinLeave" then
				-- A split inherits its parent’s presentation options.
				saved.parent = saved.windows[win] or saved.parent
			else
				present(win)
			end
		end,
	})
end

local function disable()
	api.nvim_del_autocmd(saved.event)
	for win in pairs(saved.windows) do
		restore(win)
	end
	for buf, enabled in pairs(saved.hints) do
		if api.nvim_buf_is_loaded(buf) then
			hints.enable(enabled, { bufnr = buf })
		end
	end
	vim.g.cmp_enabled = saved.cmp
	vim.g.autoformat = saved.format
	vim.diagnostic.enable(saved.diagnostics)
	Snacks.toggle.get("indent"):set(saved.indent)
	require("ibl").update({ enabled = saved.guides })
	if saved.blame then
		require("gitblame").enable()
	end
	saved = nil
end

function M.setup()
	local toggle = Snacks.toggle.new({
		id = "presentation",
		name = "Presentation Mode",
		get = function()
			return saved ~= nil
		end,
		set = function(state)
			if state and not saved then
				enable()
			elseif not state and saved then
				disable()
			end
		end,
	})
	toggle:map("<leader>up")
	if vim.g.presentation == 1 then
		vim.schedule(function()
			toggle:set(true)
		end)
	end
end

return M
