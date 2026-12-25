// hls.js's minified entry exposes the same constructor as the typed package.
type constructor
type imported = {default: constructor}
@val external load: @as("hls.js/dist/hls.min") _ => promise<imported> = "import"
