# Make a skin for Mud and Blood (no programming)

This guide is for artists. You paint, you copy a folder, you change a name or two in a text file. No code.

Modular Soldiers draws every soldier from small body parts (head, torso, arms, hands, legs, boots) and moves them
into each pose: walking, aiming, reloading, throwing, lying down, dying. So you don't draw every frame of every
animation. You paint **one sheet of pieces**, and the mod builds the soldier from them in every pose.

![The blank parts sheet](../templates/mannequin/parts.png)

## What you need

- **Mud and Blood** with **[QuarterMaster](https://github.com/Gamiseus/QuarterMaster)**, and **Modular Soldiers**
  installed and ticked in your profile (QuarterMaster: Mods > Browse > Modular Soldiers).
- **An image editor with layers.** Free ones: [Krita](https://krita.org), [GIMP](https://www.gimp.org),
  [Photopea](https://www.photopea.com) (in your browser). Aseprite and Photoshop work too.
- **A text editor** for two small edits: Notepad is fine.
- **The templates and examples:** on the [Modular Soldiers releases page](https://github.com/HappiCroco/modular-soldiers/releases),
  download `modular-soldiers-for-artists.zip` and unpack it anywhere. (Or, on the
  [project page](https://github.com/HappiCroco/modular-soldiers), the green **Code** button > **Download ZIP**.)

Inside you will find:

- `templates/`: one folder per unit, each with `parts.png` (the sheet to paint over), `guides.png` (the joints)
  and `parts.lua` (where the pieces are; leave its numbers alone).
- `examples/`: ready-made little mods to copy.
- `docs/`: the guides, this one included.

## Step 1: Paint the sheet

1. Pick the template of the unit you want to change. The folder names:

   | Folder | Unit in the game |
   |---|---|
   | `allied` | US rifleman (and the US commandos) |
   | `sarge` | US sergeant (and the "First" grunts of the Big Red One) |
   | `para` | US paratrooper |
   | `french` | French militia |
   | `axis` | German rifleman (Wehrmacht) |
   | `officer` | German officer |
   | `ss` | SS |
   | `luft` | Luftwaffe on foot |
   | `fj` | Fallschirmjäger |
   | `jager` | Jäger |
   | `vg` | Volksgrenadier |
   | `volks` | Volkssturm |
   | `feld` | Feldgendarmerie |
   | `frie` | Brandenburger |
   | `crew` | German vehicle crew |
   | `mannequin` | Plain grey: for a brand-new unit painted from scratch |

2. Open its `parts.png` in your editor. Optionally add `guides.png` as a layer on top: the **red crosses** are
   the joints each piece hangs from, the **blue arrows** show the way he faces.
3. Turn the template layer's opacity down (it is your guide, not your picture) and paint on a **new layer**,
   one piece per box.
4. Hide the template and guide layers and **export only your painting** as `parts.png`: a PNG with a transparent
   background, **the same size as the template**.

The rules that matter:

- **Everything is seen from above, with him facing down** (his face and hands toward the bottom of the box).
  The body in `dead` is seen from the front. Keep the optional hands turned as shown in their boxes.
- **Keep each piece inside its box**, and the joints on the red crosses. Don't move or resize the boxes.
- **Left and right are the picture's**: facing down, his right arm is on your left. You may paint only one side; the other
  side borrows it, mirrored.
- **Paint the whole back in `torsoCrouch`**, including the jacket under the pack and any gear you want.
  With version 0.8.5 or later, you can change the shape without an oval showing through. Leave the whole
  box blank to keep the usual back.
- **Paint the whole sleeve** between the crosses. Keep the cuff close to the wrist. The middle stretches when
  he reaches and the sleeve looks shorter when he bends his arm. You can paint just one half of an arm.
- **Hands are optional.** Leave all hands blank to keep the game's style of fingers in each pose. For gloves,
  start with `handFist`, `handOpen` and `handGrip`. The mod turns and flips them for you. Want a curled hand
  for a reload? Paint `handHook` too. All 28 extra hands appear on every sheet, even if your kit only uses
  some of them. You can paint them all now or leave boxes blank to borrow the basic hands.
- **Keep the sheet and its own `parts.lua` together.** Old sheets still work. The extra hands need version 0.8.2 or later.
- **Leave out the rifle, the shadow and muzzle flashes**: the game draws those.
- **You can start with just a new helmet.** Leave the rest blank and the mod draws it for you.
- Paint at the box size: the boxes are twice the size the soldier appears on screen.
- **For sharper soldiers on big screens** (version 0.10.0 or later): scale the template to 200% before you paint, and add
  the line `detail = 2,` under `return {` in `parts.lua`.
- **For limbs that run into each other without black lines** (also 0.10.0): add `joined = true,` there too and paint the
  pieces without outlines. How: [Joined](painting-units.md#joined-limbs-that-flow-into-each-other).

The full list of pieces, one by one, is in [Paint a unit](painting-units.md#2-the-pieces).

## Step 2: Choose how your skin is used

| You want | Use | Programming |
|---|---|---|
| **Every soldier of a unit the game already has** looks your way (all US riflemen, all SS...) | A skin pack (below) | None |
| **A brand-new unit** that joins the battles next to the game's own | [The painted unit example](#a-brand-new-unit) | A few names to change |
| A unit built entirely in code, colours and gear included | [Build a unit in code](code-units.md) | Lua |

### A skin pack (no programming)

One skin pack can hold new looks for several units at once.

1. **Copy** the folder `examples/skinPack` and give the copy your pack's name, for example `winter-whites`.
   Use only small letters, numbers and dashes.
2. **Open `mod.json`** in Notepad and change two lines:
   - `"id": "my-skin-pack"` → `"id": "winter-whites"` (the same as the folder name)
   - `"name": "My Skin Pack"` → the name players will see, for example `"name": "Winter Whites"`
   - You may also change `"authors"` to your name and `"description"` to what the pack does.
3. **Open `script_skins.lua`** in Notepad and change the one line near the top:
   `local MOD_ID = "my-skin-pack"` → `local MOD_ID = "winter-whites"` (exactly the id from step 2).
   Change nothing else.
4. **Copy the template folder** of each unit you reskin (for example `templates/allied`) **into your pack's
   `skins` folder**, keeping its name: `winter-whites/skins/allied/`.
5. **Put your painted `parts.png`** into that folder, replacing the template's. Keep `parts.lua` next to it.
6. **Install your pack:** drop the `winter-whites` folder onto the QuarterMaster launcher window (or copy it
   into your mods folder), tick it in your profile next to Modular Soldiers, and launch.

Every soldier of that unit is now drawn with your pieces, in every pose, and his body on the ground too.

To add another unit later, add another template folder to `skins` (`skins/ss`, `skins/fj`...) and paint it.

### A brand-new unit

The ready-made example is `examples/paintedUnit`: "Mannequin Troopers", German riflemen with painted parts who
join one Classic wave in four.

1. Copy the folder and rename it (small letters, numbers and dashes), for example `mountain-troops`.
2. In `mod.json`, change `"id"` to the folder name and `"name"` to what players see.
3. In `script_unit.lua`, change the three names in quotes near the top: `MOD_ID` (exactly the id from
   `mod.json`), `UNIT` (his name inside the game, one word) and `DISPLAY_NAME` (the name players see). Each line
   has a comment saying what it is; `CHANCE` below them is how often a wave brings one, in percent.
4. Paint `parts/parts.png` (it starts as the grey mannequin template).
5. Install it as above.

[Put your unit in battle](in-battle.md) tells you how he joins the fight and how to call one in with the console
to look at him.

## Step 3: Check it

- **The game's log** says how many pieces it found. In the QuarterMaster launcher, open your profile's log
  (`Mods/qm/log/latest.log`) and look for a line like
  `[modularSoldiers] allied: reskinned with 9 painted pieces from winter-whites/skins/allied`.
  - **Fewer pieces than you painted:** a box came out empty (the piece is outside its box), or the sheet is not
    the template's size.
  - **`no skins found`:** the id in `script_skins.lua` is not the same as in `mod.json`, or the template folder
    is not inside `skins`.
  - **Nothing at all:** the pack is not ticked in your profile, or Modular Soldiers isn't.
- **A limb looks detached:** its joints are off the red crosses.
- **A head or torso looks turned:** he must face down in the box.

## Step 4: Share it

- **With friends:** zip your pack's folder and send it. They drop it onto their launcher.
- **With everyone, in QuarterMaster's Browse:** put the folder on GitHub and follow the
  [QuarterMaster publishing guide](https://gamiseus.github.io/wiki/packaging-and-publishing/).

Your skins are yours. Modular Soldiers is free to use and build on; just don't sell it (see its LICENSE).
