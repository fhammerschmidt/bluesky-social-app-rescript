type pickerImage = {mime: string, height: float, width: float, path: string, size: float}
type unifiedOptions = {selectionCountRemaining: float, videoMaxDurationMs: option<float>}
let openPicker: Nullable.t<dict<unknown>> => promise<array<pickerImage>>
let openUnifiedPicker: unifiedOptions => promise<Bindings.ExpoImagePicker.result>
