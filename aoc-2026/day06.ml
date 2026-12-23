open Core
open List.Let_syntax

let graph =
  (let%bind row = In_channel.read_lines "day06.in" in
   let src, dsts = String.lsplit2_exn row ~on:'-' in
   let%bind dst = String.split dsts ~on:',' in
   [ src, dst; dst, src ])
  |> String.Map.of_alist_multi
  |> Map.map ~f:String.Set.of_list
;;

(** BFS *)
let layers start =
  let neighbors lights =
    Set.to_list lights |> List.map ~f:(Map.find_exn graph) |> String.Set.union_list
  in
  let rec go seen layer =
    if Set.is_empty layer
    then []
    else (
      let seen = Set.union seen layer in
      layer :: go seen (Set.diff (neighbors layer) seen))
  in
  go String.Set.empty start
;;

let part1 =
  Map.filter graph ~f:(fun ns -> Set.length ns < 4)
  |> Map.key_set
  |> layers
  |> List.last_exn
  |> Set.choose_exn
;;

let anchors = [ "1", (47, 30); "2", (29, 59); "3", (56, 35) ]
let layers_from id = layers (String.Set.singleton id)
let manhattan (x1, y1) (x2, y2) = Int.abs (x1 - x2) + Int.abs (y1 - y2)
let steps a b = layers_from a |> List.findi_exn ~f:(fun _ -> Fn.flip Set.mem b) |> fst

let ring (x, y) d =
  let%bind i = List.range 0 d in
  let j = d - i in
  [ x + i, y + j; x + j, y - i; x - i, y - j; x - j, y + i ]
;;

(** Add corner of their bounding box too because for some reason 3 points was ambigious *)
let corner =
  let pos = List.map anchors ~f:snd |> List.reduce_exn ~f:(Tuple2.map2 ~f:Int.max) in
  let id =
    anchors
    |> List.map ~f:(fun (id, p) -> List.nth_exn (layers_from id) (manhattan p pos))
    |> List.reduce_exn ~f:Set.inter
    |> Set.choose_exn
  in
  id, pos
;;

let part2 =
  let inter a b = List.filter a ~f:(List.mem b ~equal:[%equal: int * int]) in
  let x, y =
    corner :: anchors
    |> List.map ~f:(fun (id, pos) -> ring pos (steps "2026" id))
    |> List.reduce_exn ~f:inter
    |> List.hd_exn
  in
  [%string "%{x#Int},%{y#Int}"]
;;

let () = print_endline [%string "Part 1 = %{part1}, Part 2 = %{part2}"]
