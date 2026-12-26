# Turbo Wreckage - Roblox AI Racing Combat Game

A vehicular combat racing game featuring AI opponents, smart NPCs, dynamic gameplay, and multiple unique zones.

---

## Quick Start

1. Open Roblox Studio
2. Create scripts in `ServerScriptService` and `StarterPlayerScripts`
3. Copy code from the provided files
4. Press Play to test!

---

## Features Overview

### World Zones
| Zone | Location | Features |
|------|----------|---------|
| **Hub** | (0, 0, 0) | Central spawn, glowing pillars, teleporter pads |
| **Arena** | (400, 0, 0) | Combat arena, pillars, ramps, obstacles |
| **Circuit** | (-400, 0, 0) | Oval track, barriers, grandstands, finish arch |
| **Desert** | (0, 0, -450) | Dunes, rocks, cacti, ancient temple, oasis |
| **SciFi** | (0, 0, 400) | Neon grid, towers, holograms, floating platforms |

### AI Systems
- **AI Racing Opponents**: Waypoint-based pathfinding with rubber-banding difficulty
- **AI Combat Enemies**: Chase/attack/retreat states with lead targeting
- **Smart NPCs**: Dynamic greetings, quest tracking, mood-based dialogue

### Vehicle Types
| Type | Speed | Health | Armor | Weapons |
|------|-------|--------|-------|---------|
| Standard | 80 | 200 | 1.0 | Ram |
| Speedster | 100 | 150 | 0.8 | Ram, Projectile |
| Tank | 60 | 300 | 1.5 | Ram, Mine |
| Balanced | 85 | 220 | 1.2 | Ram, Projectile, Mine |
| Aggressive | 90 | 180 | 1.0 | Projectile, Mine |
| **DIMI BEAST** | 150 | 250 | 2.0 | Ram, Projectile, Mine, Nuke, Grenade |

### Weapon Models
| Weapon | Description |
|--------|-------------|
| **Projectile** | Yellow neon projectile with trail |
| **Mine** | Red pulsing mine with spikes |
| **Grenade** | Bouncing explosive with lever |
| **Nuke** | Full rocket with fins and engines |
| **EMP** | Electric pulse with expanding rings |
| **Shield** | Blue force field bubble |

---

## Controls

| Key | Action |
|-----|--------|
| W/S | Accelerate/Reverse |
| A/D | Steer Left/Right |
| SPACE | Brake |
| SHIFT | Boost |
| R | Fire Projectile |
| F | Activate Ram |
| Q | Drop Mine |
| G | Drop Grenade |
| E | Switch Weapon |
| T | Honk Horn |
| H | Repair |
| V | Shield |
| J | EMP Pulse |
| X | Camera Mode |
| Click | Aim & Fire |
| TAB | Toggle Controls |
| B | Spawn Secret Vehicle |
| N | Launch Nuke |

---

## Secret Vehicle

**Unlock Code:** Type in chat: `i love antoniosdimi`

Once unlocked:
- Press **B** to spawn **DIMI BEAST**
- Press **N** to launch a devastating NUKE!

### DIMI BEAST Features
- Speed: 150 (fastest!)
- Health: 250
- Armor: 2.0 (most durable!)
- Golden neon body with wings
- Dual nuke launchers
- Particle aura effects

---

## Leaderboard System

Track your progress with the in-game leaderboard!

### Statistics Tracked
- **Kills** - Destroy enemy vehicles (+100 points)
- **Deaths** - Vehicle destroyed (-25 points)
- **Wins** - Race victory (+500 points)
- **Races** - Races completed (+10 points)
- **K/D Ratio** - Kill/Death ratio

### Score Formula
```
Score = (Kills × 100) - (Deaths × 25) + (Wins × 500) + (Races × 10)
```

### Leaderboard Features
- Top 10 players displayed
- Real-time updates
- Kill notifications
- Score broadcast system
- Press "LB" button to toggle
- 3D trophy showing kill leader

### Roblox Default Leaderboard
Integrated stats in Roblox's default leaderboard:
| Stat | Description |
|------|-------------|
| **Kills** | Total kills |
| **Deaths** | Total deaths |
| **Wins** | Race wins |
| **Score** | Total score |
| **Rank** | Current position |
| **K/D** | Kill/Death ratio |

### Kill Leader System
- **3D Trophy** at center of map displays current kill leader
- When someone becomes #1 in kills:
  - Golden popup for ALL players: "🏆 NEW KILL LEADER! 🏆"
  - Trophy updates with player name and kill count
  - Celebration effects

### Death Memes (50+ Options)
When someone dies, ALL players see random memes:
```
💀 [PlayerName] died!
"rip bozo"
"GG EZ"
"Skill issue"
"L + Ratio"
"Copium levels: MAX"
"Touch grass challenge: FAILED"
...and more!
```

### Kill Celebrations (25+ Options)
When you get a kill, you see:
```
💀 KILL CONFIRMED!
"Get destroyed!"
"Flawless victory!"
"Godlike!"
...and more!
```

---

## Rickroll Room

**Trigger:** Type in chat: `rickroll`

When triggered:
1. Player teleported to hidden room
2. 30 second timer (can't leave early!)
3. Disco ball with changing colored lights
4. Confetti particles
5. Rickroll music playing
6. Rotating lyrics on screen:
   - "🎵 NEVER GONNA GIVE YOU UP 🎵"
   - "🎵 NEVER GONNA LET YOU DOWN 🎵"
   - etc.
7. After 30 seconds, escape notification sent to all players

---

## Game Flow

1. **Lobby** - Players spawn, select vehicles
2. **Countdown** - 5-second countdown
3. **Racing** - Complete laps, fight enemies
4. **Finish** - Winner determined
5. **Reset** - Game resets

---

## NPC Interactions

Approach NPCs and click to interact:
- Get quest assignments
- Receive tips and encouragement
- Mood-based dialogue reactions

### Quest System
1. **First Blood** - Destroy your first enemy
2. **Race Champion** - Win without damage
3. **Speed Demon** - Lap under 60 seconds

---

## File Structure

```
roblox_turbo_wreckage/
├── ServerScriptService/
│   ├── MainServer.lua
│   ├── Config.lua
│   ├── GameManager.lua
│   ├── VehicleController.lua
│   ├── VehicleSpawner.lua
│   ├── AIRacingOpponent.lua
│   ├── AICombatEnemy.lua
│   ├── SmartNPC.lua
│   ├── RaceTrack.lua
│   ├── WorldMap.lua
│   ├── CombatSystem.lua
│   ├── SecretUnlock.lua
│   ├── WeaponModels.lua
│   ├── Leaderboard.lua
│   └── RickrollRoom.lua
└── StarterPlayerScripts/
    ├── MainClient.lua
    ├── PlayerController.lua
    └── HUDController.lua
```

---

## Difficulty Scaling

| Level | Aggression | Speed | Accuracy |
|-------|-----------|-------|----------|
| Easy | 0.5 | 0.8× | 60% |
| Medium | 0.7 | 1.0× | 75% |
| Hard | 0.9 | 1.2× | 90% |

---

## Tips for AI Competition

1. **Racing AI** - Focus on waypoint optimization and rubber-banding
2. **Combat AI** - Adjust aggression/speed for desired difficulty
3. **Smart NPCs** - Customize dialogue for better player experience
4. **Balance** - Test with different player counts

---

## Credits

Created for Roblox AI Competition
Good luck!
