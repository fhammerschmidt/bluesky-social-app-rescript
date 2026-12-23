// The SDK job record contains more fields; callers retain the original value.
type status = {progress?: float}
@get external progress: status => option<float> = "progress"
// Only use after checking progress presence; preserves the original second read.
@get external progressValue: status => float = "progress"
