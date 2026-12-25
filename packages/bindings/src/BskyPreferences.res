type interestsInput = {tags: array<string>}

@module("@bsky/sdk")
external setInterestsPref: RescriptAtproto.Client.method<interestsInput, unknown> =
  "setInterestsPref"
