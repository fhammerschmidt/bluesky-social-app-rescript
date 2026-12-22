export type PollTheme =
  'default' | 'red' | 'pink' | 'orange' | 'green' | 'blue' | 'purple'
export type PollThemeColors = {
  strong: string
  tint: string
  icon: string
  bright: string
  buttonBg: string
  buttonBgPressed: string
}
export const pollThemes: Exclude<PollTheme, 'default'>[]
export const pollThemeColors: Record<
  Exclude<PollTheme, 'default'>,
  PollThemeColors
>
export function getPollThemeColors(
  theme: string | undefined,
): PollThemeColors | undefined
export function getPollThemeShades(
  colors: PollThemeColors,
  isLight: boolean,
): {line: string; fill: string}
export function compositeColor(fg: string, alpha: number, bg: string): string
export function contrastRatio(a: string, b: string): number
export function withContrast(color: string, bg: string, min?: number): string
