// Retain the TypeScript namespace API for the remaining original test callers.
export * as starterPack from './StarterPackSchema'
export * as post from '#/types/bsky/post'
export * as profile from '#/types/bsky/profile'
export {
  isType,
  matches,
  parse,
  safeParse,
} from 'rescript-atproto/src/LexiconSchema'
