import Foundation

/// A single scheduled note: which voice waveform, what pitch, how long, and
/// when (relative to the song clock).
struct SongNote {
    let frequency: Double
    let duration: Double
    let waveform: Voice.Waveform
    let amplitude: Float
    let delaySamples: Int   // populated when fired
    let beatOffset: Double  // when within the song (in beats)
}

/// A complete music track: a list of notes plus tempo and loop length.
struct Song {
    var bpm: Double
    var loopBeats: Double
    var notes: [SongNote]
}

/// Walks the song clock forward, firing notes as the playhead crosses them.
final class Sequencer {
    private var song: Song?
    private var sampleRate: Double = 44100
    private var elapsedSamples: Int = 0
    private var loopStartSample: Int = 0
    /// Indexes already emitted within the current loop.
    private var firedThisLoop = Set<Int>()

    func load(track song: Song, sampleRate: Double) {
        self.song = song
        self.sampleRate = sampleRate
        self.elapsedSamples = 0
        self.loopStartSample = 0
        self.firedThisLoop.removeAll()
    }

    func clear() {
        song = nil
        firedThisLoop.removeAll()
    }

    func tick(framesToAdvance: Int, fire: (SongNote) -> Void) {
        guard let song = song else { return }
        let beatsPerSample = song.bpm / 60.0 / sampleRate
        let loopSamples = Int(song.loopBeats / song.bpm * 60.0 * sampleRate)
        let prev = elapsedSamples - loopStartSample
        elapsedSamples += framesToAdvance
        let next = elapsedSamples - loopStartSample

        for (i, note) in song.notes.enumerated() {
            if firedThisLoop.contains(i) { continue }
            let noteSample = Int(note.beatOffset / song.bpm * 60.0 * sampleRate)
            if noteSample >= prev && noteSample < next {
                let delay = noteSample - prev
                let fired = SongNote(frequency: note.frequency,
                                     duration: note.duration,
                                     waveform: note.waveform,
                                     amplitude: note.amplitude,
                                     delaySamples: delay,
                                     beatOffset: note.beatOffset)
                fire(fired)
                firedThisLoop.insert(i)
            }
        }
        if next >= loopSamples {
            loopStartSample += loopSamples
            firedThisLoop.removeAll()
        }
    }
}

// MARK: - Note pitch helper

enum Pitch {
    /// MIDI-style: 60 = C4, 69 = A4 (440Hz).
    static func midi(_ n: Int) -> Double {
        return 440.0 * pow(2.0, Double(n - 69) / 12.0)
    }
    static var C2: Double  { midi(36) }
    static var D2: Double  { midi(38) }
    static var E2: Double  { midi(40) }
    static var F2: Double  { midi(41) }
    static var G2: Double  { midi(43) }
    static var A2: Double  { midi(45) }
    static var C3: Double  { midi(48) }
    static var D3: Double  { midi(50) }
    static var E3: Double  { midi(52) }
    static var F3: Double  { midi(53) }
    static var G3: Double  { midi(55) }
    static var A3: Double  { midi(57) }
    static var B3: Double  { midi(59) }
    static var C4: Double  { midi(60) }
    static var Cs4: Double { midi(61) }
    static var D4: Double  { midi(62) }
    static var Ds4: Double { midi(63) }
    static var E4: Double  { midi(64) }
    static var F4: Double  { midi(65) }
    static var Fs4: Double { midi(66) }
    static var G4: Double  { midi(67) }
    static var Gs4: Double { midi(68) }
    static var A4: Double  { midi(69) }
    static var As4: Double { midi(70) }
    static var B4: Double  { midi(71) }
    static var C5: Double  { midi(72) }
    static var D5: Double  { midi(74) }
    static var E5: Double  { midi(76) }
    static var F5: Double  { midi(77) }
    static var G5: Double  { midi(79) }
    static var A5: Double  { midi(81) }
    static var B5: Double  { midi(83) }
}
