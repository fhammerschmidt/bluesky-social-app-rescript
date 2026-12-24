@module("@atproto/common-web")
external chunkArray: (array<'a>, int) => array<array<'a>> = "chunkArray"

type retryOptions = {maxRetries: int, retryable: unknown => bool}

@module("@atproto/common-web")
external retry: (unit => promise<'a>, retryOptions) => promise<'a> = "retry"
