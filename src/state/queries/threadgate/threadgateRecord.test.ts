import {getThreadgateRecord} from './ThreadgateRecordApi'

const didUri = 'at://did:plc:alice/app.bsky.feed.post/anchor'
const handleUri = 'at://alice.test/app.bsky.feed.post/anchor'

it('recovers missing records, but not a failed handle-resolution preflight', async () => {
  const missing = new Error('Could not locate record: missing')
  const call = jest.fn().mockRejectedValue(missing)
  const pdsClient = {call} as unknown as Parameters<
    typeof getThreadgateRecord
  >[0]['pdsClient']
  await expect(
    getThreadgateRecord({pdsClient, postUri: didUri}),
  ).resolves.toBeNull()
  expect(call).toHaveBeenCalledTimes(1)
  call.mockClear()
  await expect(
    getThreadgateRecord({pdsClient, postUri: handleUri}),
  ).rejects.toBe(missing)
  expect(call).toHaveBeenCalledTimes(1)
})

it('preserves arbitrary raw SDK rejection objects without exception normalization', async () => {
  const raw = Object.freeze({
    get RE_EXN_ID() {
      throw new Error('Native rejection should not be normalized')
    },
  })
  const call = jest.fn().mockRejectedValue(raw)
  const pdsClient = {call} as unknown as Parameters<
    typeof getThreadgateRecord
  >[0]['pdsClient']
  await expect(getThreadgateRecord({pdsClient, postUri: didUri})).rejects.toBe(
    raw,
  )
  expect(call).toHaveBeenCalledTimes(2)
})
