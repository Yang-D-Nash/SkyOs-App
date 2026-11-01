import Foundation
import FirebaseFirestore
import FirebaseFunctions

enum MerchOwnerAccessFailure {
    static func isDenied(_ error: Error) -> Bool {
        let value = error as NSError
        return (value.domain == FirestoreErrorDomain &&
            [FirestoreErrorCode.permissionDenied.rawValue, FirestoreErrorCode.unauthenticated.rawValue].contains(value.code)) ||
            (value.domain == FunctionsErrorDomain &&
            [FunctionsErrorCode.permissionDenied.rawValue, FunctionsErrorCode.unauthenticated.rawValue].contains(value.code))
    }
}
