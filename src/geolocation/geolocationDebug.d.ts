import {type Geolocation} from '#/geolocation/types'
export const enabled: boolean
export const geolocation: Geolocation
export const deviceGeolocation: Geolocation | undefined
export function resolve<T>(data: T): Promise<T>
