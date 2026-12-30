type save = {
  isNewDraft: bool,
  hasText: bool,
  hasImages: bool,
  hasVideo: bool,
  hasGif: bool,
  hasQuote: bool,
  hasLink: bool,
  postCount: float,
  textLength: float,
}

type load = {
  draftAgeMs: float,
  hasText: bool,
  hasImages: bool,
  hasVideo: bool,
  hasGif: bool,
  postCount: float,
}

type delete = {logContext: [#DraftsList], draftAgeMs: float}

type listOpen = {draftCount: float}

type post = {draftAgeMs: float, wasEdited: bool}

type discard = {
  logContext: [#ComposerClose | #BeforeDraftsList],
  hadContent: bool,
  textLength: float,
}
