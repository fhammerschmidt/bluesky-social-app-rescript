export const PREVIEW_AVATAR_SIZE: number
export const AVATAR_GAP: number
export const TOGGLE_PADDING_END: number
export const CHEVRON_SIZE: number
export const COUNT_GAP: number
export const COUNT_CHAR_WIDTH: number
export function fitAvatarCount(options: {
  width: number
  resolved: number
  total: number
  hasToggle: boolean
  formatRemaining: (remaining: number) => string
}): number
