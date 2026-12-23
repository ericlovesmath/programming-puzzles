:- table cross/4, size/1, walk(_, _, _, min).
:- dynamic rooms/3, walls/3.
:- initialization(main, main).

main :-
    read_file_to_string("day12.in", Input, []),
    atomic_list_concat(Rooms, '\n\n\n', Input),
    maplist(parse, Rooms),
    cross(10-'T', -1, 1, Steps),
    Answer is Steps - 1,
    writeln(Answer).

parse(Text) :-
    atomic_list_concat([Header, Rooms, Walls], '\n\n', Text),
    atomic_list_concat([_, Name, _], '"', Header),
    forall(char_at(Rooms, Pos, Char), assertz(rooms(Name, Pos, Char))),
    forall(char_at(Walls, Pos, Char), assertz(walls(Name, Pos, Char))).

% Positions are 100*Y + X, using odd X and Y so doors fit in between
char_at(Text, Pos, Char) :-
    atomic_list_concat(Rows, '\n', Text),
    nth0(R, Rows, Row),
    sub_atom(Row, C, 1, _, Char),
    Pos is 101 + 200*R + 2*C.

% Left Right Up Down
side(-1).
side(1).
side(-100).
side(100).

% Level 1 is drawn with walls and floor, higher levels with rooms
tile(1-Name, Pos, 0-Char) :- walls(Name, Pos, Char).
tile(Level-Name, Pos, Below-Char) :-
    Level > 1,
    Below is Level - 1,
    rooms(Name, Pos, Char).

% Steps to cross a room
cross(0-'.', _, To, 1) :- side(To).
cross(Room, From, To, Steps) :-
    door(From, Start),
    walk(Room, Start, End, Steps),
    door(To, End).

% Steps between two doors
walk(_, Door, Door, 0).
walk(Room, Start, End, Steps) :-
    walk(Room, Start, Door, Steps0),
    side(From),
    plus(Pos, From, Door),
    tile(Room, Pos, Tile),
    cross(Tile, From, To, Steps1),
    plus(Pos, To, End),
    Steps is Steps0 + Steps1.

% The middle door on each side of a room
door(Side, Door) :- side(Side), size(N), Door is 101*N + N*Side.

size(N) :- aggregate_all(count, (walls('T', Pos, _), Pos < 200), N).
