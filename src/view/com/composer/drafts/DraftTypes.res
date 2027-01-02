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
@get external deviceName: rawDraft => option<string> = "deviceName"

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

type page = {drafts: array<summary>}
type queryData = {pages: array<page>}

type query = {
  data: option<queryData>,
  isLoading: bool,
  isError: bool,
  isFetching: bool,
  isRefetching: bool,
  isRefetchError: bool,
  isFetchingNextPage: bool,
  isFetchNextPageError: bool,
  hasNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
  refetch: unit => promise<unknown>,
}

type deleteInput = {draftId: string, draft: rawDraft}
type deleteMutation = {mutate: deleteInput => unit}
