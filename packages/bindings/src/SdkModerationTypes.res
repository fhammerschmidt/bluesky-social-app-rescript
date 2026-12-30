// The SDK's moderation configuration is a plain record, not a class.
// Opaque SDK-owned leaf values are carried through without reconstruction.
type mutedWord = {
  @as("$type") kind?: string,
  id?: string,
  value: string,
  targets: array<string>,
  expiresAt?: string,
  actorTarget?: string,
}

type interpretedLabelDefinition
type labelPreference = [#ignore | #warn | #hide]
type prefsLabeler = {did: string, labels: dict<labelPreference>}

type fullPrefs = {
  adultContentEnabled: bool,
  labels: dict<labelPreference>,
  labelers: array<prefsLabeler>,
  mutedWords: array<mutedWord>,
  hiddenPosts: array<string>,
}

type options = {
  userDid: option<string>,
  prefs: fullPrefs,
  labelDefs?: dict<array<interpretedLabelDefinition>>,
}

@get @return(nullable) external mutedWords: fullPrefs => option<array<mutedWord>> = "mutedWords"
