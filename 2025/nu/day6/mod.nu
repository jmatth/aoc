def main [input: string] {
  print -n 'Part 1: '
  print (main p1 $input)
  print -n 'Part 2: '
  print (main p2 $input)
}

def 'main p1' [input: string] {
  open $input |
    from ssv -n -m 1 |
    transpose -i |
    rename -c { ($in | columns | last): operator} |
    insert operands { values | drop } |
    each {|r|
      match $r.operator {
        '+' => ($r.operands | into int | math sum),
        '*' => ($r.operands | into int | math product),
        _   => (panic $'Unknown operator "($r.operator)"')
      }
    } |
    math sum
}

def 'main p2' [input: string] {
  let all = open $input |
    lines |
    each { split chars }
  let opgroups = $all |
    last |
    enumerate |
    chunk-by-until {|r| $r.item | str trim | is-not-empty } |
    each {|r| {op: $r.item.0, cols: $r.index}}
  let operands = $all | drop
  
  $opgroups | each {|o|
    let nums = $o.cols |
      each {|c|
        $operands | each { get $c } | str join | str trim
      } |
      where ($it | is-not-empty) |
      into int
    match $o.op {
      '+' => ($nums | into int | math sum),
      '*' => ($nums | into int | math product),
      _   => (panic $'Unknown operator "($o.op)"')
    }
  } | math sum
}

export def "chunk-by-until" [pred: closure]: list<any> -> list<list<any>> {
  let res = reduce -f {res: [], next: []} {|it, acc|
    if (do $pred $it) {
      {
        res: ($acc.res | append ([$acc.next] | where ($it | is-not-empty))),
        next: [$it],
      }
    } else {
      {
        res: $acc.res,
        next: ($acc.next | append [$it]),
      }
    }
  }
  $res.res | append ([$res.next] | where ($it | is-not-empty))
}
