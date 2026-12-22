extension IETF.RFC.`2183`.Size {

    public enum Error: Swift::Error, Sendable, Equatable {

        case negative(Int)

        case invalidFormat(String)
    }
}

extension IETF.RFC.`2183`.Size.Error: Swift.Hashable {}
