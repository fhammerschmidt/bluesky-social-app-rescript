import {type Leaflet} from '#/components/icons/community/SvgIconCommunityLeaflet'
export type AtmosphereProvider = {name: string; Icon: typeof Leaflet}
export function getAtmosphereProvider(
  providerId: string | undefined,
): AtmosphereProvider | undefined
