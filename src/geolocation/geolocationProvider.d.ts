import {type ReactElement, type ReactNode} from 'react'

import {type Geolocation} from '#/geolocation/types'
export {
  useIsDeviceGeolocationGranted,
  useRequestDeviceGeolocation,
} from '#/geolocation/geolocationDevice'
export {resolve} from '#/geolocation/geolocationService'
export * from '#/geolocation/types'
export function useGeolocation(): Geolocation
export function useDeviceGeolocationApi(): {
  setDeviceGeolocation(deviceGeolocation: Geolocation): void
}
export function Provider(props: {children: ReactNode}): ReactElement
