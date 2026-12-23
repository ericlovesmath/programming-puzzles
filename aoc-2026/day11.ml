open Core

type op =
  | Add of int
  | Sub of int

type condition =
  | Always
  | Below of int
  | At_least of int

let parse line =
  let cond = function
    | [ "if"; "acc"; "<"; y ] -> Below (Int.of_string y)
    | [ "if"; "acc"; ">"; y ] -> At_least (Int.of_string y + 1)
    | _ -> Always
  in
  match String.split line ~on:' ' with
  | "acc" :: "=" :: "acc" :: "+" :: x :: tl -> Add (Int.of_string x), cond tl
  | "acc" :: "=" :: x :: "-" :: "acc" :: tl -> Sub (Int.of_string x), cond tl
  | _ -> raise_s [%message "invalid line" line]
;;

let input = In_channel.read_lines "day11.in" |> List.map ~f:parse

let execute (op, cond) (pos, n) =
  let move pos =
    match op with
    | Add x -> pos + x, n
    | Sub x -> x + 1 - pos, -n
  in
  match cond with
  | Always -> [ move pos ]
  | Below y -> [ move (min pos y); max pos y, n ]
  | At_least y -> [ move (max pos y); min pos y, n ]
;;

let step changes instrs =
  changes
  |> List.concat_map ~f:(execute instrs)
  |> Int.Map.of_alist_reduce ~f:( + )
  |> Map.to_alist
;;

let traverse min max = List.fold input ~init:[ min, 1; max + 1, -1 ] ~f:step

let count changes =
  let%with.tilde pos, n = List.sum (module Int) changes in
  if pos <= 2026 then n else 0
;;

let reachable =
  let%with.tilde (Add x | Sub x), _ = List.sum (module Int) input in
  Int.abs x
;;

let part1 = traverse 2026 2026 |> List.hd_exn |> fst
let part2 = traverse (-2026 - reachable) (2026 + reachable) |> count
let () = print_endline [%string "Part 1 = %{part1#Int}, Part 2 = %{part2#Int}"]
