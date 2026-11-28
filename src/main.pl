% ==========================================================
% MODULO main
% Menu por consola. Arrancar con:
%     swipl src/main.pl
%     ?- menu.
% ==========================================================
:- module(main, [menu/0]).

% Punto de entrada unico: reexporta el resto de los modulos (y los
% operadores propios), de modo que al cargar solo este archivo se
% puede consultar todo el sistema desde la consola.
:- reexport(conocimiento).
:- reexport(motor).
:- reexport(explicador).
:- reexport(metainterprete).


% ----------------------------------------------------------
% MENU POR CONSOLA
% Arrancar con:  ?- menu.
% ----------------------------------------------------------
menu :-
    writeln('=== Recomendador de peliculas ==='),
    (   pedir_usuario(U) -> bucle(U) ; true ).

pedir_usuario(U) :-
    write('Tu nombre: '), flush_output,
    leer_atomo(A),
    (   A == end_of_file -> fail
    ;   A == ''          -> pedir_usuario(U)
    ;   usuario(A)       -> U = A, format('Hola de nuevo, ~w.~n', [U])
    ;   format('~w es nuevo. ', [A]),
        write('Cuantos minutos maximos de pelicula toleras? [150]: '), flush_output,
        leer_numero(M, 150),
        nuevo_usuario(A, M),
        U = A,
        format('Usuario ~w creado.~n', [U])
    ).

bucle(U) :-
    mostrar_menu,
    leer_atomo(Op),
    (   Op == end_of_file -> true
    ;   Op == '6'         -> writeln('Hasta luego.')
    ;   ejecutar(Op, U),
        bucle(U)
    ).

mostrar_menu :-
    nl,
    writeln('1. Ver recomendaciones'),
    writeln('2. Registrar pelicula vista'),
    writeln('3. Explicar una recomendacion'),
    writeln('4. Ver / cambiar mis generos favoritos'),
    writeln('5. Ver catalogo por genero'),
    writeln('6. Salir'),
    write('Opcion: '), flush_output.

ejecutar('1', U) :- !,
    recomendaciones_ordenadas(U, Lista),
    (   Lista == []
    ->  writeln('No hay recomendaciones por ahora.')
    ;   writeln('Recomendaciones (de mejor a peor puntuacion):'),
        forall(( nth1(I, Lista, P), puntuacion(P, S), titulo(P, T) ),
               format('  ~d. ~w (~1f)~n', [I, T, S]))
    ).
ejecutar('2', U) :- !,
    write('Titulo (ej. el padrino): '), flush_output,
    leer_atomo(P),
    (   pelicula(P, _, _, _, _, _)
    ->  write('Tu nota del 1 al 5 [4]: '), flush_output,
        leer_numero(N, 4),
        (   registrar_vista(U, P, N)
        ->  titulo(P, T), format('Registrada: ~w con nota ~d.~n', [T, N])
        ;   writeln('La nota debe estar entre 1 y 5.')
        )
    ;   writeln('Esa pelicula no esta en el catalogo (opcion 5 para verla).')
    ).
ejecutar('3', U) :- !,
    write('Titulo de la pelicula: '), flush_output,
    leer_atomo(P),
    (   pelicula(P, _, _, _, _, _)
    ->  explicar(U, P)
    ;   writeln('Esa pelicula no esta en el catalogo (opcion 5 para verla).')
    ).
ejecutar('4', U) :- !,
    findall(G, U le_gusta G, Gs),
    format('Tus generos: ~w~n', [Gs]),
    generos(Todos),
    format('Disponibles: ~w~n', [Todos]),
    write('Genero a agregar o quitar (Enter para volver): '), flush_output,
    leer_atomo(G),
    (   ( G == '' ; G == end_of_file ) -> true
    ;   U le_gusta G -> quitar_gusto(U, G), format('Quitado: ~w.~n', [G])
    ;   agregar_gusto(U, G) -> format('Agregado: ~w.~n', [G])
    ;   writeln('Genero no valido.')
    ).
ejecutar('5', _) :- !,
    generos(Gs),
    forall(member(G, Gs),
           ( peliculas_de_genero(G, Ps),
             format('~w: ~w~n', [G, Ps]) )).
ejecutar(_, _) :-
    writeln('Opcion no valida.').

% ----------------------------------------------------------
% ENTRADA POR CONSOLA
% Convierte "El Padrino" en el atomo el_padrino.
% Devuelve end_of_file si se cierra la entrada.
% ----------------------------------------------------------
leer_atomo(A) :-
    read_line_to_string(user_input, S),
    (   S == end_of_file
    ->  A = end_of_file
    ;   string_lower(S, L),
        split_string(L, " ", " ", Partes0),
        exclude(==(""), Partes0, Partes),
        atomic_list_concat(Partes, '_', A)
    ).

leer_numero(N, Defecto) :-
    leer_atomo(A),
    (   ( A == '' ; A == end_of_file ) -> N = Defecto
    ;   atom_number(A, X), integer(X) -> N = X
    ;   write('Escribe un numero entero: '), flush_output,
        leer_numero(N, Defecto)
    ).
