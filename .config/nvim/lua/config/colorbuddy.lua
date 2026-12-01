-- colorbuddy custom highlights
-- This file must run after the colorscheme is loaded, otherwise the
-- colorscheme will overwrite the highlight groups defined here.

local colorbuddy = require("colorbuddy")
local colors = colorbuddy.colors
local Grop = colorbuddy.Group
local styles = colorbuddy.styles

local function apply()
	-- Visual mode selection
	Grop.new("visual", colors.none, colors.none, styles.reverse, colors.none)

	-- Selected line in the blink.cmp completion menu
	Grop.new("BlinkCmpMenuSelection", colors.none, colors.none, styles.reverse, colors.none)
end

apply()

-- Re-apply the highlights when the colorscheme changes
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("UserColorbuddy", { clear = true }),
	callback = apply,
})
