// hls.js's minified entry exposes the same constructor as the typed package.
type constructor
type imported = {default: constructor}
@val external load: @as("hls.js/dist/hls.min") _ => promise<imported> = "import"

type instance
type config
@get external config: instance => config = "config"
@set external setMaxMaxBufferLength: (config, float) => unit = "maxMaxBufferLength"
@set external setSubtitleTrack: (instance, int) => unit = "subtitleTrack"
