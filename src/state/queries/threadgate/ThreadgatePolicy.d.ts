import {type app} from '#/lexicons'
import {type ThreadgateAllowUISetting} from './types'

export function threadgateViewToAllowUISetting(
  threadgateView: app.bsky.feed.defs.ThreadgateView | undefined,
): ThreadgateAllowUISetting[]
export function threadgateRecordToAllowUISetting(
  threadgate: app.bsky.feed.threadgate.Main | undefined,
): ThreadgateAllowUISetting[]
export function threadgateAllowUISettingToAllowRecordValue(
  threadgate: ThreadgateAllowUISetting[],
): app.bsky.feed.threadgate.Main['allow']
export function mergeThreadgateRecords(
  prev: app.bsky.feed.threadgate.Main,
  next: Omit<Partial<app.bsky.feed.threadgate.Main>, 'hiddenReplies'> & {
    hiddenReplies?: string[]
  },
): app.bsky.feed.threadgate.Main
export function createThreadgateRecord(
  threadgate: Omit<
    Partial<app.bsky.feed.threadgate.Main>,
    'post' | 'hiddenReplies'
  > & {
    post?: string
    hiddenReplies?: string[]
  },
): app.bsky.feed.threadgate.Main
