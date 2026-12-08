# Sistema experto recomendador de peliculas en Prolog

Proyecto final de **Programacion Declarativa**. Un sistema experto en SWI-Prolog
que recomienda peliculas segun los gustos, el historial y el tiempo disponible de
cada usuario, y que **explica por que** recomienda cada una.

## Estructura

```
sistema-experto-peliculas/
|-- src/
|   |-- main.pl             menu por consola; punto de entrada (reexporta los demas modulos)
|   |-- conocimiento.pl     peliculas, usuarios, operadores propios, base de datos dinamica
|   |-- motor.pl            recomendacion: negacion, corte, aritmetica, razones, findall/setof
|   |-- explicador.pl       explicaciones en texto; metaprogramacion con =.. y functor/3
|   `-- metainterprete.pl   meta-interprete con traza del arbol SLD
|-- tests/
|   `-- pruebas.pl          41 casos de prueba automaticos
|-- docs/
|   `-- memoria.tex         memoria del proyecto (LaTeX)
`-- README.md
```

## Requisitos

SWI-Prolog 9 o posterior.

## Uso

```
swipl src/main.pl
?- menu.
```

Tambien se puede consultar el sistema directamente:

```prolog
?- recomendar(ana, Peli, Razones).
?- recomendaciones_ordenadas(luis, Lista).
?- explicar(luis, reservoir_dogs).
?- registrar_vista(ana, interstellar, 5).
?- trazar_recomendacion(luis, reservoir_dogs).   % traza del arbol SLD
?- Peli dirigida_por nolan.
```

Opciones del menu: ver recomendaciones, registrar una pelicula vista (con nota de
1 a 5), explicar una recomendacion, cambiar generos favoritos, ver el catalogo y salir.
Los titulos se escriben con espacios y sin importar las mayusculas (`El Padrino`).

## Pruebas

```
swipl -q -g correr_pruebas -t halt tests/pruebas.pl
```

Debe terminar con `Resumen: 41 de 41 pruebas correctas, 0 fallos.`

## Conceptos de la asignatura aplicados

| Concepto | Donde |
|---|---|
| Hechos, reglas y resolucion SLD (Conf. 1 a 3) | `conocimiento.pl`, `motor.pl`, `metainterprete.pl` |
| Negacion como fracaso y corte (Conf. 4) | `no_vista/2`, `clasificar_duracion/2`, `gusta_el_genero/2` |
| Aritmetica y operadores propios (Conf. 5) | `cabe_en_su_tiempo/2`, `bien_valorada/1`, `ana le_gusta accion` |
| Base de datos dinamica (Conf. 6) | `registrar_vista/3`, `agregar_gusto/2`, `nuevo_usuario/2` |
| `findall`, `setof` y `^` (Conf. 6) | `recomendar/3`, `generos/1`, `recomendaciones_ordenadas/2` |
| Metaprogramacion (Conf. 6) | `texto_razon/2` (`=..`), `nombre_razon/2` (`functor/3`), `solve/2` |

## Notas de diseno

- Los operadores propios (`le_gusta`, `ha_visto`...) se **exportan** desde
  `conocimiento.pl` en la lista del modulo; si no, los demas archivos dan error de sintaxis.
- El meta-interprete recibe objetivos calificados por modulo (`Modulo:Meta`) y busca el
  modulo donde cada predicado esta realmente definido.
- Los datos agregados durante la sesion (peliculas vistas, usuarios nuevos) viven solo
  mientras dura la sesion de Prolog.
