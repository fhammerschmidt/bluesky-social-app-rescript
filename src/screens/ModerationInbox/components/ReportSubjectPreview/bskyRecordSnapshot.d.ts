import {type AtUri} from '@atproto/syntax'

import {type app, type com, type tools} from '#/lexicons'
type LabelValues = com.atproto.label.defs.SelfLabels['values'] | undefined
type PostRecord = app.bsky.feed.post.Main
type Snapshot =
  | {
      kind: 'post'
      text: string
      facets: PostRecord['facets']
      tags: PostRecord['tags']
      langs: PostRecord['langs']
      createdAt: PostRecord['createdAt']
      labels: LabelValues
    }
  | {
      kind: 'feed'
      name: string
      description: app.bsky.feed.generator.Main['description']
      createdAt: app.bsky.feed.generator.Main['createdAt']
      labels: LabelValues
    }
  | {
      kind: 'list'
      name: string
      description: app.bsky.graph.list.Main['description']
      createdAt: app.bsky.graph.list.Main['createdAt']
      labels: LabelValues
    }
  | {
      kind: 'starterPack'
      name: string
      description: app.bsky.graph.starterpack.Main['description']
      createdAt: app.bsky.graph.starterpack.Main['createdAt']
      labels: undefined
    }
  | {
      kind: 'liveStatus'
      createdAt: app.bsky.actor.status.Main['createdAt']
      labels: undefined
    }
export function canShowBskyRecordSnapshot(
  uri: AtUri,
  report: Pick<tools.ozone.inbox.getReport.ReportView, 'subject' | 'record'>,
): boolean
export function getBskyRecordSnapshot(
  collection: string,
  record: unknown,
): Snapshot | undefined
