# Crystal of Aetheria

> _A turn-based fantasy in Swift._
> _A story for one hero, four allies, and the song at the end of the sky._

Crystal of Aetheria is a complete turn-based RPG for iPhone, written entirely
in **SwiftUI + AVAudioEngine**. Every pixel of art and every note of music is
generated at runtime — there are no .png, .mp3, or .wav assets anywhere in
the bundle. Heroes, enemies, bosses, backgrounds, spells, the chiptune
soundtrack, and all sound effects are synthesized from code.

```
                        CRYSTAL OF AETHERIA
                              ──────
                a turn-based fantasy in Swift
```

---

## ▶  How to play

1. Open `CrystalOfAetheria.xcodeproj` in **Xcode 15.4 or newer**.
2. Pick an iPhone simulator (iPhone 15, iPhone 16, etc.) or your own device.
3. ⌘R to build & run.

That's it — no Cocoapods, no Swift packages, no external assets. Deployment
target is iOS 17. Tested in portrait orientation on iPhone.

---

## ❖  The Story

> _"Long ago, the world of Aetheria was lit by a single Crystal — a chord of
> pure light suspended above the cloudsea. When the Crystal sang, the seasons
> turned. When it sang, the dead slept. When it sang, the gates that bound
> the Void Below stayed shut. Then, in the year of the Hollow Moon, the
> Crystal shattered…"_

You command five chosen heroes across four chapters, each ending with a boss
fight that grows harder than the last. The final boss has its own original
score.

| # | Chapter            | Boss                                  |
|---|--------------------|---------------------------------------|
| 1 | The Verdwood       | **Garmoth the Plague-Maw**            |
| 2 | The Iron Wastes    | **Magnus the Iron Tyrant**            |
| 3 | The Hollow Frost   | **Lyrith, the Frost Queen**           |
| 4 | The Crystal Tower  | **Mortis, Lord of the Void** _(final)_ |

---

## ⚔  The Party

|        | Hero      | Job class    | Style                                                          |
|--------|-----------|--------------|----------------------------------------------------------------|
| 🏹 | Lyra      | Ranger       | Bow attacks · Venom · Volley · Gale Shot _(limit)_             |
| 🛡 | Cedric    | Knight       | Sword + shield · Iron Oath · Lion's Roar · Aegis _(limit)_     |
| 🗡 | Ardyn     | Dark Knight  | Void blade · Dark Slash · Bloodlust · Soul Eater _(limit)_     |
| 🎩 | Vivienne  | Black Mage   | Fire · Blizzard · Thunder · Firaga · Meteor · Ultima _(limit)_ |
| ☥ | Eldrin    | White Mage   | Cure · Cura · Curaga · Esuna · Holy · Bahamut's Wish _(limit)_ |

Each hero builds a **Limit Break gauge** as they take damage. When it fills,
their signature ultimate ability becomes available — no MP cost.

---

## ✦  Systems

- **Turn-based combat** with speed-rolled turn order and a 1-screen battle
  layout (party on the right, enemies on the left).
- **HP / MP** per hero with classic FF-style formulas
  (`Attack² / (Defense+1) · power / 40 · variance`).
- **Item management:** Potion, Hi-Potion, X-Potion, Ether, Turbo Ether,
  Elixir, Phoenix Down, Antidote, Remedy, Grenade, Mega Bomb, Crystal Shard.
- **Status effects:** Poison, Burn, Freeze, Shock, Shield, Haste, Provoke,
  Doom.
- **Elemental weaknesses & resistances** — Fire melts the frostbound,
  Holy banishes the wraiths, the final boss resists everything but Holy.
- **Limit Break gauge** that fills with damage taken.
- **Escalating boss difficulty.** Each boss has its own scripted move
  pattern and a sub-pattern that triggers when enraged.
- **Procedural chiptune music** with separate tracks for:
  title screen, four region world themes, regular battle, boss battle, the
  final boss, victory fanfare, game over, and ending.
- **Procedural sprites** drawn from SwiftUI `Shape`s — five hero classes,
  twelve regular monsters, and four bosses.

---

## ♪  Audio

Audio is generated entirely live by a custom synth in
[`Audio/AudioEngine.swift`](CrystalOfAetheria/Audio/AudioEngine.swift):

- An `AVAudioSourceNode` calls a render block on the audio thread.
- 8 software voices (`Voice`) generate pulse-square, triangle, white-noise,
  and band-passed noise-sweep waveforms with an ADSR-ish envelope.
- A [`Sequencer`](CrystalOfAetheria/Audio/Sequencer.swift) advances a song
  clock sample-by-sample and fires note events into the voice pool.
- [`MusicComposer`](CrystalOfAetheria/Audio/MusicComposer.swift) defines
  all songs as note-lists (frequency, beat offset, duration, waveform).
- The final boss theme is the most layered: 32-bar loop, two-voice
  countermelody, 16th-note bass, and a drum on every beat.

Music can be toggled on/off from the title screen. SFX too.

---

## 🎨  Graphics

All art is vector. Each hero sprite is a stack of `Shape`s in
[`Views/Sprites/CharacterSprite.swift`](CrystalOfAetheria/Views/Sprites/CharacterSprite.swift)
— the bunny ears on the Viera Ranger, the void aura on the Dark Knight, the
witch hat on the Black Mage, the ankh staff on the White Mage. Idle bob and
attack lunge are SwiftUI animations.

Enemy sprites live in
[`Views/Sprites/EnemySprite.swift`](CrystalOfAetheria/Views/Sprites/EnemySprite.swift),
including all four bosses with custom flourishes (Garmoth's spore plumes,
Magnus's magma cracks, Lyrith's snowstorm orbit, Mortis's pulsing void
sphere).

Backgrounds (`BackgroundView`) layer sky-distant-mid-foreground gradients and
silhouettes per region.

Battle effects (`AbilityEffectOverlay`) are 11 distinct full-screen
animations — slash, arrow volley, fire burst, ice shards, thunder bolt,
shadow wave, holy beam, heal light, wind cutter, meteor, ultima surge.

---

## 🧭  Controls

The whole game is controlled by tapping:

- **Title screen** — tap NEW GAME to begin.
- **Story screen** — tap to advance text. Each line types out one character
  at a time.
- **World map** — tap the highlighted encounter to embark, or tap REST to
  fully restore the party.
- **Battle** — when a hero's turn comes up, tap a command:
  - **Strike / Shoot / Cleave / Smite** — the hero's basic attack.
  - **Skill / Spell** — opens the ability list. Tap an ability, then a
    target.
  - **Item** — opens the inventory. Tap an item, then a target.
  - **Defend** — halve damage taken this round.
  - **Flee** — escape (not allowed in boss battles).
- **Menu** (top-right on world map) — view party, inventory, run stats.

---

## 🧱  Project layout

```
CrystalOfAetheria/
├── CrystalOfAetheriaApp.swift         # @main entry, sets up GameState + audio
├── RootView.swift                     # Scene router
├── Models/
│   ├── JobClass.swift                 # 5 hero classes + stat curves
│   ├── Ability.swift                  # All spells & skills, AbilityLibrary
│   ├── Item.swift                     # Inventory + 12 item types
│   ├── Character.swift                # HP/MP/status/limit gauge per hero
│   ├── Enemy.swift                    # 12 regular monsters + 4 bosses
│   └── Story.swift                    # 4 chapters of scripted encounters
├── Engine/
│   ├── GameState.swift                # Top-level state machine
│   ├── BattleEngine.swift             # Turn loop, AI, command processing
│   └── DamageFormula.swift            # FF-style damage & heal math
├── Audio/
│   ├── AudioEngine.swift              # AVAudioSourceNode synth + voices
│   ├── Sequencer.swift                # Song clock, note dispatch
│   └── MusicComposer.swift            # 9 original songs
└── Views/
    ├── TitleView.swift                # Title screen + star field
    ├── StoryView.swift                # Chapter text crawl
    ├── WorldMapView.swift             # Encounter selection
    ├── BattleView.swift               # Combat scene
    ├── MenuView.swift                 # Party / items / status
    ├── EndScreens.swift               # Victory / GameOver / Credits
    ├── Sprites/
    │   ├── CharacterSprite.swift
    │   ├── EnemySprite.swift
    │   └── BackgroundView.swift
    └── Effects/
        └── BattleEffects.swift        # Spell animations + damage numbers
```

---

## 📜  Credits

Game design, story, code, music, and pixel-pushed-but-actually-vector art:
all written from scratch for this project.

Built with SwiftUI + AVAudioEngine.

> _"Then we end it," he says. "All of it." — Ardyn, Chapter IV_
