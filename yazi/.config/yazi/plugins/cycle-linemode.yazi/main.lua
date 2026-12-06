
--- @sync entry

return {
	entry = function(state)
		local modes = {
			"mtime",
			"permissions",
			"owner",
			"size",
			"none",
		}

		state.index = (state.index or 0) % #modes + 1

		ya.emit("linemode", { modes[state.index] })
	end,
}
