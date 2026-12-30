import {type ThreadItemPostNumbering} from '#/screens/PostThread/components/ThreadItemPostNumber'
import {type app} from '#/lexicons'

export type Permutation = {
  /** Unique, kebab-case. Names the saved files: `<id>-day.png`. */
  id: string
  /** What the case is, shown over its images. */
  name: string
  group: PermutationGroup
  post: app.bsky.feed.defs.PostView
  /** Where the post sits in its author's thread, as the share sheet passes it. */
  postNumbering?: ThreadItemPostNumbering
}

export declare const PERMUTATION_GROUPS: readonly [
  'Text',
  'Photos',
  'Video and GIFs',
  'Links',
  'Quotes',
  'Threads',
  'Authors',
  'Records',
  'Moderation',
]

export type PermutationGroup = (typeof PERMUTATION_GROUPS)[number]

export declare const PERMUTATIONS: Permutation[]
