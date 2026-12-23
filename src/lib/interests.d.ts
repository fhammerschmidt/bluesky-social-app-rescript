export const interests: readonly [
  'animals',
  'art',
  'books',
  'comedy',
  'comics',
  'culture',
  'dev',
  'education',
  'finance',
  'food',
  'gaming',
  'journalism',
  'movies',
  'music',
  'nature',
  'news',
  'pets',
  'photography',
  'politics',
  'science',
  'sports',
  'tech',
  'tv',
  'writers',
]
export type Interest = (typeof interests)[number]
export const popularInterests: (
  | 'art'
  | 'gaming'
  | 'sports'
  | 'comics'
  | 'music'
  | 'politics'
  | 'photography'
  | 'science'
  | 'news'
)[]
export function useInterestsDisplayNames(): Record<string, string>
