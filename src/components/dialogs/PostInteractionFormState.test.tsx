import {act, renderHook} from '@testing-library/react-native'

import {
  createPostgateRecord,
  embeddingRules,
} from '#/state/queries/postgate/PostgatePolicy'
import {type ThreadgateAllowUISetting} from '#/state/queries/threadgate'
import {useFormState} from './PostInteractionFormState'

it('keeps unsaved quote changes and translates precise reply selections', () => {
  const postgate = createPostgateRecord({
    post: 'at://did:plc:a/app.bsky.feed.post/p',
    embeddingRules: [embeddingRules.disableRule],
    detachedEmbeddingUris: ['at://did:plc:b/app.bsky.feed.post/q'],
  })
  const settings: ThreadgateAllowUISetting[] = [
    {type: 'followers'},
    {type: 'list', list: 'at://did:plc:a/app.bsky.graph.list/list'},
  ]
  const changePostgate = jest.fn()
  const changeSettings = jest.fn()
  const hook = renderHook(
    (record: typeof postgate) =>
      useFormState(record, changePostgate, settings, changeSettings),
    {initialProps: postgate},
  )
  expect(hook.result.current.quotesEnabled).toBe(false)
  expect(hook.result.current.toggleGroupValues).toEqual([
    'followers',
    'list:at://did:plc:a/app.bsky.graph.list/list',
  ])
  expect(hook.result.current.numberOfListsSelected).toBe(1)
  act(() => hook.result.current.onChangeQuotesEnabled(true))
  expect(hook.result.current.quotesEnabled).toBe(true)
  expect(changePostgate).toHaveBeenLastCalledWith(
    expect.objectContaining({
      post: postgate.post,
      detachedEmbeddingUris: postgate.detachedEmbeddingUris,
      embeddingRules: [],
    }),
  )
  hook.rerender({...postgate})
  expect(hook.result.current.quotesEnabled).toBe(true)
  hook.result.current.toggleGroupOnChange([
    'following',
    'list:at://did:plc:a/app.bsky.graph.list/list',
  ])
  expect(changeSettings).toHaveBeenLastCalledWith([
    {type: 'following'},
    {type: 'list', list: 'at://did:plc:a/app.bsky.graph.list/list'},
  ])
  hook.result.current.toggleGroupOnChange([])
  expect(changeSettings).toHaveBeenLastCalledWith([{type: 'everybody'}])
})
