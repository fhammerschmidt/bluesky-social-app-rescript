type emojiName =
  | @as("at") At
  | @as("arc") Arc
  | @as("heartEyes") HeartEyes
  | @as("alien") Alien
  | @as("apple") Apple
  | @as("atom") Atom
  | @as("celebrate") Celebrate
  | @as("gameController") GameController
  | @as("leaf") Leaf
  | @as("musicNote") MusicNote
  | @as("rose") Rose
  | @as("shaka") Shaka
  | @as("ufo") Ufo
  | @as("zap") Zap
  | @as("explosion") Explosion
  | @as("lab") Lab

type emoji = {name: emojiName, component: TEMPLATE.icon}

type emojiItems = {
  at: emoji,
  arc: emoji,
  heartEyes: emoji,
  alien: emoji,
  apple: emoji,
  atom: emoji,
  celebrate: emoji,
  gameController: emoji,
  leaf: emoji,
  musicNote: emoji,
  rose: emoji,
  shaka: emoji,
  ufo: emoji,
  zap: emoji,
  explosion: emoji,
  lab: emoji,
}

let emojiNames = [
  At,
  Arc,
  HeartEyes,
  Alien,
  Apple,
  Atom,
  Celebrate,
  GameController,
  Leaf,
  MusicNote,
  Rose,
  Shaka,
  Ufo,
  Zap,
  Explosion,
  Lab,
]

let emojiItems: emojiItems = {
  at: {name: At, component: SvgIconAt.\"At_Stroke2_Corner0_Rounded"},
  arc: {name: Arc, component: SvgIconEmoji.\"EmojiArc_Stroke2_Corner0_Rounded"},
  heartEyes: {name: HeartEyes, component: SvgIconEmoji.\"EmojiHeartEyes_Stroke2_Corner0_Rounded"},
  alien: {name: Alien, component: SvgIconAlien.\"Alien_Stroke2_Corner0_Rounded"},
  apple: {name: Apple, component: SvgIconApple.\"Apple_Stroke2_Corner0_Rounded"},
  atom: {name: Atom, component: SvgIconAtom.\"Atom_Stroke2_Corner0_Rounded"},
  celebrate: {name: Celebrate, component: SvgIconCelebrate.\"Celebrate_Stroke2_Corner0_Rounded"},
  gameController: {
    name: GameController,
    component: SvgIconGameController.\"GameController_Stroke2_Corner0_Rounded",
  },
  leaf: {name: Leaf, component: SvgIconLeaf.\"Leaf_Stroke2_Corner0_Rounded"},
  musicNote: {name: MusicNote, component: SvgIconMusicNote.\"MusicNote_Stroke2_Corner0_Rounded"},
  rose: {name: Rose, component: SvgIconRose.\"Rose_Stroke2_Corner0_Rounded"},
  shaka: {name: Shaka, component: SvgIconShaka.\"Shaka_Stroke2_Corner0_Rounded"},
  ufo: {name: Ufo, component: SvgIconUFO.\"UFO_Stroke2_Corner0_Rounded"},
  zap: {name: Zap, component: SvgIconZap.\"Zap_Stroke2_Corner0_Rounded"},
  explosion: {name: Explosion, component: SvgIconExplosion.\"Explosion_Stroke2_Corner0_Rounded"},
  lab: {name: Lab, component: SvgIconLab.\"Lab_Stroke2_Corner0_Rounded"},
}

type avatarColor =
  | @as("#FE8311") Color1
  | @as("#FED811") Color2
  | @as("#73DF84") Color3
  | @as("#1185FE") Color4
  | @as("#EF75EA") Color5
  | @as("#F55454") Color6

let avatarColors = [Color1, Color2, Color3, Color4, Color5, Color6]
