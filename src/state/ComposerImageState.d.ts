import {type ImageManipulatorContext} from 'expo-image-manipulator'
export {compressImage} from '#/lib/media/image/compress'

export type ImageTransformation = {
  crop?: Parameters<ImageManipulatorContext['crop']>[0]
}
export type ImageMeta = {
  path: string
  width: number
  height: number
  mime: string
}
export type ImageInput = Omit<ImageMeta, 'mime'> & {
  mime: string | null | undefined
}
export type ImageSource = ImageInput & {id: string}

type ComposerImageBase = {
  alt: string
  source: ImageSource
  localRefPath?: string
}
type ComposerImageWithoutTransformation = ComposerImageBase & {
  transformed?: undefined
  manips?: undefined
}
type ComposerImageWithTransformation = ComposerImageBase & {
  transformed: ImageMeta
  manips?: ImageTransformation
}
export type ComposerImage =
  ComposerImageWithoutTransformation | ComposerImageWithTransformation
export type InitialImage = {
  uri: string
  width: number
  height: number
  altText?: string
}
export function createComposerImage(
  raw: ImageInput,
): Promise<ComposerImageWithoutTransformation>
export function createInitialImages(
  uris?: InitialImage[],
): ComposerImageWithoutTransformation[]
export function pasteImage(
  uri: string,
): Promise<ComposerImageWithoutTransformation>
export function cropImage(img: ComposerImage): Promise<ComposerImage>
export function manipulateImage(
  img: ComposerImage,
  trans: ImageTransformation,
): Promise<ComposerImage>
export function resetImageManipulation(
  img: ComposerImage,
): ComposerImageWithoutTransformation
export function purgeTemporaryImageFiles(): void
