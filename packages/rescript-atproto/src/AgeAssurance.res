// Lexicon rules are open tagged records, including future unknown rule tags.
type rule

type regionKey = {countryCode: string, regionCode: option<string>}

type region = {
  ...regionKey,
  minAccessAge: float,
  rules: array<rule>,
  platforms?: array<string>,
  additionalVerificationMethods?: array<string>,
  @as("$type") tag?: string,
}

type config = {regions: array<region>, @as("$type") tag?: string}

type serverState = {
  access: string,
  status: string,
  lastInitiatedAt?: string,
  @as("$type") tag?: string,
}

type stateMetadata = {accountCreatedAt?: string, @as("$type") tag?: string}

type beginInput = {email: string, language: string}
type beginParams = {...beginInput, countryCode: string, regionCode: option<string>}
type appealSubject = {@as("$type") tag: [#"com.atproto.admin.defs#repoRef"], did: string}
type appealParams = {subject: appealSubject, reason: string}

@module("@atproto/lex") @instanceOf("XrpcResponseError")
type xrpcResponseError
