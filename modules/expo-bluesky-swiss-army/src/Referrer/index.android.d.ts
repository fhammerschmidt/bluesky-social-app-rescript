import {type GooglePlayReferrerInfo, type ReferrerInfo} from './types'
export const NativeModule: unknown
export function getGooglePlayReferrerInfoAsync(): Promise<GooglePlayReferrerInfo | null>
export function getReferrerInfo(): Promise<ReferrerInfo | null>
