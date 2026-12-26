import {type ReactNode} from 'react'
import {type AtUriString, toDatetimeString} from '@atproto/syntax'
import {act, renderHook} from '@testing-library/react-native'

import {
  Provider,
  useMergedThreadgateHiddenReplies,
  useThreadgateHiddenReplyUrisAPI,
} from './threadgateHiddenReplies'

it('tracks hidden replies by array identity and gives recent unhides precedence', () => {
  const server = 'at://did:plc:a/app.bsky.feed.post/server' as AtUriString
  const late = 'at://did:plc:a/app.bsky.feed.post/late' as AtUriString
  const replacement =
    'at://did:plc:a/app.bsky.feed.post/replacement' as AtUriString
  const record = {
    $type: 'app.bsky.feed.threadgate' as const,
    post: 'at://did:plc:a/app.bsky.feed.post/anchor' as AtUriString,
    createdAt: toDatetimeString(new Date('2026-01-02T03:04:05.000Z')),
    hiddenReplies: [server],
  }
  const wrapper = ({children}: {children: ReactNode}) => (
    <Provider>{children}</Provider>
  )
  const hook = renderHook(
    () => ({
      merged: useMergedThreadgateHiddenReplies({threadgateRecord: record}),
      api: useThreadgateHiddenReplyUrisAPI(),
    }),
    {wrapper},
  )
  try {
    const initial = hook.result.current.merged
    record.hiddenReplies.push(late)
    hook.rerender({})
    expect(hook.result.current.merged).toBe(initial)
    record.hiddenReplies = [server, replacement]
    hook.rerender({})
    expect([...hook.result.current.merged]).toEqual([server, replacement])
    act(() => hook.result.current.api.removeHiddenReplyUri(server))
    expect([...hook.result.current.merged]).toEqual([replacement])
  } finally {
    hook.unmount()
  }
})
