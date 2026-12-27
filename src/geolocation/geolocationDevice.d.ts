import {type Geolocation} from '#/geolocation/types'
export function getDeviceGeolocation(): Promise<Geolocation>
export function useRequestDeviceGeolocation(): () => Promise<
  {granted: true; location: Geolocation | undefined} | {granted: false}
>
export function useSyncDeviceGeolocationOnStartup(
  sync: (location: Geolocation | undefined) => void,
): void
export function useIsDeviceGeolocationGranted(): boolean
