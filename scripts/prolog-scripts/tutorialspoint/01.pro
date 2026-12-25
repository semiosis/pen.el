#!/usr/bin/env swipl

% initialization(:Goal, +When)
:- initialization(mainf, main).

mainf() :-
    write('Hello World').

% :- initialization(:Goal)
% # :- initialization(main).

