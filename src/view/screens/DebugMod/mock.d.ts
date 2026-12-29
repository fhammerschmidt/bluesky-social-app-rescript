import {type $Typed} from '@atproto/lex'

import {type app, type com} from '#/lexicons'

// Transitional typed contract for the original DebugMod screen.
export declare const mock: {
  post(args: {
    text: string
    facets?: app.bsky.feed.post.Main['facets']
    reply?: app.bsky.feed.post.Main['reply']
    embed?: app.bsky.feed.post.Main['embed']
  }): app.bsky.feed.post.Main
  postView(args: {
    /**
     * Distinguishes several posts by the same author.
     */
    rkey?: string
    record: app.bsky.feed.post.Main
    author: app.bsky.actor.defs.ProfileViewBasic
    embed?: app.bsky.feed.defs.PostView['embed']
    replyCount?: number
    repostCount?: number
    likeCount?: number
    viewer?: app.bsky.feed.defs.ViewerState
    labels?: com.atproto.label.defs.Label[]
  }): app.bsky.feed.defs.PostView
  embedRecordView(args: {
    rkey?: string
    record: app.bsky.feed.post.Main
    author: app.bsky.actor.defs.ProfileViewBasic
    labels?: com.atproto.label.defs.Label[]
    /**
     * The quoted post's own embeds, e.g. its images.
     */
    embeds?: app.bsky.embed.record.ViewRecord['embeds']
  }): app.bsky.embed.record.View
  imagesView(): $Typed<app.bsky.embed.images.View>
  profileViewBasic(args: {
    handle: string
    displayName?: string
    description?: string
    viewer?: app.bsky.actor.defs.ViewerState
    labels?: com.atproto.label.defs.Label[]
  }): app.bsky.actor.defs.ProfileViewBasic & {description?: string}
  actorViewerState(args: {
    muted?: boolean
    mutedByList?: app.bsky.graph.defs.ListViewBasic
    blockedBy?: boolean
    blocking?: string
    blockingByList?: app.bsky.graph.defs.ListViewBasic
    following?: string
    followedBy?: string
  }): app.bsky.actor.defs.ViewerState
  replyNotification(args: {
    record: app.bsky.feed.post.Main
    author: app.bsky.actor.defs.ProfileViewBasic
    labels?: com.atproto.label.defs.Label[]
  }): app.bsky.notification.listNotifications.Notification
  followNotification(args: {
    author: app.bsky.actor.defs.ProfileViewBasic
    subjectDid: string
    labels?: com.atproto.label.defs.Label[]
  }): app.bsky.notification.listNotifications.Notification
  generatorView(args: {
    creator: app.bsky.actor.defs.ProfileViewBasic
    displayName: string
  }): app.bsky.feed.defs.GeneratorView
  starterPackViewBasic(args: {
    creator: app.bsky.actor.defs.ProfileViewBasic
    name: string
  }): app.bsky.graph.defs.StarterPackViewBasic
  label(args: {
    val: string
    uri: string
    src?: string
  }): com.atproto.label.defs.Label
}
