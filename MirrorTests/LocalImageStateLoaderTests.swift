//
//  MirrorTests.swift
//  MirrorTests
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import XCTest
@testable import Mirror

final class LocalImageStateLoaderTests: XCTestCase {

    func test_save_RetreavedSaved() throws {
        let sut = makeSUT()
        let initStete = MirrorEditState(id: "1", JSON: "any-json")
        let exp = expectation(description: "wait")
        sut.save(state: initStete) { result in
            sut.load { result in
                switch result {
                case let .success(loadedState):
                    XCTAssertEqual(loadedState, initStete)
                    exp.fulfill()
                case .failure: XCTFail()
                }
            }
        }
        wait(for: [exp], timeout: 0.3)
    }
    
    func test_save_save_save_RetreavedLatest() throws {
        let sut = makeSUT()
        let exp = expectation(description: "wait")
        sut.save(state: MirrorEditState(id: "1", JSON: "any-json-1")) { result in
            sut.save(state: MirrorEditState(id: "2", JSON: "any-json-2")) { result in
                sut.save(state: MirrorEditState(id: "3", JSON: "any-json-3")) { result in
                    sut.load { result in
                        switch result {
                        case let .success(loadedState):
                            XCTAssertEqual(loadedState, MirrorEditState(id: "3", JSON: "any-json-3"))
                            exp.fulfill()
                        case .failure: XCTFail()
                        }
                    }
                }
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
