import type {DidString} from '@atproto/syntax'

import type {EmbedPlayerSource} from '#/lib/strings/embedPlayer'
export type PersistedAccount = {
  service: string
  did: DidString
  handle: string
  email?: string
  emailConfirmed?: boolean
  emailAuthFactor?: boolean
  refreshJwt?: string
  accessJwt?: string
  signupQueued?: boolean
  active?: boolean
  status?: string
  pdsUrl?: string
  isSelfHosted?: boolean
}
export type PersistedCurrentAccount = Omit<
  PersistedAccount,
  'service' | 'handle'
> & {service?: string; handle?: string}
export type Schema = {
  colorMode: 'system' | 'light' | 'dark'
  darkTheme?: 'dim' | 'dark'
  session: {
    accounts: PersistedAccount[]
    currentAccount?: PersistedCurrentAccount
  }
  reminders: {lastEmailConfirm?: string}
  languagePrefs: {
    primaryLanguage: string
    contentLanguages: string[]
    postLanguage: string
    postLanguageHistory: string[]
    appLanguage: string
  }
  requireAltTextEnabled: boolean
  largeAltBadgeEnabled?: boolean
  externalEmbeds?: Partial<Record<EmbedPlayerSource, 'show' | 'hide'>>
  invites: {copiedInvites: string[]}
  onboarding: {step: string}
  hiddenPosts?: string[]
  useInAppBrowser?: boolean
  lastSelectedHomeFeed?: string
  pdsAddressHistory?: string[]
  disableHaptics?: boolean
  disableAutoplay?: boolean
  kawaii?: boolean
  hasCheckedForStarterPack?: boolean
  subtitlesEnabled?: boolean
  mutedThreads: string[]
  trendingDisabled?: boolean
  trendingVideoDisabled?: boolean
}
export const defaults: Schema
export function tryParse(rawData: string): Schema | undefined
export function tryStringify(value: Schema): string | undefined
