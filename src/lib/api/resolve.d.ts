import {type Client} from '@atproto/lex'

import {type LinkMeta} from '#/lib/link-meta/linkMeta'
import {type ComposerImage} from '#/state/ComposerImageState'
import {type ChatInvitePreview} from '#/state/queries/joinLinks'
import {type Gif} from '#/features/gifPicker/types'
import {type app, type com} from '#/lexicons'

type ResolvedExternalLink = {
  type: 'external'
  uri: string
  title: string
  description: string
  thumb: ComposerImage | undefined
  authorDid?: string
  /**
   * The AT-URI of the Atmosphere record representing this external content, if
   * it exists. Example: a site.standard.document record.
   */
  associatedRefs?: LinkMeta['associatedRefs']
  view?: LinkMeta['view']
  data?: LinkMeta['data']
}

type ResolvedPostRecord = {
  type: 'record'
  record: com.atproto.repo.strongRef.Main
  kind: 'post'
  view: app.bsky.feed.defs.PostView
}

type ResolvedFeedRecord = {
  type: 'record'
  record: com.atproto.repo.strongRef.Main
  kind: 'feed'
  view: app.bsky.feed.defs.GeneratorView
}

type ResolvedListRecord = {
  type: 'record'
  record: com.atproto.repo.strongRef.Main
  kind: 'list'
  view: app.bsky.graph.defs.ListView
}

type ResolvedStarterPackRecord = {
  type: 'record'
  record: com.atproto.repo.strongRef.Main
  kind: 'starter-pack'
  view: app.bsky.graph.defs.StarterPackView
}

type ResolvedChatInvite = {
  type: 'chat-invite'
  uri: string
  code: string
  view?: ChatInvitePreview
}

export type ResolvedLink =
  | ResolvedExternalLink
  | ResolvedPostRecord
  | ResolvedFeedRecord
  | ResolvedListRecord
  | ResolvedStarterPackRecord
  | ResolvedChatInvite

export class EmbeddingDisabledError extends Error {
  constructor()
}

export type LinkResolvers = {
  appviewClient: Client
  chatClient: Client
}

export function resolveLink(
  clients: LinkResolvers,
  uri: string,
): Promise<ResolvedLink>
export function resolveGif(gif: Gif): Promise<ResolvedExternalLink>
export function imageToThumb(
  imageUri: string,
): Promise<ComposerImage | undefined>
