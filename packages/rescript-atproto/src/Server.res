// Actual com.atproto.server lexicon data. The app preserves full raw records.
type links = {@as("$type") kind?: string, privacyPolicy?: string, termsOfService?: string}
type contact = {@as("$type") kind?: string, email?: string}

type describeServer = {
  did: string,
  links?: links,
  contact?: contact,
  blobUploadLimit?: float,
  inviteCodeRequired?: bool,
  availableUserDomains: array<string>,
  phoneVerificationRequired?: bool,
}

type createAccountInput = {
  did?: string,
  email?: string,
  plcOp?: dict<unknown>,
  handle: string,
  password?: string,
  inviteCode?: string,
  recoveryKey?: string,
  verificationCode?: string,
  verificationPhone?: string,
}

type createAccountOutput = {
  did: string,
  didDoc?: dict<unknown>,
  handle: string,
  accessJwt: string,
  refreshJwt: string,
}

type requestPasswordResetInput = {email: string}
type resetPasswordInput = {token: string, password: string}
