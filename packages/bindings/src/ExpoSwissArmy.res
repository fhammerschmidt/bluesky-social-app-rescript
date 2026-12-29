type playReferrer = {installReferrer?: string, clickTimestamp?: float, installTimestamp?: float}

@module("@bsky.app/expo-bluesky-swiss-army") @scope("Referrer")
external getGooglePlayReferrerInfoAsync: unit => promise<Null.t<playReferrer>> =
  "getGooglePlayReferrerInfoAsync"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external getString: string => option<string> = "getString"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external setValueNull: (string, Null.t<string>) => unit = "setValue"
