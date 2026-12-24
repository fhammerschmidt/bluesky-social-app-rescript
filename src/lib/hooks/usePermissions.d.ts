export function usePhotoLibraryPermission(): {
  requestPhotoAccessIfNeeded: () => Promise<boolean>
}
export function useVideoLibraryPermission(): {
  requestVideoAccessIfNeeded: () => Promise<boolean>
}
export function useCameraPermission(): {
  requestCameraAccessIfNeeded: () => Promise<boolean>
}
