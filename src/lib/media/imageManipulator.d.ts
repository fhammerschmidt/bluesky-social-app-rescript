import {
  type ImageManipulatorContext,
  type ImageResult,
  type SaveOptions,
} from 'expo-image-manipulator'
export function renderImage(
  source: string,
  manipulate?: (context: ImageManipulatorContext) => void,
  saveOptions?: SaveOptions,
): Promise<ImageResult>
