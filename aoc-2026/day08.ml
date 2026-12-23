open Core

let seed, start, length =
  Stdlib.Scanf.sscanf
    (In_channel.read_all "day08.in")
    "Seed: %s Password start: %d Password length: %d"
    Tuple3.create
;;

let rec letter i =
  let rec find n len =
    if i >= len + n
    then find (n + 1) (len + n)
    else (
      let last = (2 * n) - 2 in
      letter (last - (i - len)))
  in
  if i < String.length seed then seed.[i] else find 1 (String.length seed)
;;

let password start = String.init length ~f:(fun i -> letter (start - 1 + i))
let part1 = password start
let part2 = password (start + 100_000_000_000_000)
let () = print_endline [%string "Part 1 = %{part1}, Part 2 = %{part2}"]
