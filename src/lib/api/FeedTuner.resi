type rec t = {
  seenKeys: Set.t<string>,
  seenUris: Set.t<string>,
  seenRootUris: Set.t<string>,
  tunerFns: array<tunerFn>,
}
and tunerFn = (t, array<FeedSlice.t>, bool) => array<FeedSlice.t>

let make: array<tunerFn> => t
let tune: (t, array<FeedApiTypes.item>, bool) => array<FeedSlice.t>
let removeReplies: tunerFn
let removeReposts: tunerFn
let removeQuotePosts: tunerFn
let removeOrphans: tunerFn
let removeMutedThreads: tunerFn
let dedupThreads: tunerFn
let followedRepliesOnly: string => tunerFn
let preferredLangOnly: array<string> => tunerFn
