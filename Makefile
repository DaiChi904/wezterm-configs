STYLUA ?= stylua
LUA_FILES := $(shell find . -type f -name '*.lua' -not -path './.git/*')

.PHONY: fmt fmt-check

fmt:
	@test -n "$(LUA_FILES)" || (echo "No Lua files found."; exit 0)
	$(STYLUA) $(LUA_FILES)

fmt-check:
	@test -n "$(LUA_FILES)" || (echo "No Lua files found."; exit 0)
	$(STYLUA) --check $(LUA_FILES)
