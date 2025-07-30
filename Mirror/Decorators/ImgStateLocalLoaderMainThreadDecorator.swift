
import Foundation

struct ImgStateLocalLoaderMainThreadDecorator: StatesLoading {
    private let decoratee: StatesLoading
    init(decoratee: StatesLoading) {
        self.decoratee = decoratee
    }
    func loadLocal(completion: @escaping (Result<[MirrorEditState], ImageStateLoadingError>) -> Void) {
        decoratee.loadLocal() { result in
            if Thread.isMainThread {
                completion(result)
            } else {
                DispatchQueue.main.async {
                    completion(result)
                }
            }
        }
    }
}
