import {type Directory} from 'expo-file-system'
export function getImageCacheDirectory(): Directory | null
export function moveIfNecessary(from: string): Promise<string>
