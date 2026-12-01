if vim.g.vscode then
	require("config.vscode")

	return
end
require("core.init")

require("config.colorbuddy")
