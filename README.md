# Spellwright

2D-mobilspil i Godot 4.x (GDScript). Du er en archmage i Arkian Worlds, hvis butik får besøg af magikere og væsner, der vil købe spellscrolls.

## Sådan kører du det
1. Åbn Godot 4.x → Import → vælg `project.godot` i denne mappe.
2. Tryk Play (F5). 720x1280 portræt; mus virker som touch på PC, fingertap på mobil.

## Gameplay (MVP)
En kunde bestiller en navngiven spell (f.eks. *Ildstorm*). Du skal sammensætte scrollen ved at vælge de rigtige komponenter i kategorierne **Skole → Størrelse → Levering** (og **Varighed** fra niveau 3) — i den rigtige rækkefølge. Korrekt scroll giver point og går et niveau op (flere skoler, flere kategorier, mindre tålmodighed). Forkert komponent eller udløbet tålmodighed = game over.

Komponenterne følger Arkian Worlds-reglerne: magiske skills (Incendium, Rimevæv, Tempest, ...), område/størrelse, rækkevidde/levering og varighed; hver skill koster 1 MP.

Kun indbyggede Godot-former (ColorRect/Polygon2D/Label) — ingen eksterne assets.
