% ==========================================================
% MODULO conocimiento
% Base de conocimiento (peliculas, usuarios, gustos, historial),
% operadores propios y actualizacion de la base de datos dinamica.
% ==========================================================
:- module(conocimiento, [
    % operadores propios: hay que EXPORTARLOS para que los modulos
    % que importan este archivo puedan leer 'ana le_gusta accion'
    op(700, xfx, le_gusta),
    op(700, xfx, ha_visto),
    op(700, xfx, es_de_genero),
    op(700, xfx, dirigida_por),
    op(700, xfx, tiene_tiempo_hasta),
    % datos
    pelicula/6, usuario/1, le_gusta/2, ha_visto/2,
    valoracion/3, tiene_tiempo_hasta/2,
    % relaciones derivadas
    es_de_genero/2, dirigida_por/2, anio/2, duracion/2, puntuacion/2,
    % actualizacion (assert/retract)
    registrar_vista/3, olvidar_vista/2, agregar_gusto/2, quitar_gusto/2,
    nuevo_usuario/2, genero_existente/1,
    % consultas con setof
    generos/1, peliculas_de_genero/2
    
]).

% ----------------------------------------------------------
% OPERADORES PROPIOS
% Deben declararse ANTES de usarlos en hechos y reglas.
% ----------------------------------------------------------
:- op(700, xfx, le_gusta).
:- op(700, xfx, ha_visto).
:- op(700, xfx, es_de_genero).
:- op(700, xfx, dirigida_por).
:- op(700, xfx, tiene_tiempo_hasta).


% ----------------------------------------------------------
% BASE DE DATOS DINAMICA
% ----------------------------------------------------------
:- dynamic usuario/1.
:- dynamic le_gusta/2.
:- dynamic ha_visto/2.
:- dynamic tiene_tiempo_hasta/2.
:- dynamic valoracion/3.      


% ----------------------------------------------------------
% BASE DE CONOCIMIENTO
% pelicula(Titulo, Genero, Director, Anio, Minutos, Puntuacion)
% ----------------------------------------------------------
pelicula(matrix,                     ciencia_ficcion, wachowski, 1999, 136, 8.7).
pelicula(inception,                  ciencia_ficcion, nolan,     2010, 148, 8.8).
pelicula(interstellar,               ciencia_ficcion, nolan,     2014, 169, 8.7).
pelicula(alien,                      ciencia_ficcion, scott,     1979, 117, 8.5).
pelicula(blade_runner,               ciencia_ficcion, scott,     1982, 117, 8.1).
pelicula(terminator_2,               ciencia_ficcion, cameron,   1991, 137, 8.6).
pelicula(avatar,                     ciencia_ficcion, cameron,   2009, 162, 7.9).

pelicula(el_padrino,                 drama,           coppola,   1972, 175, 9.2).
pelicula(el_padrino_2,               drama,           coppola,   1974, 202, 9.0).
pelicula(forrest_gump,               drama,           zemeckis,  1994, 142, 8.8).
pelicula(la_lista_de_schindler,      drama,           spielberg, 1993, 195, 9.0).
pelicula(cadena_perpetua,            drama,           darabont,  1994, 142, 9.3).

pelicula(pulp_fiction,               crimen,          tarantino, 1994, 154, 8.9).
pelicula(reservoir_dogs,             crimen,          tarantino, 1992,  99, 8.3).
pelicula(goodfellas,                 crimen,          scorsese,  1990, 145, 8.7).
pelicula(seven,                      crimen,          fincher,   1995, 127, 8.6).

pelicula(the_dark_knight,            accion,          nolan,     2008, 152, 9.0).
pelicula(gladiator,                  accion,          scott,     2000, 155, 8.5).
pelicula(mad_max_fury_road,          accion,          miller,    2015, 120, 8.1).
pelicula(die_hard,                   accion,          mctiernan, 1988, 132, 8.2).

pelicula(jurassic_park,              aventura,        spielberg, 1993, 127, 8.2).
pelicula(el_senor_de_los_anillos,    aventura,        jackson,   2001, 178, 8.9).
pelicula(indiana_jones,              aventura,        spielberg, 1981, 115, 8.4).

pelicula(toy_story,                  animacion,       lasseter,  1995,  81, 8.3).
pelicula(coco,                       animacion,       unkrich,   2017, 105, 8.4).
pelicula(el_viaje_de_chihiro,        animacion,       miyazaki,  2001, 125, 8.6).
pelicula(up,                         animacion,       docter,    2009,  96, 8.3).

pelicula(el_resplandor,              terror,          kubrick,   1980, 146, 8.4).
pelicula(get_out,                    terror,          peele,     2017, 104, 7.8).
pelicula(el_silencio_de_los_corderos,suspenso,        demme,     1991, 118, 8.6).


% ----------------------------------------------------------
% USUARIOS
% ----------------------------------------------------------
usuario(ana).
usuario(luis).
usuario(marta).
usuario(carlos).

% Gustos (usan el operador propio le_gusta)
ana    le_gusta ciencia_ficcion.
ana    le_gusta animacion.
luis   le_gusta accion.
luis   le_gusta crimen.
marta  le_gusta drama.
marta  le_gusta suspenso.
marta  le_gusta animacion.
carlos le_gusta terror.
carlos le_gusta aventura.
carlos le_gusta ciencia_ficcion.

% Peliculas ya vistas (operador propio ha_visto)
ana    ha_visto inception.
ana    ha_visto matrix.
ana    ha_visto toy_story.
luis   ha_visto pulp_fiction.
luis   ha_visto the_dark_knight.
marta  ha_visto forrest_gump.
marta  ha_visto el_padrino.
carlos ha_visto jurassic_park.
carlos ha_visto alien.

% Valoraciones iniciales: valoracion(Usuario, Pelicula, Nota 1..5)
valoracion(ana,    inception,     5).
valoracion(ana,    matrix,        4).
valoracion(ana,    toy_story,     5).
valoracion(luis,   pulp_fiction,  5).
valoracion(luis,   the_dark_knight, 4).
valoracion(marta,  forrest_gump,  5).
valoracion(marta,  el_padrino,    3).
valoracion(carlos, jurassic_park, 4).
valoracion(carlos, alien,         2).

% Tiempo maximo que cada usuario dispone, en minutos
ana    tiene_tiempo_hasta 170.
luis   tiene_tiempo_hasta 150.
marta  tiene_tiempo_hasta 200.
carlos tiene_tiempo_hasta 140.


% ----------------------------------------------------------
% RELACIONES DERIVADAS
% Permiten leer la base como lenguaje natural.
% ----------------------------------------------------------
Peli es_de_genero G   :- pelicula(Peli, G, _, _, _, _).
Peli dirigida_por D   :- pelicula(Peli, _, D, _, _, _).
anio(Peli, A)         :- pelicula(Peli, _, _, A, _, _).
duracion(Peli, M)     :- pelicula(Peli, _, _, _, M, _).
puntuacion(Peli, S)   :- pelicula(Peli, _, _, _, _, S).



% ----------------------------------------------------------
% ACTUALIZACION DE LA BASE DE DATOS
% ----------------------------------------------------------

% registrar_vista(+Usuario, +Pelicula, +Nota)
% Si ya la habia registrado, reemplaza la valoracion.
registrar_vista(U, Peli, Nota) :-
    usuario(U),
    pelicula(Peli, _, _, _, _, _),
    integer(Nota), between(1, 5, Nota),
    retractall(U ha_visto Peli),
    retractall(valoracion(U, Peli, _)),
    assertz(U ha_visto Peli),
    assertz(valoracion(U, Peli, Nota)).


olvidar_vista(U, Peli) :-
    retract(U ha_visto Peli),
    retractall(valoracion(U, Peli, _)).

agregar_gusto(U, G) :-
    usuario(U),
    genero_existente(G),
    \+ U le_gusta G,
    assertz(U le_gusta G).

quitar_gusto(U, G) :-
    retract(U le_gusta G),
    !.

nuevo_usuario(U, Minutos) :-
    atom(U),
    \+ usuario(U),
    integer(Minutos), Minutos > 0,
    assertz(usuario(U)),
    assertz(U tiene_tiempo_hasta Minutos).

genero_existente(G) :-
    pelicula(_, G, _, _, _, _),
    !.

% ----------------------------------------------------------
% CONSULTAS DE CATALOGO CON setof (Conf. 6: setof, ^)
% ----------------------------------------------------------

% Todos los generos, ordenados y sin repetir.
generos(Lista) :-
    setof(G, P^D^A^M^S^pelicula(P, G, D, A, M, S), Lista).

% Peliculas de un genero, ordenadas alfabeticamente.
peliculas_de_genero(G, Lista) :-
    setof(P, D^A^M^S^pelicula(P, G, D, A, M, S), Lista).
