% ==========================================================
% MODULO motor
% Motor de recomendacion: negacion, corte, aritmetica, razones,
% findall y setof.
% ==========================================================
:- module(motor, [
    recomendar/3, bien_valorada/1, 
    cabe_en_su_tiempo/2, clasificar_duracion/2, 
    gusta_el_genero/2
]).
:- use_module(conocimiento).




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