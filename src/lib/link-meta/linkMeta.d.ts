import {type app} from '#/lexicons'

export enum LikelyType {
  HTML,
  Text,
  Image,
  Video,
  Audio,
  AtpData,
  Other,
}

export interface LinkMeta {
  error?: string
  likelyType: LikelyType
  url: string
  title?: string
  description?: string
  image?: string
  author?: string
  /**
   * The AT-URI of the Atmosphere record representing this external content, if
   * it exists. Example: a site.standard.document record.
   */
  associatedRefs?: app.bsky.embed.external.External['associatedRefs']
  view?: app.bsky.embed.external.View
  /** Hydrated Atmosphere card data (article, publication, etc.), if any. */
  data?: app.bsky.embed.external.View['data']
}

export function getLinkMeta(
  url: string,
  timeout?: number,
  onFetchStart?: () => void,
): Promise<LinkMeta>
export function getLikelyType(url: URL | string): LikelyType
