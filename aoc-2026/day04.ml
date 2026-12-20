open Core

let color c = String.index "roygbv" c
let parse row = row |> String.to_list |> List.map ~f:color

let input =
  In_channel.read_all "day04.in"
  |> String.strip
  |> String.split_lines
  |> List.map ~f:parse
;;

let check line len =
  List.for_all (List.range 0 len) ~f:(fun init ->
    line
    |> List.filteri ~f:(fun i _ -> i mod len = init)
    |> List.filter_opt
    |> List.dedup_and_sort ~compare:Int.compare
    |> List.length
    |> ( >= ) 1)
;;

let shortest_period line =
  List.range 1 (List.length line) ~stop:`inclusive |> List.find_exn ~f:(check line)
;;

let part1 = List.sum (module Int) ~f:shortest_period input
let part2 = shortest_period (List.concat input)
let () = print_endline [%string "Part 1 = %{part1#Int}, Part 2 = %{part2#Int}"]
