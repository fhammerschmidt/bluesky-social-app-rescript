type emojiName = [
  | #at
  | #arc
  | #heartEyes
  | #alien
  | #apple
  | #atom
  | #celebrate
  | #gameController
  | #leaf
  | #musicNote
  | #rose
  | #shaka
  | #ufo
  | #zap
  | #explosion
  | #lab
]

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

let emojiNames: array<emojiName> = [
  #at,
  #arc,
  #heartEyes,
  #alien,
  #apple,
  #atom,
  #celebrate,
  #gameController,
  #leaf,
  #musicNote,
  #rose,
  #shaka,
  #ufo,
  #zap,
  #explosion,
  #lab,
]

let emojiItems: emojiItems = {
  at: {name: #at, component: SvgIconAt.\"At_Stroke2_Corner0_Rounded"},
  arc: {name: #arc, component: SvgIconEmoji.\"EmojiArc_Stroke2_Corner0_Rounded"},
  heartEyes: {name: #heartEyes, component: SvgIconEmoji.\"EmojiHeartEyes_Stroke2_Corner0_Rounded"},
  alien: {name: #alien, component: SvgIconAlien.\"Alien_Stroke2_Corner0_Rounded"},
  apple: {name: #apple, component: SvgIconApple.\"Apple_Stroke2_Corner0_Rounded"},
  atom: {name: #atom, component: SvgIconAtom.\"Atom_Stroke2_Corner0_Rounded"},
  celebrate: {name: #celebrate, component: SvgIconCelebrate.\"Celebrate_Stroke2_Corner0_Rounded"},
  gameController: {
    name: #gameController,
    component: SvgIconGameController.\"GameController_Stroke2_Corner0_Rounded",
  },
  leaf: {name: #leaf, component: SvgIconLeaf.\"Leaf_Stroke2_Corner0_Rounded"},
  musicNote: {name: #musicNote, component: SvgIconMusicNote.\"MusicNote_Stroke2_Corner0_Rounded"},
  rose: {name: #rose, component: SvgIconRose.\"Rose_Stroke2_Corner0_Rounded"},
  shaka: {name: #shaka, component: SvgIconShaka.\"Shaka_Stroke2_Corner0_Rounded"},
  ufo: {name: #ufo, component: SvgIconUFO.\"UFO_Stroke2_Corner0_Rounded"},
  zap: {name: #zap, component: SvgIconZap.\"Zap_Stroke2_Corner0_Rounded"},
  explosion: {name: #explosion, component: SvgIconExplosion.\"Explosion_Stroke2_Corner0_Rounded"},
  lab: {name: #lab, component: SvgIconLab.\"Lab_Stroke2_Corner0_Rounded"},
}

type avatarColor = [
  | #"#FE8311"
  | #"#FED811"
  | #"#73DF84"
  | #"#1185FE"
  | #"#EF75EA"
  | #"#F55454"
]

let avatarColors: array<avatarColor> = [
  #"#FE8311",
  #"#FED811",
  #"#73DF84",
  #"#1185FE",
  #"#EF75EA",
  #"#F55454",
]
