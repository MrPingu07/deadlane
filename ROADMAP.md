# Roadmap

## Current Status

The core gameplay loop is functional.

The project currently has:

- Player movement
- Enemy spawning and movement
- Enemy collision and knockback
- Projectile system with pooling
- Multiple weapons
- Weapon inventory
- Rocket explosions
- Resolution-independent rendering
- Fixed 16:9 gameplay viewport
- Automatic pillarboxing / letterboxing
- Scrolling road
- Scrolling sky strips
- Automatic discovery of `upN.png` / `downN.png` assets

---

## Rendering & Resolution

- [x] Fixed 16:9 gameplay viewport
- [x] Resizable window
- [x] Resolution-independent gameplay
- [x] Pillarboxing for ultrawide resolutions
- [x] Letterboxing for non-16:9 resolutions
- [x] Custom sky background
- [x] Scrolling upper and lower sky strips
- [x] Automatic scrolling-strip asset discovery
- [ ] GPU texture culling / streaming for large numbers of strip frames
- [ ] Finalize rendering parameters and settings

---

## Gameplay

- [x] Player movement
- [x] Enemy spawning
- [x] Enemy movement
- [x] Enemy health
- [x] Player/enemy collisions
- [x] Knockback
- [ ] Improve enemy variety
- [ ] Enemy attacks
- [ ] Boss enemies
- [ ] Pickups / items
- [ ] Grenades and other explosive sources

---

## Weapons

- [x] Weapon inventory
- [x] Semi-auto weapon
- [x] Shotgun
- [x] Flame weapon
- [x] Laser
- [x] Rocket
- [x] Projectile pooling
- [x] Rocket explosions
- [ ] Expand weapon behavior
- [ ] Additional explosive interactions
- [ ] Weapon balancing

---

## Explosions

The explosion system should remain independent from the rocket weapon.

Potential explosion sources include:

- [x] Rocket impact
- [ ] Enemy collision
- [ ] Boss attacks
- [ ] Grenades
- [ ] Enemy explosive attacks
- [ ] Other future gameplay events

The goal is for any gameplay system to be able to spawn an explosion without depending on the rocket weapon.

---

## Content

- [ ] More enemy types
- [ ] Bosses
- [ ] More weapons
- [ ] Pickups
- [ ] More environments / visual themes
- [ ] Custom sprite sets
- [ ] Sound effects
- [ ] Music
- [ ] Visual effects

---

## Multiplayer

Long-term goal:

- [ ] Local multiplayer
- [ ] Support up to 4 local players
- [ ] Player-specific controls
- [ ] Multiplayer-compatible enemy and projectile systems
- [ ] Multiplayer-compatible camera / viewport behavior

---

## Polish

- [ ] HUD
- [ ] Menus
- [ ] Pause screen
- [ ] Game over / restart flow
- [ ] Better visual feedback
- [ ] Screen shake
- [ ] Audio feedback
- [ ] Performance profiling
- [ ] Final balancing
- [ ] Release build / distribution
