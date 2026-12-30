import {type GooglePlayReferrerInfo, type ReferrerInfo} from './types'
export function getGooglePlayReferrerInfoAsync(): Promise<GooglePlayReferrerInfo>
export function getReferrerInfo(): Promise<ReferrerInfo | null>
