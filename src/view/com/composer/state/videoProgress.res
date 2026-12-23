type phase = [#compressing | #uploading | #uploadingWithoutCompression | #processing]
type skipReason = VideoTelemetry.skipReason

// Keep the full pipeline monotonic; backend processing occupies the final half.
let phaseRanges = dict{
  "compressing": (0., 0.3),
  "uploading": (0.3, 0.5),
  "uploadingWithoutCompression": (0., 0.5),
  "processing": (0.5, 1.),
}

let didSkipVideoCompression = reason =>
  switch reason {
  | Some(#"compress-error-fallback") | None => false
  | Some(_) => true
  }

let videoProgressForPhase = (phase: phase, phaseProgress) => {
  let (start, end) = phaseRanges->Dict.getUnsafe(phase :> string)
  let clamped = Math.min(1., Math.max(0., phaseProgress))
  start +. (end -. start) *. clamped
}

let videoProgressWithinPhase = (phase: phase, progress) => {
  let (start, end) = phaseRanges->Dict.getUnsafe(phase :> string)
  Math.min(1., Math.max(0., (progress -. start) /. (end -. start)))
}

let advanceVideoProgress = (currentProgress, phase, phaseProgress) =>
  Math.max(currentProgress, videoProgressForPhase(phase, phaseProgress))
