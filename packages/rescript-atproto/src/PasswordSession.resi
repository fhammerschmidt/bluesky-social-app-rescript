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
  onUpdated?: data => unit,
  onDeleted?: data => unit,
  onUpdateFailure?: (data, unknown) => unit,
}

let resume: (data, resumeOptions<'input, 'init, 'response>) => promise<t>
let data: t => data
let refresh: t => promise<data>

let did: t => string
let fetchHandler: (t, string, 'init) => promise<'response>
let asAgent: t => Client.Factory.agentInput<'init, 'response>

type loginOptions<'input, 'init, 'response> = {
  ...resumeOptions<'input, 'init, 'response>,
  service: string,
  identifier: string,
  password: string,
  authFactorToken?: string,
  allowTakendown?: bool,
}

let make: (data, resumeOptions<'input, 'init, 'response>) => t
let login: loginOptions<'input, 'init, 'response> => promise<t>
let destroyed: t => bool

type signupInput = {
  email: string,
  password: string,
  handle: string,
  inviteCode?: string,
  verificationPhone?: string,
  verificationCode?: string,
}

type createAccountOptions<'input, 'init, 'response> = {
  ...resumeOptions<'input, 'init, 'response>,
  service: string,
}

let createAccount: (signupInput, createAccountOptions<'input, 'init, 'response>) => promise<t>
