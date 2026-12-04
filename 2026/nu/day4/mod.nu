export def main [] {
  let result = $in | lines | each { gen_instr } | reduce --fold 0 {|it, acc| $acc + $it }
  print $result
}

export def pt2 [] {
  let result = $in | lines | str join | gen_instr
  print $result
}

export def gen_instr [] {
  let code = $in | split chars

  if ($code | all {|c| $c == '?'}) { 1 }

  1..($code | length) | each {|want_len|
    mut result = []
    for start in 0..($want_len - 1) {
      let cycle = $code | enumerate | where ($it.index mod $want_len) == $start | get item
      let colors = $cycle | uniq
      if ($colors | length) == 1 or ($colors | where $it != '?' | length) == 1 {
        let next = $colors | where $it != '?' | first | default '?'
        $result = $result | append $next
        continue
      }
      return { success: false }
    }
    return { success: true, code: $result }
  }
  | where {|r| $r.success == true }
  | first
  | get code
  | length
}
