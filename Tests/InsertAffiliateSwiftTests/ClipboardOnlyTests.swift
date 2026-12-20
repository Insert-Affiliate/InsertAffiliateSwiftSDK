import XCTest
@testable import InsertAffiliateSwift

private final class RecordingProtocol: URLProtocol {
    nonisolated(unsafe) static var bodies: [Data] = []

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.path.hasSuffix("/appDeepLinkEvents") ?? false
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        Self.bodies.append(readBody())
        let response = HTTPURLResponse(url: request.url!, statusCode: 201, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(#"{"matchFound":false}"#.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    private func readBody() -> Data {
        guard let stream = request.httpBodyStream else { return request.httpBody ?? Data() }
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 1024)
        while case let count = stream.read(&buffer, maxLength: buffer.count), count > 0 {
            data.append(buffer, count: count)
        }
        return data
    }
}

final class ClipboardOnlyTests: XCTestCase {
    private let sentKey = "InsertAffiliate_SystemInfoSent"

    override func setUp() {
        super.setUp()
        RecordingProtocol.bodies = []
        URLProtocol.registerClass(RecordingProtocol.self)
        UserDefaults.standard.removeObject(forKey: sentKey)
    }

    override func tearDown() {
        URLProtocol.unregisterClass(RecordingProtocol.self)
        UserDefaults.standard.removeObject(forKey: sentKey)
        super.tearDown()
    }

    func testSendsOnlyTheClipboardID() async throws {
        let clickID = "11111111-2222-4333-8444-555555555555"

        await InsertAffiliateSwift.sendClipboardIDToBackend(clickID)

        XCTAssertEqual(RecordingProtocol.bodies.count, 1)
        let body = try JSONSerialization.jsonObject(with: XCTUnwrap(RecordingProtocol.bodies.first)) as? [String: String]
        XCTAssertEqual(body, ["clipboardID": clickID])
        XCTAssertTrue(UserDefaults.standard.bool(forKey: sentKey))
    }

    func testSendsNothingWithoutAClipboardIDAndDoesNotAskAgain() async {
        await InsertAffiliateSwift.sendClipboardIDToBackend(nil)

        XCTAssertTrue(RecordingProtocol.bodies.isEmpty)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: sentKey))
    }
}
