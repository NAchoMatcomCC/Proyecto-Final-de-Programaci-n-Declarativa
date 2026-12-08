% ==========================================================
% CASOS DE PRUEBA - Recomendador de peliculas
% Ejecutar desde la raiz del proyecto:
%     swipl -q -g correr_pruebas -t halt tests/pruebas.pl
% Cada prueba imprime OK o FALLO y, al final, un resumen.
% ==========================================================
:- use_module('../src/conocimiento').
:- use_module('../src/motor').
:- use_module('../src/explicador').
:- use_module('../src/metainterprete').
:- dynamic resultado/1.

prueba(Nombre, Meta) :-
    (   catch(Meta, _, fail)
    ->  format('OK     ~w~n', [Nombre]), assertz(resultado(ok))
    ;   format('FALLO  ~w~n', [Nombre]), assertz(resultado(fallo))
    ).

correr_pruebas :-
    % --- Hechos, reglas y operadores (Conf. 1, 2, 5) ---
    prueba('T01 operador le_gusta consulta un hecho',        ana le_gusta ciencia_ficcion),
    prueba('T02 operador es_de_genero con variable',         (coco es_de_genero G1, G1 == animacion)),
    prueba('T03 dirigida_por devuelve las 3 de nolan',
           (findall(P, P dirigida_por nolan, L3), msort(L3, [inception,interstellar,the_dark_knight]))),
    % --- Negacion (Conf. 4) ---
    prueba('T04 no_vista excluye lo ya visto',               \+ no_vista(ana, matrix)),
    prueba('T05 no_vista incluye lo no visto',               no_vista(ana, interstellar)),
    % --- Aritmetica (Conf. 5) ---
    prueba('T06 bien_valorada acepta 9.2',                   bien_valorada(el_padrino)),
    prueba('T07 bien_valorada rechaza 7.8',                  \+ bien_valorada(get_out)),
    prueba('T08 es_clasico (1979) y no es_reciente',         (es_clasico(alien), \+ es_reciente(alien))),
    prueba('T09 cabe_en_su_tiempo respeta el limite',        (cabe_en_su_tiempo(ana, interstellar), \+ cabe_en_su_tiempo(luis, interstellar))),
    % --- Corte (Conf. 4) ---
    prueba('T10 clasificar_duracion corta/media/larga',
           (clasificar_duracion(81, corta), clasificar_duracion(120, media), clasificar_duracion(175, larga))),
    prueba('T11 clasificar_duracion da una sola solucion',
           (findall(T, clasificar_duracion(90, T), [corta]))),
    prueba('T12 primera_recomendacion da una sola respuesta',
           (findall(P, primera_recomendacion(ana, P, _), [_]))),
    % --- Recomendar (Conf. 4 y 6) ---
    prueba('T13 recomendar(ana) no incluye vistas',
           \+ ( recomendar(ana, P, _), member(P, [inception, matrix, toy_story]) )),
    prueba('T14 interstellar para ana: razon mismo director',
           ( recomendar(ana, interstellar, R14), memberchk(mismo_director_que(inception), R14) )),
    prueba('T15 alien valorada con 2: no genera mismo director',
           \+ ( recomendar(carlos, blade_runner, R15), memberchk(mismo_director_que(_), R15) )),
    prueba('T16 las razones no tienen repetidos',
           forall(recomendar(ana, _, Rs), is_set(Rs))),
    prueba('T17 setof devuelve la lista ordenada por puntuacion',
           ( recomendaciones_ordenadas(ana, [Primera|_]), Primera == interstellar )),
    prueba('T18 generos/1 devuelve 8 generos ordenados',
           ( generos(Gs), length(Gs, 8), msort(Gs, Gs) )),
    prueba('T19 peliculas_de_genero(animacion)',
           ( peliculas_de_genero(animacion, [coco,el_viaje_de_chihiro,toy_story,up]) )),
    % --- Base de datos dinamica (Conf. 6) ---
    prueba('T20 registrar_vista agrega ha_visto y valoracion',
           ( registrar_vista(ana, interstellar, 5), ana ha_visto interstellar, valoracion(ana, interstellar, 5) )),
    prueba('T21 tras registrar, ya no se recomienda',
           \+ recomendar(ana, interstellar, _)),
    prueba('T22 registrar dos veces no duplica',
           ( registrar_vista(ana, interstellar, 3), findall(N, valoracion(ana, interstellar, N), [3]) )),
    prueba('T23 registrar con nota invalida falla',
           \+ registrar_vista(ana, coco, 9)),
    prueba('T24 registrar pelicula inexistente falla',
           \+ registrar_vista(ana, no_existe, 3)),
    prueba('T25 olvidar_vista revierte el registro',
           ( olvidar_vista(ana, interstellar), \+ ana ha_visto interstellar, recomendar(ana, interstellar, _) )),
    prueba('T26 agregar_gusto y quitar_gusto',
           ( agregar_gusto(luis, aventura), luis le_gusta aventura,
             quitar_gusto(luis, aventura), \+ luis le_gusta aventura )),
    prueba('T27 agregar_gusto rechaza genero inexistente',
           \+ agregar_gusto(luis, western)),
    prueba('T28 nuevo_usuario crea usuario nuevo',
           ( nuevo_usuario(sofia, 120), usuario(sofia), sofia tiene_tiempo_hasta 120 )),
    prueba('T29 nuevo_usuario rechaza uno ya existente',
           \+ nuevo_usuario(ana, 100)),
    % --- Explicaciones (Conf. 6) ---
    prueba('T30 explicar imprime texto para una recomendada',
           ( with_output_to(string(S30), explicar(ana, alien)), sub_string(S30, _, _, _, "Te recomiendo") )),
    prueba('T31 explicar avisa cuando no se recomienda',
           ( with_output_to(string(S31), explicar(ana, matrix)), sub_string(S31, _, _, _, "no se recomienda") )),
    % --- Correccion de mismo_director_que ---
    prueba('T32 mismo_director exige valoracion positiva (sin nota no cuenta)',
           setup_call_cleanup(
               assertz(ana ha_visto alien),
               \+ razon(ana, blade_runner, mismo_director_que(alien)),
               retract(ana ha_visto alien))),
    prueba('T33 mismo_director sigue funcionando con nota >= 4',
           razon(ana, interstellar, mismo_director_que(inception))),
    % --- Metaprogramacion: =.. y functor/3 (Conf. 6) ---
    prueba('T34 texto_razon da una sola solucion para razones conocidas',
           ( findall(T, texto_razon(genero(accion), T), [_]),
             findall(T2, texto_razon(clasico, T2), [_]) )),
    prueba('T35 texto_razon generico para un criterio sin texto propio',
           ( texto_razon(criterio_nuevo(a, b), T35), T35 == 'cumple el criterio criterio nuevo (a, b)' )),
    prueba('T36 nombre_razon y tipos_de_razon usan functor/3',
           ( nombre_razon(duracion(larga), duracion),
             tipos_de_razon([genero(a), genero(b), clasico], [genero, clasico]) )),
    % --- Meta-interprete con traza (Conf. 6 y 3) ---
    prueba('T37 solve da la misma respuesta que ejecutar directamente',
           ( with_output_to(string(_), solve(recomendar(luis, reservoir_dogs, RS), 0)),
             recomendar(luis, reservoir_dogs, RD), RS == RD )),
    prueba('T38 solve respeta el corte de clasificar_duracion',
           ( with_output_to(string(_), findall(T38, solve(clasificar_duracion(90, T38), 0), [corta])) )),
    prueba('T39 solve maneja la negacion (no_vista)',
           ( with_output_to(string(_), ( solve(no_vista(ana, interstellar), 0), \+ solve(no_vista(ana, matrix), 0) )) )),
    prueba('T40 la traza muestra Llamada, Exito y sangria',
           ( with_output_to(string(S40), traza(gusta_el_genero(luis, reservoir_dogs))),
             sub_string(S40, _, _, _, "Llamada"), sub_string(S40, _, _, _, "Exito"),
             sub_string(S40, _, _, _, "\n  Llamada") )),
    prueba('T41 trazar_recomendacion falla si no se recomienda',
           with_output_to(string(_), \+ trazar_recomendacion(ana, matrix))),
    resumen.

resumen :-
    aggregate_all(count, resultado(ok), O),
    aggregate_all(count, resultado(fallo), F),
    T is O + F,
    format('~nResumen: ~d de ~d pruebas correctas, ~d fallos.~n', [O, T, F]).
