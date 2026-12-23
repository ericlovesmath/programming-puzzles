:- use_module(library(clpq)).
:- use_module(library(strings)).
:- initialization(main, main).

main :-
    read_file_to_string("day07.in", Input, []),
    string_lines(Input, Lines),
    maplist(add_line(Locs), Lines),
    show("Part 1", "SHOVEL", Locs),
    show("Part 2", "X", Locs).

add_line(Locs, Line) :-
    split_string(Line, " ,", "", Strings),
    maplist(word, Strings, Words),
    fact(Words, Locs).

word(String, Number) :- number_string(Number, String), !.
word(String, String).

fact([A, "is", "at", X, Y], Locs) :-
    loc(A, AX, AY, Locs),
    { AX = X, AY = Y }.

fact([A, "is", DX, DY, "from", B], Locs) :-
    loc(A, AX, AY, Locs),
    loc(B, BX, BY, Locs),
    { AX = BX + DX, AY = BY + DY }.

fact([M, "is", "between", A, "and", B], Locs) :-
    loc(M, MX, MY, Locs),
    loc(A, AX, AY, Locs),
    loc(B, BX, BY, Locs),
    { 2*MX = AX + BX, 2*MY = AY + BY }.

loc(Name, X, Y, Locs) :- memberchk(loc(Name, X, Y), Locs).

% Print loc
show(Part, Name, Locs) :-
    loc(Name, X, Y, Locs),
    format("~w = ~w,~w~n", [Part, X, Y]).
