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

recomendar(U, Peli, Razones) :-
    usuario(U),
    Peli es_de_genero G,
    U le_gusta G,
    Razones = [genero(G)].