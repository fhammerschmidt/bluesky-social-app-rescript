import {type AtmosphereApp} from './useAtmosphereAppsQuery'
export function getFeaturedAppsHalf(
  apps: AtmosphereApp[],
  half: 'first' | 'second',
): AtmosphereApp[]
