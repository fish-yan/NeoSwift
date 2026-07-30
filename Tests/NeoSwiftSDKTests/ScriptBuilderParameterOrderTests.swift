import XCTest
@testable import NeoSwiftSDK

final class ScriptBuilderParameterOrderTests: XCTestCase {
    func testPushParamsUsesNeoVMStackOrder() throws {
        let script = try ScriptBuilder()
            .pushParams([.integer(1), .integer(2), .any(nil)])
            .toArray()

        // The VM must pop nil, 2, then 1 so PACK reconstructs [1, 2, nil].
        XCTAssertEqual(script, [
            OpCode.pushNull.opcode,
            OpCode.push2.opcode,
            OpCode.push1.opcode,
            OpCode.push3.opcode,
            OpCode.pack.opcode,
        ])
    }

    func testPushIntegerUsesLittleEndianSignedEncodingAtFixedWidthBoundaries() throws {
        // 0.1 GAS is 10_000_000 in the native token's smallest unit. Its
        // minimal signed representation is exactly four bytes, which must
        // still be reversed from BInt's big-endian order for NeoVM.
        XCTAssertEqual(
            try ScriptBuilder().pushInteger(10_000_000).toArray(),
            [OpCode.pushInt32.opcode, 0x80, 0x96, 0x98, 0x00]
        )

        // Positive values whose highest magnitude bit is set need a zero sign
        // byte at the most-significant (last) end of the little-endian operand.
        XCTAssertEqual(
            try ScriptBuilder().pushInteger(128).toArray(),
            [OpCode.pushInt16.opcode, 0x80, 0x00]
        )
        XCTAssertEqual(
            try ScriptBuilder().pushInteger(32_768).toArray(),
            [OpCode.pushInt32.opcode, 0x00, 0x80, 0x00, 0x00]
        )

        // Negative values must be sign-extended with 0xff at the same end.
        XCTAssertEqual(
            try ScriptBuilder().pushInteger(-800_000).toArray(),
            [OpCode.pushInt32.opcode, 0x00, 0xcb, 0xf3, 0xff]
        )
    }
}
