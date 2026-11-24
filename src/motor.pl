:- module(motor, [recomendar/3]).
:- use_module(conocimiento).

% ----------------------------------------------------------
% RELACIONES DERIVADAS
% Permiten leer la base como lenguaje natural.
% ----------------------------------------------------------
Peli es_de_genero G   :- pelicula(Peli, G, _, _, _, _).
duracion(Peli, M)     :- pelicula(Peli, _, _, _, M, _).
puntuacion(Peli, S)   :- pelicula(Peli, _, _, _, _, S).


% ----------------------------------------------------------
% ARITMETICA
% ----------------------------------------------------------
bien_valorada(Peli) :-
    puntuacion(Peli, S),
    S >= 8.5.

cabe_en_su_tiempo(U, Peli) :-
    U tiene_tiempo_hasta Max,
    duracion(Peli, M),
    M =< Max.


% ----------------------------------------------------------
% CORTE
% Cortes que hacen exclusivas las alternativas: en cuanto una
% condicion se cumple, no se prueban las siguientes.
% ----------------------------------------------------------
clasificar_duracion(M, corta) :- M < 100, !.
clasificar_duracion(M, media) :- M < 150, !.
clasificar_duracion(_, larga).


% Corte "verde": no cambia el resultado. Con estos datos cada pelicula
% tiene un solo genero, asi que no hay soluciones repetidas que podar;

gusta_el_genero(U, Peli) :-
    Peli es_de_genero G,
    U le_gusta G,
    !.


recomendar(U, Peli, Razones) :-
    usuario(U),
    Peli es_de_genero G,
    U le_gusta G,
    Razones = [genero(G)].