type photoPermission = {requestPhotoAccessIfNeeded: unit => promise<bool>}
type videoPermission = {requestVideoAccessIfNeeded: unit => promise<bool>}
type cameraPermission = {requestCameraAccessIfNeeded: unit => promise<option<bool>>}
let usePhotoLibraryPermission: unit => photoPermission
let useVideoLibraryPermission: unit => videoPermission
let useCameraPermission: unit => cameraPermission
