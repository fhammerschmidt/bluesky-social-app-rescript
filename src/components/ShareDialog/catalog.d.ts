export type ShareContent = {
  /** The public bsky.app link to the post. */
  url: string
  /** Subject line, for apps that take one (email, Reddit). */
  title: string
}

type GetShareUrl = (content: ShareContent) => string

export type IOSSharePlatform =
  | ({
      /**
       * Checked with `canOpenURL` and declared in `LSApplicationQueriesSchemes`,
       * which allows at most 50. Also opens the app for `copyAndOpen`.
       */
      scheme: string
      associated?: never
    } & (
      | {
          getShareUrl: GetShareUrl
          copyAndOpen?: never
          /**
           * If the share link won't open, fall back to `copyAndOpen`. For apps
           * whose share link is undocumented and might stop working.
           */
          pasteFallback?: true
        }
      | {
          getShareUrl?: never
          pasteFallback?: never
          /**
           * Copy the link and open the app, so the person pastes it. For apps with
           * no link that opens them with text filled in, since iOS can't send to
           * one app's share screen directly.
           */
          copyAndOpen: true
        }
    ))
  | {
      scheme?: never
      /**
       * For apps with no URL scheme to detect. Shown when the signed-in
       * account's profile has this associated record, e.g. a Germ
       * declaration. The share link should be a universal link.
       */
      associated: 'germ'
      getShareUrl: GetShareUrl
      copyAndOpen?: never
      pasteFallback?: never
    }

export type AndroidSharePlatform =
  | {
      /** Any one installed counts. Declared in the manifest's `<queries>`. */
      packages: string[]
      scheme?: never
      getShareUrl: GetShareUrl
      directShare?: never
    }
  | {
      packages?: never
      /**
       * For system handlers with no fixed package, like `sms` and `mailto`.
       * Checked with `canOpenURL`.
       */
      scheme: string
      getShareUrl: GetShareUrl
      directShare?: never
    }
  | {
      packages: string[]
      scheme?: never
      getShareUrl?: never
      /**
       * Send the link to the app's own share screen. For apps with no link
       * that opens them with text filled in.
       */
      directShare: true
    }

export type SharePlatform = {
  /** Stable key, used in analytics and remote config. */
  id: string
  /** Brand name, not translated. */
  label: string
  /** Omitted when the app isn't supported on that OS. */
  ios?: IOSSharePlatform
  android?: AndroidSharePlatform
}

export type SharePlatformId =
  | 'messages'
  | 'whatsapp'
  | 'discord'
  | 'telegram'
  | 'signal'
  | 'germ'
  | 'email'
  | 'gmail'
  | 'facebook'
  | 'messenger'
  | 'line'
  | 'snapchat'
  | 'reddit'
  | 'x'
  | 'threads'
export const SHARE_PLATFORMS: readonly (SharePlatform & {id: SharePlatformId})[]
export function getSharePlatform(id: SharePlatformId): SharePlatform
export function getNativeQueries(): {
  iosSchemes: string[]
  androidPackages: string[]
  androidSchemes: string[]
}
