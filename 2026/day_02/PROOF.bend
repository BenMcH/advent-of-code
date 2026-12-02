import Base
import ./LAWS.bend as Laws
import ./main.bend as Main

# Each block of six resets the remainder and advances the quotient.
def mod_six_idempotent(+n: Nat, +quotient: Nat) ->
  {Nat.mod(Pair.snd(Nat, Nat, Nat.divmod.go(n, 5n, quotient, 0n)), 6n) ==
    Pair.snd(Nat, Nat, Nat.divmod.go(n, 5n, quotient, 0n)) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n+rest:
      mod_six_idempotent(rest, 1n+quotient)

def Laws.look_ahead_wraps_indefinitely(n):
  %mod_six_idempotent(n, 0n) : {Main.rotate_left(_, "roygbv") == Main.look_ahead(Nat.mod(n, 6n)) : String}
  {==}

def bool_truth(b: Bool) -> Type:
  match b:
    case False{}:
      Empty
    case True{}:
      Unit

def false_is_not_true(e: {False{} == True{} : Bool}) -> Empty:
  %Equal.sym(Bool, False{}, True{}, e) : bool_truth(_)
  Unit{}

def word_cmp_tail_eq(a: Bool, b: Bool, c: Cmp,
                     e: {Cmp.is_eq(Word.cmp.fin(a, b, c)) == True{} : Bool}) ->
  {c == EQ{} : Cmp}:
  match c:
    case LT{}:
      Empty.absurd({LT{} == EQ{} : Cmp}, false_is_not_true(e))
    case EQ{}:
      {==}
    case GT{}:
      Empty.absurd({GT{} == EQ{} : Cmp}, false_is_not_true(e))

def bool_cmp_eq(a: Bool, b: Bool, e: {Cmp.is_eq(Bool.cmp(a, b)) == True{} : Bool}) -> {a == b : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, false_is_not_true(e))
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, false_is_not_true(e))
    case True{} True{}:
      {==}

def word_cmp_eq(+n: Nat, +a: Word(n), +b: Word(n), +e: {Cmp.is_eq(Word.cmp(n, a, b)) == True{} : Bool}) ->
  {a == b : Word(n)}:
  match n a b:
    case 0n WNil{} WNil{}:
      {==}
    case 1n+p WCon{+ah, +at} WCon{+bh, +bt}:
      %word_cmp_eq(p, at, bt,
        Equal.cong(Cmp, Bool, Cmp.is_eq, Word.cmp(p, at, bt), EQ{},
          word_cmp_tail_eq(ah, bh, Word.cmp(p, at, bt), e))) :
        {WCon{ah, at} == WCon{bh, _} : Word(1n+p)}
      %bool_cmp_eq(ah, bh, (
        %word_cmp_tail_eq(ah, bh, Word.cmp(p, at, bt), e) :
          {Cmp.is_eq(Word.cmp.fin(ah, bh, _)) == True{} : Bool}
        e
      )) : {WCon{ah, at} == WCon{_, at} : Word(1n+p)}
      {==}

type WheelColor is Data:
  Red{}
  Orange{}
  Yellow{}
  Green{}
  Blue{}
  Violet{}

def wheel_color_char(color: WheelColor) -> Char:
  match color:
    case Red{}:
      'r'
    case Orange{}:
      'o'
    case Yellow{}:
      'y'
    case Green{}:
      'g'
    case Blue{}:
      'b'
    case Violet{}:
      'v'

# Prove the bound as division consumes one full lap at a time.
def lookup_offset_bound_from_division(+n: Nat, +quotient: Nat, color: WheelColor) ->
  {Laws.is_wheel_distance(Main.lookup_offset(
    Main.rotate_left(Pair.snd(Nat, Nat, Nat.divmod.go(n, 5n, quotient, 0n)), "roygbv"),
    SCon{wheel_color_char(color), SNil{}})) == True{} : Bool}:
  match n color:
    case 0n Red{}:
      {==}
    case 0n Orange{}:
      {==}
    case 0n Yellow{}:
      {==}
    case 0n Green{}:
      {==}
    case 0n Blue{}:
      {==}
    case 0n Violet{}:
      {==}
    case 1n Red{}:
      {==}
    case 1n Orange{}:
      {==}
    case 1n Yellow{}:
      {==}
    case 1n Green{}:
      {==}
    case 1n Blue{}:
      {==}
    case 1n Violet{}:
      {==}
    case 2n Red{}:
      {==}
    case 2n Orange{}:
      {==}
    case 2n Yellow{}:
      {==}
    case 2n Green{}:
      {==}
    case 2n Blue{}:
      {==}
    case 2n Violet{}:
      {==}
    case 3n Red{}:
      {==}
    case 3n Orange{}:
      {==}
    case 3n Yellow{}:
      {==}
    case 3n Green{}:
      {==}
    case 3n Blue{}:
      {==}
    case 3n Violet{}:
      {==}
    case 4n Red{}:
      {==}
    case 4n Orange{}:
      {==}
    case 4n Yellow{}:
      {==}
    case 4n Green{}:
      {==}
    case 4n Blue{}:
      {==}
    case 4n Violet{}:
      {==}
    case 5n Red{}:
      {==}
    case 5n Orange{}:
      {==}
    case 5n Yellow{}:
      {==}
    case 5n Green{}:
      {==}
    case 5n Blue{}:
      {==}
    case 5n Violet{}:
      {==}
    case 6n+rest color:
      lookup_offset_bound_from_division(rest, 1n+quotient, color)

def lookup_offset_stays_within_one_lap(n: Nat, color: WheelColor) ->
  {Laws.is_wheel_distance(Main.lookup_offset(
    Main.look_ahead(n), SCon{wheel_color_char(color), SNil{}})) == True{} : Bool}:
  lookup_offset_bound_from_division(n, 0n, color)

def char_cmp_eq(+a: Char, +b: Char, e: {Char.is_eq(a, b) == True{} : Bool}) -> {a == b : Char}:
  match a b:
    case Chr{U32{+x}} Chr{U32{+y}}:
      %word_cmp_eq(32n, x, y, e) : {Chr{U32{x}} == Chr{U32{_}} : Char}
      {==}

def wheel_colors_string(colors: List<&2, WheelColor>) -> String:
  match colors:
    case Nil{}:
      SNil{}
    case Con{head, tail}:
      SCon{wheel_color_char(head), wheel_colors_string(tail)}

def wheel_color_witness(target: Char) -> Type:
  &color: WheelColor -> {wheel_color_char(color) == target : Char}

def find_wheel_color_step(same: Bool, +head: WheelColor, +target: Char, -tail: String,
                         equal: {Char.is_eq(wheel_color_char(head), target) == same : Bool},
                         member: {String.contains.if(tail, SCon{target, SNil{}}, String.starts_with.go.if(SNil{}, tail, same)) == True{} : Bool},
                         next: {String.contains(tail, SCon{target, SNil{}}) == True{} : Bool} -> wheel_color_witness(target)) ->
  wheel_color_witness(target):
  match same:
    case True{}:
      (head, char_cmp_eq(wheel_color_char(head), target, equal))
    case False{}:
      next(member)

# Convert the law's Boolean membership evidence into a named wheel color.
def find_wheel_color(+colors: List<&2, WheelColor>, +target: Char,
                     member: {String.contains(wheel_colors_string(colors), SCon{target, SNil{}}) == True{} : Bool}) ->
  wheel_color_witness(target):
  match colors:
    case Nil{}:
      Empty.absurd(wheel_color_witness(target), false_is_not_true(member))
    case Con{+head, +tail}:
      find_wheel_color_step(Char.is_eq(wheel_color_char(head), target), head, target,
        wheel_colors_string(tail), {==}, member,
        tail_member => find_wheel_color(tail, target, tail_member))

def lookup_offset_bound_for_witness(+n: Nat, -target: Char, witness: wheel_color_witness(target)) ->
  {Laws.is_wheel_distance(Main.lookup_offset(Main.look_ahead(n), SCon{target, SNil{}})) == True{} : Bool}:
  match witness:
    case (wheel_color, equal):
      %equal : {Laws.is_wheel_distance(
        Main.lookup_offset(Main.look_ahead(n), SCon{_, SNil{}})) == True{} : Bool}
      lookup_offset_stays_within_one_lap(n, wheel_color)

def Laws.lookup_offset_stays_within_range(n, color, on_wheel):
  lookup_offset_bound_for_witness(n, color,
    find_wheel_color([Red{}, Orange{}, Yellow{}, Green{}, Blue{}, Violet{}], color, on_wheel))

def Laws.look_ahead_with_offset_zero_returns_roygbv():
  {==}

def Laws.look_ahead_with_offset_one_returns_oygbvr():
  {==}

def Laws.look_ahead_with_offset_six_returns_roygbv():
  {==}

def Laws.lookup_offset_returns_distance():
  {==}

def Laws.lookup_offset_wraps_to_start():
  {==}

def Laws.lookup_offset_uses_rotated_colors():
  {==}

def Laws.calculate_total_offset_simple():
  {==}

def Laws.calculate_total_offset_wraps():
  {==}

def Laws.calculate_total_offset():
  {==}

def Laws.collect_instructions():
  {==}

def Laws.current_letter():
  {==}

def Laws.current_letter_moves():
  {==}

def Laws.current_letter_wraps():
  {==}

def Laws.biggest_move():
  {==}

def Laws.biggest_move_without_reserve():
  {==}

def Laws.part_two_spends_each_instruction_once():
  {==}
