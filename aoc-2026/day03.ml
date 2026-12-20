open Core

let input =
  In_channel.read_all "day03.in"
  |> String.strip
  |> String.split_lines
  |> Array.of_list_map ~f:(fun row ->
    String.to_array row |> Array.map ~f:(Char.equal '#'))
;;

let width = Array.length input
let is_filled (x, y) = 0 <= x && x < width && 0 <= y && y < width && input.(x).(y)

let count_squares ~tilted =
  let candidates =
    let open Sequence.Let_syntax in
    let%bind x = Sequence.range 0 width in
    let%bind y = Sequence.range 0 width in
    let%bind a = Sequence.range 1 width in
    let%bind b = if tilted then Sequence.range 0 width else return 0 in
    return [ x, y; x + a, y + b; x + b, y - a; x + a + b, y + b - a ]
  in
  Sequence.count candidates ~f:(List.for_all ~f:is_filled)
;;

let part1 = count_squares ~tilted:false
let part2 = count_squares ~tilted:true
let () = print_endline [%string "Part 1 = %{part1#Int}, Part 2 = %{part2#Int}"]
