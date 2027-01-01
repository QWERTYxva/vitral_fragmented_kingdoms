# Vitral: Fragmented Kingdoms — diseño

Plataformas de precisión (Celeste) con un mapa distinto en cada partida (The Binding of Isaac).

## Idea central

El mundo empieza en gris. Cada fragmento de vitral recuperado enciende un color
en todas las salas y da un poder. Al reunir los tres se completa el vitral.

| Fragmento | Poder |
|---|---|
| Azul | Doble dash |
| Rojo | Golpe al suelo, que rompe cristales |
| Amarillo | Doble salto |

## Reglas

- Morir reinicia la sala al instante. Reintentos sin límite; nunca se pierde la partida.
- El mapa no cambia hasta terminarlo. Cada mapa tiene un código para repetirlo.
- El orden de los fragmentos cambia en cada partida y siempre se puede ganar:
  ningún fragmento queda detrás de una sala que exija su propio poder.
- Al final se muestran el tiempo y las muertes.

## Mapa

`scene/Partida/Generador.gd` coloca 14 salas en árbol: inicio, retos y fragmento azul; una
puerta que exige el doble dash; y detrás más retos, los otros dos fragmentos y el final.
Las salas se hacen a mano (una escena de una pantalla cada una) y se eligen al azar.
Generar plataformas al azar se descarta: da salas injustas o imposibles.

Para añadir una sala: clic derecho en `scene/Salas/sala_base.tscn` > Nueva escena heredada,
pintar el TileMap, marcar salidas y tipo, y guardarla en `scene/Salas`. Entra sola en el mapa.

Piezas: piedra, repisas que se atraviesan desde abajo, repisas de vidrio que se rompen,
cristales en suelo, techo y paredes, y destellos que recargan el dash.

## Pruebas

- `pruebas/explorar_salas.tscn`: juega solo cada sala y comprueba que se puede pasar, y que
  la puerta no se cruza sin el doble dash.
- `pruebas/partida_completa.tscn`: 2000 mapas y una partida de principio a fin.

## Aspecto

- Escenario: una catedral de piedra. Los ventanales son el vitral y se encienden por colores,
  igual que los rayos de luz que entran por ellos.
- Personaje: un encapuchado cuya capa tiene un paño por fragmento.
- Peligros: cristales rotos, claros y con contorno aunque falten colores. Sin calaveras.
- El arte se genera con `herramientas/generar_arte.py`.

## Fases

1. Hecho: vitral y cambio de color.
2. Hecho: mapa aleatorio, minimapa, código, sala final, tiempo y muertes.
3. Golpe al suelo y doble salto, con salas que los usen.
4. Un mapa de tres zonas, una por poder, y más salas.

Fuera por ahora: enemigos, tienda y guardar la partida al cerrar.
