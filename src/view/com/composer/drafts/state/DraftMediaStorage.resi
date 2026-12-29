let saveMediaToLocal: (string, string) => promise<unit>
let loadMediaFromLocal: string => promise<string>
let deleteMediaFromLocal: string => promise<unit>
let mediaExists: string => bool
let ensureMediaCachePopulated: unit => promise<unit>
let clearMediaCache: unit => unit
let revokeMediaUrl: string => unit
let revokeAllMediaUrls: unit => unit
