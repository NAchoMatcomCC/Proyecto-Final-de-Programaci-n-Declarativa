% ==========================================================
% MODULO metainterprete
% Meta-interprete de Prolog con traza del arbol SLD.
%
% Un interprete de Prolog escrito en Prolog. Resuelve un objetivo
% buscando sus clausulas con clause/2 y muestra cada paso:
%   Llamada : se intenta resolver el objetivo
%   Exito   : se resolvio (con las variables ya ligadas)
%   Falla   : se agotaron las alternativas
% La sangria indica la profundidad en el arbol de derivacion.
%
% Como el programa esta repartido en modulos, el objetivo llega
% calificado (Modulo:Meta). Para cada predicado se busca el modulo
% donde esta DEFINIDO (puede estar importado) y sus clausulas se
% resuelven dentro de ese modulo.
%
% Limitacion: el corte solo se trata bien al final de una clausula,
% que es donde aparece en este programa.
% ==========================================================
:- module(metainterprete, [solve/2, traza/1, trazar_recomendacion/2]).
:- use_module(conocimiento).   % carga los operadores propios que usa la traza al imprimir
:- use_module(motor).

:- meta_predicate solve(0, +), traza(0).

% Modulos del proyecto cuyas clausulas se recorren con clause/2.
% Los predicados de bibliotecas (lists, apply...) se ejecutan tal cual.
modulo_del_proyecto(user).
modulo_del_proyecto(conocimiento).
modulo_del_proyecto(motor).
modulo_del_proyecto(explicador).
modulo_del_proyecto(main).

traza(Meta) :-
    solve(Meta, 0).

trazar_recomendacion(U, Peli) :-
    traza(recomendar(U, Peli, _)).

solve(M:Meta, Nivel) :-
    escribir_paso(Nivel, 'Llamada', Meta),
    (   resolver(M, Meta, Nivel),
        escribir_paso(Nivel, 'Exito  ', Meta)
    ;   escribir_paso(Nivel, 'Falla  ', Meta),
        fail
    ).

% Casos especiales que el interprete controla por si mismo
resolver(_, true, _) :- !.
resolver(M, \+ G, Nivel) :- !,                 % negacion como fracaso
    N1 is Nivel + 1,
    \+ solve(M:G, N1).
resolver(M, findall(T, G, L), Nivel) :- !,     % todas las soluciones
    N1 is Nivel + 1,
    findall(T, solve(M:G, N1), L).
% Predicados del proyecto: se busca una clausula y se resuelve su cuerpo
resolver(M, Meta, Nivel) :-
    modulo_de_definicion(M, Meta, DM), !,
    N1 is Nivel + 1,
    clause(DM:Meta, Cuerpo),
    cuerpo(DM, Cuerpo, N1, Corte),
    (   Corte == corte -> ! ; true ).
% Predicados predefinidos (aritmetica, format, list_to_set...): se ejecutan
resolver(M, Meta, _) :-
    call(M:Meta).

cuerpo(_, true, _, _) :- !.
cuerpo(_, !, _, corte) :- !.
cuerpo(DM, (A, B), Nivel, Corte) :- !,
    cuerpo(DM, A, Nivel, Corte),
    cuerpo(DM, B, Nivel, Corte).
cuerpo(DM, Meta, Nivel, _) :-
    solve(DM:Meta, Nivel).

% modulo_de_definicion(+Contexto, +Meta, -Modulo)
% Tiene exito si Meta es un predicado definido por el proyecto y
% devuelve el modulo donde realmente esta definido.
modulo_de_definicion(M, Meta, DM) :-
    callable(Meta),
    predicate_property(M:Meta, defined),
    \+ predicate_property(M:Meta, built_in),
    (   predicate_property(M:Meta, imported_from(Origen))
    ->  DM = Origen
    ;   DM = M
    ),
    modulo_del_proyecto(DM).

escribir_paso(Nivel, Etiqueta, Meta) :-
    Espacios is Nivel * 2,
    \+ \+ ( numbervars(Meta, 0, _),
            format('~*c~w ~W~n', [Espacios, 32, Etiqueta, Meta,
                                  [quoted(false), numbervars(true),
                                   module(conocimiento)]]) ).
