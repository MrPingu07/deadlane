# Retro Car Game

A small retro-style top-down car game built with **Lua + LÖVE2D**, focused on simple gameplay, modular systems, data-driven weapons, object pooling, and clean separation of responsibilities.

The project is intentionally kept lightweight: gameplay systems should remain independent, predictable, and easy to extend without turning `main.lua` or `game.lua` into a monolithic collection of behavior.

---

## Current Status

The core gameplay loop is already functional:

* Player movement
* Enemy car spawning
* Enemy movement
* Player ↔ enemy collision
* Player knockback
* Enemy destruction on player collision
* Projectile object pool
* Projectile lifetime
* Projectile viewport cleanup
* Weapon inventory
* Weapon cycling
* Semi-auto weapon
* Shotgun
* Continuous laser
* Continuous flamethrower
* Per-projectile damage
* Enemy health
* Enemy destruction when HP reaches `0`
* Weapon cooldowns
* Weapon-specific behavior without hardcoding weapon slots

The project is currently focused on building the weapon system and combat layer.

---

# Architecture

The project follows a modular architecture where each system owns its own behavior.

```text
main.lua
   │
   ▼
game.lua
   │
   ├── player.lua
   ├── road.lua
   ├── roadlines.lua
   ├── sky.lua
   ├── enemy.lua
   ├── collision.lua
   ├── projectile.lua
   └── inventory.lua
          │
          └── weapons/
                 ├── semiauto.lua
                 ├── shotgun.lua
                 ├── flame.lua
                 ├── laser.lua
                 └── rocket.lua
```

The goal is that higher-level systems do not need to know the internal implementation of individual weapons.

For example, `game.lua` does not care whether the current weapon is a shotgun, laser, or rocket.

It simply communicates with the currently equipped weapon through its common interface.

---

# Main Loop

`main.lua` is intentionally minimal.

Its responsibility is to delegate the LÖVE callbacks to `game.lua`.

Conceptually:

```text
love.load()
    ↓
game.load()

love.update(dt)
    ↓
game.update(dt)

love.draw()
    ↓
game.draw()

love.keypressed(key)
    ↓
game.keypressed(key)
```

Gameplay behavior does not belong in `main.lua`.

---

# Game Controller

## `game.lua`

`game.lua` coordinates the major gameplay systems.

It is responsible for the order in which systems are updated and drawn.

The current update flow is approximately:

```text
player.update()
roadLines.update()
enemy.update()
projectile.update()

currentWeapon.update()

projectile ↔ enemy collisions

player ↔ enemy collisions
```

The important architectural rule is that `game.lua` should coordinate systems rather than implement their internal behavior.

---

# Player

## `player.lua`

The player owns:

* Position
* Dimensions
* Movement speed
* Keyboard movement
* Knockback
* Knockback decay
* Screen boundaries
* Collision cooldown

The player can be pushed by enemy cars after a collision.

The knockback is intentionally independent from normal movement.

---

# Enemy System

## `enemy.lua`

Enemies are spawned dynamically and move from right to left.

Each enemy contains:

```lua
x
y
width
height
speed
health
```

Enemy spawning includes vertical separation logic so cars do not spawn directly on top of each other.

### Health

Enemies currently start with:

```text
100 HP
```

Damage is centralized through:

```lua
enemy.takeDamage(enemy, damage)
```

Damage cannot reduce HP below zero.

An enemy is removed when:

```text
health <= 0
```

The HP value is currently displayed above each enemy as a debug visualization.

---

# Collision System

## `collision.lua`

Collision logic is centralized here.

Current responsibilities include:

### Rectangle collision

```lua
collision.check(a, b)
```

### Knockback direction

```lua
collision.getKnockbackDirection(player, enemy)
```

The knockback direction is calculated from the enemy toward the player, causing the player to move away from the collision.

---

# Projectile System

## `projectile.lua`

Projectiles use a fixed-size object pool.

There is no per-shot table allocation.

Current pool:

```text
100 projectiles
```

The pool contains reusable projectile objects.

Each projectile contains properties such as:

```text
x
y
width
height

dx
dy
speed

lifetime
offscreenTime

damage

active
```

### Spawning

Weapons request a projectile through:

```lua
projectile.spawn(...)
```

The first inactive projectile in the pool is reused.

If the pool is full, `spawn()` returns `nil`.

---

## Projectile Lifetime

Projectiles can expire through:

1. Explicit lifetime
2. Leaving the viewport

A projectile that remains outside the viewport for approximately:

```text
200 ms
```

is automatically deactivated.

The viewport test considers both:

```text
X axis
Y axis
```

This prevents projectiles from remaining active indefinitely outside the visible game area.

---

# Inventory

## `inventory.lua`

The player currently has a debug inventory containing five weapons.

The current development order is:

```text
Slot 1 → Semiauto
Slot 2 → Shotgun
Slot 3 → Flame
Slot 4 → Laser
Slot 5 → Rocket
```

The inventory is cycled with:

```text
Q
```

The intended final design may use fewer weapon slots, but development currently exposes all weapons simultaneously for testing.

The important rule is that weapon behavior must **not depend on its slot number**.

Weapons are accessed through:

```lua
inventory.getCurrentWeapon()
```

---

# Weapon Interface

All weapons are expected to expose the same basic interface:

```lua
weapon.update(dt, player, enemies, firing)
weapon.fire(player)
weapon.draw(player)
```

This allows `game.lua` to remain completely agnostic about the currently equipped weapon.

Conceptually:

```text
                Current Weapon
                     │
          ┌──────────┼──────────┐
          ▼          ▼          ▼
       update()    fire()     draw()
```

The weapon itself decides what those operations mean.

---

# Weapon Trigger Types

Weapons do not all behave the same way.

## PRESS

The weapon fires once when the attack button is pressed.

Currently:

```text
Semiauto
Shotgun
Rocket
```

Holding the attack button does not repeatedly fire them.

---

## HOLD

The weapon remains active while the attack button is held.

Currently:

```text
Flame
Laser
```

This distinction is important because `love.keyboard.isDown()` represents a held state, not a single button press.

The game controller therefore detects the initial press separately when necessary.

---

# Semiauto

## `weapons/semiauto.lua`

Current damage:

```text
33 damage / projectile
```

The weapon fires one projectile per attack press.

It has its own cooldown.

The projectile travels forward along the X axis.

---

# Shotgun

## `weapons/shotgun.lua`

Current configuration:

```text
8 pellets
20 damage / pellet
40° spread
450 projectile speed
1 second projectile lifetime
```

Each trigger press generates eight independent projectiles.

Each pellet has its own collision and damage event.

The spread forms an arc centered on the player's forward direction.

---

# Flamethrower

## `weapons/flame.lua`

The flamethrower is a continuous weapon.

It is activated while the attack button is held.

Current design:

```text
10 damage / particle
50 ms fire interval
```

Each emission creates multiple particles.

Particles have randomized:

* Speed
* Spread
* Size
* Lifetime

The intended behavior is a dense, short-range stream rather than a single projectile.

Conceptually:

```text
Player
  ───────→ ·
      ───→ · ·
        ─→ · · ·
      ───→ · ·
  ───────→ ·
```

The flamethrower uses the projectile pool rather than allocating new projectile objects dynamically.

---

# Laser

## `weapons/laser.lua`

The laser is a continuous, instantaneous beam.

It does **not** use the projectile system.

While the attack button is held:

```text
Player ─────────────────── Enemy
```

The laser travels along the X axis.

It stops at the **first enemy it encounters**.

Enemies behind that enemy are not affected.

### Damage

```text
5 damage every 50 ms
```

Damage is therefore independent of frame rate.

The laser uses an internal timer rather than dealing damage once per frame.

The beam disappears immediately when the attack button is released.

---

# Rocket

## `weapons/rocket.lua`

The rocket weapon currently exists as an interface placeholder.

It follows the same weapon contract:

```lua
rocket.update(...)
rocket.fire(...)
rocket.draw(...)
```

Its gameplay behavior is not yet implemented.

---

# Damage Model

Damage is currently attached to the source of the attack.

Projectile-based weapons set:

```lua
projectile.damage
```

The enemy receives damage through:

```lua
enemy.takeDamage(...)
```

This centralization prevents different weapons from implementing incompatible HP rules.

Current values:

| Weapon   |          Damage |
| -------- | --------------: |
| Semiauto | 33 / projectile |
| Shotgun  |     20 / pellet |
| Flame    |   10 / particle |
| Laser    |       5 / 50 ms |
| Rocket   |             TBD |

Enemy base health:

```text
100 HP
```

---

# Object Pooling

Projectile creation is pool-based.

The project deliberately avoids continuously creating and destroying projectile tables during gameplay.

Instead:

```text
Pool
 │
 ├── inactive
 ├── inactive
 ├── active
 ├── active
 ├── inactive
 └── ...
```

When a weapon fires:

```text
find inactive projectile
        ↓
initialize it
        ↓
active = true
```

When it expires:

```text
active = false
```

The same object can then be reused by a future shot.

This is particularly important for the flamethrower, where many particles can be generated rapidly.

---

# Current Controls

```text
WASD
    Move

SPACE
    Attack

Q
    Cycle weapon
```

The inventory currently exposes all five weapons for development and testing.

---

# Development Philosophy

The project prioritizes:

### Modularity

Systems should be replaceable without rewriting unrelated systems.

### Encapsulation

Weapons own weapon behavior.

Enemies own enemy behavior.

The projectile system owns projectile lifetime and pooling.

The collision module owns collision calculations.

### No slot-dependent behavior

Never assume:

```lua
slot == 4
```

means laser.

The inventory determines which weapon is equipped; the weapon itself determines its behavior.

### Pooling

Frequently created gameplay objects should use reusable pools whenever practical.

### Deterministic timing

Cooldowns, damage intervals, and lifetimes should be based on `dt`, not frame count.

### Simple systems

Avoid abstraction for abstraction's sake.

The goal is not to build an elaborate engine.

The goal is to have a small game whose systems remain understandable as the project grows.

---

# Development Roadmap

## Combat

* [x] Projectile pool
* [x] Projectile damage
* [x] Enemy health
* [x] Enemy destruction
* [x] Semiauto
* [x] Shotgun
* [x] Laser
* [x] Flamethrower
* [ ] Rocket
* [ ] Explosion / area damage
* [ ] Weapon balancing

## Player

* [x] Movement
* [x] Enemy collision
* [x] Knockback
* [x] Collision cooldown
* [ ] Additional player feedback

## Weapons

* [x] Inventory
* [x] Weapon cycling
* [x] Press-type weapons
* [x] Hold-type weapons
* [x] Shared weapon interface
* [ ] Final weapon slot count
* [ ] Final weapon selection UI

## Visual Feedback

* [x] Basic projectile rendering
* [x] Laser rendering
* [x] Enemy HP debug display
* [ ] Flamethrower visual refinement
* [ ] Rocket visuals
* [ ] Explosion effects
* [ ] Hit effects
* [ ] Muzzle effects

---

# Project Structure

```text
.
├── main.lua
├── game.lua
├── player.lua
├── enemy.lua
├── collision.lua
├── projectile.lua
├── inventory.lua
│
├── road.lua
├── roadlines.lua
├── sky.lua
│
└── weapons/
    ├── semiauto.lua
    ├── shotgun.lua
    ├── flame.lua
    ├── laser.lua
    └── rocket.lua
```

---

# Philosophy

The project is intentionally being built incrementally.

A feature should first work mechanically.

Then its behavior can be refined.

Then its visuals can be added.

The architecture should make it possible to add new weapons without rewriting the game loop.

The desired end state is a small, fast, predictable codebase where adding a new weapon means primarily creating one new module rather than modifying the entire game.

---

## License

See `LICENSE`.
