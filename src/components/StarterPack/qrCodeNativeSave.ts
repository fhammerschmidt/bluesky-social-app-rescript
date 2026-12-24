import {Asset, requestPermissionsAsync} from '#/lib/media/media-library'

// Retain the single native async permission/catch boundary until ReScript can
// preserve arbitrary raw JavaScript exceptions. The caller adopts this exact
// promise rather than inserting another async/await layer.
export async function saveNativeQrCode(
  uri: string,
  onDenied: () => void,
  onError: (error: unknown) => void,
  onSaved: () => void,
) {
  const res = await requestPermissionsAsync(true)
  if (!res.granted) {
    onDenied()
    return
  }
  try {
    await Asset.create(`file://${uri}`)
  } catch (error: unknown) {
    onError(error)
    return
  }
  onSaved()
}
