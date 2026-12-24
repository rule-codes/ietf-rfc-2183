public import IETF_RFC_5322
import Product_Macro

extension IETF.RFC.`2183` {

    @Memberwise
    public struct Parameters: Hashable, Sendable {

        public var filename: Filename?

        public var creationDate: IETF.RFC.`5322`.DateTime?

        public var modificationDate: IETF.RFC.`5322`.DateTime?

        public var readDate: IETF.RFC.`5322`.DateTime?

        public var size: Size?

        public var name: ParameterValue?

        public var extensionParameters: [ParameterName: ParameterValue] = [:]
    }
}
