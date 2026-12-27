type info = {referrer: string, hostname: string}

@module("@bsky.app/expo-bluesky-swiss-army") @scope("Referrer")
external getReferrerInfo: unit => promise<Null.t<info>> = "getReferrerInfo"
