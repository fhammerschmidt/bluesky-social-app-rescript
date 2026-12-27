type variant = [#newPosts | #newPostsToFetch | #new | #scrollToTop]
type author = {did: string, avatar?: string}
type presentation = [#generic | #facepile | #new]
type input = {variant: variant, count: float, faceCount: int}
let newPostsPillLeadsUp: variant => bool
let newPostsPillPresentation: input => Null.t<presentation>
