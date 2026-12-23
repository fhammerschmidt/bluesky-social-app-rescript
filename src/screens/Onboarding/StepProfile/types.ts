import {Alien_Stroke2_Corner0_Rounded as Alien} from '#/components/icons/SvgIconAlien'
import {Apple_Stroke2_Corner0_Rounded as Apple} from '#/components/icons/SvgIconApple'
import {At_Stroke2_Corner0_Rounded as At} from '#/components/icons/SvgIconAt'
import {Atom_Stroke2_Corner0_Rounded as Atom} from '#/components/icons/SvgIconAtom'
import {Celebrate_Stroke2_Corner0_Rounded as Celebrate} from '#/components/icons/SvgIconCelebrate'
import {
  EmojiArc_Stroke2_Corner0_Rounded as EmojiArc,
  EmojiHeartEyes_Stroke2_Corner0_Rounded as EmojiHeartEyes,
} from '#/components/icons/SvgIconEmoji'
import {Explosion_Stroke2_Corner0_Rounded as Explosion} from '#/components/icons/SvgIconExplosion'
import {GameController_Stroke2_Corner0_Rounded as GameController} from '#/components/icons/SvgIconGameController'
import {Lab_Stroke2_Corner0_Rounded as Lab} from '#/components/icons/SvgIconLab'
import {Leaf_Stroke2_Corner0_Rounded as Leaf} from '#/components/icons/SvgIconLeaf'
import {MusicNote_Stroke2_Corner0_Rounded as MusicNote} from '#/components/icons/SvgIconMusicNote'
import {Rose_Stroke2_Corner0_Rounded as Rose} from '#/components/icons/SvgIconRose'
import {Shaka_Stroke2_Corner0_Rounded as Shaka} from '#/components/icons/SvgIconShaka'
import {UFO_Stroke2_Corner0_Rounded as UFO} from '#/components/icons/SvgIconUFO'
import {Zap_Stroke2_Corner0_Rounded as Zap} from '#/components/icons/SvgIconZap'

/**
 * If you want to add or remove icons from the selection, just add the name to the `emojiNames` array and
 * add the item to the `emojiItems` record..
 */

export const emojiNames = [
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
] as const
export type EmojiName = (typeof emojiNames)[number]

export interface Emoji {
  name: EmojiName
  component: typeof EmojiArc
}
export const emojiItems: Record<EmojiName, Emoji> = {
  at: {
    name: 'at',
    component: At,
  },
  arc: {
    name: 'arc',
    component: EmojiArc,
  },
  heartEyes: {
    name: 'heartEyes',
    component: EmojiHeartEyes,
  },
  alien: {
    name: 'alien',
    component: Alien,
  },
  apple: {
    name: 'apple',
    component: Apple,
  },
  atom: {
    name: 'atom',
    component: Atom,
  },
  celebrate: {
    name: 'celebrate',
    component: Celebrate,
  },
  gameController: {
    name: 'gameController',
    component: GameController,
  },
  leaf: {
    name: 'leaf',
    component: Leaf,
  },
  musicNote: {
    name: 'musicNote',
    component: MusicNote,
  },
  rose: {
    name: 'rose',
    component: Rose,
  },
  shaka: {
    name: 'shaka',
    component: Shaka,
  },
  ufo: {
    name: 'ufo',
    component: UFO,
  },
  zap: {
    name: 'zap',
    component: Zap,
  },
  explosion: {
    name: 'explosion',
    component: Explosion,
  },
  lab: {
    name: 'lab',
    component: Lab,
  },
}

export const avatarColors = [
  '#FE8311',
  '#FED811',
  '#73DF84',
  '#1185FE',
  '#EF75EA',
  '#F55454',
] as const
export type AvatarColor = (typeof avatarColors)[number]
