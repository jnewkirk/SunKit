#if os(macOS)
import Foundation
import Testing

@Suite(.enabled(if: ProcessInfo.processInfo.environment[Constant.regenerateJPLReferenceVariable] != nil))
struct JPLReferenceGenerator {
    @Test
    func generateJPLReference() throws {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let package = tests.deletingLastPathComponent().deletingLastPathComponent()
        let script = package
            .appendingPathComponent(Constant.scriptsFolder)
            .appendingPathComponent(Constant.jplReferenceScript)
        let output = tests
            .appendingPathComponent(Constant.testDataFolder)
            .appendingPathComponent(Constant.jplReferenceDataFile + ".json")

        let pipe = Pipe()
        let process = Process()
        process.executableURL = URL(fileURLWithPath: Constant.python)
        process.arguments = [script.path, output.path]
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()
        let log = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        process.waitUntilExit()

        #expect(process.terminationStatus == 0, "\(log)")
    }
}
#endif
