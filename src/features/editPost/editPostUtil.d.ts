import {type SelfLabel} from '#/lib/moderation'
import {type app} from '#/lexicons'
export const editWindowMs: number
export const minAccountAgeMs: number
export function getEditTimeRemaining(
  post: {indexedAt: string},
  now?: number,
): number
export function formatTimeRemaining(ms: number): string
export function getAccountEditEligibility(
  accountCreatedAt: string | undefined,
  now?: number,
): {eligible: true} | {eligible: false; daysLeft: number}
export function getEditableText(record: app.bsky.feed.post.Main): string
export type EditableImage = {
  alt: string
  thumb: string
  width: number
  height: number
}
type RecordEmbed = app.bsky.feed.post.Main['embed']
type ViewEmbed = app.bsky.feed.defs.PostView['embed']
export function getEditableImages(
  post: app.bsky.feed.defs.PostView,
  record: app.bsky.feed.post.Main,
): EditableImage[]
export function withImageAltText(
  embed: RecordEmbed,
  alts: string[],
): RecordEmbed
export function withViewImageAltText(
  embed: ViewEmbed,
  alts: string[],
): ViewEmbed
export function canAddSelfLabels(record: app.bsky.feed.post.Main): boolean
export function getSelfLabels(record: app.bsky.feed.post.Main): SelfLabel[]
export function withAddedSelfLabels(
  record: app.bsky.feed.post.Main,
  labels: SelfLabel[],
): app.bsky.feed.post.Main['labels']
