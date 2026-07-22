STYLUA ?= stylua
WEZTERM ?= wezterm
LUA_FILES := $(shell find . -type f -name '*.lua' -not -path './.git/*')

.PHONY: fmt fmt-check test lua-test shell-test config-check

fmt:
	@if [ -n "$(LUA_FILES)" ]; then \
		$(STYLUA) $(LUA_FILES); \
	else \
		echo "No Lua files found."; \
	fi

fmt-check:
	@if [ -n "$(LUA_FILES)" ]; then \
		$(STYLUA) --check $(LUA_FILES); \
	else \
		echo "No Lua files found."; \
	fi

test: lua-test shell-test

lua-test:
	$(WEZTERM) --config-file "$(CURDIR)/tests/wezterm.lua" show-keys --lua | grep "__tests_passed__" >/dev/null

shell-test:
	bash tests/apply.bash

config-check:
	$(WEZTERM) --config-file "$(CURDIR)/wezterm/wezterm.lua" show-keys --lua \
		| grep "key = 'O', mods = 'SUPER'" >/dev/null
