const waypoints_map = [r o y g b v r o y g b v]

export def main [
  --sort # Sort the input to produce the furthest travel (part 2)
] {
  let input_unsorted = $in | split chars | where { str trim | is-not-empty }
  let input = if $sort { $input_unsorted | reorder } else { $input_unsorted }
  mut count = 0
  mut curr = 'r'
  for i in $input {
    let curri = $waypoints_map | enumerate | where item == $curr | first | get index
    let nexti = ($waypoints_map | skip ($curri + 1) | enumerate | where item == $i | first | get index) + ($curri + 1)
    $count += $nexti - $curri
    $curr = $waypoints_map | get $nexti
  }
  print $count
}

export def rank_instr []: string -> int {
  match $in {
    'r' => 0
    'v' => 1
    'b' => 2
    'g' => 3
    'y' => 4
    'o' => 5
  }
}

export def reorder [] {
  $in
  | wrap char
  | insert rank {|r| $r.char | rank_instr }
  | sort-by rank
  | get char
  | collect
}
