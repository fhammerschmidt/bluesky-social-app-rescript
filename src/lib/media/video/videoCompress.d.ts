import {type ImagePickerAsset} from 'expo-image-picker'

import {type CompressedVideo, type ProbedMetadata} from './types'

export function compressVideo(
  file: ImagePickerAsset,
  opts?: {
    signal?: AbortSignal
    onProgress?: (progress: number) => void
    onProbe?: (metadata: ProbedMetadata) => void
  },
): Promise<CompressedVideo>
