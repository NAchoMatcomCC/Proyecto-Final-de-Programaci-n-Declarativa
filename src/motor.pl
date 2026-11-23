:- module(motor, [recomendar/3]).
:- use_module(conocimiento).

Peli es_de_genero G :- pelicula(Peli, G, _, _, _, _).

recomendar(U, Peli, Razones) :-
    usuario(U),
    Peli es_de_genero G,
    U le_gusta G,
    Razones = [genero(G)].