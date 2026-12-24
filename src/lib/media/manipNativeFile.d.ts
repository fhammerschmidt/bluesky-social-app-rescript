import {type Directory} from 'expo-file-system'

import {type Dimensions} from './types'
export function normalizePath(path: string): string
export function safeDelete(path: string): void
export function getImageDim(path: string): Promise<Dimensions>
export function moveToPermanentPath(
  path: string,
  ext: string,
  destinationDirectory?: Directory,
): Promise<string>
export function prepareShareDirectory(): Directory
export function withTempFile<T>(
  filename: string,
  encoded: string,
  callback: (url: string) => T | Promise<T>,
): Promise<T>
export function extFromMime(mimeType?: string | null): string | undefined
