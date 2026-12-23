import {type EmojiArc_Stroke2_Corner0_Rounded as EmojiArc} from '#/components/icons/SvgIconEmoji'

export const emojiNames: readonly [
  'at',
  'arc',
  'heartEyes',
  'alien',
  'apple',
  'atom',
  'celebrate',
  'gameController',
  'leaf',
  'musicNote',
  'rose',
  'shaka',
  'ufo',
  'zap',
  'explosion',
  'lab',
]
export type EmojiName = (typeof emojiNames)[number]

export interface Emoji {
  name: EmojiName
  component: typeof EmojiArc
}
export const emojiItems: Record<EmojiName, Emoji>

export const avatarColors: readonly [
  '#FE8311',
  '#FED811',
  '#73DF84',
  '#1185FE',
  '#EF75EA',
  '#F55454',
]
export type AvatarColor = (typeof avatarColors)[number]
