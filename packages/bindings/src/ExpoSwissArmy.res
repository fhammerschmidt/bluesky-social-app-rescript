type playReferrer = {installReferrer?: string, clickTimestamp?: float, installTimestamp?: float}

@module("@bsky.app/expo-bluesky-swiss-army") @scope("Referrer")
external getGooglePlayReferrerInfoAsync: unit => promise<Null.t<playReferrer>> =
  "getGooglePlayReferrerInfoAsync"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external getString: string => option<string> = "getString"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external setValueNull: (string, Null.t<string>) => unit = "setValue"

// SharedPrefs' installed native wrapper dispatches these primitive types and
// normalizes both native null and undefined to undefined on missing values.
@unboxed
type sharedValue = Text(string) | Number(float) | Boolean(bool)

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external setValue: (string, sharedValue) => unit = "setValue"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external removeValue: string => unit = "removeValue"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external getNumber: string => option<float> = "getNumber"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external getBool: string => option<bool> = "getBool"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external addToSet: (string, string) => unit = "addToSet"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external removeFromSet: (string, string) => unit = "removeFromSet"

@module("@bsky.app/expo-bluesky-swiss-army") @scope("SharedPrefs")
external setContains: (string, string) => bool = "setContains"
