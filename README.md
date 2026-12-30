Warning first: PATCH IS COMPLETELY WRITTEN BY AI. I have no idea how
it will behave on your system, and I don't even know if you have this bug.
It may only be useful to me. If anything goes wrong, run the script with
restore as an argument and it will put the backups back.

This fixes the fog in the native Linux version of Torchlight II. The
developers made a mistake in the shaders for moving objects: they write a
negative fog distance (fogPos.z is negative in front of the camera).
Most drivers ignore the sign and fog by distance anyway, so Windows and
macOS (probably) look right. Mesa follows the value literally, so on Linux
a lot of objects simply get no fog: characters, monsters, lanterns,
animated props.

A mod cannot fix this. The game reads these shaders only from the
programs/ folder, and mod packs do not override that folder. I tried.
So this is a patch to the game files instead.

In my screenshots bloom is turned off, so the fog difference is easier to
see:
https://github.com/stomarver/FOX/blob/main/preview/ingame_before.png?raw=true
https://github.com/stomarver/FOX/blob/main/preview/ingame_after.png?raw=true
https://github.com/stomarver/FOX/blob/main/preview/mainmenu_before.png?raw=true
https://github.com/stomarver/FOX/blob/main/preview/mainmenu_after.png?raw=true
