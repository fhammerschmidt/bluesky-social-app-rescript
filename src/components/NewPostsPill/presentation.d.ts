export type NewPostsPillVariant =
  'newPosts' | 'newPostsToFetch' | 'new' | 'scrollToTop'
export function newPostsPillLeadsUp(variant: NewPostsPillVariant): boolean
export function newPostsPillPresentation(input: {
  variant: NewPostsPillVariant
  count: number
  faceCount: number
}): 'generic' | 'facepile' | 'new' | null
