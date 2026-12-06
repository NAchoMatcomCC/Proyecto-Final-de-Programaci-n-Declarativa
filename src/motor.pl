% ==========================================================
% MODULO motor
% Motor de recomendacion: negacion, corte, aritmetica, razones,
% findall y setof.
% ==========================================================
:- module(motor, [
    recomendar/3, primera_recomendacion/3, recomendaciones_ordenadas/2,
    no_vista/2, bien_valorada/1, es_clasico/1, es_reciente/1,
    cabe_en_su_tiempo/2, clasificar_duracion/2, gusta_el_genero/2,
    razon/3

]).
:- use_module(conocimiento).

% ----------------------------------------------------------
% NEGACION (Conf. 4)
% Primero se genera el candidato y DESPUES se filtra con \+.
% ----------------------------------------------------------
no_vista(U, Peli) :-
    pelicula(Peli, _, _, _, _, _),
    \+ U ha_visto Peli.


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

es_clasico(Peli) :-
    anio(Peli, A),
    A < 1990.

es_reciente(Peli) :-
    anio(Peli, A),
    A >= 2010.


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


% ----------------------------------------------------------
% RAZONES DE RECOMENDACION
% razon(Usuario, Pelicula, Motivo)
% ----------------------------------------------------------
razon(U, Peli, genero(G)) :-
    Peli es_de_genero G,
    U le_gusta G.

razon(U, Peli, mismo_director_que(Otra)) :-
    U ha_visto Otra,
    Otra \= Peli,
    valoracion(U, Otra, N), N >= 4,          % exige una valoracion positiva real
    Peli dirigida_por D,
    Otra dirigida_por D.

razon(_, Peli, muy_bien_valorada) :-
    bien_valorada(Peli).

razon(_, Peli, clasico) :-
    es_clasico(Peli).

razon(_, Peli, reciente) :-
    es_reciente(Peli).

razon(U, Peli, duracion(Tipo)) :-
    cabe_en_su_tiempo(U, Peli),
    duracion(Peli, M),
    clasificar_duracion(M, Tipo).

% ----------------------------------------------------------
% RECOMENDACION
% Una pelicula se recomienda si: no la ha visto, es de un
% genero que le gusta y cabe en su tiempo disponible.
% Las razones se reunen con findall y se quitan repetidas.
% ----------------------------------------------------------
recomendar(U, Peli, Razones) :-
    usuario(U),
    no_vista(U, Peli),
    gusta_el_genero(U, Peli),
    cabe_en_su_tiempo(U, Peli),
    findall(R, razon(U, Peli, R), Rs),
    list_to_set(Rs, Razones).

% Solo la primera recomendacion (corte para no seguir buscando)
primera_recomendacion(U, Peli, Razones) :-
    recomendar(U, Peli, Razones),
    !.


% Recomendaciones de mejor a peor puntuacion.
% setof ordena los pares Puntuacion-Pelicula de menor a mayor
% y elimina repetidos; despues se invierte la lista.
recomendaciones_ordenadas(U, Lista) :-
    (   setof(S-P, R^( recomendar(U, P, R), puntuacion(P, S) ), Asc)
    ->  reverse(Asc, Desc),
        pairs_values(Desc, Lista)
    ;   Lista = []
    ).