open Core

type button =
  | Append of int
  | Multiply of int
  | Divide of int
  | Replace of char * char
  | Octal
  | Backspace

let button_of_string str =
  let digit c = Char.to_int c - Char.to_int '0' in
  match String.to_list str with
  | [ '['; d; ']' ] -> Append (digit d)
  | [ '['; '*'; d; ']' ] -> Multiply (digit d)
  | [ '['; '/'; d; ']' ] -> Divide (digit d)
  | [ '['; a; '-'; '>'; b; ']' ] -> Replace (a, b)
  | [ '['; 'o'; 'c'; 't'; ']' ] -> Octal
  | [ '['; 'b'; 'k'; 's'; 'p'; ']' ] -> Backspace
  | _ -> raise_s [%message "invalid button" str]
;;

let push num = function
  | Append d -> (num * 10) + d
  | Multiply d -> num * d
  | Divide d -> num / d
  | Replace (a, b) ->
    Int.to_string num |> String.tr ~target:a ~replacement:b |> Int.of_string
  | Octal -> Printf.sprintf "%o" num |> Int.of_string
  | Backspace -> num / 10
;;

let input =
  In_channel.read_all "day05.in"
  |> String.strip
  |> String.split_on_chars ~on:[ ' ' ]
  |> List.map ~f:button_of_string
;;

let part1 =
  [ []; [ input ]; [ input; input ]; [ input; input; input ] ]
  |> List.concat_map ~f:List.all
  |> List.map ~f:(List.fold_left ~init:0 ~f:push)
  |> Int.Set.of_list
  |> Set.sum (module Int) ~f:Fn.id
;;

let part2 =
  let rec visit seen n =
    if n >= 10_000 || Set.mem seen n
    then seen
    else List.fold input ~init:(Set.add seen n) ~f:(fun seen b -> visit seen (push n b))
  in
  visit Int.Set.empty 0 |> Set.sum (module Int) ~f:Fn.id
;;

let () = print_endline [%string "Part 1 = %{part1#Int}, Part 2 = %{part2#Int}"]
