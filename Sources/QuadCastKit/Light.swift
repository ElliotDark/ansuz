import Foundation
import IOKit
import IOUSBHost

/// The lighting controller: its own USB device, separate from the audio one.
/// macOS binds no driver to interface 0, so no root access is needed. This does
/// not work inside the App Sandbox, which refuses to open the interface.
public final class Light {
    static let vendorID = 0x03F0
    static let productIDs: Set<Int> = [0x028C, 0x098C]  // only 028C is tested
    static let interfaceNumber = 0

    private let interface: IOUSBHostInterface

    public init() throws {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOUSBHostInterface"), &iterator) == KERN_SUCCESS else {
            throw QuadCastError("cannot list USB interfaces")
        }
        defer { IOObjectRelease(iterator) }

        while case let service = IOIteratorNext(iterator), service != 0 {
            func number(_ key: String) -> Int? {
                IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? Int
            }
            guard number("idVendor") == Light.vendorID,
                  let pid = number("idProduct"), Light.productIDs.contains(pid),
                  number("bInterfaceNumber") == Light.interfaceNumber
            else {
                IOObjectRelease(service)
                continue
            }
            // IOUSBHostInterface takes over the service reference.
            interface = try IOUSBHostInterface(__ioService: service, options: [], queue: nil, interestHandler: nil)
            return
        }
        throw QuadCastError("QuadCast S lighting controller (03f0:028c) not found. Is the mic plugged in?")
    }

    deinit { interface.destroy() }

    private func send(_ report: Wire.Report) throws {
        // HID class SET_REPORT, feature report 0, to interface 0.
        let request = IOUSBDeviceRequest(
            bmRequestType: 0x21, bRequest: 0x09, wValue: 0x0300,
            wIndex: UInt16(Light.interfaceNumber), wLength: UInt16(report.count))
        let data = NSMutableData(bytes: report, length: report.count)
        var sent = 0
        try interface.__send(request, data: data, bytesTransferred: &sent, completionTimeout: 1)
        guard sent == report.count else {
            throw QuadCastError("short USB write: \(sent) of \(report.count) bytes")
        }
    }

    /// Sends reports in order, leaving the gap the controller needs.
    public func send(_ reports: [Wire.Report]) throws {
        for report in reports {
            try send(report)
            usleep(15_000)
        }
    }
}
