type photoPermission = {requestPhotoAccessIfNeeded: unit => promise<bool>}
type videoPermission = {requestVideoAccessIfNeeded: unit => promise<bool>}
type cameraPermission = {requestCameraAccessIfNeeded: unit => promise<option<bool>>}

let usePhotoLibraryPermission = () => {
  // The browser file picker does not require OS permissions.
  let requestPhotoAccessIfNeeded = async () => true
  {requestPhotoAccessIfNeeded: requestPhotoAccessIfNeeded}
}

let useCameraPermission = () => {
  let requestCameraAccessIfNeeded = async () => Some(false)
  {requestCameraAccessIfNeeded: requestCameraAccessIfNeeded}
}

let useVideoLibraryPermission = () => {
  let requestVideoAccessIfNeeded = async () => true
  {requestVideoAccessIfNeeded: requestVideoAccessIfNeeded}
}
