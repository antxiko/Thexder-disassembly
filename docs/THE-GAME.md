# The game

In *Thexder* you drive a robot that turns into a plane. You have to cross ten levels full of enemies, each fifteen screens wide, and find the way out. There are no lives: just one energy bar.

![a game](imagenes/partida.gif)

*The first fifteen seconds of level 1, played with the keys and with nothing changed.*

## The controls

| | Keyboard | Joystick |
|---|---|---|
| walk and jump | the cursor keys | the stick |
| transform | down | down |
| shoot | the space bar | the first button |
| shield | SHIFT | the second button |
| pause | STOP | |
| give up the game | ESC and Q together | |

A joystick works in either port.

## The robot

![walking](imagenes/anda.gif)

It walks, climbs steps one block high and turns round in four steps. It cannot shoot while turning.

![jumping](imagenes/salta.gif)

It jumps sixteen rows, three quarters of the playing area. If you keep the stick pushed, it jumps again on landing.

## The plane

![transforming](imagenes/transforma.gif)

Push **down** and the robot becomes a plane. The plane flies in eight directions and **never stops**: let go of the controls and it goes straight on. It becomes a robot again when it crashes, or when you ask for a direction too far from its own.

It is one row shorter than the robot, so it fits where the other does not. If it crashes in a corridor too low for the robot, **it turns round in mid-air**:

![turning round](imagenes/rebota.gif)

*The plug in the corridor was placed in memory.*

## The laser

![the robot's laser](imagenes/laser.gif)

**The robot aims by itself.** It picks an enemy on the side it is facing, hits it, and on the next turn moves on to another. That way it attacks them all at once.

![the plane's laser](imagenes/laser_avion.gif)

The plane, on the other hand, only shoots straight ahead.

Shooting costs you: **one point of energy every 17 shots**.

## The energy

You start with 100, and the most you can have, which the screen calls **ENMAX**, is also 100. That maximum goes up when you destroy certain enemies and at the end of each level, up to 500.

You lose one point on every turn of the game, fifteen a second, while an enemy is on top of you or the robot is standing on it. Having one **right beside you costs nothing**. Spiked floors hurt too.

You win energy by destroying enemies: [here is what each one gives](THE-ENEMIES.html). The bar only goes up to 100; anything above that shows in the number.

## The shield

![the shield](imagenes/escudo.gif)

It costs 10 energy, and you need at least 20 to raise it. It lasts 38 seconds, less if you are hit. It beeps faster and faster as it runs out.

With the shield up, enemies that touch you break. They give their points, but **no energy**: only the laser does that.

## The way out

![end of a level](imagenes/fin_de_nivel.gif)

It is almost at the end of each level, in a low corridor. You have to fly through it. When you leave:

| | Energy | ENMAX | Points |
|---|---|---|---|
| **without having used the shield** in that level | +100 | +30 | 100,000 |
| having used it | - | +10 | - |

## If you take too long

![the chasers](imagenes/perseguidores.gif)

*With the time moved forward, and 500 energy, set in memory.*

After three and a half minutes **chasers** start coming in from the sides of the screen, one a second. They take 14 hits and never run out. In level 9 they come sooner, after two and a half minutes; in 1 and 10 they would take over an hour.

Near the way out, at the bottom right of the map, they no longer appear.

## After level 10

![the congratulations](imagenes/enhorabuena.gif)

The game congratulates you and **goes on from level 2**. From then on almost every enemy takes 16 hits, and the chasers come a little sooner each time round.

## And if you run out of energy

![GAME OVER](imagenes/game_over.gif)

*With three points of energy set in memory.*
