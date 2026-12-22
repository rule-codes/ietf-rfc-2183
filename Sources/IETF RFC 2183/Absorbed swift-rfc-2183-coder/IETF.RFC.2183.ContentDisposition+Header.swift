#if Coder
    import Binary
    public import IETF_RFC_5322

    extension IETF.RFC.`2183`.ContentDisposition {

        public var header: IETF.RFC.`5322`.Header {
            get throws(IETF.RFC.`5322`.Header.Value.Error) {
                IETF.RFC.`5322`.Header(
                    name: .contentDisposition,
                    value: try IETF.RFC.`5322`.Header.Value(String(self))
                )
            }
        }
    }
#endif
