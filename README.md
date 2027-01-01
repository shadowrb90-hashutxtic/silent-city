# شهر خاموش | Silent City

Prototype of a third-person 3D urban mystery game built with Godot 4.

## Current build
- Procedurally generated central district with roads, sidewalks, lane markings, office towers and emissive windows.
- Atmospheric night sky, fog, directional lighting and street lamps.
- Trees, a B-7 power station and an ORACLE terminal in the central plaza.
- Kaveh player character assembled from 3D mesh parts.
- Third-person follow camera with touch-drag look support.
- Mobile on-screen movement, jump and interaction buttons.
- Desktop keyboard movement and mouse camera look.
- Two-step opening mission:
  1. Restore power at station B-7.
  2. Reach the ORACLE terminal and uncover the first clue about Project ALPHA.
- Basic city-state variables for budget and public trust.

## Controls
- Desktop: W/A/S/D to move; Space to jump; hold the right mouse button and move the mouse to look around.
- Touch: use the on-screen direction and jump buttons; drag on the right side of the screen to rotate the camera; use «تعامل» near the active mission location.

## Run
1. Open Godot 4.
2. Import this repository as a project.
3. Run `main.tscn`.

## Status and limitations
This is an early prototype, not a finished open-world game. The district and character are currently made from procedural primitive meshes rather than final production assets. The project has not yet been run through the Godot editor, profiled on a phone, or exported as an Android APK. Animation, proper joystick controls, audio, saving, traffic, NPCs, expanded city-management systems, and optimized final art are still required.

## Story direction
Kaveh takes responsibility for a smart city after a mysterious blackout. Restoring the B-7 power station brings the ORACLE terminal back online, revealing that Project ALPHA may have predicted the blackout. The wider mystery involves ATLAS, NEXUS, ALPHA CORE and ORACLE.
