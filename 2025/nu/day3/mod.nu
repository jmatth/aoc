export def bank_to_nums []: string -> list<int> {
  $in | split chars | each { into int }
}

export def max_bank []: list<int> -> int {
  let reversed = ($in | reverse)
  mut ones = $reversed.0
  mut tens = $reversed.1
  
  for digit in ($reversed | skip 2) {
    if $digit >= $tens {
      if $tens >= $ones {
        $ones = $tens
      }
      $tens = $digit
    }
  }

  $tens * 10 + $ones
}

export def max_bank_for [count: int]: list<int> -> int {
  let bank = $in
  let tosearchcount = ($bank | length) - $count
  mut on = $bank | skip $tosearchcount
  for digit in ($bank | take $tosearchcount | reverse) {
    mut pushing = $digit
    for i in 0..<$count {
      if $pushing >= ($on | get $i) {
        let tmp = $on | get $i
        $on = $on | update $i $pushing
        $pushing = $tmp
      } else {
        break
      }
    }
  }
  
  $on | reverse | enumerate | each {|r| $r.item * 10 ** $r.index} | math sum
}

def main [input: string] {
  let part1answer = open $input |
  lines |
  each { bank_to_nums | max_bank_for 2 } |
  math sum
  print $part1answer
  
  let part2answer = open $input |
  lines |
  each { bank_to_nums | max_bank_for 12 } |
  math sum
  print $part2answer
  
}
