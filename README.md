# Tu-154M v3 for X-Plane 12

Freeware Tu-154M for X-Plane 12 (XP12), with a modern UNS-1 cockpit and a classic KLN/NVU cockpit in one aircraft.

<img width="1298" height="1038" alt="1" src="https://github.com/user-attachments/assets/71e335f6-3147-473a-b28e-5c4ddff24e03" />


**For home flight simulation only**

## Contents

- [About this aircraft](#about-this-aircraft)
- [Pictures](#pictures)
- [Installation](#installation)
- [Updates](#updates)
- [English cockpit](#english-cockpit)
- [Manuals](#manuals)
- [FAQ](#faq)
- [Credits](#credits)
- [License](#license)
- [What's new](#whats-new)

## About this aircraft

Tu-154M model based on the original by **Felis** and on the later development of the [Tu-154B2-CE](https://github.com/Unicode4all/Tu-154B2-CE) project.

Tu-154M as its crews knew it: a heavy, fast three-engine jet that has to be flown, not just programmed. Its flight behaviour was calculated from the real Tu-154M Flight Manual.

You choose the era you want to fly in:

**The modern cockpit** has the UNS-1 flight management system, custom made to follow the original, together with the MFD-640 or the Kontur. You get your route, weather and terrain on screen, and the KLN 90B is there too as a back-up.

**The classic cockpit** is the old school: NVU navigation, the KLN 90B and a fully working Groza M-154 radar.

The EFB tablet takes care of payload, fuel, take-off and landing data and ground services. The cockpit is in Russian, with English available as a [separate download](#english-cockpit).

## Pictures

<img width="1046" height="1035" alt="2" src="https://github.com/user-attachments/assets/a21f43e4-900e-42e1-a82e-05dbac0f06e4" />

<img width="1626" height="831" alt="3" src="https://github.com/user-attachments/assets/aba54599-b17b-4c10-9f46-b52914040509" />

<img width="977" height="805" alt="4" src="https://github.com/user-attachments/assets/b02543f7-86eb-4aae-a237-74feb312ee07" />

<img width="1278" height="979" alt="Screenshot 2026-12-14 at 10 30 58" src="https://github.com/user-attachments/assets/9560e23a-43fd-49ac-9616-16972fd1c390" />

<img width="1014" height="785" alt="5" src="https://github.com/user-attachments/assets/0c758aaf-e60e-467b-ba12-865dcf1f898c" />


## Installation

1. On this page, click the green **Code** button, then **Download ZIP**.
2. Unzip it.
3. Move the aircraft folder into `X-Plane 12/Aircraft`.
4. Start X-Plane 12 and choose the Tu-154M.

After the first load, reload the aircraft once or restart the sim.

## Updates

The aircraft can be updated with the **SkunkCrafts Updater**. If the notes of a new version ask for a fresh install, delete the old aircraft folder and re-download the aircraft.

## English cockpit

Download the English cockpit textures here: [English cockpit](https://github.com/niko-230/Tu-154M_v3.X/releases/tag/English_cockpit)

1. Make a copy of the aircraft's `objects` folder, so you can go back to Russian later.
2. Put all files from the `ENGLISH_COCKPIT` folder into the aircraft's `objects` folder and replace the files there.

## Manuals

All manuals are in the `docs` folder of the aircraft:

- UNS-1 FMS Operations Manual for the Tu-154M v3
- KLN 90B Manual
- Tu-154M Flight Manual, Books 1 and 2 (`docs/real_docs`)
- Technical manual and limitations, in English and Russian

## FAQ

**Why do I get a red "kln90b: notification (SASL)" error?**
One of your add-on sceneries probably has an airport file that the KLN 90B cannot read. Open `SASLLog.txt` in the `plugins/KLN90B` folder: the last "Parsing APT file" line before the error names the scenery. Close X-Plane, move that scenery out of `Custom Scenery`, load the aircraft once, then put the scenery back.

**Where are the chocks, covers, doors and ground power?**
In the EFB tablet, on the GROUND SERVICES page.

**How do I load passengers, cargo and fuel?**
In the EFB tablet, on the PAYLOAD page.

**How do I change the settings?**
In the EFB tablet, on the CONFIG page.

**What if something else is wrong?**
Open an [issue](https://github.com/niko-230/Tu-154M_v3.X/issues) and attach your `Log.txt`.

## Credits

This aircraft stands on the work of many people. Thank you to:

- **Felis**: original author of the Tu-154M for X-Plane
- **Ivan** and **Masterskaya**
- **Unicode4all, Silver** and the **[Tu-154B2-CE](https://github.com/Unicode4all/Tu-154B2-CE)** team: the base of this aircraft
- **Evgeny** and **Ilya**: community work on the Tu-154M to bring it into X-Plane 12
- **[todirbg](https://github.com/todirbg/kln90b)**: KLN 90B
- **TeaFox**: English cockpit textures base


The UNS-1, MFD-640 and Groza radar scripts were written for this project. The Kontur script was rewritten for it, following the Kontur of the Tu-154B2-CE. The MFD-640 terrain map uses the [Earth topography 10 arc-minute grid](https://github.com/fatiando-data/earth-topography-10arcmin) by the Fatiando a Terra project (CC-BY 4.0, converted for this aircraft).

## License

Based on the [Tu-154B2-CE](https://github.com/Unicode4all/Tu-154B2-CE) project, licensed under GPL-3.0.

This is a free community project. It is not affiliated with Tupolev, any airline or any equipment manufacturer. Not for real-world navigation.

## What's new

**3.3.5**
- MFD-640 and Kontur are both available in the UNS cockpit
- English cockpit textures
- TAWS callouts follow EFB language settings
- Winglets option
- Effects added to brakes for overheating
- KLN gets lit buttons in dark
- XTLua is no longer used

**3.3**
- MFD-640 added, also shows the KLN route
- Groza M-154 radar with full functionality
- UNS-1 and its manual updated
- Lower load on your system

**3.2.3.1**
- Kontur shows the top of descent when all requirements are met
- KURS-MP devices added for VOR operation
- Soft engine covers with Civil ground equipment, hard covers with Military and Default
- Visual and sound refinements

**3.2.2**
- Radar screens follow the chosen cockpit without a reload

**3.2**
- UNS-1 fully reworked to follow the original

**3.1**
- Tu-154M engineer panel imported
- Flight behaviour recalculated from the Flight Manual
- EFB tables revised

**3.0**
- Engines, wings, fuselage and flight model reworked on the basis of Tu-154 B-2
- Sound re-engineered
- Digital devices recreated
- Objects edited
- Textures edited
