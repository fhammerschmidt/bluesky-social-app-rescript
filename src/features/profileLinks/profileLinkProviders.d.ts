/**
 * A generated icon in `#/components/icons/community`. Kept as a name so this
 * module stays free of native imports.
 */
export type SupportProviderLogoName =
  | 'BackerKit'
  | 'BigCartel'
  | 'Boosty'
  | 'Booth'
  | 'BuyMeACoffee'
  | 'CashApp'
  | 'Chuffed'
  | 'Crowdfundr'
  | 'Donorbox'
  | 'Etsy'
  | 'Fourthwall'
  | 'Givebutter'
  | 'GiveSendGo'
  | 'GoFundMe'
  | 'Github'
  | 'Gumroad'
  | 'Indiegogo'
  | 'Inprint'
  | 'ItchIo'
  | 'JustGiving'
  | 'Kickstarter'
  | 'KoFi'
  | 'Liberapay'
  | 'OpenCollective'
  | 'Patreon'
  | 'PayPal'
  | 'PixivFanbox'
  | 'Redbubble'
  | 'Skeb'
  | 'Stripe'
  | 'Substack'
  | 'Throne'
  | 'Venmo'
  | 'Vgen'
  | 'Zeffy'

export type SupportProvider = {
  name: string
  logo: SupportProviderLogoName
  /**
   * Registrable domain, or a specific host like `buy.stripe.com`. Matches the
   * domain itself and its subdomains only, so `ko-fi.com.example.net` does not
   * count as Ko-fi.
   */
  domain: string
  /**
   * For providers that share a domain with non-support pages.
   */
  pathPrefix?: string
}

export const supportProviders: SupportProvider[]
export const shortenerDomains: string[]
export function normalizeProfileLinkUrl(input: string): string | null
export function getSupportProvider(url: string): SupportProvider | undefined
export function isInsecureLink(url: string): boolean
export function isShortenerLink(url: string): boolean
export function formatLinkUrl(url: string): string
export function getLinkHost(url: string): string

export type LinkInputValidation = {
  /** Canonical https URL, or null if the input isn't a usable link. */
  url: string | null
  provider: SupportProvider | undefined
  isEmpty: boolean
  isShortener: boolean
  isInsecure: boolean
}

export function validateLinkInput(input: string): LinkInputValidation
