import {type Leaflet} from '#/components/icons/community/SvgIconCommunityLeaflet'
import {type app} from '#/lexicons'

export type StandardSitePublisher = {
  host: string
  name: string
  Icon: typeof Leaflet
}
export function getStandardSitePublisherHost(
  view: app.bsky.embed.external.ViewExternal,
): string | null
export function hostMatches(host: string, target: string): boolean
export function matchStandardSiteHostByPublication(
  view: app.bsky.embed.external.ViewExternal,
): StandardSitePublisher | null
export function matchStandardSiteHostByUrl(
  url: string | undefined,
): StandardSitePublisher | null
