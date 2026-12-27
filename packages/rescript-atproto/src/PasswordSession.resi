let isAuthFactorError: unknown => bool

type data = {
  accessJwt: string,
  active?: bool,
  did: string,
  didDoc?: CommonWeb.didDocument,
  email?: string,
  emailAuthFactor?: bool,
  emailConfirmed?: bool,
  handle: string,
  refreshJwt: string,
  status?: string,
  service: string,
}

let extractPdsEndpoint: option<CommonWeb.didDocument> => option<string>

@module("@atproto/lex-password-session") @instanceOf("PasswordSession")
type t

type resumeOptions<'input, 'init, 'response> = {
  fetch: ('input, option<'init>) => promise<'response>,
}

let resume: (data, resumeOptions<'input, 'init, 'response>) => promise<t>
let data: t => data

let did: t => string
let fetchHandler: (t, string, 'init) => promise<'response>
let asAgent: t => Client.Factory.agentInput<'init, 'response>
