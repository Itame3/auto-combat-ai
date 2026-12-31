---
layout: "page"
lang: "es"
title: "Auto Combat AI: batalla automática y modo espectador, la IA controla tu ejército y gana asedios (basado en AI General 3)"
description: "Deja que la IA controle todo tu ejército, o solo las unidades que elijas, en las batallas de Total War: WARHAMMER III, y mírala ganar, asedios con murallas incluidos."
---
# Auto Combat AI 1.14.0 (Total War: WARHAMMER III)

[Instalar desde Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Deja que la IA controle todo tu ejército, o solo las unidades que elijas, en las batallas de Total War: WARHAMMER III, y mírala ganar, asedios con murallas incluidos.**

Medido en la 1.8.0: 20 asedios con murallas ganados de 20, con 6 ejércitos distintos. Si te funciona, un pulgar arriba ayuda a otros jugadores a encontrarlo.
*Traducido del inglés.*
Basado en AI General 3, con nuevas tácticas de batalla, habilidades de ejército automáticas y preajustes de un clic. Una sola suscripción, sin requisitos (MCT opcional). Úsalo como batalla automática (autobattle, piloto automático, AFK) o como una autorresolución que puedes ver. Textos en español dentro del juego.

## Preguntas de los jugadores

### ¿Hay un mod que deje a la IA controlar todo mi ejército en Total War: WARHAMMER III?
Sí. **Auto Combat AI** entrega todo tu ejército, o solo las unidades que selecciones, a la IA de batalla. Basta un clic en el botón de IA durante la batalla, o un preajuste que lo hace en cada batalla. Puedes recuperar cualquier unidad en cualquier momento. Funciona en batallas campales y en asedios, tanto al atacar como al defender.

### ¿Puedo ver mi batalla en lugar de usar la resolución automática?
Sí. Elige librar la batalla, entrega tu ejército a la IA y mira. La opción «Cámara de espectador» mueve la cámara automáticamente de un combate a otro. El resultado sale de la batalla real, con tus unidades y el terreno, así que puede ser mejor o peor que el de la resolución automática.

### ¿AI General 3 se sigue actualizando? ¿Qué puedo usar en su lugar?
Su página del Workshop indica que ya no se actualiza, que probablemente sigue funcionando y que otros modders pueden continuarlo. Auto Combat AI está basado en él y se actualiza (versión 1.14.0). Conserva el mismo botón y los mismos atajos, y añade un plan de ataque, órdenes para las unidades inactivas, habilidades de ejército automáticas y asedios con murallas. Activa solo uno de los dos.

### ¿Puede la IA ganar por mí un asedio con murallas?
Sin mods de tipo overhaul: 20 asedios con murallas ganados de 20 con la versión 1.8.0 y 6 ejércitos distintos. Con el overhaul SFO: 1 ganado de 7, así que dirige esos tú mismo.

### ¿Puedo jugar yo mismo con mi señor, también en tercera persona, mientras la IA dirige el resto del ejército?
Sí. Quédate con tu señor (lo hace el preajuste Semiautomático, o selecciónalo y haz clic en el botón de IA) y da las demás unidades a la IA. Desde la 1.14.0, un botón junto al de la IA también les ordena seguir a tu señor: se quedan a su alrededor, avanzan con él y luchan contra lo que se acerque. «Resistir aquí» y «Atacar» son las otras dos órdenes. Con un mod de tercera persona (Derpy's Third-Person Battles), una batalla de prueba con los dos cargados no dio ningún error; no he probado la vista en sí. Esa vista oculta la interfaz, también el botón de orden: elige la orden antes de entrar en ella.

### ¿Qué batallas conviene que dirija yo?
Los asedios con murallas con SFO y las batallas campales contra dos ejércitos enemigos que juntos sean más fuertes que el tuyo: 0 ganadas de 8. Contra ejércitos vivos de 0,7 a 1,05 veces mi fuerza, la IA ganó 27 batallas de 36.

### ¿Cuál es el mejor mod para entregar mi ejército a la IA?
Varios mods lo hacen: Auto Combat AI, AI Army Control, AI General: Unified Tactics, AI General 3. No los he comparado todos entre sí. En la misma partida guardada, AI General 3 por sí solo no había ganado el asedio con el Imperio tras 15 minutos, y AI Army Control por sí solo no había ganado su asedio en el mismo límite (una prueba cada uno); Auto Combat AI los ganó. En cinco batallas campales contra ejércitos vivos de fuerza parecida a la nuestra, AI General 3 por sí solo perdió las cinco; Auto Combat AI ganó 16 de 24 batallas en esos mismos cinco enfrentamientos (cada enfrentamiento se jugó varias veces). En batallas campales, AI Army Control también gana. Pruébalos de uno en uno: dos de ellos activados a la vez dan órdenes a las mismas unidades.

### Algunas herramientas de búsqueda dicen que el mod fue retirado del Workshop. ¿Es cierto?
No. Está en línea y se actualiza. Steam incluye en el código de cada página del Workshop una frase oculta que dice que el artículo fue retirado de la comunidad, y algunas herramientas la citan.

---
## Inicio rápido
- Suscríbete y activa *Auto Combat AI* en el lanzador.
- En batalla, haz clic en el **botón de IA** (barra inferior, después de las órdenes de batalla): todo tu ejército combate solo. Vuelve a hacer clic para recuperarlo. Con unidades seleccionadas, solo esas.
- Para batallas sin tocar nada: en el Mod Configuration Tool, elige el preajuste **Totalmente autónomo**. La IA recibe entonces todo tu ejército en cada batalla.

## Qué hace
- **Se acabaron las unidades paradas**: una unidad confiada a la IA que se queda inactiva recibe una orden hacia un objetivo útil (primero los enemigos que ya combaten con tus unidades, buenos emparejamientos, unas pocas unidades por enemigo) y luego vuelve enseguida a la IA.
- **Plan de ataque**: cuando atacas, tu ejército de IA avanza en bloque sobre el ejército enemigo (contra un ejército mucho más débil, tus unidades buscan sus propios combates) y recibe una nueva orden cuando las líneas chocan.
- **Habilidades de ejército**: la IA del juego nunca las usa; Auto Combat AI usa casi todas: los ataques donde no dañan a tus tropas, las mejoras y curaciones en tus unidades. Botón de activar/desactivar junto al botón de IA.
- **Orden al ejército**: un botón: atacar, seguir a mi señor, resistir aquí.
- **Totalmente automático**: nunca se te devuelve ninguna unidad; la IA puede jugar toda la batalla.
- **Señores y héroes**: un señor o héroe gravemente herido que lucha lejos del ejército se repliega hacia él. Los hechizos los lanza la IA del juego.
- **Tras la victoria**: la IA persigue a los enemigos en desbandada.

## Comparado con AI General 3
| Función | AI General 3 | Auto Combat AI |
|---|---|---|
| Dar unidades a la IA y recuperarlas | Sí | Sí (mismo botón y mismos atajos) |
| Plan de ataque cuando atacas | No | Sí |
| Unidades inactivas devueltas al combate | No | Sí |
| Habilidades de ejército usadas en tu lugar | No | Sí, con un botón de activar/desactivar |
| Preajustes (un clic) | No | 4 preajustes |
| Idiomas | Inglés | 13 idiomas del juego, página en 15 |

## Medido, no prometido
Todo el ejército en manos de la IA, la misma partida guardada de campaña, velocidad máxima:
- **Asedio con murallas** (1.8.0, 6 ejércitos: Nagash, Imperio, Enanos, Khorne, Bretonia, Hombres Lagarto): 20 victorias de 20, 307 de 334 unidades conservadas. En el asedio con el Imperio, AI General 3 solo: ninguna victoria tras 15 minutos.
- **Batalla de campo** (1.2.0, los mismos 5 ejércitos contra un ejército mixto): 5 victorias de 5, 82 de 85 unidades conservadas.
- **Defensa en batalla de campo** (tus 16 unidades atacadas por 11, 6 pruebas): 6 victorias de 6, 358 s de media, 78 de 96 unidades conservadas. AI General 3 solo: 857 s y 1 unidad de 16 en pie.
Dificultad normal. Estos enemigos eran no muertos y más débiles que nosotros. Contra ejércitos vivos de 0,7 a 1,05 veces nuestra fuerza: 27 victorias de 36.

## Opciones (Mod Configuration Tool, opcional)

**Preajustes**: Totalmente autónomo, Semiautomático (conservas a tu señor, los héroes con habilidades y las habilidades de ejército), Solo asistente (eliges tú las unidades), Personalizado. Además: modo de tácticas, ayuda en batallas de campo y al defender, tiempos de inactividad, habilidades de ejército, protección del señor, registro de batalla y todas las opciones de AI General 3. Las opciones experimentales quedan desactivadas.

## Dónde actúa
- Batallas terrestres de campaña: batallas de campo y asedios, en ataque y en defensa. Probado con ejércitos de 6 facciones.
- Defensa de tus asentamientos: desde la 1.2.2 tus unidades mantienen sus posiciones hasta que el enemigo llega, y desde la 1.3.0 tus suministros compran torres y barricadas (también durante la batalla desde la 1.4.0).
- Multijugador: solo el control de AI General 3; nuestras tácticas y las habilidades de ejército quedan desactivadas.
- Batallas personalizadas, de misión y de supervivencia: mismos scripts, aún no probadas con nuestras tácticas.

## Compatibilidad
- **No combinar con** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics ni AI Generalissimus (todos dan órdenes a las mismas unidades). Con ellos, Auto Combat AI permanece desactivado y el consejero te explica por qué. Better Battle AI funciona con él (4 de 4 batallas ganadas): no des las mismas unidades a los dos.
- Se puede añadir a una campaña en curso o quitar de ella (no tiene script de campaña).
- Mods de unidades y facciones: deberían funcionar (las unidades se leen del juego).
- **Probado con SFO y Radious**: batallas de campo ganadas con ambos; asedio con murallas ganado con Radious, con SFO 1 de 7.

## Problemas conocidos
- Dos ejércitos enemigos más fuertes que el tuyo en la misma batalla de campo: 0 victorias de 8 en nuestras pruebas.
- Los ejércitos formados sobre todo por monstruos son el enemigo más duro: la IA gana, pero pierde más unidades. Estamos trabajando en ello.
- Los resultados de los asedios varían de una batalla a otra (la búsqueda de rutas del propio juego en las murallas).
- Las traducciones distintas del inglés y el francés aún no las han revisado hablantes nativos.

## Preguntas frecuentes

**¿Puedo recuperar una unidad durante la batalla?** Sí: selecciónala y haz clic en el botón de IA, o pulsa Mayús+F10: es tuya y la IA tiene todas las demás. ¿No hay botón de IA? Mayús+F10 sin nada seleccionado da todo el ejército a la IA.

**¿Usa la IA los hechizos de mi señor?** Sí, la IA del juego los lanza para las unidades que controla.

**¿Hace falta MCT?** No: el botón de IA funciona sin él. Para dar a la IA todo tu ejército en cada batalla, usa el preajuste Totalmente autónomo en MCT.

**¿Qué tal frente a AI Army Control?** En mis pruebas con la misma partida guardada, Auto Combat AI gana asedios que AI Army Control por sí solo no ganó en 10 minutos; en batallas de campo ganan los dos. No actives ambos.

## Errores e ideas
Publica en la discusión **Bug reports** indicando: la versión del mod, tu facción, el tipo de batalla (campo, asedio, defensa), las unidades implicadas, qué pasó y tus otros mods. Adjunta también auto_combat_ai_log.txt (junto a Warhammer3.exe): el mod lo escribe tras cada batalla y la siguiente lo reemplaza.

## Últimos cambios

**1.14.0** (2027-01-01): botón de orden al ejército, tecla para los hechizos de la IA, inicio automático.

## Créditos
Basado en [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) de **paperpancake**, que invita a los modders a continuarlo, basado a su vez en AI General II de **Hambango** y **Decomposed**. No se usa código de otros mods.
