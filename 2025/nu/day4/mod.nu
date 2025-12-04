export def to_grid []: list<string> -> list<list<bool>> {
  each { split chars | each {|c| $c == '@' } }
}

def is_movable [grid: list<list<bool>>, row: int, col: int]: nothing -> bool {
  let rowlist = $grid | get $row
  let val = $rowlist | get $col
  if not $val { return false }
  let space_above = $row > 0
  let space_below = $row < (($grid | length) - 1)
  let space_left = $col > 0
  let space_right = $col < (($rowlist | length) - 1)
  let adjacent: int = [
    (if $space_above and $space_left and ($grid | get ($row - 1) | get ($col - 1)) { 1 } else { 0 })
    (if $space_above and ($grid | get ($row - 1) | get $col) { 1 } else { 0 })
    (if $space_above and $space_right and ($grid | get ($row - 1) | get ($col + 1)) { 1 } else { 0 })
    (if $space_left and ($rowlist | get ($col - 1)) { 1 } else { 0 })
    (if $space_right and ($rowlist | get ($col + 1)) { 1 } else { 0 })
    (if $space_below and $space_left and ($grid | get ($row + 1) | get ($col - 1)) { 1 } else { 0 })
    (if $space_below and ($grid | get ($row + 1) | get ($col)) { 1 } else { 0 })
    (if $space_below and $space_right and ($grid | get ($row + 1) | get ($col + 1)) { 1 } else { 0 })
  ] | math sum
  return ($adjacent < 4)
}

export def get_removable [grid: list<list<bool>>]: nothing -> list<list<bool>> {
  $grid | enumerate | each {|r|
    $r.item | enumerate | each {|c|
      is_movable $grid $r.index $c.index
    }
  }
}

def remove [grid: list<list<bool>>, mask: list<list<bool>>]: nothing -> list<list<bool>> {
  $grid | enumerate | each {|r|
    $r.item | enumerate | each {|c|
      $c.item and not ($mask | get $r.index | get $c.index)
    }
  }
}

export def to_movable [grid: list<list<bool>>]: nothing -> int {
  mut result = 0
  
  for row in 0..<($grid | length) {
    let rowlist = $grid | get $row
    for col in 0..<($rowlist | length) {
      let val = $rowlist | get $col
      if not $val { continue }
      let space_above = $row > 0
      let space_below = $row < (($grid | length) - 1)
      let space_left = $col > 0
      let space_right = $col < (($rowlist | length) - 1)
      let adjacent: int = [
        (if $space_above and $space_left and ($grid | get ($row - 1) | get ($col - 1)) { 1 } else { 0 })
        (if $space_above and ($grid | get ($row - 1) | get $col) { 1 } else { 0 })
        (if $space_above and $space_right and ($grid | get ($row - 1) | get ($col + 1)) { 1 } else { 0 })
        (if $space_left and ($rowlist | get ($col - 1)) { 1 } else { 0 })
        (if $space_right and ($rowlist | get ($col + 1)) { 1 } else { 0 })
        (if $space_below and $space_left and ($grid | get ($row + 1) | get ($col - 1)) { 1 } else { 0 })
        (if $space_below and ($grid | get ($row + 1) | get ($col)) { 1 } else { 0 })
        (if $space_below and $space_right and ($grid | get ($row + 1) | get ($col + 1)) { 1 } else { 0 })
      ] | math sum
      if $adjacent < 4 {
        $result += 1
      }
    }
  }

  $result
}

def main [input: string] {
  mut grid = open $input | lines | to_grid
  mut removed = 0
  loop {
    print ($grid | flatten | where $it | length)
    let mask = get_removable $grid
    let removable = $mask | flatten | where $it | length
    if $removable < 1 {
      break
    }
    $grid = remove $grid $mask
    $removed += $removable
  }
  
  print $'Removed ($removed) total'
}