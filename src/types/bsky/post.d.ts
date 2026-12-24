import {type $Typed} from '@atproto/lex'

import {type app} from '#/lexicons'
import {isType} from '#/types/bsky'

export type Embed =
  | {
      type: 'post'
      view: $Typed<app.bsky.embed.record.ViewRecord>
    }
  | {
      type: 'post_not_found'
      view: $Typed<app.bsky.embed.record.ViewNotFound>
    }
  | {
      type: 'post_blocked'
      view: $Typed<app.bsky.embed.record.ViewBlocked>
    }
  | {
      type: 'post_detached'
      view: $Typed<app.bsky.embed.record.ViewDetached>
    }
  | {
      type: 'feed'
      view: $Typed<app.bsky.feed.defs.GeneratorView>
    }
  | {
      type: 'list'
      view: $Typed<app.bsky.graph.defs.ListView>
    }
  | {
      type: 'labeler'
      view: $Typed<app.bsky.labeler.defs.LabelerView>
    }
  | {
      type: 'starter_pack'
      view: $Typed<app.bsky.graph.defs.StarterPackViewBasic>
    }
  | {
      type: 'images'
      view: $Typed<app.bsky.embed.images.View>
    }
  | {
      type: 'gallery'
      view: $Typed<app.bsky.embed.gallery.View>
    }
  | {
      type: 'link'
      view: $Typed<app.bsky.embed.external.View>
    }
  | {
      type: 'video'
      view: $Typed<app.bsky.embed.video.View>
    }
  | {
      type: 'post_with_media'
      view: Embed
      media: Embed
    }
  | {
      type: 'unknown'
      view: null
    }

export type EmbedType<T extends Embed['type']> = Extract<Embed, {type: T}>

export function parseEmbedRecordView(value: app.bsky.embed.record.View): Embed
export function parseEmbed(embed: app.bsky.feed.defs.PostView['embed']): Embed
