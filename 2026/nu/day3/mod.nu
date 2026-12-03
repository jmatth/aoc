export def main [] {
  let grid = $in | lines | each { split chars | enumerate } | enumerate
  mut count = 0

  for row in $grid {
    for col in $row.item {
      if $col.item == '#' {
        let next_trees = $row.item | skip ($col.index + 1) | where $it.item == '#'
        if ($next_trees | is-empty) { break }
        for n in $next_trees {
          let d = $n.index - $col.index
          let next_row = $grid | get -o ($row.index + $d) | get -o item
          if $next_row == null { break }
          if ($next_row | get -o $col.index | get item) == '#' and ($next_row | get -o ($col.index + $d) | get item) == '#' {
            $count += 1
          }
        }
      }
    }
  }

  print $count
}
