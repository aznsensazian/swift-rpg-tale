import AVFoundation
import Foundation

/// A synthesizer engine that generates all music and sound effects for the
/// game procedurally — no sample files needed. Three voices (two pulse-square
/// channels, one triangle channel, one noise channel) are mixed in an
/// AVAudioSourceNode and shaped by simple ADSR envelopes.
final class AudioEngine: ObservableObject {

    static let shared = AudioEngine()

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode!
    private let sampleRate: Double = 44100
    private let chunkLock = NSLock()

    // Channel voices (allocated up-front).
    private var voices: [Voice] = (0..<8).map { _ in Voice() }

    // Music sequencer
    private var sequencer = Sequencer()
    private var currentTrack: MusicTrack? = nil
    @Published var musicEnabled: Bool = true
    @Published var sfxEnabled: Bool = true

    private init() {
        configureSession()
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!
        sourceNode = AVAudioSourceNode(format: format) { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self = self else { return noErr }
            self.render(frameCount: Int(frameCount), into: audioBufferList)
            return noErr
        }
        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.65
    }

    private func configureSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Not fatal — just continue without audio session bonuses.
        }
    }

    func start() {
        guard !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            print("AudioEngine failed to start: \(error)")
        }
    }

    func stop() {
        engine.stop()
    }

    // MARK: - Music control

    func play(_ track: MusicTrack) {
        guard musicEnabled else { return }
        chunkLock.lock(); defer { chunkLock.unlock() }
        currentTrack = track
        sequencer.load(track: MusicComposer.song(for: track), sampleRate: sampleRate)
    }

    func stopMusic() {
        chunkLock.lock(); defer { chunkLock.unlock() }
        currentTrack = nil
        sequencer.clear()
    }

    func toggleMusic() {
        musicEnabled.toggle()
        if !musicEnabled { stopMusic() }
        else if let t = currentTrack { play(t) }
    }

    // MARK: - SFX

    func sfx(for ability: Ability) {
        guard sfxEnabled else { return }
        switch ability.animation {
        case .slash, .pierce:    sfx(.swordSlash)
        case .arrowVolley:       sfx(.arrow)
        case .fireBurst:         sfx(.fire)
        case .iceShards:         sfx(.ice)
        case .thunderbolt:       sfx(.thunder)
        case .shadowWave:        sfx(.shadow)
        case .holyBeam:          sfx(.holy)
        case .heal:              sfx(.heal)
        case .windCutter:        sfx(.wind)
        case .meteor:            sfx(.meteor)
        case .ultimaSurge:       sfx(.ultima)
        }
    }

    enum SFXKind {
        case cursor
        case confirm
        case cancel
        case swordSlash
        case arrow
        case fire
        case ice
        case thunder
        case shadow
        case holy
        case heal
        case wind
        case meteor
        case ultima
        case enemyAttack
        case enemySpell
        case itemUse
        case victory
        case defeat
        case crystal
        case bossWarning
        case levelUp
    }

    func sfx(_ kind: SFXKind) {
        guard sfxEnabled else { return }
        chunkLock.lock(); defer { chunkLock.unlock() }
        switch kind {
        case .cursor:
            triggerSFX(freq: 880, duration: 0.06, waveform: .pulse(0.5), amp: 0.18)
        case .confirm:
            triggerSFX(freq: 660, duration: 0.05, waveform: .pulse(0.25), amp: 0.22)
            triggerSFX(freq: 990, duration: 0.06, waveform: .pulse(0.25), amp: 0.22, delay: 0.05)
        case .cancel:
            triggerSFX(freq: 330, duration: 0.10, waveform: .pulse(0.5), amp: 0.20)
        case .swordSlash:
            triggerNoiseSweep(start: 6000, end: 800, duration: 0.18, amp: 0.32)
        case .arrow:
            triggerNoiseSweep(start: 4500, end: 1200, duration: 0.14, amp: 0.22)
            triggerSFX(freq: 1100, duration: 0.10, waveform: .triangle, amp: 0.20, delay: 0.05)
        case .fire:
            triggerNoiseSweep(start: 1200, end: 200, duration: 0.32, amp: 0.32)
            triggerSFX(freq: 200, duration: 0.30, waveform: .pulse(0.6), amp: 0.20)
        case .ice:
            for i in 0..<5 {
                triggerSFX(freq: Double(2000 + i * 250), duration: 0.06, waveform: .triangle, amp: 0.22, delay: Double(i) * 0.03)
            }
        case .thunder:
            triggerNoiseSweep(start: 7000, end: 200, duration: 0.40, amp: 0.42)
            triggerSFX(freq: 90, duration: 0.30, waveform: .pulse(0.5), amp: 0.30)
        case .shadow:
            triggerSFX(freq: 110, duration: 0.40, waveform: .pulse(0.75), amp: 0.32)
            triggerSFX(freq: 220, duration: 0.40, waveform: .pulse(0.75), amp: 0.22, delay: 0.04)
        case .holy:
            for i in 0..<8 {
                triggerSFX(freq: Double(1000 + i * 110), duration: 0.18, waveform: .triangle, amp: 0.20, delay: Double(i) * 0.04)
            }
        case .heal:
            triggerSFX(freq: 880, duration: 0.18, waveform: .triangle, amp: 0.22)
            triggerSFX(freq: 1320, duration: 0.18, waveform: .triangle, amp: 0.20, delay: 0.08)
            triggerSFX(freq: 1760, duration: 0.22, waveform: .triangle, amp: 0.18, delay: 0.16)
        case .wind:
            triggerNoiseSweep(start: 800, end: 6500, duration: 0.32, amp: 0.22)
        case .meteor:
            triggerNoiseSweep(start: 200, end: 6500, duration: 0.4, amp: 0.30)
            triggerSFX(freq: 80, duration: 0.50, waveform: .pulse(0.5), amp: 0.42, delay: 0.4)
        case .ultima:
            for i in 0..<14 {
                triggerSFX(freq: Double(220 + i * 60), duration: 0.10, waveform: .pulse(0.25), amp: 0.20, delay: Double(i) * 0.045)
            }
            triggerNoiseSweep(start: 200, end: 8000, duration: 0.7, amp: 0.35, delay: 0.20)
        case .enemyAttack:
            triggerNoiseSweep(start: 3000, end: 400, duration: 0.16, amp: 0.28)
        case .enemySpell:
            triggerSFX(freq: 180, duration: 0.30, waveform: .pulse(0.75), amp: 0.30)
            triggerNoiseSweep(start: 600, end: 60, duration: 0.30, amp: 0.18)
        case .itemUse:
            triggerSFX(freq: 1200, duration: 0.08, waveform: .triangle, amp: 0.18)
            triggerSFX(freq: 1500, duration: 0.10, waveform: .triangle, amp: 0.18, delay: 0.05)
        case .victory:
            // Quick fanfare (5-note chord)
            let notes: [Double] = [523.25, 659.25, 783.99, 1046.5]
            for (i, n) in notes.enumerated() {
                triggerSFX(freq: n, duration: 0.16, waveform: .pulse(0.5), amp: 0.22, delay: Double(i) * 0.10)
            }
        case .defeat:
            for (i, n) in [220.0, 196.0, 174.6, 146.8].enumerated() {
                triggerSFX(freq: n, duration: 0.4, waveform: .pulse(0.5), amp: 0.30, delay: Double(i) * 0.4)
            }
        case .crystal:
            for i in 0..<6 {
                triggerSFX(freq: 800 + Double(i) * 220, duration: 0.20, waveform: .triangle, amp: 0.22, delay: Double(i) * 0.08)
            }
        case .bossWarning:
            for i in 0..<3 {
                triggerSFX(freq: 90, duration: 0.25, waveform: .pulse(0.5), amp: 0.38, delay: Double(i) * 0.35)
            }
        case .levelUp:
            for (i, n) in [523.25, 659.25, 783.99, 1046.5, 1318.5].enumerated() {
                triggerSFX(freq: n, duration: 0.12, waveform: .pulse(0.25), amp: 0.22, delay: Double(i) * 0.08)
            }
        }
    }

    // MARK: - Internal: voice scheduling

    private func triggerSFX(freq: Double, duration: Double, waveform: Voice.Waveform, amp: Double, delay: Double = 0) {
        let v = acquireVoice()
        v.schedule(freq: freq, duration: duration, waveform: waveform, amplitude: Float(amp), delaySamples: Int(delay * sampleRate))
    }

    private func triggerNoiseSweep(start: Double, end: Double, duration: Double, amp: Double, delay: Double = 0) {
        let v = acquireVoice()
        v.scheduleNoiseSweep(startCutoff: start, endCutoff: end, duration: duration, amplitude: Float(amp), delaySamples: Int(delay * sampleRate))
    }

    private func acquireVoice() -> Voice {
        // Find first idle voice, or steal oldest.
        if let idle = voices.first(where: { $0.isIdle }) { return idle }
        return voices.max(by: { $0.framesPlayed < $1.framesPlayed }) ?? voices[0]
    }

    // MARK: - Audio rendering

    private func render(frameCount: Int, into bufferList: UnsafeMutablePointer<AudioBufferList>) {
        let abl = UnsafeMutableAudioBufferListPointer(bufferList)
        guard abl.count >= 2 else { return }
        let left  = abl[0].mData!.assumingMemoryBound(to: Float.self)
        let right = abl[1].mData!.assumingMemoryBound(to: Float.self)

        for i in 0..<frameCount { left[i] = 0; right[i] = 0 }

        chunkLock.lock()
        // Pump the sequencer to emit notes into voices.
        if currentTrack != nil, musicEnabled {
            sequencer.tick(framesToAdvance: frameCount, fire: { [weak self] note in
                guard let self = self else { return }
                let v = self.acquireVoice()
                v.schedule(freq: note.frequency,
                           duration: note.duration,
                           waveform: note.waveform,
                           amplitude: note.amplitude,
                           delaySamples: note.delaySamples)
            })
        }
        chunkLock.unlock()

        for voice in voices {
            voice.render(into: left, right: right, frames: frameCount, sampleRate: sampleRate)
        }

        // Soft clip
        for i in 0..<frameCount {
            left[i]  = tanhClip(left[i])
            right[i] = tanhClip(right[i])
        }
    }

    @inline(__always)
    private func tanhClip(_ x: Float) -> Float {
        let v = max(-1.5, min(1.5, x))
        return v - (v * v * v) / 3.0
    }
}

// MARK: - Voice (one synth channel)

final class Voice {
    enum Waveform: Equatable {
        case pulse(Float)      // duty cycle 0...1
        case triangle
        case noise
        case noiseSweep        // band-passed noise sweep
    }

    private var freq: Double = 0
    private var phase: Double = 0
    private var amplitude: Float = 0
    private var waveform: Waveform = .pulse(0.5)
    private var framesRemaining: Int = 0
    private var totalFrames: Int = 0
    private var delaySamples: Int = 0
    private(set) var framesPlayed: Int = 0
    private var noiseState: UInt32 = 0xACE1
    // Sweep state for noise sweep
    private var startCutoff: Double = 0
    private var endCutoff: Double = 0
    private var filterY: Double = 0

    var isIdle: Bool { framesRemaining <= 0 && delaySamples <= 0 }

    func schedule(freq: Double, duration: Double, waveform: Waveform, amplitude: Float, delaySamples: Int) {
        self.freq = freq
        self.waveform = waveform
        self.amplitude = amplitude
        self.delaySamples = delaySamples
        self.totalFrames = Int(duration * 44100)
        self.framesRemaining = totalFrames
        self.framesPlayed = 0
    }

    func scheduleNoiseSweep(startCutoff: Double, endCutoff: Double, duration: Double, amplitude: Float, delaySamples: Int) {
        self.waveform = .noiseSweep
        self.startCutoff = startCutoff
        self.endCutoff = endCutoff
        self.amplitude = amplitude
        self.delaySamples = delaySamples
        self.totalFrames = Int(duration * 44100)
        self.framesRemaining = totalFrames
        self.framesPlayed = 0
        self.filterY = 0
    }

    /// Render into the stereo buffers (additive mixing).
    func render(into left: UnsafeMutablePointer<Float>,
                right: UnsafeMutablePointer<Float>,
                frames: Int, sampleRate: Double) {
        var i = 0
        while i < frames {
            if delaySamples > 0 {
                let advance = min(delaySamples, frames - i)
                delaySamples -= advance
                i += advance
                continue
            }
            if framesRemaining <= 0 { return }

            let elapsed = totalFrames - framesRemaining
            // ADSR-ish envelope: 4ms attack, exponential release.
            let attackFrames = max(64, Int(0.003 * sampleRate))
            var env: Float
            if elapsed < attackFrames {
                env = Float(elapsed) / Float(attackFrames)
            } else {
                let rel = Float(framesRemaining) / Float(totalFrames - attackFrames + 1)
                env = max(0, rel)
            }
            env *= amplitude

            var sample: Float = 0
            switch waveform {
            case .pulse(let duty):
                phase += freq / sampleRate
                if phase >= 1.0 { phase -= 1.0 }
                sample = phase < Double(duty) ? 0.5 : -0.5
            case .triangle:
                phase += freq / sampleRate
                if phase >= 1.0 { phase -= 1.0 }
                let p = phase
                sample = Float(p < 0.5 ? (p * 4 - 1) : (3 - p * 4))
                sample *= 0.6
            case .noise:
                sample = Float(nextNoise()) * 0.5
            case .noiseSweep:
                let t = Double(elapsed) / Double(max(1, totalFrames))
                let cutoff = startCutoff + (endCutoff - startCutoff) * t
                // simple one-pole lowpass over white noise
                let alpha = 1.0 - exp(-2.0 * .pi * cutoff / sampleRate)
                filterY = filterY + alpha * (Double(nextNoise()) - filterY)
                sample = Float(filterY)
            }

            left[i]  += sample * env
            right[i] += sample * env
            framesRemaining -= 1
            framesPlayed += 1
            i += 1
        }
    }

    @inline(__always)
    private func nextNoise() -> Double {
        // 16-bit LFSR — same trick as old game consoles.
        var s = noiseState
        let bit = ((s ^ (s >> 1)) & 1) ^ 1
        s = (s >> 1) | (bit << 15)
        noiseState = s
        return Double(Int16(truncatingIfNeeded: s)) / 32768.0
    }
}

// MARK: - Music tracks

enum MusicTrack: Hashable {
    case titleTheme
    case worldTheme(region: WorldRegion)
    case battleTheme
    case bossTheme
    case finalBossTheme
    case victoryFanfare
    case gameOverTheme
    case endingTheme
    case creditsTheme
}
