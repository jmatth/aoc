# Convert a stream of "(L|R)\d+" strings representing left or right turns of a
# dial into integers.
def mparse []: list<string> -> int {
	each {|line|
		let mod = if ($line | str starts-with 'L') { -1 } else { 1 }
		let rest = $line | str substring 1..-1
		($rest | into int) * $mod
	}
}

export def count_zeros [] {
	$in |
	mparse |
	reduce --fold {dial: 50, zeroes: 0} {|it, acc|
		let dial = ($acc.dial + $it) mod 100
		let zeroes = $acc.zeroes + (if $dial == 0 { 1 } else { 0 })

		return {
			dial: $dial,
			zeroes: $zeroes
		}
	}
}

export def count_zero_clicks [] {
	$in |
	mparse |
	reduce --fold {dial: 50, clicks: 0} {|it, acc|
		let rawdial = ($acc.dial + $it)
		let dial = $rawdial mod 100
		let clicks = ($rawdial / 100 | into int | math abs) + match $rawdial {
			0 => 1,
			$rd if $rd < 0 and $acc.dial > 0 => 1,
			$rd if $rd > 0 and $acc.dial < 0 => 1,
			_ => 0,
		}

		return {
			dial: $dial,
			clicks: ($acc.clicks + $clicks),
		}
	}
}

def main [input: string] {
	let input_lines = open $input | lines | collect
	print ($input_lines | count_zeros | print $in)
	print ($input_lines | count_zero_clicks | print $in)
}
