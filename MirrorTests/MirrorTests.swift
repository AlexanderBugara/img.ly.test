//
//  MirrorTests.swift
//  MirrorTests
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import XCTest
@testable import Mirror

final class MirrorTests: XCTestCase {

    func testExample() throws {
        let sut = makeSUT()
        let initStete = MirrorEditState(id: "1", JSON: "any-json")
        let exp = expectation(description: "wait")
        sut.save(state: initStete) { result in
            switch result {
            case .success:
                sut.load { result in
                    switch result {
                    case let .success(loadedState):
                        XCTAssertEqual(loadedState, initStete)
                        exp.fulfill()
                    case .failure: XCTFail()
                    }
                }
            case .failure: XCTFail()
            }
        }
        wait(for: [exp], timeout: 0.3)
    }

    func makeSUT() -> LocalImageStateLoader {
        let storage = Storage(inMemory: true)
        return LocalImageStateLoader(storage: storage)
    }
}

extension MirrorEditState: Equatable {
    public static func == (lhs: MirrorEditState, rhs: MirrorEditState) -> Bool {
        lhs.id == rhs.id && lhs.JSON == rhs.JSON
    }
}
