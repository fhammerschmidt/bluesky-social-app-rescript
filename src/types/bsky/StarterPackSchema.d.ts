import {type app} from '#/lexicons'

export function isBasicView(
  v: unknown,
): v is app.bsky.graph.defs.StarterPackViewBasic
export function isView(v: unknown): v is app.bsky.graph.defs.StarterPackView
export function isTrustedView(
  v: unknown,
): v is app.bsky.graph.defs.StarterPackView
export type AnyStarterPackView =
  app.bsky.graph.defs.StarterPackViewBasic | app.bsky.graph.defs.StarterPackView
