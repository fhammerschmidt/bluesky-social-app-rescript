import {type app, type com} from '#/lexicons'
export function isStandardSiteDocumentUri(
  ref: com.atproto.repo.strongRef.Main,
): boolean
export function isStandardSitePublicationUri(
  ref: com.atproto.repo.strongRef.Main,
): boolean
export function isStandardSiteUri(ref: com.atproto.repo.strongRef.Main): boolean
export function isStandardSiteEmbed(
  view: app.bsky.embed.external.ViewExternal,
): boolean | undefined
export function isStandardSitePublicationEmbed(
  view: app.bsky.embed.external.ViewExternal,
): boolean | undefined
