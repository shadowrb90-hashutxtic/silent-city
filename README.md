# شهر خاموش | Silent City

A third-person 3D urban mystery prototype built with Godot 4.

## Prototype systems
- Procedural central district: roads, sidewalks, lane markings, office towers and emissive windows.
- Atmospheric night sky, fog, directional lighting and street lamps.
- B-7 power station and an ORACLE terminal in the central plaza.
- Kaveh player character assembled from 3D mesh parts.
- Third-person follow camera with touch-drag look support.
- Mobile on-screen movement, jump and interaction buttons.
- Desktop keyboard movement and mouse camera look.
- Simple moving traffic and static citizen figures to give the district life.
- City budget and public-trust indicators.
- Four-step opening chapter: restore B-7 power, activate ORACLE, investigate the ALPHA archive, then shut down the NEXUS uplink.
- Persistent chapter progress, bounded player-position loading, and safe defaults for invalid saved positions.
- Local save/load support.

## Controls
- Desktop: W/A/S/D to move; Space to jump; hold the right mouse button and move the mouse to look around.
- Save: F5. Load: F9.
- Touch: use the on-screen direction and jump buttons; drag on the right side of the screen to rotate the camera; use «تعامل» near the active mission location.

## Run
1. Open Godot 4.
2. Import this repository as a project.
3. Run `main.tscn`.

## Status and limitations
This is an early prototype, not a finished open-world game. The district, cars and characters currently use procedural primitive meshes rather than final production assets. The project has not yet been run through the Godot editor, profiled on a phone, or exported as an Android APK. The project still needs in-editor runtime testing, Android-device profiling and APK export. Character animation, a true analog virtual joystick, audio, traffic navigation, animated NPCs, expanded city-management systems and production-quality art are not yet implemented.

## Story direction
Kaveh takes responsibility for a smart city after a mysterious blackout. Restoring the B-7 power station brings the ORACLE terminal back online, revealing that Project ALPHA may have predicted the blackout. The wider mystery involves ATLAS, NEXUS, ALPHA CORE and ORACLE.
