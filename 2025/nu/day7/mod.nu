$env.config.recursion_limit = 150

def main [input: string] {
  print -n 'Part 1: '
  print (main p1 $input)
  print -n 'Part 2: '
  print (main p2 $input)
}

def 'main p1' [input: string] {
  open $input | lines | each { split chars } | reduce -f {c: 0} {|it, acc|
    $acc
    let prev = if p in $acc { $acc.p } else { $it }
    mut res = $it 
    mut count = $acc.c
    for c in ($prev | enumerate) {
      if $c.item == S or $c.item == '|' {
        if ($res | get $c.index) == '^' {
          let i = $c.index - 1
          let k = $c.index + 1
          $res = $res | update $i '|' | update $k '|'
          $count += 1
        } else {
          $res = $res | update $c.index '|'
        }
      }
    }
    {
      p: $res,
      c: $count,
    }
  } | get c
}

def 'main p2' [input: string] {
  let all = open $input | lines
  let start = $all | first | str index-of S
  let tail = $all | skip 1 | each { split chars }
  let result = qstep {} 0 $start $tail
  $result.c
}

def qstep [memo: record, depth: int, particle: int, remaining: list<list<string>>] {
  let k = $'($depth)-($particle)'
  if ($k in $memo) {
    return {
      m: $memo,
      c: ($memo | get $k),
    }
  }
  if ($remaining | is-empty ) {
    return {
      m: ($memo | insert $k 1),
      c: 1,
    }
  }
  let curr = $remaining | first
  let tail = $remaining | skip 1
  if ($curr | get $particle) == '.' {
    let pass = (qstep $memo ($depth + 1) $particle $tail)
    return {
      m: ($pass.m | insert $k $pass.c),
      c: $pass.c,
    }
  }
  let left = (qstep $memo ($depth + 1) ($particle - 1) $tail)
  let right = (qstep $left.m ($depth + 1) ($particle + 1) $tail)
  return {
    m: ($right.m | insert $k ($left.c + $right.c)),
    c: ($left.c + $right.c),
  }
}