##@ Debug

%: ## Debug target
	@echo '$*=$($*)'

d-%: ## Debug target for a specific variable
	@echo '$*=$($*)'
	@echo '  origin = $(origin $*)'
	@echo '   value = $(value  $*)'
	@echo '  flavor = $(flavor $*)'
