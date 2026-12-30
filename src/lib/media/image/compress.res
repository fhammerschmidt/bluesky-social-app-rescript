// Cap decoded-memory pressure across all callers.
let limit = Limit.createLimit(2.)

let compressImage = (image, opts) =>
  limit(() => CompressToFit.compressToFit(MediaImageTypes.displayGeometry(image), opts))
