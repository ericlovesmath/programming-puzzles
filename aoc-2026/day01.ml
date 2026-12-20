open Core

let by_count =
  In_channel.read_lines "day01.in"
  |> List.map ~f:(fun line -> Int.of_string line, 1)
  |> Map.of_alist_reduce (module Int) ~f:( + )
  |> Map.to_alist
  |> List.sort ~compare:(Comparable.lift Int.compare ~f:snd)
  |> List.map ~f:fst
;;

let prod_three ids = List.fold (List.take ids 3) ~init:1 ~f:( * )
let part1 = prod_three (List.rev by_count)
let part2 = prod_three by_count
let () = print_endline [%string "Part 1 = %{part1#Int}, Part 2 = %{part2#Int}"]
