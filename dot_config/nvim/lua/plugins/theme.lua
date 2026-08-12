-- Reads the current Omarchy theme's Neovim colorscheme choice and applies it
-- directly, without pulling in "LazyVim/LazyVim" as a real plugin (that spec
-- shape comes from omarchy-nvim, which is a full LazyVim config; declaring it
-- here would auto-run `require("lazyvim").setup(opts)` via lazy.nvim's
-- opts-implies-config behavior and boot the entire LazyVim framework
-- alongside NvChad).

local omarchy_theme_file = vim.fn.expand("~/.config/omarchy/current/theme/neovim.lua")

local function read_omarchy_theme()
	if vim.fn.filereadable(omarchy_theme_file) == 0 then
		return nil
	end

	local chunk = loadfile(omarchy_theme_file)
	if not chunk then
		return nil
	end

	local ok, spec = pcall(chunk)
	if not ok or type(spec) ~= "table" then
		return nil
	end

	local plugin, colorscheme
	for _, entry in ipairs(spec) do
		if entry[1] == "LazyVim/LazyVim" then
			colorscheme = entry.opts and entry.opts.colorscheme
		elseif entry[1] then
			plugin = entry
		end
	end

	if not plugin or not colorscheme then
		return nil
	end

	return plugin, colorscheme
end

local plugin, colorscheme = read_omarchy_theme()

if not plugin then
	return {}
end

return {
	{
		plugin[1],
		name = plugin.name,
		lazy = false,
		priority = 1000,
		-- stashed here (not a real lazy.nvim option) so omarchy-theme-hotreload.lua
		-- can read back which colorscheme to apply
		colorscheme = colorscheme,
		config = function()
			pcall(vim.cmd.colorscheme, colorscheme)
		end,
	},
}
