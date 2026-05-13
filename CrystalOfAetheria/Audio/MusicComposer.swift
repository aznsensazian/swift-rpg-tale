import Foundation

/// All songs are written here as note lists. They loop seamlessly via the
/// sequencer's modulo-by-loop-beats clock.
///
/// Each track has at least three layers:
///   * lead   — pulse wave melody
///   * harmony / arpeggios — pulse wave countermelody
///   * bass   — triangle wave bass line
/// Boss themes add a 4th: a noise channel "drum" pattern.
enum MusicComposer {

    static func song(for track: MusicTrack) -> Song {
        switch track {
        case .titleTheme:              return titleTheme()
        case .worldTheme(let region):  return worldTheme(region: region)
        case .battleTheme:             return battleTheme()
        case .bossTheme:               return bossTheme()
        case .finalBossTheme:          return finalBossTheme()
        case .victoryFanfare:          return victoryFanfare()
        case .gameOverTheme:           return gameOverTheme()
        case .endingTheme:             return endingTheme()
        case .creditsTheme:            return creditsTheme()
        }
    }

    // MARK: - Helpers

    private static func n(_ freq: Double, beat: Double, dur: Double,
                          wf: Voice.Waveform = .pulse(0.5),
                          amp: Float = 0.16) -> SongNote {
        SongNote(frequency: freq, duration: dur, waveform: wf, amplitude: amp, delaySamples: 0, beatOffset: beat)
    }

    private static func bass(_ freq: Double, beat: Double, dur: Double = 0.5, amp: Float = 0.18) -> SongNote {
        SongNote(frequency: freq, duration: dur, waveform: .triangle, amplitude: amp, delaySamples: 0, beatOffset: beat)
    }

    private static func drum(_ beat: Double, amp: Float = 0.22) -> SongNote {
        // short noise burst as kick/snare
        SongNote(frequency: 0, duration: 0.08, waveform: .noise, amplitude: amp, delaySamples: 0, beatOffset: beat)
    }

    // MARK: - Tracks

    /// Title Theme — gentle, mysterious, Final Fantasy "Prelude" vibe with
    /// rising arpeggios over a slow triangle pad.
    private static func titleTheme() -> Song {
        var notes: [SongNote] = []
        let bpm = 80.0
        let loopBeats = 32.0

        // Arpeggios in C-major / A-minor (Aeolian wash)
        let arp1: [Double] = [Pitch.C4, Pitch.E4, Pitch.G4, Pitch.B4, Pitch.C5, Pitch.B4, Pitch.G4, Pitch.E4]
        let arp2: [Double] = [Pitch.A3, Pitch.C4, Pitch.E4, Pitch.G4, Pitch.A4, Pitch.G4, Pitch.E4, Pitch.C4]
        let arp3: [Double] = [Pitch.F3, Pitch.A3, Pitch.C4, Pitch.E4, Pitch.F4, Pitch.E4, Pitch.C4, Pitch.A3]
        let arp4: [Double] = [Pitch.G3, Pitch.B3, Pitch.D4, Pitch.F4, Pitch.G4, Pitch.F4, Pitch.D4, Pitch.B3]

        let pattern: [[Double]] = [arp1, arp2, arp3, arp4]
        for (block, pat) in pattern.enumerated() {
            for (i, p) in pat.enumerated() {
                notes.append(n(p, beat: Double(block) * 8.0 + Double(i) * 1.0, dur: 0.95,
                               wf: .triangle, amp: 0.14))
            }
        }

        // Lead melody (sparse, dreamy)
        let leadPattern: [(Double, Double, Double)] = [
            (Pitch.E5, 4,  3),
            (Pitch.D5, 7,  1),
            (Pitch.C5, 8,  4),
            (Pitch.B4, 12, 3),
            (Pitch.A4, 15, 1),
            (Pitch.G4, 16, 4),
            (Pitch.E4, 20, 2),
            (Pitch.D4, 22, 2),
            (Pitch.C4, 24, 6),
        ]
        for (p, b, d) in leadPattern {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.25), amp: 0.16))
        }

        // Bass
        let bassPattern: [(Double, Double)] = [
            (Pitch.C2, 0), (Pitch.C2, 4),
            (Pitch.A2, 8), (Pitch.A2, 12),
            (Pitch.F2, 16), (Pitch.F2, 20),
            (Pitch.G2, 24), (Pitch.G2, 28),
        ]
        for (f, b) in bassPattern { notes.append(bass(f, beat: b, dur: 3.5, amp: 0.18)) }

        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    /// World map themes vary by region for tonal flavor.
    private static func worldTheme(region: WorldRegion) -> Song {
        switch region {
        case .verdwood:    return verdwoodTheme()
        case .ironWastes:  return ironWastesTheme()
        case .hollowFrost: return hollowFrostTheme()
        case .crystalTower: return crystalTowerTheme()
        }
    }

    private static func verdwoodTheme() -> Song {
        // Pastoral, hopeful — D-major.
        var notes: [SongNote] = []
        let bpm = 112.0
        let loopBeats = 16.0

        let melody: [(Double, Double, Double)] = [
            (Pitch.A4, 0, 0.95), (Pitch.B4, 1, 0.45), (Pitch.A4, 1.5, 0.45),
            (Pitch.G4, 2, 1.45), (Pitch.Fs4, 3.5, 0.45),
            (Pitch.E4, 4, 0.95), (Pitch.Fs4, 5, 0.95), (Pitch.G4, 6, 1.95),
            (Pitch.A4, 8, 0.95), (Pitch.D5, 9, 0.95), (Pitch.Cs4 + 1, 10, 0.95),
            (Pitch.B4, 11, 0.45), (Pitch.A4, 11.5, 0.45),
            (Pitch.G4, 12, 1.95), (Pitch.Fs4, 14, 1.95),
        ]
        for (p, b, d) in melody {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.16))
        }

        // Harmony
        let harm: [(Double, Double)] = [
            (Pitch.D4, 0), (Pitch.D4, 2), (Pitch.D4, 4), (Pitch.D4, 6),
            (Pitch.A3, 8), (Pitch.A3, 10), (Pitch.G3, 12), (Pitch.G3, 14),
        ]
        for (p, b) in harm { notes.append(n(p, beat: b, dur: 1.8, wf: .pulse(0.25), amp: 0.10)) }

        // Bass
        for b in stride(from: 0.0, through: loopBeats - 1, by: 1.0) {
            let beat = b
            let root: Double = beat < 8 ? Pitch.D2 : Pitch.G2
            notes.append(bass(root, beat: beat, dur: 0.9, amp: 0.20))
        }
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    private static func ironWastesTheme() -> Song {
        // Marching, ominous — D-minor.
        var notes: [SongNote] = []
        let bpm = 96.0
        let loopBeats = 16.0

        let melody: [(Double, Double, Double)] = [
            (Pitch.D4, 0, 0.95), (Pitch.F4, 1, 0.95), (Pitch.A4, 2, 0.95), (Pitch.F4, 3, 0.95),
            (Pitch.D4, 4, 1.95), (Pitch.C4, 6, 1.95),
            (Pitch.D4, 8, 0.95), (Pitch.F4, 9, 0.95), (Pitch.G4, 10, 0.95), (Pitch.F4, 11, 0.95),
            (Pitch.E4, 12, 1.95), (Pitch.D4, 14, 1.95),
        ]
        for (p, b, d) in melody {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.16))
        }
        // Pedal bass
        for b in stride(from: 0.0, through: loopBeats - 1, by: 1.0) {
            notes.append(bass(Pitch.D2, beat: b, dur: 0.45, amp: 0.18))
        }
        // Subtle drum on every other beat
        for b in stride(from: 1.0, through: loopBeats - 1, by: 2.0) {
            notes.append(drum(b, amp: 0.14))
        }
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    private static func hollowFrostTheme() -> Song {
        // Cold, sparkling — F# minor pentatonic.
        var notes: [SongNote] = []
        let bpm = 90.0
        let loopBeats = 16.0

        // High shimmering arpeggios
        let shimmer: [Double] = [Pitch.Fs4, Pitch.A4, Pitch.B4, Pitch.D5, Pitch.E5, Pitch.D5, Pitch.B4, Pitch.A4]
        for (i, p) in shimmer.enumerated() {
            notes.append(n(p, beat: Double(i) * 0.5, dur: 0.45, wf: .triangle, amp: 0.13))
        }
        for (i, p) in shimmer.reversed().enumerated() {
            notes.append(n(p, beat: 8.0 + Double(i) * 0.5, dur: 0.45, wf: .triangle, amp: 0.13))
        }

        let melody: [(Double, Double, Double)] = [
            (Pitch.B4, 0, 1.95), (Pitch.A4, 2, 0.95), (Pitch.Fs4, 3, 0.95),
            (Pitch.E4, 4, 2.95), (Pitch.Fs4, 7, 0.95),
            (Pitch.A4, 8, 1.95), (Pitch.Fs4, 10, 0.95), (Pitch.E4, 11, 0.95),
            (Pitch.D4, 12, 2.95), (Pitch.Fs4, 15, 0.95),
        ]
        for (p, b, d) in melody {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.18))
        }
        // Long pad bass
        notes.append(bass(Pitch.Fs4 / 2, beat: 0, dur: 3.5, amp: 0.18))
        notes.append(bass(Pitch.D4 / 2,  beat: 4, dur: 3.5, amp: 0.18))
        notes.append(bass(Pitch.A4 / 2,  beat: 8, dur: 3.5, amp: 0.18))
        notes.append(bass(Pitch.E4 / 2,  beat: 12, dur: 3.5, amp: 0.18))
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    private static func crystalTowerTheme() -> Song {
        // Dread-filled, suspenseful — slow E-minor with held drones.
        var notes: [SongNote] = []
        let bpm = 76.0
        let loopBeats = 16.0

        // Long ominous chords
        for (i, p) in [Pitch.E4, Pitch.G4, Pitch.B4, Pitch.E5].enumerated() {
            notes.append(n(p, beat: 0, dur: 3.8, wf: .triangle, amp: 0.10 - Float(i) * 0.005))
        }
        for (i, p) in [Pitch.D4, Pitch.F4, Pitch.A4, Pitch.D5].enumerated() {
            notes.append(n(p, beat: 4, dur: 3.8, wf: .triangle, amp: 0.10 - Float(i) * 0.005))
        }
        for (i, p) in [Pitch.C4, Pitch.E4, Pitch.G4, Pitch.C5].enumerated() {
            notes.append(n(p, beat: 8, dur: 3.8, wf: .triangle, amp: 0.10 - Float(i) * 0.005))
        }
        for (i, p) in [Pitch.B3, Pitch.D4, Pitch.F4, Pitch.B4].enumerated() {
            notes.append(n(p, beat: 12, dur: 3.8, wf: .triangle, amp: 0.10 - Float(i) * 0.005))
        }
        // Slow lead motif
        let melody: [(Double, Double, Double)] = [
            (Pitch.B4, 1, 2.5), (Pitch.G4, 5, 2.5), (Pitch.E4, 9, 2.5), (Pitch.D4, 13, 2.5),
        ]
        for (p, b, d) in melody {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.16))
        }
        // Drone
        notes.append(bass(Pitch.E2, beat: 0, dur: 15.5, amp: 0.14))
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    /// Battle theme — uptempo, driving.
    private static func battleTheme() -> Song {
        var notes: [SongNote] = []
        let bpm = 156.0
        let loopBeats = 16.0

        // Lead riff (A-minor pentatonic with chromatic passing tones)
        let riff: [(Double, Double, Double)] = [
            (Pitch.A4, 0, 0.45), (Pitch.C5, 0.5, 0.45),
            (Pitch.E5, 1, 0.45), (Pitch.D5, 1.5, 0.45),
            (Pitch.C5, 2, 0.45), (Pitch.A4, 2.5, 0.45),
            (Pitch.E5, 3, 0.95),
            (Pitch.G4, 4, 0.45), (Pitch.A4, 4.5, 0.45),
            (Pitch.C5, 5, 0.45), (Pitch.B4, 5.5, 0.45),
            (Pitch.A4, 6, 0.95), (Pitch.G4, 7, 0.95),
            (Pitch.F4, 8, 0.45), (Pitch.A4, 8.5, 0.45),
            (Pitch.C5, 9, 0.45), (Pitch.D5, 9.5, 0.45),
            (Pitch.E5, 10, 0.95), (Pitch.D5, 11, 0.95),
            (Pitch.C5, 12, 0.45), (Pitch.E5, 12.5, 0.45),
            (Pitch.G5, 13, 0.45), (Pitch.E5, 13.5, 0.45),
            (Pitch.A4, 14, 1.95),
        ]
        for (p, b, d) in riff {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.16))
        }
        // Harmony pulse (third above)
        for (p, b, d) in riff {
            notes.append(n(p * 1.25, beat: b, dur: d, wf: .pulse(0.25), amp: 0.10))
        }
        // Bass — driving 8th notes on tonic/sub
        for b in stride(from: 0.0, through: loopBeats - 0.5, by: 0.5) {
            let chord: Double
            if b < 4         { chord = Pitch.A2 }
            else if b < 8    { chord = Pitch.F2 }
            else if b < 12   { chord = Pitch.G2 }
            else             { chord = Pitch.A2 }
            notes.append(bass(chord, beat: b, dur: 0.45, amp: 0.20))
        }
        // Snare on 2 & 4, kick on 1 & 3 (every beat)
        for beat in 0..<Int(loopBeats) {
            notes.append(drum(Double(beat), amp: 0.16))
        }
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    /// Boss theme — darker, slower, heavier.
    private static func bossTheme() -> Song {
        var notes: [SongNote] = []
        let bpm = 138.0
        let loopBeats = 16.0

        // Ominous D-minor motif
        let motif: [(Double, Double, Double)] = [
            (Pitch.D4, 0, 0.45), (Pitch.D4, 0.5, 0.45),
            (Pitch.F4, 1, 0.45), (Pitch.A4, 1.5, 0.45),
            (Pitch.G4, 2, 0.45), (Pitch.F4, 2.5, 0.45),
            (Pitch.E4, 3, 0.95),
            (Pitch.D4, 4, 0.45), (Pitch.D4, 4.5, 0.45),
            (Pitch.F4, 5, 0.45), (Pitch.A4, 5.5, 0.45),
            (Pitch.A4, 6, 0.45), (Pitch.G4, 6.5, 0.45),
            (Pitch.F4, 7, 0.95),
            (Pitch.As4, 8, 0.95), (Pitch.A4, 9, 0.95),
            (Pitch.G4, 10, 0.95), (Pitch.F4, 11, 0.95),
            (Pitch.E4, 12, 0.95), (Pitch.D4, 13, 0.95),
            (Pitch.Cs4, 14, 0.95), (Pitch.D4, 15, 0.95),
        ]
        for (p, b, d) in motif {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.20))
        }
        // Counter pulse (octave up)
        for (p, b, d) in motif {
            notes.append(n(p * 2, beat: b + 0.25, dur: d * 0.9, wf: .pulse(0.25), amp: 0.08))
        }
        // Heavy bass
        for b in stride(from: 0.0, through: loopBeats - 0.5, by: 0.5) {
            notes.append(bass(Pitch.D2, beat: b, dur: 0.45, amp: 0.22))
        }
        // Drums — kick on 1/3, snare on 2/4
        for beat in stride(from: 0.0, through: loopBeats - 0.25, by: 0.5) {
            notes.append(drum(beat, amp: beat.truncatingRemainder(dividingBy: 1) == 0 ? 0.22 : 0.16))
        }
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    /// FINAL BOSS — epic, fast, layered, longer loop.
    private static func finalBossTheme() -> Song {
        var notes: [SongNote] = []
        let bpm = 168.0
        let loopBeats = 32.0

        // Section A — fast descending Phrygian motif
        let secA: [(Double, Double, Double)] = [
            (Pitch.E5, 0, 0.20), (Pitch.D5, 0.25, 0.20),
            (Pitch.C5, 0.5, 0.20), (Pitch.B4, 0.75, 0.20),
            (Pitch.A4, 1, 0.20), (Pitch.G4, 1.25, 0.20),
            (Pitch.F4, 1.5, 0.20), (Pitch.E4, 1.75, 0.20),
            (Pitch.A4, 2, 0.70), (Pitch.G4, 2.75, 0.20),
            (Pitch.F4, 3, 0.95),
            (Pitch.E5, 4, 0.20), (Pitch.D5, 4.25, 0.20),
            (Pitch.C5, 4.5, 0.20), (Pitch.B4, 4.75, 0.20),
            (Pitch.A4, 5, 0.20), (Pitch.G4, 5.25, 0.20),
            (Pitch.F4, 5.5, 0.20), (Pitch.E4, 5.75, 0.20),
            (Pitch.D4, 6, 1.95),
        ]
        for (p, b, d) in secA {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.20))
        }

        // Section B — heroic lead
        let secB: [(Double, Double, Double)] = [
            (Pitch.A5, 8, 0.95), (Pitch.G5, 9, 0.45), (Pitch.F5, 9.5, 0.45),
            (Pitch.E5, 10, 1.95), (Pitch.F5, 12, 0.95), (Pitch.E5, 13, 0.45),
            (Pitch.D5, 13.5, 0.45), (Pitch.C5, 14, 1.95),
            (Pitch.B4, 16, 0.95), (Pitch.A4, 17, 0.45), (Pitch.B4, 17.5, 0.45),
            (Pitch.C5, 18, 1.95), (Pitch.D5, 20, 0.95),
            (Pitch.E5, 21, 0.45), (Pitch.F5, 21.5, 0.45),
            (Pitch.A5, 22, 1.95),
            (Pitch.G5, 24, 0.95), (Pitch.F5, 25, 0.95),
            (Pitch.E5, 26, 0.95), (Pitch.D5, 27, 0.95),
            (Pitch.C5, 28, 0.95), (Pitch.B4, 29, 0.95),
            (Pitch.A4, 30, 1.95),
        ]
        for (p, b, d) in secB {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.22))
        }

        // Counter-melody (fifth below)
        for (p, b, d) in secB {
            notes.append(n(p * 0.6674, beat: b, dur: d, wf: .pulse(0.25), amp: 0.10))
        }

        // Heavy bass — 16th note attack
        for b in stride(from: 0.0, through: loopBeats - 0.25, by: 0.25) {
            let chord: Double
            let m = Int(b) % 16
            if m < 4         { chord = Pitch.A2 }
            else if m < 8    { chord = Pitch.F2 }
            else if m < 12   { chord = Pitch.G2 }
            else             { chord = Pitch.D2 }
            notes.append(bass(chord, beat: b, dur: 0.22, amp: 0.24))
        }

        // Drums — relentless
        for b in stride(from: 0.0, through: loopBeats - 0.25, by: 0.25) {
            let amp: Float = (b.truncatingRemainder(dividingBy: 1) < 0.001) ? 0.24 : 0.14
            notes.append(drum(b, amp: amp))
        }

        // Punctuating brass-style stabs in section A
        for b in stride(from: 0.0, through: 7.0, by: 4.0) {
            notes.append(n(Pitch.A2, beat: b, dur: 0.3, wf: .pulse(0.5), amp: 0.25))
            notes.append(n(Pitch.E3, beat: b, dur: 0.3, wf: .pulse(0.5), amp: 0.20))
        }

        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    /// Victory fanfare — bright, classic.
    private static func victoryFanfare() -> Song {
        var notes: [SongNote] = []
        let bpm = 140.0
        let loopBeats = 12.0

        let melody: [(Double, Double, Double)] = [
            (Pitch.C5, 0, 0.15), (Pitch.C5, 0.2, 0.15), (Pitch.C5, 0.4, 0.15),
            (Pitch.C5, 0.6, 0.95), (Pitch.Gs4, 1.6, 0.95),
            (Pitch.As4, 2.6, 0.95), (Pitch.C5, 3.6, 1.95),
            (Pitch.G4, 6, 0.95), (Pitch.As4, 7, 0.95), (Pitch.C5, 8, 2.95),
        ]
        for (p, b, d) in melody {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.24))
        }
        // Harmony a third up
        for (p, b, d) in melody {
            notes.append(n(p * 1.26, beat: b, dur: d, wf: .pulse(0.25), amp: 0.14))
        }
        // Bass
        notes.append(bass(Pitch.C3, beat: 0, dur: 1.5, amp: 0.22))
        notes.append(bass(Pitch.Gs4 / 2, beat: 1.6, dur: 0.9, amp: 0.22))
        notes.append(bass(Pitch.As4 / 2, beat: 2.6, dur: 0.9, amp: 0.22))
        notes.append(bass(Pitch.C3, beat: 3.6, dur: 1.9, amp: 0.22))
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    /// Game over — slow, sorrowful.
    private static func gameOverTheme() -> Song {
        var notes: [SongNote] = []
        let bpm = 60.0
        let loopBeats = 16.0

        let melody: [(Double, Double, Double)] = [
            (Pitch.A4, 0, 1.95), (Pitch.G4, 2, 1.95),
            (Pitch.F4, 4, 1.95), (Pitch.E4, 6, 1.95),
            (Pitch.D4, 8, 1.95), (Pitch.C4, 10, 1.95),
            (Pitch.B3, 12, 1.95), (Pitch.A3, 14, 1.95),
        ]
        for (p, b, d) in melody {
            notes.append(n(p, beat: b, dur: d, wf: .triangle, amp: 0.18))
        }
        notes.append(bass(Pitch.A2, beat: 0, dur: 7.5, amp: 0.16))
        notes.append(bass(Pitch.F2, beat: 8, dur: 7.5, amp: 0.16))
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    /// Ending — triumphant resolution.
    private static func endingTheme() -> Song {
        var notes: [SongNote] = []
        let bpm = 92.0
        let loopBeats = 24.0

        let melody: [(Double, Double, Double)] = [
            (Pitch.G4, 0, 1.95), (Pitch.C5, 2, 0.95), (Pitch.B4, 3, 0.95),
            (Pitch.A4, 4, 1.95), (Pitch.G4, 6, 1.95),
            (Pitch.F4, 8, 1.95), (Pitch.E4, 10, 1.95),
            (Pitch.D4, 12, 1.95), (Pitch.G4, 14, 1.95),
            (Pitch.C5, 16, 1.95), (Pitch.E5, 18, 1.95),
            (Pitch.D5, 20, 1.95), (Pitch.C5, 22, 1.95),
        ]
        for (p, b, d) in melody {
            notes.append(n(p, beat: b, dur: d, wf: .pulse(0.5), amp: 0.20))
        }
        // Bass progression
        let prog: [(Double, Double)] = [
            (Pitch.C3, 0), (Pitch.G2, 4),
            (Pitch.A2, 8), (Pitch.F2, 12),
            (Pitch.C3, 16), (Pitch.G2, 20),
        ]
        for (p, b) in prog { notes.append(bass(p, beat: b, dur: 3.5, amp: 0.20)) }
        // Sparkles
        for i in 0..<24 {
            let f = Pitch.C5 * pow(2.0, Double(i % 8) / 12.0)
            notes.append(n(f, beat: Double(i), dur: 0.30, wf: .triangle, amp: 0.08))
        }
        return Song(bpm: bpm, loopBeats: loopBeats, notes: notes)
    }

    private static func creditsTheme() -> Song {
        // Same as ending but with a gentle counter melody.
        return endingTheme()
    }
}
