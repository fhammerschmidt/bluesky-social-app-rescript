@module("@atproto/common-web")
external chunkArray: (array<'a>, int) => array<array<'a>> = "chunkArray"

type retryOptions = {maxRetries: int, retryable: unknown => bool}

@module("@atproto/common-web")
external retry: (unit => promise<'a>, retryOptions) => promise<'a> = "retry"

// A parsed DID document is passed through to the SDK; this is not validation.
type didDocument
external didDocumentFromJson: JSON.t => didDocument = "%identity"

@module("@atproto/common-web") @return(nullable)
external getPdsEndpoint: didDocument => option<string> = "getPdsEndpoint"

type tid
@module("@atproto/common-web") @scope("TID") external nextTid: option<tid> => tid = "next"
@send external tidString: tid => string = "toString"
