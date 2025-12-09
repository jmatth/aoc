def 'main' [] {}

def 'main p1' [input: string, size: int] {
  mut circuits = open $input | lines | each { split row ',' | each { into int } | collect {|r| [{x: $r.0, y: $r.1, z: $r.2}]}}
  
  for i in 1..$size {
    let cs = $circuits | enumerate
    let shortest = $cs | drop | each {|c|
      let cstart = $c.item | first
      let start_shortest = (find_shortest $cstart ($cs | skip ($c.index + 1)))
      if ($c.item | length) < 2 {
        $start_shortest | inspect
        return {a: ({r: $c.index, i: 0}), b: $start_shortest, d: $start_shortest.d}
      }
      let end_shortest = find_shortest ($c.item | last) ($cs | skip ($c.index + 1))
      if $start_shortest.d < $end_shortest.d {
        return {a: ({r: $c.index, i: 0}), b: $start_shortest, d: $start_shortest.d}
      } else {
        return {a: ({r: $c.index, i: 0}), b: $end_shortest, d: $end_shortest.d}
      }
    } | sort-by d | first
    $circuits = $circuits |
      update ($shortest.a.r) [
        ...(
          if $shortest.a.i == 0 {
            $circuits | get $shortest.a.r
          } else {
            $circuits | get $shortest.a.r | reverse
          }
        )
        ...(
          if $shortest.b.i == 0 {
            $circuits | get $shortest.b.r
          } else {
            $circuits | get $shortest.b.r | reverse
          }
        )
      ] |
      reject $shortest.b.r
  }
  $circuits | inspect
}

def 'main p1-c' [input: string, size: int] {
  let circuits = open $input | lines | each { split row ',' | each { into int } | collect {|r| {x: $r.0, y: $r.1, z: $r.2}}}
  
  $circuits | enumerate | insert nearest {|r| find_shortest2 $r.item $circuits $r.index} | sort-by nearest.d
}

export def find_shortest2 [cstart, cs, self] {
  $cs | reject $self | each {|other|
    let d = eucd $cstart $other
    return {v: $other, d: $d}
  } | sort-by d | first
}

export def find_shortest [cstart, cs] {
  $cs | each {|other|
    let startd = eucd $cstart $other.item.0
    if ($other.item | length) < 2 {
      return {r: $other.index, d: $startd, i: 0}
    }
    let endd = eucd $cstart ($other.item | last)
    if $startd < $endd {
      return {r: $other.index, d: $startd, i: 0}
    } else {
      return {r: $other.index, d: $endd, i: (($other.item | length) - 1)}
    }
  } | sort-by d | first
}

export def eucd [p1, p2]: nothing -> float {
  ($p1.x - $p2.x) ** 2 + ($p1.y - $p2.y) ** 2 + ($p1.z - $p2.z) ** 2 | math sqrt
}