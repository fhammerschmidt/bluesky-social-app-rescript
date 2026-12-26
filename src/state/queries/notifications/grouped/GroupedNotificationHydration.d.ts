import {type AtUriString, type DidString} from '@atproto/syntax'

import {type app} from '#/lexicons'
import {
  type ActorGroup,
  type NonEmptyArray,
  type ParentPost,
  type PostGroup,
} from './types'

type ProfileView = app.bsky.actor.defs.ProfileViewBasic
type PostView = app.bsky.feed.defs.PostView
type GeneratorView = app.bsky.feed.defs.GeneratorView
type StarterPackView = app.bsky.graph.defs.StarterPackViewBasic

export type Context = {
  viewerDid: string | undefined
  profiles: Map<string, ProfileView>
  posts: Map<string, ParentPost>
  generators: Map<string, GeneratorView>
  starterPacks: Map<string, StarterPackView>
}

export function createContext(
  relatedViews: app.bsky.notification.getGroupedNotifications.$OutputBody['relatedViews'],
  viewerDid: string | undefined,
): Context
export function resolveActor(did: string, ctx: Context): ProfileView | undefined
export function resolvePost(uri: string, ctx: Context): PostView | undefined
export function resolveParent(uri: string, ctx: Context): ParentPost
export function resolvePostUris(
  items: {post: AtUriString}[],
  ctx: Context,
): AtUriString[]
export function resolveMultiPost(
  kind: {actor: string; items: {post: AtUriString}[]},
  ctx: Context,
):
  ({actor: ProfileView; posts: NonEmptyArray<PostView>} & PostGroup) | undefined
export function resolveActorGroup(
  items: {actor: DidString}[],
  ctx: Context,
): ActorGroup | undefined
