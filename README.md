# ietf-rfc-2183

An independent implementation of IETF RFC 2183. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you read or write a Content-Disposition header field, for a MIME attachment, an inline part or a form field.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-2183", branch: "main")`
- `.product(name: "IETF RFC 2183", package: "ietf-rfc-2183")`
- `.product(name: "IETF RFC 2183 Foundation Integration", package: "ietf-rfc-2183")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 2183` (library)
- `IETF RFC 2183 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_2183

- `IETF.RFC.2183` (enum)
- `IETF.RFC.2183.ContentDisposition` (struct)
- `IETF.RFC.2183.ContentDisposition.Coder` (struct)
- `IETF.RFC.2183.ContentDisposition.Coder.Failure` (typealias)
- `IETF.RFC.2183.ContentDisposition.Coder.Output` (typealias)
- `IETF.RFC.2183.ContentDisposition.Error` (enum)
- `IETF.RFC.2183.DispositionType` (struct)
- `IETF.RFC.2183.DispositionType.Coder` (struct)
- `IETF.RFC.2183.DispositionType.Coder.Failure` (typealias)
- `IETF.RFC.2183.DispositionType.Coder.Output` (typealias)
- `IETF.RFC.2183.DispositionType.Error` (enum)
- `IETF.RFC.2183.Filename` (struct)
- `IETF.RFC.2183.Filename.Coder` (struct)
- `IETF.RFC.2183.Filename.Coder.Failure` (typealias)
- `IETF.RFC.2183.Filename.Coder.Output` (typealias)
- `IETF.RFC.2183.Filename.Error` (enum)
- `IETF.RFC.2183.ParameterName` (struct)
- `IETF.RFC.2183.ParameterName.Coder` (struct)
- `IETF.RFC.2183.ParameterName.Coder.Failure` (typealias)
- `IETF.RFC.2183.ParameterName.Coder.Output` (typealias)
- `IETF.RFC.2183.ParameterName.Error` (enum)
- `IETF.RFC.2183.ParameterValue` (struct)
- `IETF.RFC.2183.ParameterValue.Error` (enum)
- `IETF.RFC.2183.Parameters` (struct)
- `IETF.RFC.2183.Size` (struct)
- `IETF.RFC.2183.Size.Coder` (struct)
- `IETF.RFC.2183.Size.Coder.Failure` (typealias)
- `IETF.RFC.2183.Size.Coder.Output` (typealias)
- `IETF.RFC.2183.Size.Error` (enum)

## Later documents

- Does not follow RFC 2231: Sections 3 and 4 add split and charset-tagged parameter values such as filename*; ietf-rfc-2231 decodes them, and this package keeps them as unknown extension parameters, as RFC 2183 does.
