# Platform game on FPGA (VHDL / C)

[English](#english) | [Français](#français)

![Game running on a VGA screen](docs/images/gameplay.png)

## English

School project, March to April 2026 (4th year of engineering school, MEA).

A vertical platform game inspired by Doodle Jump, running on a Digilent Basys 3 board (Xilinx Artix-7). The game logic is written in C and runs on ICOBS Light, a microcontroller built around an Ibex RISC-V core and implemented in the FPGA. The graphics are generated in hardware by a custom VGA peripheral written in VHDL.

### Gameplay

- The character moves left and right with the buttons and bounces automatically on platforms. Platforms scroll down to give the impression of climbing.
- Normal platforms and breakable platforms that collapse and fall faster.
- An enemy that does not kill the player but reverses the controls and makes the character blink for a few seconds.
- Start screen and game-over screen, restart with the up button.
- Three difficulty levels selected with two switches, current score on the 7-segment display, best score shown with the down button.

### Architecture

The C program decides where every object is; the hardware draws them in real time.

- **Software**: an infinite loop reads the buttons, updates the character (input, enemy effect, gravity), checks collisions, updates the score, scrolls and regenerates platforms, detects the game over, then writes every position to the VGA peripheral.
- **Hardware**: a VGA controller (640x480) connected to the AHB-Lite bus. Positions are written by the CPU in memory-mapped registers (for example `VGA.Perso_X = perso_x;`). For each pixel, the controller checks which object it belongs to, computes the address in the corresponding sprite ROM and outputs the colour, with a fixed priority order when objects overlap.
- **Memory optimisation**: 13 sprites are stored in block ROMs (`.coe` files). To fit in the FPGA, images were reduced and upscaled in hardware (all sprites except the character and the enemy), and the colour depth was lowered from 12 to 6 bits.

| Hardware architecture | Program flowchart |
|---|---|
| ![Hardware](docs/images/hardware_architecture.png) | ![Flowchart](docs/images/software_flowchart.png) |

![Score on the 7-segment display](docs/images/basys3_score.png)

### Repository layout

| Path | Content |
|---|---|
| `hardware/` | VHDL sources: top level, AHB-Lite VGA peripheral, VGA timing, sprite selection, 7-segment display |
| `software/` | C game logic (`src/main.c`) and register definitions (`lib/arch/`) |
| `ip/` | Vivado IP configurations (`.xci`) and sprite images (`.coe`) |
| `constraints/` | Basys 3 pin constraints |
| `build/` | Bitstream and compiled program, ready to load on the board |
| `docs/` | Report (in French) |

The ICOBS Light base architecture (processor, bus, standard peripherals) was provided by the course; the VGA peripheral, sprite memories and game were developed for this project.

Tools: Vivado, VHDL, C, Basys 3.

---

## Français

Projet d'école, mars à avril 2026 (4e année d'école d'ingénieur, MEA).

Jeu de plateforme vertical inspiré de Doodle Jump, sur carte Digilent Basys 3 (Xilinx Artix-7). La logique du jeu est écrite en C et tourne sur ICOBS Light, un microcontrôleur basé sur un cœur RISC-V Ibex implémenté dans le FPGA. L'affichage est généré par un périphérique VGA écrit en VHDL.

### Fonctionnalités

- Le personnage se déplace à gauche et à droite avec les boutons et rebondit automatiquement sur les plateformes, qui défilent vers le bas.
- Plateformes normales et plateformes cassables qui se brisent et tombent plus vite.
- Un ennemi qui ne tue pas le joueur mais inverse les commandes et fait clignoter le personnage pendant quelques secondes.
- Écran de début et écran de fin, relance avec le bouton haut.
- Trois niveaux de difficulté avec deux switches, score courant sur l'afficheur 7 segments, meilleur score avec le bouton bas.

### Architecture

Le programme C décide de la position de chaque objet, le matériel se charge de l'affichage en temps réel.

- **Logiciel** : une boucle infinie lit les boutons, met à jour le personnage (commandes, effet de l'ennemi, gravité), teste les collisions, met à jour le score, fait défiler et régénère les plateformes, détecte la fin de partie, puis envoie toutes les positions au périphérique VGA.
- **Matériel** : un contrôleur VGA 640x480 relié au bus AHB-Lite. Les positions sont écrites par le processeur dans des registres mappés en mémoire. Pour chaque pixel, le contrôleur détermine à quel objet il appartient, calcule l'adresse dans la ROM du sprite et renvoie la couleur, avec un ordre de priorité en cas de chevauchement.
- **Optimisation mémoire** : 13 sprites sont stockés en ROM (fichiers `.coe`). Pour tenir dans le FPGA, les images ont été réduites puis agrandies par le matériel (sauf le personnage et l'ennemi), et la profondeur de couleur est passée de 12 à 6 bits.

### Organisation

| Chemin | Contenu |
|---|---|
| `hardware/` | Sources VHDL : top, périphérique VGA AHB-Lite, timings VGA, sélection des sprites, afficheur 7 segments |
| `software/` | Logique du jeu en C (`src/main.c`) et définition des registres (`lib/arch/`) |
| `ip/` | Configurations des IP Vivado (`.xci`) et images des sprites (`.coe`) |
| `constraints/` | Contraintes de brochage de la Basys 3 |
| `build/` | Bitstream et programme compilé, prêts à charger sur la carte |
| `docs/` | Rapport |

L'architecture de base ICOBS Light (processeur, bus, périphériques standards) était fournie dans le cadre du cours ; le périphérique VGA, les mémoires de sprites et le jeu ont été développés pour ce projet.

Outils : Vivado, VHDL, C, Basys 3.
