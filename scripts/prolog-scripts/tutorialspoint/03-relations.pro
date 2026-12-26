#!/usr/bin/env swipl

%% https://www.tutorialspoint.com/prolog/prolog_relations.htm

parent(sudip, piyush).
parent(sudip, raj).
male(piyush).
male(raj).

brother(X,Y) :- parent(Z,X), parent(Z,Y), male(X), X \= Y.
brothers(X,Y) :- parent(Z,X), parent(Z,Y), male(X), male(Y), X \= Y.

