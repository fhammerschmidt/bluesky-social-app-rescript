type buffer = ArrayBuffer.t
type bytes
@new external view: buffer => bytes = "Uint8Array"
@get external length: bytes => float = "length"
@get_index external at: (bytes, float) => option<int> = ""
type result = {isGif: bool, isAnimated: bool, frames: float}
let atOrZero = (bytes, index) => bytes->at(index)->Option.getOr(0)

// As in the original parser, only the GIF prefix is required; truncated
// tables/sub-blocks terminate at the end of the buffer.
let isAnimatedGif = buffer => {
  let bytes = view(buffer)
  if bytes->atOrZero(0.) != 71 || bytes->atOrZero(1.) != 73 || bytes->atOrZero(2.) != 70 {
    {isGif: false, isAnimated: false, frames: 0.}
  } else {
    let i = ref(13.) // Header and logical screen descriptor.
    let flags = bytes->atOrZero(10.)
    let tableSize = flags => 3. *. Int.toFloat(Int.shiftLeft(1, Int.bitwiseAnd(flags, 7) + 1))

    // Optional global color table.
    if Int.bitwiseAnd(flags, 0x80) != 0 {
      i := i.contents +. tableSize(flags)
    }
    let frames = ref(0.)
    let skipBlocks = () => {
      while bytes->atOrZero(i.contents) != 0 {
        i := i.contents +. Int.toFloat(bytes->atOrZero(i.contents)) +. 1.
      }
      i := i.contents +. 1.
    }
    while i.contents < bytes->length {
      let block = bytes->atOrZero(i.contents)
      i := i.contents +. 1.
      switch block {
      | 0x2c =>
        // Image descriptor, optional local color table, LZW sub-blocks.
        frames := frames.contents +. 1.
        i := i.contents +. 8.
        let flags = bytes->atOrZero(i.contents)
        i := i.contents +. (Int.bitwiseAnd(flags, 0x80) != 0 ? tableSize(flags) +. 1. : 1.)
        i := i.contents +. 1.
        skipBlocks()
      | 0x21 =>
        // Extension type and its data sub-blocks.
        i := i.contents +. 1.
        skipBlocks()
      | 0x3b => break // Trailer.
      | _ => ()
      }
    }
    {isGif: true, isAnimated: frames.contents > 1., frames: frames.contents}
  }
}
