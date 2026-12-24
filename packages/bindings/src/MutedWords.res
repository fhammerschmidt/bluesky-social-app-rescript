// The SDK owns the shape and moderation algorithm for raw muted-word records.
type word
type options = {mutedWords: array<word>, text: string}
@module("@bsky/sdk/moderation") external hasMutedWord: options => bool = "hasMutedWord"
