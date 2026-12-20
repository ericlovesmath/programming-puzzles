open Core

let input =
  In_channel.read_all "day02.in"
  |> String.strip
  |> String.to_list
  |> List.map ~f:(String.index_exn "roygbv")
;;

let step i c =
  let d = (c - i) mod 6 in
  i + if d > 0 then d else d + 6
;;

let run = List.fold_left ~init:0 ~f:step
let part1 = run input

let part2 =
  [ 0; 5; 4; 3; 2; 1 ]
  |> List.concat_map ~f:(fun color -> List.filter input ~f:(Int.equal color))
  |> run
;;

let () = print_endline [%string "Part 1 = %{part1#Int}, Part 2 = %{part2#Int}"]
