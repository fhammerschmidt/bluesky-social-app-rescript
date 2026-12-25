import {TID} from '@atproto/common-web'
import {type Client} from '@atproto/lex'

import {bulkWriteFollows} from '../onboardingFollow'

jest.mock('#/lexicons', () => ({
  com: {atproto: {repo: {applyWrites: 'apply'}}},
  app: {bsky: {graph: {getFollows: 'get'}}},
}))
type Scenario = {
  length: number
  failWrite?: number
  observed?: number
  via?: boolean
  duplicate?: boolean
}
function mockReject(reason: unknown): Promise<never> {
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw rejection identity
  return Promise.reject(reason)
}
const rawFailure = Symbol('write failure')
const indexFailure = Symbol('index failure')
async function capture(scenario: Scenario) {
  jest.useFakeTimers({now: new Date('2026-01-02T03:04:05.000Z')})
  const trace: unknown[] = []
  let rkey = 0
  let writes = 0
  let reads = 0
  const spy = jest
    .spyOn(TID, 'nextStr')
    .mockImplementation(() => String(++rkey))
  const dids = Array.from(
    {length: scenario.length},
    (_, i) => 'did:plc:' + (scenario.duplicate ? i % 3 : i),
  )
  const via = scenario.via
    ? ({
        uri: 'at://did:plc:owner/app.bsky.graph.starterpack/pack',
        cid: 'bafy',
      } as Parameters<typeof bulkWriteFollows>[3])
    : undefined
  const pds = {
    get assertDid() {
      trace.push(['assertDid'])
      return 'did:plc:me'
    },
    call(method: unknown, params: unknown) {
      trace.push(['write', ++writes, method, params])
      if (writes === scenario.failWrite) return mockReject(rawFailure)
      return Promise.resolve({})
    },
  } as unknown as Client
  const appview = {
    call(method: unknown, params: unknown) {
      trace.push(['read', ++reads, method, params])
      if (reads % 2 === 0 && reads !== (scenario.observed ?? 1))
        return mockReject(indexFailure)
      return Promise.resolve({
        follows: reads === (scenario.observed ?? 1) ? [{}] : [],
      })
    },
  } as unknown as Client
  try {
    let output: unknown
    const pending = bulkWriteFollows(pds, appview, dids, via).then(
      value => {
        output = [...value]
      },
      reason => {
        output = reason
      },
    )
    await jest.runAllTimersAsync()
    await pending
    return {trace, output, writes, reads, rkey}
  } finally {
    spy.mockRestore()
    jest.useRealTimers()
  }
}
test.each([0, 1, 50, 51, 101])(
  'writes ordered 50-record chunks and follows until indexed: %s',
  async length => {
    const result = await capture({length, via: true, observed: 3})
    expect(result.writes).toBe(Math.ceil(length / 50))
    expect(result.reads).toBe(3)
    expect(result.rkey).toBe(length)
    expect(result.output).toEqual(
      Array.from({length}, (_, i) => [
        'did:plc:' + i,
        'at://did:plc:me/app.bsky.graph.follow/' + (i + 1),
      ]),
    )
    const writes = result.trace.filter(
      e => Array.isArray(e) && e[0] === 'write',
    )
    expect(writes).toEqual(
      Array.from({length: Math.ceil(length / 50)}, (_, i) => [
        'write',
        i + 1,
        'apply',
        {
          repo: 'did:plc:me',
          writes: Array.from(
            {length: Math.min(50, length - i * 50)},
            (_, j) => {
              const index = i * 50 + j
              return {
                $type: 'com.atproto.repo.applyWrites#create',
                collection: 'app.bsky.graph.follow',
                rkey: String(index + 1),
                value: {
                  $type: 'app.bsky.graph.follow',
                  subject: 'did:plc:' + index,
                  createdAt: '2026-01-02T03:04:05.000Z',
                  via: {
                    uri: 'at://did:plc:owner/app.bsky.graph.starterpack/pack',
                    cid: 'bafy',
                  },
                },
              }
            },
          ),
        },
      ]),
    )
  },
)
test('write failure preserves raw rejection and skips indexing', async () => {
  const result = await capture({length: 101, failWrite: 2, via: true})
  expect(result.output).toBe(rawFailure)
  expect(result.writes).toBe(2)
  expect(result.reads).toBe(0)
})
test('no observed follows after five tries still returns the raw follow URI map', async () => {
  const result = await capture({length: 5, duplicate: true, observed: 6})
  expect(result.reads).toBe(5)
  expect(result.output).toEqual([
    ['did:plc:0', 'at://did:plc:me/app.bsky.graph.follow/4'],
    ['did:plc:1', 'at://did:plc:me/app.bsky.graph.follow/5'],
    ['did:plc:2', 'at://did:plc:me/app.bsky.graph.follow/3'],
  ])
})
