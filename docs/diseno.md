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

Unas 15 salas en tres zonas, una por fragmento. Las salas se hacen a mano (una
escena de una pantalla cada una) y el juego las elige y conecta al azar.
Generar plataformas al azar se descarta: da salas injustas o imposibles.

## Aspecto

- Fondo: vitral geométrico con líneas de plomo que se enciende por colores.
- Suelo y paredes: siluetas oscuras con el borde claro.
- Peligros: cristales rotos, siempre destacados aunque falten colores. Sin calaveras.

## Fases

1. Vitral y cambio de color en las dos pantallas actuales.
2. Mapa aleatorio, minimapa y código de partida.
3. Golpe al suelo y doble salto, con salas que los usen.
4. Sala final, tiempo y muertes.

Fuera por ahora: enemigos, tienda y guardar la partida al cerrar.
