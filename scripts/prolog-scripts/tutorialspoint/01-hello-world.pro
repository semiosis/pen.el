#!/usr/bin/env swipl

%% https://www.tutorialspoint.com/prolog/prolog_hello_world.htm

% initialization(:Goal, +When)
:- initialization(mainf, main).

mainf() :-
    write('Hello World').

% :- initialization(:Goal)
% # :- initialization(main).

%% Compile then run the code using consult command −
%% consult('hello_world.pl').
