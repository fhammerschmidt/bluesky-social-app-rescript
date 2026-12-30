type bookmarkEntryPoint = [#BookmarkButton | #PostMenu | #ShareMenu]

type logContext = [#FeedItem | #PostThreadItem | #Post | #ImmersiveVideo]

type editSession = {
  uri: string,
  textChanged: bool,
  langsChanged: bool,
  altTextChanged: bool,
  labelsAdded: bool,
  timeRemainingMs: float,
  durationMs: float,
}

type postWithPosition = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  feedDescriptor?: string,
  position?: float,
}

type created = {
  imageCount: float,
  isReply: bool,
  isPartOfThread: bool,
  hasLink: bool,
  hasQuote: bool,
  langs: string,
  logContext: [#Composer],
}

type editOpen = {uri: string, logContext: logContext, timeRemainingMs: float}

type editError = {...editSession, reason: [#PostChanged | #NotConfirmed | #Unknown]}

type editHistoryView = {uri: string, authorDid: string, versionCount: float, isAuthor: bool}

type like = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  doesPosterFollowLiker: option<bool>,
  doesLikerFollowPoster: option<bool>,
  likerClout: option<float>,
  postClout: option<float>,
  feedDescriptor?: string,
}

type postReference = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  feedDescriptor?: string,
}

type bookmark = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  entryPoint: bookmarkEntryPoint,
  feedDescriptor?: string,
  position?: float,
}

type quotesView = {uri: string, quoteSort: [#top | #latest]}

type view = {
  uri: string,
  authorDid: string,
  isReply: bool,
  logContext: [
    | #FeedItem
    | #PostThreadItem
    | #Post
    | #ImmersiveVideo
    | #SearchResults
    | #Bookmarks
    | #Notifications
    | #Hashtag
    | #Topic
    | #PostQuotes
  ],
  quoteSort?: [#top | #latest],
  feedDescriptor?: string,
  position?: float,
}

type share = {
  uri: string,
  authorDid: string,
  logContext: logContext,
  feedDescriptor?: string,
  postContext: [#feed | #thread],
  position?: float,
}

type photoEmbedImpression = {
  layout: [#single | #grid | #carousel],
  totalImages: float,
  postUri: string,
  postAuthorDid: string,
  feedDescriptor?: string,
}

type photoEmbedOpen = {
  layout: [#single | #grid | #carousel],
  fromImage: float,
  totalImages: float,
  postUri: string,
  postAuthorDid: string,
  feedDescriptor?: string,
}

type photoEmbedCarouselSwipe = {
  fromImage: float,
  toImage: float,
  totalImages: float,
  postUri: string,
  postAuthorDid: string,
  feedDescriptor?: string,
}

type photoEmbedLightboxSwipe = {
  layout: [#single | #grid | #carousel],
  fromImage: float,
  toImage: float,
  totalImages: float,
  postUri: string,
  postAuthorDid: string,
  feedDescriptor?: string,
}
