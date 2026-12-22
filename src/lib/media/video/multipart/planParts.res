type partPlan = {
  partNumber: float,
  offset: float,
  size: float,
}

/**
 * Splits a file into parts of at most partSize bytes.
 * The last part carries the remainder. Part numbers are 1-indexed.
 * Returns an empty list for a non-positive size.
 */
let planParts = (totalSize, partSize) => {
  if partSize <= 0. {
    JsError.throwWithMessage("partSize must be positive")
  }
  let parts = []
  let offset = ref(0.)
  let partNumber = ref(1.)
  while offset.contents < totalSize {
    let size = Math.min(partSize, totalSize -. offset.contents)
    parts->Array.push({partNumber: partNumber.contents, offset: offset.contents, size})
    offset := offset.contents +. size
    partNumber := partNumber.contents +. 1.
  }
  parts
}

let getMissingParts = (parts, receivedPartNumbers) => {
  let received = Set.fromArray(receivedPartNumbers)
  parts->Array.filter(part => !(received->Set.has(part.partNumber)))
}
