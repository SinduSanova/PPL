// File: Tests/KuisPertamaPPLTests/KuisPertamaPPLTests.swift

import XCTest
@testable import KuisPertamaPPL

final class KuisPertamaPPLTests: XCTestCase {
    
    var system: RoomBookingSystem!
    let validStudent = Student(isRegistered: true, hasViolations: false)

    override func setUp() {
        super.setUp()
        // Reset sistem ke state awal setiap kali test dijalankan
        system = RoomBookingSystem() 
    }

    // MARK: - 1. Validasi Nilai Input (EP & BVA)
    func testDuration_EP_BVA() {
        // BVA min - 1 (0 Jam) -> Invalid
        XCTAssertEqual(system.bookRoom(duration: 0, student: validStudent), .failure(.invalidDuration))
        
        // BVA min (1 Jam) -> Valid
        XCTAssertEqual(system.bookRoom(duration: 1, student: validStudent), .success("Success: Peminjaman Berhasil"))
        
        // Reset state
        system.currentState = .available 
        
        // BVA min + 1 (2 Jam) -> Valid
        XCTAssertEqual(system.bookRoom(duration: 2, student: validStudent), .success("Success: Peminjaman Berhasil"))
        
        system.currentState = .available
        
        // BVA max - 1 (3 Jam) -> Valid
        XCTAssertEqual(system.bookRoom(duration: 3, student: validStudent), .success("Success: Peminjaman Berhasil"))
        
        system.currentState = .available
        
        // BVA max (4 Jam) -> Valid
        XCTAssertEqual(system.bookRoom(duration: 4, student: validStudent), .success("Success: Peminjaman Berhasil"))
        
        system.currentState = .available
        
        // BVA max + 1 (5 Jam) -> Invalid
        XCTAssertEqual(system.bookRoom(duration: 5, student: validStudent), .failure(.invalidDuration))
    }

    // MARK: - 2. Aturan Bisnis (Decision Table)
    func testDecisionTable_Rules() {
        // R1: Y, Y, Y (Valid Student, Room Available)
        XCTAssertEqual(system.bookRoom(duration: 2, student: validStudent), .success("Success: Peminjaman Berhasil"))
        
        // R2: Y, Y, N (Valid Student, Room RESERVED)
        // Set state ke reserved untuk simulasi C3 = N
        system.currentState = .reserved 
        XCTAssertEqual(system.bookRoom(duration: 2, student: validStudent), .failure(.roomUnavailable))
        
        // Reset state
        system.currentState = .available 
        
        // R3 & R4: Y, N, Y/N (Terdaftar, Punya Pelanggaran)
        let violationStudent = Student(isRegistered: true, hasViolations: true)
        XCTAssertEqual(system.bookRoom(duration: 2, student: violationStudent), .failure(.hasViolations))
        
        // R5, R6, R7, R8: N, -, - (Tidak Terdaftar)
        let unregisteredStudent = Student(isRegistered: false, hasViolations: false)
        XCTAssertEqual(system.bookRoom(duration: 2, student: unregisteredStudent), .failure(.unregisteredStudent))
    }

    // MARK: - 3. Perubahan Status (State Transition Testing)
    func testStateTransition_Valid() {
        // TC-ST-V01: AVAILABLE + RESERVE_ROOM [Valid User] -> RESERVED
        XCTAssertEqual(system.currentState, .available)
        _ = system.bookRoom(duration: 2, student: validStudent)
        XCTAssertEqual(system.currentState, .reserved) // Ekspektasi Next State
        
        // TC-ST-V02: RESERVED + DURATION_EXPIRED -> AVAILABLE
        _ = system.expireDuration()
        XCTAssertEqual(system.currentState, .available) // Ekspektasi Next State
    }
    
    func testStateTransition_Invalid() {
        // TC-ST-I01: AVAILABLE + RESERVE_ROOM [Invalid User] -> Tetap AVAILABLE
        let invalidUser = Student(isRegistered: false, hasViolations: false)
        _ = system.bookRoom(duration: 2, student: invalidUser)
        XCTAssertEqual(system.currentState, .available) // State tidak boleh berubah
        
        // TC-ST-I02: RESERVED + RESERVE_ROOM -> Tetap RESERVED (Error)
        _ = system.bookRoom(duration: 2, student: validStudent) // Buat jadi reserved dulu
        _ = system.bookRoom(duration: 2, student: validStudent) // Coba pinjam lagi
        XCTAssertEqual(system.currentState, .reserved) // Harus tetap reserved
        
        // TC-ST-I03: AVAILABLE + DURATION_EXPIRED -> Tetap AVAILABLE (Error)
        system.currentState = .available
        _ = system.expireDuration() // Panggil expired saat masih available
        XCTAssertEqual(system.currentState, .available) 
    }
}