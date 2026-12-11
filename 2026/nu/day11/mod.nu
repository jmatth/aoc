def do_instr [acc: int, instr: string]: nothing -> int {
  -1
}

type instr = table<add: int, sub: int, gt: int, lt: int>

export def parseinstr []: string -> any {
  parse -r 'acc = (acc \+ (?<add>-?\d+)|(?<sub>-?\d+) - acc)( if (acc < (?<lt>-?\d+)|acc > (?<gt>-?\d+)))?'
  | select -o add sub lt gt
  | update cells { try { into int } }
}

export def main []: string -> int {
  mut acc = 2026

  $in
  | lines
  | each { parseinstr }
  | flatten
  | reduce --fold 2026 {|instr, acc|
    (
    if $instr.lt != null and $acc >= $instr.lt { $acc } else
    if $instr.gt != null and $acc <= $instr.gt { $acc } else
    if $instr.add != null { $acc + $instr.add } else
    if $instr.sub != null { $instr.sub - $acc } else
    { error make 'illegal state' }
    )
  }
}
