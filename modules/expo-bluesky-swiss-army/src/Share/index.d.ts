import {type NativeShareResult} from './types'
export const isAvailable: boolean
export function shareText(text: string): Promise<NativeShareResult>
export function getInstalledPackages(
  packages: string[],
): Promise<string[] | null>
export function shareTextToPackage(
  text: string,
  packageName: string,
): Promise<void>
