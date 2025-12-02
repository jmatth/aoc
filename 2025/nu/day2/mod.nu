export def parse_ranges [] {
  split row ',' |
  wrap o |
  insert range {|r|
    $r.o |
    split column '-' start end
  } |
  insert start {|r|
    $r.range.start |
    into int |
    first
  } |
  insert end {|r|
    $r.range.end |
    into int |
    first
  } |
  each {|r|
    $r.start..$r.end
  }
}

export def is_invalid [val: int] {
  let strval = $val | into string
  let len = $strval | str length
  if $len mod 2 != 0 {
    return false
  }
  return (($strval | str substring 0..<($len // 2)) == ($strval | str substring ($len // 2)..-1))
}

export def is_more_invalid [val: int] {
  let strval = $val | into string
  let len = $strval | str length
  if $len < 2 {
    return false
  }
  for sublen in 1..($len // 2) {
    if $len mod $sublen != 0 {
      continue
    }
    let base = $strval | str substring 0..<$sublen
    mut success = true
    for substart in (seq $sublen $sublen ($len - $sublen)) {
      let subval = $strval | str substring $substart..<($substart + $sublen)
      if $base != $subval {
        $success = false
        break 
      }
    }
    if $success {
      return true
    }
  }
  return false
}

def main [input: string] {
  let result = open $input |
  parse_ranges |
  each {|r|
    $r | where (is_more_invalid $it) | append 0 | math sum
  } |
  flatten |
  math sum
  print $result
}