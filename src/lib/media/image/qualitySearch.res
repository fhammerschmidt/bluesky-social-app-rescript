let firstQuality = 90.
let minQuality = 25.
let maxQuality = 100.
let maxEncodes = 6.

/** Stop once a result that fits uses at least this much of the budget. */
let goodEnoughRatio = 0.9

/** Interpolation aims here, inside the good-enough range. */
let targetRatio = 0.95

type qualityFit<'payload> = {
  quality: float,
  size: float,
  payload: 'payload,
}

type qualityMiss = {quality: float, size: float}

type t<'payload> = {
  mutable best: Nullable.t<qualityFit<'payload>>,
  maxBytes: float,
  nextQuality: unit => Nullable.t<float>,
  record: (float, float, 'payload) => unit,
}

/**
 * Assumes size grows exponentially with quality, which is close enough to
 * land near the target in a step or two. Always returns a quality strictly
 * between the two bounds, so the search narrows every time.
 */
let interpolate = (maxBytes, fit: qualityFit<'payload>, miss: qualityMiss) => {
  let target = Math.log(maxBytes *. targetRatio)
  let low = Math.log(Math.max(fit.size, 1.))
  let high = Math.log(miss.size)
  let fraction = if high > low {
    Math.min(Math.max((target -. low) /. (high -. low), 0.), 1.)
  } else {
    0.5
  }
  let quality = Math.round(fit.quality +. fraction *. (miss.quality -. fit.quality))
  Math.min(Math.max(quality, fit.quality +. 1.), miss.quality -. 1.)
}

/**
 * Picks JPEG qualities (1-100) to try until it has close to the highest one
 * whose output fits in maxBytes. Call nextQuality(), encode at that quality
 * and record the result, until nextQuality() returns null. Then best is the
 * result to use, or null if nothing fit.
 *
 * Kept in sync with QualitySearch.swift and QualitySearch.kt in
 * expo-bluesky-image-compressor, whose README describes the strategy.
 */
let createQualitySearch = maxBytes => {
  let tooBig = ref(None)
  let encodes = ref(0.)
  let done = ref(false)
  let rec search = {
    best: Nullable.null,
    maxBytes,
    nextQuality: () => {
      if done.contents || encodes.contents >= maxEncodes {
        Nullable.null
      } else {
        switch (tooBig.contents, search.best) {
        | (None, Value(best)) =>
          if best.quality < maxQuality {
            Nullable.make(maxQuality)
          } else {
            Nullable.null
          }
        | (None, _) => Nullable.make(firstQuality)
        | (Some(miss), Null | Undefined) =>
          if miss.quality > minQuality {
            Nullable.make(minQuality)
          } else {
            Nullable.null
          }
        | (Some(miss), Value(best)) =>
          if miss.quality -. best.quality <= 1. {
            Nullable.null
          } else {
            Nullable.make(interpolate(search.maxBytes, best, miss))
          }
        }
      }
    },
    record: (quality, size, payload) => {
      encodes := encodes.contents +. 1.
      if size <= search.maxBytes {
        search.best = Nullable.make({quality, size, payload})
        if quality >= maxQuality || size >= search.maxBytes *. goodEnoughRatio {
          done := true
        }
      } else {
        tooBig := Some({quality, size})
      }
    },
  }
  search
}
