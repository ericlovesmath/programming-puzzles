open Core
open List.Let_syntax

module Point = struct
  type t = int * int

  include Tuple.Comparable (Int) (Int)

  let ( + ) (r1, c1) (r2, c2) = r1 + r2, c1 + c2
  let up, down, left, right = (-1, 0), (1, 0), (0, -1), (0, 1)
  let all_sides = [ up; down; left; right ]
end

module Edges = struct
  let empty = Point.Map.empty
  let key pos side = Point.(pos + pos + side)

  let sides state (edges : bool Point.Map.t) pos =
    List.filter Point.all_sides ~f:(fun side ->
      [%equal: bool option] (Map.find edges (key pos side)) (Some state))
  ;;

  let on = sides true
  let off = sides false

  let learn edges facts =
    let new_facts =
      let%bind pos, (sides, state) = facts in
      let%bind side = sides in
      return (key pos side, state)
    in
    Point.Map.of_alist_reduce (Map.to_alist edges @ new_facts) ~f:Fn.const
  ;;
end

open Edges

let pipes =
  Point.
    [ '|', [ up; down ], 2
    ; '-', [ left; right ], 3
    ; 'F', [ down; right ], 5
    ; '7', [ down; left ], 7
    ; 'L', [ up; right ], 11
    ; 'J', [ up; left ], 13
    ; '#', [], 0
    ]
;;

let board =
  let lines = In_channel.read_lines "day09.in" in
  let border = String.map (List.hd_exn lines) ~f:(Fn.const '#') in
  List.concat_mapi
    ((border :: lines) @ [ border ])
    ~f:(fun r line ->
      String.to_list [%string "#%{line}#"] |> List.mapi ~f:(fun c tile -> (r, c), tile))
;;

let given =
  let%bind pos, tile = board in
  let%bind pipe, sides, _ = pipes in
  if Char.(pipe = tile) then [ pos, (sides, true); pos, (Point.all_sides, false) ] else []
;;

let two_sides edges pos =
  match on edges pos, off edges pos with
  | [ _; _ ], _ -> [ Point.all_sides, false ]
  | _, [ _; _ ] -> [ Point.all_sides, true ]
  | _ -> []
;;

let loop_length = List.count board ~f:(fun (_, tile) -> Char.(tile <> '#'))

let one_loop edges pos =
  let connected pos = on edges pos >>| Point.( + ) pos in
  let rec walk from pos length =
    match List.filter (connected pos) ~f:(Fn.non (Point.equal from)) with
    | [ next ] -> walk pos next (length + 1)
    | _ -> pos, length
  in
  match connected pos, walk pos pos 1 with
  | [ _ ], (far_end, length) when length < loop_length ->
    let closes_loop side = Point.(pos + side = far_end) in
    [ List.filter Point.all_sides ~f:closes_loop, false ]
  | _ -> []
;;

let rec deduce rules edges =
  let facts =
    let%bind pos, _ = board in
    let%bind rule = rules in
    let%bind fact = rule edges pos in
    return (pos, fact)
  in
  let next = learn edges facts in
  if Map.length next = Map.length edges then edges else deduce rules next
;;

let total_time edges =
  let%with.tilde ((r, c) as pos), _ = List.sum (module Int) board in
  let connected = on edges pos in
  let%with.tilde _, sides, time = List.sum (module Int) pipes in
  if [%equal: Point.t list] sides connected then time * (r + (1000 * (c - 1))) else 0
;;

let solve rules = learn empty given |> deduce rules |> total_time
let part1 = solve [ two_sides ]
let part2 = solve [ two_sides; one_loop ]
let () = print_endline [%string "Part 1 = %{part1#Int}, Part 2 = %{part2#Int}"]
