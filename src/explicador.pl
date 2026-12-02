% ==========================================================
% MODULO explicador
% Convierte las razones (terminos Prolog) en texto.
% Metaprogramacion con =.. y functor/3.
% ==========================================================
:- module(explicador, [
    titulo/2, texto_razon/2, nombre_razon/2, tipos_de_razon/2, explicar/2
]).
:- use_module(conocimiento).
:- use_module(motor).

% ----------------------------------------------------------
% EXPLICACIONES (Conf. 6: metaprogramacion)
% Cada razon (un termino Prolog) se convierte en texto.
% ----------------------------------------------------------
titulo(Peli, Titulo) :-
    atomic_list_concat(Partes, '_', Peli),
    atomic_list_concat(Partes, ' ', Titulo).

texto_razon(genero(G), T) :- !,
    titulo(G, GT),
    format(atom(T), 'es de ~w, un genero que te gusta', [GT]).
texto_razon(mismo_director_que(O), T) :- !,
    titulo(O, OT),
    format(atom(T), 'tiene el mismo director que ~w, que viste y valoraste bien', [OT]).
texto_razon(muy_bien_valorada, 'tiene una puntuacion alta (8.5 o mas)') :- !.
texto_razon(clasico, 'es un clasico (anterior a 1990)') :- !.
texto_razon(reciente, 'es reciente (2010 o posterior)') :- !.
texto_razon(duracion(corta), 'es corta (menos de 100 minutos) y cabe en tu tiempo') :- !.
texto_razon(duracion(media), 'dura entre 100 y 150 minutos y cabe en tu tiempo') :- !.
texto_razon(duracion(larga), 'es larga, pero aun cabe en tu tiempo') :- !.

% Clausula generica (metaprogramacion, Conf. 6): si aparece un tipo de
% razon sin texto propio, se descompone el termino con =.. y se arma una
% frase con su nombre y sus argumentos. Los cortes anteriores hacen que
% solo se llegue aqui cuando ninguna clausula especifica aplica.
texto_razon(Razon, Texto) :-
    Razon =.. [Nombre | Args],
    atomic_list_concat(Partes, '_', Nombre),
    atomic_list_concat(Partes, ' ', NombreLegible),
    (   Args == []
    ->  format(atom(Texto), 'cumple el criterio ~w', [NombreLegible])
    ;   atomic_list_concat(Args, ', ', ArgsTxt),
        format(atom(Texto), 'cumple el criterio ~w (~w)', [NombreLegible, ArgsTxt])
    ).

% nombre_razon(+Razon, -Nombre): functor/3 separa el nombre del termino.
nombre_razon(Razon, Nombre) :-
    functor(Razon, Nombre, _).

% Resumen de los tipos de criterio que se cumplieron, sin repetir.
tipos_de_razon(Razones, Tipos) :-
    maplist(nombre_razon, Razones, Nombres),
    list_to_set(Nombres, Tipos).

explicar(U, Peli) :-
    titulo(Peli, T),
    (   recomendar(U, Peli, Razones)
    ->  format('Te recomiendo ~w porque:~n', [T]),
        forall(member(R, Razones),
               ( texto_razon(R, Txt), format('  - ~w~n', [Txt]) )),
        tipos_de_razon(Razones, Tipos),
        length(Tipos, NTipos),
        format('(~d criterios distintos: ~w)~n', [NTipos, Tipos])
    ;   format('~w no se recomienda a ~w (ya la vio, no es de sus generos o no cabe en su tiempo).~n',
               [T, U])
    ).
