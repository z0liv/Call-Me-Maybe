VENV = .venv
BIN = $(VENV)/bin
UV = uv

FLAKE = $(UV) run flake8 .
MYPY = $(UV) run mypy . --warn-return-any --warn-unused-ignores \
	--ignore-missing-imports --disallow-untyped-defs --check-untyped-defs
MYPY_STRICT = $(UV) run mypy . --strict

MAIN = main.py
LOCK_STAMP = $(VENV)/.uv-synced

.DEFAULT_GOAL = run

run: install
	$(UV) run python3 $(MAIN)

debug: install
	$(UV) run python3 -m pdb $(MAIN)

install: $(LOCK_STAMP)

$(LOCK_STAMP): pyproject.toml uv.lock
	$(UV) sync --all-extras --dev
	touch $@

lint: install
	$(FLAKE)
	$(MYPY)

lint-strict: install
	$(FLAKE)
	$(MYPY_STRICT)

clean:
	rm -rf $(VENV)
	rm -rf *.egg-info .mypy_cache .ruff_cache
	find . -type d \( -name "__pycache__" -o -name ".mypy_cache" \) -exec rm -rf {} +

.PHONY: run debug install lint lint-strict clean
