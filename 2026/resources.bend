import Base

def check_end(extra: List<&2, U32>, text: String) -> IO(String):
  match extra:
    case Nil{}:
      IO.pure(String, text)
    case _:
      IO.die(String, 1, "Input did not fit in one 16 MiB read.")

def finish_read(result: Result<&1, &1, U32 & String, String>, end: File & Result<&1, &1, U32 & String, List<&2, U32>>) -> IO(String):
  (file, extra) = end
  do IO<String>:
    File.close(file)
    text : String <- IO.pass(String)(result)
    tail : List<&2, U32> <- IO.pass(List<&2, U32>)(extra)
    check_end(tail, text)

def verify_read(read_result: File & Result<&1, &1, U32 & String, String>) -> IO(String):
  (file, result) = read_result
  do IO<String>:
    end : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_bytes(file, 1)
    finish_read(result, end)

# Read a regular UTF-8 puzzle input file of up to 16 MiB.
def read(path: String) -> IO(String):
  do IO<String>:
    file : File <- IO.try(File, File.open(path, "r"))
    result : File & Result<&1, &1, U32 & String, String> <- File.read(file, 16777216)
    verify_read(result)

# Split on LF or CRLF. Keep blank lines and omit the final empty segment
# introduced by a trailing newline.
def collect_lines(text: String, current: String) -> List<&2, String>:
  match text current:
    case SNil{} SNil{}:
      []
    case SNil{} _:
      [String.reverse(current)]
    case SCon{'\n', rest} SCon{'\r', line}:
      String.reverse(line) <> collect_lines(rest, "")
    case SCon{'\n', rest} _:
      String.reverse(current) <> collect_lines(rest, "")
    case SCon{c, rest} _:
      collect_lines(rest, SCon{c, current})

def lines(text: String) -> List<&2, String>:
  collect_lines(text, "")

# Return Unicode characters in order, including line endings.
def chars(text: String) -> List<&2, Char>:
  String.to_list(text)

def read_lines(path: String) -> IO(List<&2, String>):
  do IO<List<&2, String>>:
    text : String <- read(path)
    return lines(text)

def read_chars(path: String) -> IO(List<&2, Char>):
  do IO<List<&2, Char>>:
    text : String <- read(path)
    return chars(text)

def to_u32_list(lines: List<&2, String>) -> Maybe<&2, List<&2, U32>>:
  match lines:
    case Nil{}:
      Some{[]}
    case Con{line, rest}:
      do Maybe<&2, List<&2, U32>>:
        id : U32 <- U32.read(String.trim(line))
        ids : List<&2, U32> <- to_u32_list(rest)
        return id <> ids
