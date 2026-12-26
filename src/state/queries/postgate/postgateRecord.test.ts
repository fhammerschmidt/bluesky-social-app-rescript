import {type Client} from '@atproto/lex'

import {com} from '#/lexicons'
import {getPostgateRecord} from './PostgateRecordApi'

const postUri = 'at://did:plc:a/app.bsky.feed.post/anchor'

it('only treats missing postgate records as absent, retaining raw rejection identity', async () => {
  const call = jest.fn()
  const pdsClient = {call} as unknown as Client
  call.mockRejectedValue(new Error('Could not locate record: missing'))
  await expect(getPostgateRecord({pdsClient, postUri})).resolves.toBeUndefined()
  expect(call).toHaveBeenCalledTimes(1)
  expect(call).toHaveBeenCalledWith(com.atproto.repo.getRecord, {
    repo: 'did:plc:a',
    collection: 'app.bsky.feed.postgate',
    rkey: 'anchor',
  })
  call.mockClear()
  const failure = Symbol('raw SDK failure')
  call.mockRejectedValue(failure)
  await expect(getPostgateRecord({pdsClient, postUri})).rejects.toBe(failure)
  expect(call).toHaveBeenCalledTimes(2)
})
