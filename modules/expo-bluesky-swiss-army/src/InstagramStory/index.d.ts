import {type InstagramStoryOptions} from './types'
export type {InstagramStoryOptions}
export function isAvailable(): Promise<boolean>
export function share(options: InstagramStoryOptions): Promise<void>
