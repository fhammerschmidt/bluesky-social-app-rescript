export const embedPlayerSources: readonly [
  'youtube',
  'youtubeShorts',
  'twitch',
  'spotify',
  'soundcloud',
  'appleMusic',
  'vimeo',
  'giphy',
  'tenor',
  'klipy',
  'flickr',
  'bandcamp',
  'freemix',
]

export type EmbedPlayerSource = (typeof embedPlayerSources)[number]

export type EmbedPlayerType =
  | 'youtube_video'
  | 'youtube_short'
  | 'twitch_video'
  | 'spotify_album'
  | 'spotify_playlist'
  | 'spotify_song'
  | 'soundcloud_track'
  | 'soundcloud_set'
  | 'apple_music_playlist'
  | 'apple_music_album'
  | 'apple_music_song'
  | 'vimeo_video'
  | 'giphy_gif'
  | 'tenor_gif'
  | 'klipy_gif'
  | 'flickr_album'
  | 'bandcamp_album'
  | 'bandcamp_track'
  | 'freemix_track'

export function getEmbedPlayerMediaType(
  type: EmbedPlayerType,
): 'video' | 'audio' | 'gif' | 'other'
export const externalEmbedLabels: Record<EmbedPlayerSource, string>
/** These CDN-proxied sources do not require a warning. */
export const exemptExternalEmbedSources: Set<EmbedPlayerSource>

export interface EmbedPlayerParams {
  type: EmbedPlayerType
  playerUri: string
  /**
   * Web-only ordered list of `<source>` tags for `<video>` playback. When
   * present, the browser uses `canPlayType` to pick the first one it supports,
   * which avoids UA sniffing for codec selection. `playerUri` is used as the
   * native source and as a fallback `<video src>` when this is empty.
   */
  playerSources?: ReadonlyArray<{src: string; type: string}>
  isGif?: boolean
  source: EmbedPlayerSource
  metaUri?: string
  hideDetails?: boolean
  dimensions?: {
    height: number
    width: number
  }
}

export function parseEmbedPlayerFromUrl(
  url: string,
): EmbedPlayerParams | undefined
export function getPlayerAspect(params: {
  type: EmbedPlayerParams['type']
  hasThumb: boolean
  width: number
}): {aspectRatio?: number; height?: number}
export function getGifDims(
  originalHeight: number,
  originalWidth: number,
  viewWidth: number,
): {height: number; width: number}
export function getGiphyMetaUri(url: URL): string | undefined
export function gifVideoSources(params: {
  webm?: string
  mp4?: string
}): {src: string; type: string}[]
type GifParseResult =
  | {success: false}
  | {
      success: true
      playerUri: string
      playerSources?: ReadonlyArray<{src: string; type: string}>
      dimensions: {height: number; width: number}
    }
export function parseTenorGif(url: URL): GifParseResult
export function isTenorGifUri(url: URL | string): boolean
export function parseKlipyGif(url: URL): GifParseResult
export function isKlipyGifUri(url: URL | string): boolean
export function isGifEmbed(url: URL | string): boolean
