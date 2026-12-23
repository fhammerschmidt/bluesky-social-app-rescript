let allPostsWithinLimit: array<ComposerDraftTypes.post> => bool
let hasPoll: array<ComposerDraftTypes.post> => bool
let useValidateDraftTextOrError: (array<ComposerDraftTypes.post>, string => unit) => unit => bool
let isComposerEmpty: array<ComposerDraftTypes.post> => bool
let useMissingAltError: (ComposerDraftTypes.thread, bool) => option<string>
let linkUris: array<ComposerDraftTypes.post> => array<string>

type publication = {
  missingAltError: option<string>,
  hasUnavailableChatInvite: bool,
  hasPollEnded: bool,
}

let canPost: (ComposerDraftTypes.thread, publication) => bool

type filtered = {
  @as("type") kind: [#none | #"trailing-only" | #"non-trailing"],
  filteredThread: ComposerDraftTypes.thread,
}

let getFilteredThread: ComposerDraftTypes.thread => filtered
type videoError = {postId: string, video: ComposerVideoState.state}
let firstErroredVideo: array<ComposerDraftTypes.post> => option<videoError>
