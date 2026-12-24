/**
 * Color themes for the Invite Friends share sheet (APP-2142).
 *
 * Each theme has a light + dark pair. The QR halo / card border use the
 * matching primary color; the QR data uses qrPrimary; the avatar handle text
 * follows handleColor.
 */
export type InviteThemeKey =
  'dawn' | 'sunlight' | 'day' | 'dusk' | 'twilight' | 'night'

export type InviteThemeVariant = {
  /** QR data + eye color */
  qrPrimary: string
  /** Card top-to-bottom gradient start (top) */
  gradientFrom: string
  /** Card top-to-bottom gradient end (bottom) */
  gradientTo: string
  /** Card drop-shadow color (opaque hex; opacity handled separately) */
  shadowColor: string
  /** Handle label rendered under the QR (typically white) */
  handleColor: string
}

export type InviteTheme = {
  key: InviteThemeKey
  /** Color shown in the theme picker dot */
  swatch: string
  light: InviteThemeVariant
  dark: InviteThemeVariant
}

export const INVITE_THEME_KEYS: readonly InviteThemeKey[]
export const INVITE_THEMES: Record<InviteThemeKey, InviteTheme>
export function getInviteTheme(key: InviteThemeKey): InviteTheme
