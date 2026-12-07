export def parse_input [] {
  $in
  | lines
  | parse '{from}-{to}'
  | update to { split row , }
  | reduce --fold {} {|it, acc|
    let set_from = $acc | upsert $'($it.from)' { default [] | append $it.to | uniq }
    $it.to | reduce --fold $set_from {|to_it, acc|
      $acc | upsert $'($to_it)' { default [] | append $it.from | uniq }
    }
  }
}

export def build_grid [] {
  let input = $in
  # let grid_size = ($in | values | where ($it | length) == 3 | length) // 4
  let corner = $input | record where ($it.value | length) == 2 | columns | first
  mut grid = [[$corner]]
  mut seen = [$corner]
  mut curr = $corner
  for 0..$grid_size {
    mut row = [$curr]
    for 1..$grid_size {
      let candidates = $input | get $curr | where ($seen | get -o $it | is-empty)
      let next = $candidates | first
      $row = $row | append $next
      $seen = $seen | append $next
    }
  }
}

export def pt1 [] {
  let input = $in
  let grid_size = ($in | values | where ($it | length) == 3 | length) // 4 + 2
  let corner = $input | record where ($it.value | length) == 2 | columns | first
}

export def getside [corner] {
  let input = $in
  let 
}
