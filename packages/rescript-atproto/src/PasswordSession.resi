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
