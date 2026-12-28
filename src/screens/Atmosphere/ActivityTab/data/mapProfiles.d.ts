import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
import {type TimelinePage} from './rows'
type Profile = bsky.profile.AnyProfileView
type MappableView = NonNullable<
  | app.bsky.unspecced.getAtmosphereTimelineV2.ActivitySubject['view']
  | app.bsky.unspecced.getAtmosphereRecordViews.RecordView['view']
>
export type ProfileMapper = <P extends Profile>(profile: P) => P
export function mapTimelinePageProfiles<Page extends TimelinePage>(
  page: Page,
  map: ProfileMapper,
): Page
export function mapViewProfiles<V extends MappableView | undefined>(
  view: V,
  map: ProfileMapper,
): V
export function findProfiles(
  did: string,
  walk: (map: ProfileMapper) => unknown,
): Profile[]
