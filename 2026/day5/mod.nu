type memo = record

export def testops [] {
  # [9] [*9] [/2] [1->9] [oct] [bksp]
  [
    {|n| $n * 10 + 9 }
    {|n| $n * 9 }
    {|n| $'($n)' | str replace -a 1 9 | into int }
    {|n| $n | format number -n | get octal | into int }
    {|n| $n // 2 }
    {|n| $n // 10 }
  ]
}

export def getops []: nothing -> list<closure> {
  # [/3] [*9] [1->9] [*6] [bksp] [oct] [3] [0->9] [6]
  return [
    {|n| $n // 3}
    {|n| $n * 9}
    {|n| $'($n)' | str replace -a 1 9 | into int }
    {|n| $n * 6 }
    {|n| $n // 10 }
    {|n| $n | format number -n | get octal | into int }
    {|n| $n * 10 + 3 }
    {|n| $'($n)' | str replace -a 0 9 | into int }
    {|n| $n * 10 + 6 }
  ]
}

export def walk [depth: int, num: int, ops: list<closure>, memo: memo] {
  if $depth > 3 {
    return $memo
  }
  $ops | reduce --fold ($memo | upsert $'($num)' true) {|op, memo|
    walk ($depth + 1) (do $op $num) $ops $memo
  }
}

export def walk2 [depth: int, num: int, ops: list<closure>, memo: memo] {
  if $num > 9999 or ($memo | get -o $'($num)' | default false) {
    return $memo
  }
  print $'($depth): ($num)'
  $ops | reduce --fold ($memo | upsert $'($num)' true) {|op, memo|
    walk2 ($depth + 1) (do $op $num) $ops $memo
  }
}

export def main [] {
  $env.config.recursion_limit = 999
  let result = (walk2 0 0 (getops) {}) | columns | into int | sort
  let test_expected = [
    0
    1
    2
    4
    5
    8
    9
    11
    13
    36
    40
    49
    81
    89
    99
    119
    121
    143
    729
    819
    891
    999
  ]
  print (($result | length) == ($test_expected |length))
  print ($result == $test_expected)
  print ($result | math sum)
}
