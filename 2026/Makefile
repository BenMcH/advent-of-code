.PHONY: gen

export day

gen:
	@set -eu; \
	case "$$day" in \
		0[1-9]) day=$${day#0} ;; \
		[1-9]|1[0-9]|2[0-5]) ;; \
		*) echo 'Usage: make gen day=<1-25>' >&2; exit 1 ;; \
	esac; \
	dir=$$(printf 'day_%02d' "$$day"); \
	mkdir -p "$$dir"; \
	set -C; \
	if [ ! -e "$$dir/main.bend" ]; then \
		printf '%s\n' \
			"# Advent of Code 2026, Day $$day" \
			'# Run with: bend main.bend' \
			'import Base' '' \
			'def main() -> IO(Unit):' \
			"  IO.print(\"Day $$day starter is ready.\")" \
			> "$$dir/main.bend"; \
	fi; \
	if [ ! -e "$$dir/LAWS.bend" ]; then \
		printf '%s\n' \
			"# State Day $$day's requirements here once the puzzle is available." \
			'# Import ./main.bend when a law refers to the solver.' \
			> "$$dir/LAWS.bend"; \
	fi; \
	if [ ! -e "$$dir/PROOF.bend" ]; then \
		printf '%s\n' 'import ./LAWS.bend as Laws' '' \
			'# Add a def Laws.<name> for each law.' \
			> "$$dir/PROOF.bend"; \
	fi; \
	printf '%s\n' "$$dir is ready."
