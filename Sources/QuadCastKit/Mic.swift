import CoreAudio

/// Input gain and mute of the mic, through CoreAudio.
public struct Mic {
    let id: AudioObjectID

    public init() throws {
        var address = Mic.address(kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal)
        let system = AudioObjectID(kAudioObjectSystemObject)
        var size: UInt32 = 0
        AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size)
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        AudioObjectGetPropertyData(system, &address, 0, nil, &size, &ids)

        let match = ids.first { id in
            var nameAddress = Mic.address(kAudioObjectPropertyName, kAudioObjectPropertyScopeGlobal)
            var name: Unmanaged<CFString>?
            var nameSize = UInt32(MemoryLayout<CFString?>.size)
            guard AudioObjectGetPropertyData(id, &nameAddress, 0, nil, &nameSize, &name) == noErr,
                  let text = name?.takeRetainedValue() as String?, text.contains("QuadCast")
            else { return false }
            // The mic may appear more than once; take the side with inputs.
            var streams = Mic.address(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput)
            var streamSize: UInt32 = 0
            AudioObjectGetPropertyDataSize(id, &streams, 0, nil, &streamSize)
            return streamSize > 0
        }
        guard let match else { throw QuadCastError("QuadCast S audio input not found") }
        id = match
    }

    private static func address(
        _ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope,
        _ element: AudioObjectPropertyElement = kAudioObjectPropertyElementMain
    ) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: element)
    }

    /// Master element if the control has one, otherwise the individual channels.
    private func elements(_ selector: AudioObjectPropertySelector) -> [AudioObjectPropertyAddress] {
        func exists(_ element: UInt32) -> AudioObjectPropertyAddress? {
            var a = Mic.address(selector, kAudioObjectPropertyScopeInput, element)
            return AudioObjectHasProperty(id, &a) ? a : nil
        }
        if let main = exists(0) { return [main] }
        return (1 ... 2).compactMap { exists($0) }
    }

    private func read<T: BitwiseCopyable>(_ selector: AudioObjectPropertySelector, _ initial: T) -> T? {
        guard var a = elements(selector).first else { return nil }
        var value = initial
        var size = UInt32(MemoryLayout<T>.size)
        let status = withUnsafeMutableBytes(of: &value) {
            AudioObjectGetPropertyData(id, &a, 0, nil, &size, $0.baseAddress!)
        }
        return status == noErr ? value : nil
    }

    private func write<T: BitwiseCopyable>(_ selector: AudioObjectPropertySelector, _ value: T) throws {
        let targets = elements(selector)
        guard !targets.isEmpty else { throw QuadCastError("macOS does not expose this mic control") }
        for var a in targets {
            let status = withUnsafeBytes(of: value) {
                AudioObjectSetPropertyData(id, &a, 0, nil, UInt32($0.count), $0.baseAddress!)
            }
            guard status == noErr else { throw QuadCastError("CoreAudio error \(status)") }
        }
    }

    /// Gain in percent.
    public var gain: Int? {
        read(kAudioDevicePropertyVolumeScalar, Float32(0)).map { Int(($0 * 100).rounded()) }
    }

    public func setGain(_ percent: Int) throws {
        try write(kAudioDevicePropertyVolumeScalar, Float32(percent) / 100)
    }

    /// Software mute. Independent of the touch sensor on top of the mic.
    public var muted: Bool? {
        read(kAudioDevicePropertyMute, UInt32(0)).map { $0 != 0 }
    }

    public func setMuted(_ on: Bool) throws {
        try write(kAudioDevicePropertyMute, UInt32(on ? 1 : 0))
    }
}
