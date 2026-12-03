#!/usr/bin/env swipl

%% sp +/"^initialization(:Goal, +When)" "/tmp/ZNVxrT."
:- initialization(main, main).

main(Argv) :-
    echo(Argv).

%% ?- echo(["Hello", "world"]).

echo([]) :- nl.
echo([Last]) :- !,
    write(Last), nl.
echo([H|T]) :-
    write(H), write(' '),
    echo(T).
