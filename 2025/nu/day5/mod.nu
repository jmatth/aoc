def main [input: string] {
  let lines = open $input | lines
  let fresh = $lines |
    take until { is-empty } |
    split column '-' start end | 
    update start { into int } |
    update end { into int }
  let avail = $lines |
    skip until { is-empty } |
    skip 1 |
    each { into int }
  
  let collapsedfresh = $fresh |
    sort-by start |
    reduce -f [] {|it, acc| reduce_range $it $acc} |
    insert length {|r| $r.end - $r.start + 1} |
    insert range {|r| $r.start..$r.end}

  let freshavail = $avail | where ($collapsedfresh | get range | any { $it in $in }) | length
  let totalfresh = $collapsedfresh | get length | math sum
  print $freshavail
  print $totalfresh
}

export def reduce_range [it: record<start: int, end: int>, acc: table<start: int, end: int>]: nothing -> table<start: int, end: int> {
  if ($acc | is-empty) {
    return [$it]
  }
  
  let prev = $acc | last
  if $it.start <= $prev.end {
    let merged = $prev | update end ([$it.end $prev.end] | math max)
    return ($acc | drop | append $merged)
  }
  
  return ($acc | append $it)
}