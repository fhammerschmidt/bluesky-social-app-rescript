import {type LocationGeocodedAddress} from 'expo-location'

import {type Geolocation} from '#/geolocation/types'
export const USRegionNameToRegionCode: {[regionName: string]: string}
export function normalizeDeviceLocation(
  location: LocationGeocodedAddress,
): Geolocation
export function mergeGeolocations(
  device?: Geolocation,
  geolocationService?: Geolocation,
): Geolocation
export function getIPGeolocationString(): string | undefined
