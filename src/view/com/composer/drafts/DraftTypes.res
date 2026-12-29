type localMedia = {localPath: string, altText: string, exists: bool}
type gif = {url: string, width: float, height: float, alt: string}

type post = {
  id: string,
  text: string,
  images?: array<localMedia>,
  video?: localMedia,
  gif?: gif,
}

type rawDraft = RescriptAtproto.DraftWire.t

type meta = {
  isOriginatingDevice: bool,
  postCount: int,
  replyCount: float,
  hasMedia: bool,
  hasMissingMedia?: bool,
  mediaCount: int,
  hasQuotes: bool,
  quoteCount: int,
}

type summary = {
  id: string,
  createdAt: string,
  updatedAt: string,
  draft: rawDraft,
  posts: array<post>,
  meta: meta,
}

type page = {cursor: option<string>, drafts: array<summary>}
type deleteInput = {draftId: string, draft: rawDraft}
