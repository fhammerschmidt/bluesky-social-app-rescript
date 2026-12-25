type embedPreference = [#show | #hide]

@module("#/state/preferences")
external useExternalEmbedsPrefs: unit => Nullable.t<dict<embedPreference>> =
  "useExternalEmbedsPrefs"

@module("#/state/preferences")
external useSetExternalEmbedPref: unit => (EmbedPlayer.source, embedPreference) => unit =
  "useSetExternalEmbedPref"

@get_index external get: (dict<embedPreference>, EmbedPlayer.source) => option<embedPreference> = ""
