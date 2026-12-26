import {type ShareContent, type SharePlatformId} from './catalog'
export {OpenSharePlatformError} from './OpenSharePlatformError'
export interface OpenSharePlatformResult {
  copiedLink: boolean
}
export declare function needsPaste(id: SharePlatformId): boolean
export declare function hasPasteFallback(id: SharePlatformId): boolean
export declare function redactLink(message: string, url: string): string
export declare function openSharePlatform(
  id: SharePlatformId,
  content: ShareContent,
  options?: {paste?: boolean},
): Promise<OpenSharePlatformResult>
