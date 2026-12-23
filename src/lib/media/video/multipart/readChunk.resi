type chunkReader = {read: (float, float) => promise<Uint8Array.t>, close: unit => unit}
let createChunkReader: MediaVideoTypes.compressedVideo => chunkReader
