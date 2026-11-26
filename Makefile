SHELL := /bin/bash

MODULES := export files gpg strings system templates timedate

GREEN  := \033[32m
RED    := \033[31m
YELLOW := \033[33m
BLUE   := \033[34m
RESET  := \033[0m

.PHONY: release release-%

release:
	@for module in $(MODULES); do \
		$(MAKE) release-$$module; \
	done

release-%:
	@set -e; \
	MODULE=$*; \
	CONFIG=cliff.toml; \
	\
	if [ ! -f "$$CONFIG" ]; then \
		echo "Configuration manquante: $$CONFIG"; \
		exit 1; \
	fi; \
	\
	\
	LAST_TAG=$$(git tag --list "$$MODULE/v*" --sort=-version:refname | head -n1); \
	\
	if [ -z "$$LAST_TAG" ]; then \
		echo "Aucun tag trouvé pour $$MODULE"; \
		exit 1; \
	fi; \
	\
	echo -e "Module:\t $$MODULE"; \
	echo -e "\t" "Dernier tag : $$LAST_TAG"; \
	\
	if git diff --quiet $$LAST_TAG..HEAD -- $$MODULE ; then \
		echo -e "\t" "$(GREEN)Aucun changement dans $$MODULE$(RESET)\n"; \
		exit 0; \
	fi; \
	\
	VERSION=$${LAST_TAG#$$MODULE/v}; \
	MAJOR=$$(echo $$VERSION | cut -d. -f1); \
	MINOR=$$(echo $$VERSION | cut -d. -f2); \
	PATCH=$$(echo $$VERSION | cut -d. -f3); \
	\
	COMMITS=$$(git log --format='%s%n%b' $$LAST_TAG..HEAD -- $$MODULE); \
	\
	if echo "$$COMMITS" | grep -q "BREAKING CHANGE"; then \
		MAJOR=$$((MAJOR + 1)); \
		MINOR=0; \
		PATCH=0; \
	elif echo "$$COMMITS" | grep -Eiq '^feat(\(.+\))?!?:'; then \
		MINOR=$$((MINOR + 1)); \
		PATCH=0; \
	else \
		PATCH=$$((PATCH + 1)); \
	fi; \
	\
	NEXT_VERSION=$$MAJOR.$$MINOR.$$PATCH; \
	NEW_TAG=$$MODULE/v$$NEXT_VERSION; \
	\
	echo -e "\t" "$(RED)Nouvelle version : $$NEXT_VERSION$(RESET)"; \
	\
	git cliff \
		--bump \
		--include-path $$MODULE/ \
		--config $$CONFIG \
		--tag-pattern "$$MODULE/v[0-9].*" \
 		--output $$MODULE/CHANGELOG.md; \
	git add $$MODULE/CHANGELOG.md; \
	git cliff --latest --output tag.txt --include-path $$MODULE/ --config cliff.toml --tag-pattern "$$MODULE/v[0-9].*"; \
	git commit -m "chore: bump version (changelog) of $$MODULE to $$NEXT_VERSION"; \
	git tag $$NEW_TAG -F tag.txt; \
	echo -e "\t" "Tag créé : $$NEW_TAG\n"; \
	rm tag.txt; \
