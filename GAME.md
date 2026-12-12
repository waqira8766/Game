# The Forgotten Oath

**Constantinople, 28 May 1453.** A bread ration for a sister who never existed has become a seat on the last boat out. Follow Leon through five chapters, uncover the pact beneath the city and decide how many people belong to a household.

## Play

With the packaged Web ZIP, extract it first, open a terminal inside the folder containing `index.html`, and run:

```sh
python3 -m http.server 8080 --bind 127.0.0.1
```

Open **http://127.0.0.1:8080/** in a WebGL 2 browser. The browser needs HTTP to load the WebAssembly and game data. For an Android tablet, serve the folder from a reachable computer on your trusted LAN or an HTTPS host. Rotate to landscape and use the fullscreen icon. Saves belong to the browser profile and site address; changing port or clearing site data changes the save.

From the source repository:

```sh
godot --headless --path projects/oath --import
godot --path projects/oath
```

Use the 4.8 stable Compatibility renderer. See `PAGES.md` for the Web export and manual deployment steps. The downloadable source includes all runtime resources; the editor plugin is optional.

## Controls

| Action | Keyboard / mouse | Controller | Touch |
|---|---|---|---|
| Move / turn | WASD / right drag or arrows | Left / right stick | Left drag / right swipe |
| Sprint | Hold Shift | L3 toggle | Running figure |
| Jump, mantle, tower dive | Space | A | Raised arms, ledge or dive |
| Use, talk, enter, hide | E | Y | Hand |
| Roll / drop | Q | B | Circular arrow |
| Directional attack | J or left click + direction | X + direction | Blade + movement |
| Parry / follow-up | K or middle click / attack | LB / X | Shield / blade |
| Silent strike | F | RB | Slashed eye replaces blade |
| Sneak / distract | C / R | R3 / D-pad down | Crouch / sound waves |
| Salve | H | D-pad up | Flask |
| Map / satchel | M / I | Back / D-pad left | Minimap / bag |
| Pause | P or Escape | Start | Pause |
| Menu / subtitles | Arrows and Enter, Esc to back out or skip | D-pad and A / B | Tap selection or subtitle area |
| Fullscreen / hide HUD | F11 / Tab | Fullscreen in Settings | Fullscreen in Settings |

### First crossing

Hold sprint and move north. Jump at the tiled edge facing the gold marker. Keep moving to pull up from the next ledge, then use the hand prompt near Markos. If you land in the street, face the next wall, move against it and press jump. Sprint through low obstacles to vault. At the northeast tower approach the southern lip, then jump when the dive prompt appears.

### Pursuit and equipment

Walk next to civilians to blend. Throw a pebble in the camera direction to pull a patrol away. A growing gold arc means suspicion; escape pursuit before taking documents. Hide in straw, or break sight using changes of elevation. Assassinations require an unalerted ordinary guard. In duels, parry near the end of a gold wind-up and strike while the opponent is stunned. Roll clear of red attacks. Salves restore all health.

Market stalls sell permanent upgrades and salves. Gold marks the current route; a door symbol leads to the archive or cistern. Maps are north-up. Blue shards are optional memories. Five change which passage Leon can find; all eight reveal another detail about his family. The final choice and earlier decisions determine the ending.

The game saves after objectives, purchases, discoveries and **Save and leave**. A death restores the last checkpoint. A new game asks for confirmation before replacing a save. **Settings** cycles graphics quality, volume, sensitivity, deadzone, touch preset, size and opacity. In **Move touch buttons**, drag icons and save the layout. Battery mode is the Web default; increase quality on faster hardware.
