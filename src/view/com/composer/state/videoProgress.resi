type phase = [#compressing | #uploading | #uploadingWithoutCompression | #processing]
type skipReason = VideoTelemetry.skipReason
let didSkipVideoCompression: option<skipReason> => bool
let videoProgressForPhase: (phase, float) => float
let videoProgressWithinPhase: (phase, float) => float
let advanceVideoProgress: (float, phase, float) => float
