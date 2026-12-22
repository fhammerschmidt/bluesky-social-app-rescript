type qualityFit<'payload> = {
  quality: float,
  size: float,
  payload: 'payload,
}

type t<'payload> = {
  mutable best: Nullable.t<qualityFit<'payload>>,
  maxBytes: float,
  nextQuality: unit => Nullable.t<float>,
  record: (float, float, 'payload) => unit,
}

let createQualitySearch: float => t<'payload>
