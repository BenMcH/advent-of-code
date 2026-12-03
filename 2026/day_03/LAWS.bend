# State Day 3's requirements here once the puzzle is available.
# Import ./main.bend when a law refers to the solver.
import Base
import ./main.bend as main

law parse_file_returns_coordinates:
  {main.parse_input(["##..","...."]) == [main.Wall{0n,0n}, main.Wall{1n,0n}] : List<&2, main.Wall>}

law parse_file_returns_no_coordinates_without_walls:
  {main.parse_input(["....","...."]) == []: List<&2, main.Wall>}

law count_squares_returns_0_without_squares:
  {main.count_squares(main.parse_input(["....","...."])) == 0n : Nat}

law count_squares_returns_1_in_simple_case:
  {main.count_squares(main.parse_input(["##..","##.."])) == 1n : Nat}

law count_squares_returns_1_in_complex_case:
  {main.count_squares(main.parse_input( ["#.###", ".##.#", "##.##", ".#.#.", ".##.#"])) == 1n : Nat}

law count_squares_counts_many_squares:
  {main.count_squares(main.parse_input( ["#####", "#####", "#####", "#####", "#####"])) == 30n : Nat}

law count_misaligned_catches_squares:
  {main.count_misaligned_squares(main.parse_input( [".#...", "....#", ".....", "#....", "...#."])) == 1n : Nat}

law count_misaligned_catches_rotated_squares:
  {main.count_misaligned_squares(main.parse_input( ["..#..", ".....", "#...#", ".....", "..#.."])) == 1n : Nat}

law count_all_squares_combines_normal_and_misaligned_squares:
  {main.count_all_squares(main.parse_input(["#######","#######","#######","#######","#######","#######","#######"])) == 196n : Nat} 
