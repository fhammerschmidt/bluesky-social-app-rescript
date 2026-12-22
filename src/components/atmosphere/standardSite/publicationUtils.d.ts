import {type app, type com} from '#/lexicons'

export function isStandardSitePublicationUri(
  ref: com.atproto.repo.strongRef.Main,
): boolean
export function getPublicationAuthor(view: {
  associatedRefs?: com.atproto.repo.strongRef.Main[]
  associatedProfiles?: app.bsky.actor.defs.ProfileViewBasic[]
}): app.bsky.actor.defs.ProfileViewBasic | undefined
export function withPostLinkThumb(
  view: app.bsky.embed.external.ViewArticle,
  link: app.bsky.embed.external.ViewExternal,
): app.bsky.embed.external.ViewArticle
export function getPublicationTheme(
  view: app.bsky.embed.external.ViewArticlePublication,
): {accent: string; accentForeground: string} | undefined
export function getPublicationCardTheme(
  view: app.bsky.embed.external.ViewArticlePublication,
):
  | {
      background: string
      foreground: string
      accent: string
      accentForeground: string
    }
  | undefined
