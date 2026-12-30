let isBasicView = value => LexiconBindings.isType(LexiconBindings.starterPackViewBasic, value)
let isView = value => LexiconBindings.isType(LexiconBindings.starterPackView, value)

// A full view can arrive without $type from the app view. Trusted cache
// placeholders may instead carry $type before they pass full validation.
let isTrustedView = value =>
  isView(value) || LexiconBindings.matches(LexiconBindings.starterPackView, value)
