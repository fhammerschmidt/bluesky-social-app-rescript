type variant = [#newPosts | #newPostsToFetch | #new | #scrollToTop]
type author = {did: string, avatar?: string}
type presentation = [#generic | #facepile | #new]
type input = {variant: variant, count: float, faceCount: int}

let newPostsPillLeadsUp = variant =>
  switch variant {
  | #newPosts | #scrollToTop => true
  | #newPostsToFetch | #new => false
  }

let newPostsPillPresentation = ({variant, count, faceCount}: input): Null.t<presentation> =>
  switch variant {
  | #scrollToTop => Null.null
  | #new => Null.make(#new)
  | #newPostsToFetch => Null.make(#generic)
  | #newPosts => Null.make(count >= 4. && faceCount > 0 ? #facepile : #generic)
  }
