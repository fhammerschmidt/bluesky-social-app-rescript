import {type $Typed} from '@atproto/lex'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type app, type place, type site, type social} from '#/lexicons'
export type AtmosphereContent =
  | {type: 'article'; view: app.bsky.embed.external.ViewArticle}
  | {type: 'publication'; view: app.bsky.embed.external.ViewArticlePublication}
  | {type: 'gallery'; view: app.bsky.embed.external.ViewGallery}
  | {type: 'livestream'; view: app.bsky.embed.external.ViewLivestream}

export const ATMOSPHERE_CONTENT_COLLECTIONS: {
  readonly article: typeof site.standard.document.$type
  readonly publication: typeof site.standard.publication.$type
  readonly gallery: typeof social.grain.gallery.$type
  readonly livestream: typeof place.stream.livestream.$type
}
export function getAssociatedProfile(
  profiles?: app.bsky.actor.defs.ProfileViewBasic[],
): app.bsky.actor.defs.ProfileViewBasic | undefined
export function getProfileName(
  profile: app.bsky.actor.defs.ProfileViewBasic,
  moderationOpts: ModerationOpts | undefined,
): string
export function getProfileBanner(
  profile: app.bsky.actor.defs.ProfileViewBasic,
): string | undefined
export function getGalleryImages(
  gallery: app.bsky.embed.external.ViewGallery,
): $Typed<app.bsky.embed.external.ViewGalleryImage>[]
export function getGalleryImage(
  gallery: app.bsky.embed.external.ViewGallery,
): $Typed<app.bsky.embed.external.ViewGalleryImage> | undefined
