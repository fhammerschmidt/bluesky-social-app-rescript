/**
 * Keep the raw native crop rejection and conditional await boundaries.
 * Picker options, image processing, native permission policy and state updates
 * are supplied by the ReScript caller.
 */
export async function openAvatarLibrary<Image>({
  requestPermission,
  beforePicker,
  pick,
  shouldCrop,
  crop,
  onCropError,
  compress,
  shouldPrefetch,
  prefetch,
  finish,
}: {
  requestPermission: () => Promise<boolean>
  beforePicker: () => void
  pick: () => Promise<Image[]>
  shouldCrop: () => boolean
  crop: (image: Image) => Promise<Image>
  onCropError: (reason: unknown) => void
  compress: (image: Image) => Promise<Image>
  shouldPrefetch: () => boolean
  prefetch: (image: Image) => Promise<unknown>
  finish: (image: Image) => void
}): Promise<void> {
  if (!(await requestPermission())) return

  beforePicker()
  const items = await pick()
  let image = items[0]
  if (!image) return

  if (shouldCrop()) {
    try {
      image = await crop(image)
    } catch (reason) {
      onCropError(reason)
    }
  }

  image = await compress(image)
  if (shouldPrefetch()) {
    await prefetch(image)
  }
  finish(image)
}
