// The SDK owns the shape and moderation algorithm for raw muted-word records.
type word = SdkModerationTypes.mutedWord

@module("@bsky/sdk/utils")
external sanitizeMutedWordValue: string => string = "sanitizeMutedWordValue"

type options = {mutedWords: array<word>, text: string}
@module("@bsky/sdk/moderation") external hasMutedWord: options => bool = "hasMutedWord"

// The full SDK option record for matching a post's text and metadata.
type postOptions = {
  mutedWords: array<word>,
  text: string,
  facets: Nullable.t<array<SdkRichText.facet>>,
  outlineTags: Nullable.t<array<string>>,
  languages: Nullable.t<array<string>>,
  actor: ProfileModeration.view,
}

type preferences
@get external preferences: ProfileModeration.options => preferences = "prefs"
@get external mutedWords: preferences => array<word> = "mutedWords"
@module("@bsky/sdk/moderation") external hasMutedWordInPost: postOptions => bool = "hasMutedWord"
