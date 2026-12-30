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
<p>
<img src="preview/ingame_before.png" alt="ingame before" width="49%">
<img src="preview/ingame_after.png" alt="ingame after" width="49%">
</p>
<p>
<img src="preview/mainmenu_before.png" alt="mainmenu before" width="49%">
<img src="preview/mainmenu_after.png" alt="mainmenu after" width="49%">
</p>

---
_OBVIOUSLY, I’m not challenging the ownership of Torchlight 2; the rights OBVIOUSLY belong to Runic Games and the higher‑ups; this is just a patch that compiles right on your machine. The code is distributed “as is”; make forks, take it for yourself, do whatever you want, basically._
