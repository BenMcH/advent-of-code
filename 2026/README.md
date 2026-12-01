# Advent of Code 2026

I'm working through Advent of Code 2026 in Bend. For each day, I write `LAWS.bend` to specify the solver's behavior and handle all the wiring for actual puzzle runs, including reading input and printing answers. I use AI to implement the solver functions in `main.bend` and write the corresponding proofs in `PROOF.bend`.

## Starting a day

Run `make gen day=<number>` from this directory to scaffold `main.bend`, `LAWS.bend`, and `PROOF.bend` in the day's folder.

## Day 1 example

Check the proofs from this directory.

```sh
bend day_01/PROOF.bend --check-only
```

Put your Day 1 puzzle input in `day_01/input.txt`, with one ID per line. Run from `day_01` so `main.bend` can read `input.txt` from the working directory.

```sh
cd day_01
bend main.bend
```
