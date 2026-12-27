import type * as AgeRange from 'expo-age-range'

import {type OtherRequiredData} from '#/ageAssurance/data'
import {type Geolocation} from '#/geolocation/geolocationProvider'
import {type app} from '#/lexicons'
export const enabled: boolean
export const geolocation: Geolocation | undefined
export const deviceGeolocation: Geolocation | undefined
export const otherRequiredData: OtherRequiredData
export const serverState: app.bsky.ageassurance.getState.$OutputBody | undefined
export const config: app.bsky.ageassurance.defs.Config
export const useMockDeviceSignalsAPIResponse: boolean
export const deviceSignals: AgeRange.AgeRangeResponse | undefined
export function resolve<T>(data: T): Promise<T>
