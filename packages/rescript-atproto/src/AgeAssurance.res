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
