if vim.g.vscode then
	require("config.vscode")
	return
else
end
require("core.init")

require("config.colorbuddy")
