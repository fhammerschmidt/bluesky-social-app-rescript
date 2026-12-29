module Slice = FeedSlice

type rec t = {
  seenKeys: Set.t<string>,
  seenUris: Set.t<string>,
  seenRootUris: Set.t<string>,
  tunerFns: array<tunerFn>,
}
and tunerFn = (t, array<Slice.t>, bool) => array<Slice.t>

let make = tunerFns => {
  seenKeys: Set.make(),
  seenUris: Set.make(),
  seenRootUris: Set.make(),
  tunerFns,
}

let keepSlice = (tuner, slice: Slice.t, dryRun) => {
  if tuner.seenKeys->Set.has(slice.reactKey) {
    false
  } else {
    let index = ref(0)
    let keep = ref(true)
    while index.contents < slice.items->Array.length {
      let item = slice.items->Array.getUnsafe(index.contents)
      let uri = RescriptAtproto.PostView.uri(item.post)
      if tuner.seenUris->Set.has(uri) {
        if index.contents === 0 {
          JsArray.spliceRemoveAt(slice.items, 0.0, 1.0)->ignore
          index.contents = index.contents - 1
        }
        if index.contents === slice.items->Array.length - 1 {
          keep := false
          break
        }
      } else if !dryRun && !(Slice.isReply(slice) && Slice.isRepost(slice)) {
        tuner.seenUris->Set.add(uri)
      }
      index.contents = index.contents + 1
    }
    if keep.contents && !dryRun {
      tuner.seenKeys->Set.add(slice.reactKey)
    }
    keep.contents
  }
}

let tune = (tuner, feed, dryRun) => {
  let slices = ref(Slice.createSlices(feed))
  for tunerFn of Array.asIterable(tuner.tunerFns) {
    slices := tunerFn(tuner, slices.contents->Array.copy, dryRun)
  }
  slices.contents->Array.filter(slice => keepSlice(tuner, slice, dryRun))
}

let removeMatching = (slices, remove) => {
  let index = ref(0)
  while index.contents < slices->Array.length {
    if remove(slices->Array.getUnsafe(index.contents)) {
      JsArray.spliceRemoveAt(slices, index.contents->Int.toFloat, 1.0)->ignore
    } else {
      index.contents = index.contents + 1
    }
  }
  slices
}

let authorDid = ProfileModeration.did

let areSameAuthor = (authors: Slice.authors) => {
  let did = authorDid(authors.author)
  let same = candidate =>
    switch candidate {
    | None => true
    | Some(other) => authorDid(other) === did
    }
  same(authors.parentAuthor) && same(authors.grandparentAuthor) && same(authors.rootAuthor)
}

let isSelfOrFollowing = (profile, userDid) =>
  authorDid(profile) === userDid ||
    JsValue.isTruthy(
      profile
      ->ProfileModeration.viewer
      ->Nullable.toOption
      ->Option.flatMap(viewer => ProfileModeration.following(viewer)->Nullable.toOption),
    )

let shouldDisplayReply = (authors: Slice.authors, userDid) => {
  let did = authorDid(authors.author)
  let same = candidate =>
    switch candidate {
    | None => true
    | Some(other) => authorDid(other) === did
    }
  let differentFollowed = candidate =>
    switch candidate {
    | Some(other) => authorDid(other) !== did && isSelfOrFollowing(other, userDid)
    | None => false
    }
  isSelfOrFollowing(authors.author, userDid) &&
  ((same(authors.parentAuthor) && same(authors.rootAuthor) && same(authors.grandparentAuthor)) ||
  differentFollowed(authors.parentAuthor) ||
  differentFollowed(authors.grandparentAuthor) ||
  differentFollowed(authors.rootAuthor))
}

let removeReplies: tunerFn = (_, slices, _) =>
  removeMatching(slices, slice =>
    Slice.isReply(slice) && !Slice.isRepost(slice) && !areSameAuthor(Slice.getAuthors(slice))
  )

let removeReposts: tunerFn = (_, slices, _) => removeMatching(slices, Slice.isRepost)
let removeQuotePosts: tunerFn = (_, slices, _) => removeMatching(slices, Slice.isQuotePost)
let removeOrphans: tunerFn = (_, slices, _) => removeMatching(slices, slice => slice.isOrphan)

let removeMutedThreads: tunerFn = (_, slices, _) =>
  removeMatching(slices, slice => slice.isThreadMuted)

let dedupThreads: tunerFn = (tuner, slices, dryRun) =>
  removeMatching(slices, slice => {
    let root = slice.rootUri
    if !Slice.isRepost(slice) && tuner.seenRootUris->Set.has(root) {
      true
    } else {
      if !dryRun {
        tuner.seenRootUris->Set.add(root)
      }
      false
    }
  })

let followedRepliesOnly = (userDid): tunerFn =>
  (_, slices, _) =>
    removeMatching(slices, slice =>
      Slice.isReply(slice) &&
      !Slice.isRepost(slice) &&
      !shouldDisplayReply(Slice.getAuthors(slice), userDid)
    )

let preferredLangOnly = (languages): tunerFn =>
  (_, slices, _) => {
    if languages->Array.length === 0 {
      slices
    } else {
      let candidates =
        slices->Array.filter(slice =>
          slice.items->Array.some(item => LocaleHelpers.isPostInLanguage(item.post, languages))
        )
      candidates->Array.length === 0 ? slices : candidates
    }
  }
