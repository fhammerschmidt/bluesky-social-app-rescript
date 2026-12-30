let isXrpcError: unknown => bool
let getErrorStatus: unknown => option<float>
let getErrorName: unknown => option<string>
let matchXrpcError: (unknown, RescriptAtproto.Client.method<'request, 'response>) => option<string>
let isRecordNotFoundError: unknown => bool
