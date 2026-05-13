// File: Sources/KuisPertamaPPL/KuisPertamaPPL.swift


import Foundation

// MARK: - 1. DEFINISI SISTEM (Sistem Peminjaman Ruang)
public enum BookingError: Error {
    case invalidDuration
    case unregisteredStudent
    case hasViolations
    case roomUnavailable
    case invalidStateAction
}

public enum RoomState {
    case available
    case reserved
}

public struct Student {
    public let isRegistered: Bool
    public let hasViolations: Bool
}

public class RoomBookingSystem {
    public var currentState: RoomState = .available
    
    public func bookRoom(duration: Int, student: Student) -> Result<String, BookingError> {
        guard currentState == .available else { return .failure(.roomUnavailable) }
        guard student.isRegistered else { return .failure(.unregisteredStudent) }
        guard !student.hasViolations else { return .failure(.hasViolations) }
        guard duration >= 1 && duration <= 4 else { return .failure(.invalidDuration) }
        
        currentState = .reserved
        return .success("Success: Peminjaman Berhasil")
    }
    
    public func expireDuration() -> Result<String, BookingError> {
        guard currentState == .reserved else { return .failure(.invalidStateAction) }
        currentState = .available
        return .success("Ruangan kembali tersedia")
    }
}

// MARK: - 2. EKSEKUSI TEST & FORMAT OUTPUT TERMINAL

// Header
print("Tester: Sindu Sanova - 235150207111057\n") 

let system = RoomBookingSystem()
let validStudent = Student(isRegistered: true, hasViolations: false)

// --- BAGIAN 1: EP & BVA ---
print("=== EP & BVA ===")
let bvaTestCases = [0, 1, 2, 3, 4, 5]

for duration in bvaTestCases {
    system.currentState = .available // Reset state ke awal
    let result = system.bookRoom(duration: duration, student: validStudent)
    
    let status = (result == .success("Success: Peminjaman Berhasil")) ? "SUCCESS (VALID)" : "ERROR (INVALID)"
    print("Input Durasi: \(duration) jam => \(status)")
}
print()


// --- BAGIAN 2: DECISION TABLE ---
print("=== Decision Table ===")
// (C1: Terdaftar, C2: Tidak Pelanggaran, C3: Ruang Tersedia)
let decisionCases = [
    (true, true, true),
    (true, true, false),
    (true, false, true),
    (true, false, false),
    (false, true, true),
    (false, true, false),
    (false, false, true),
    (false, false, false)
]

for (c1, c2, c3) in decisionCases {
    system.currentState = c3 ? .available : .reserved
    let student = Student(isRegistered: c1, hasViolations: !c2)
    
    let result = system.bookRoom(duration: 2, student: student)
    var outputStr = ""
    
    switch result {
    case .success(_):
        outputStr = "BOOKING BERHASIL"
    case .failure(let error):
        switch error {
        case .unregisteredStudent: outputStr = "DITOLAK: TIDAK TERDAFTAR"
        case .hasViolations: outputStr = "DITOLAK: MEMILIKI PELANGGARAN"
        case .roomUnavailable: outputStr = "DITOLAK: RUANG TIDAK TERSEDIA"
        default: outputStr = "DITOLAK: ERROR LAINNYA"
        }
    }
    
    print("(\(c1), \(c2), \(c3)) => \(outputStr)")
}
print()


// --- BAGIAN 3: STATE TRANSITION TESTING ---
print("=== State Transition Testing ===")
let invalidStudent = Student(isRegistered: false, hasViolations: false)

// TC-ST-V01
system.currentState = .available
_ = system.bookRoom(duration: 2, student: validStudent)
print("[AVAILABLE] + RESERVE_ROOM (Valid User) => [\(system.currentState)]")

// TC-ST-V02
system.currentState = .reserved
_ = system.expireDuration()
print("[RESERVED] + DURATION_EXPIRED => [\(system.currentState)]")

// TC-ST-I01
system.currentState = .available
_ = system.bookRoom(duration: 2, student: invalidStudent)
print("[AVAILABLE] + RESERVE_ROOM (Invalid User) => [\(system.currentState)] (Ditolak)")

// TC-ST-I02
system.currentState = .reserved
_ = system.bookRoom(duration: 2, student: validStudent)
print("[RESERVED] + RESERVE_ROOM => [\(system.currentState)] (Ditolak)")

// TC-ST-I03
system.currentState = .available
_ = system.expireDuration()
print("[AVAILABLE] + DURATION_EXPIRED => [\(system.currentState)] (Ditolak)")

print()