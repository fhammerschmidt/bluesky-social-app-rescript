import {createPreparedAwaitRecovery} from '../../../packages/bindings/src/NativeControlNative'
import {resolvePdsForIdentifier} from './pdsDetection'

const mockCall = jest.fn()
jest.mock('#/state/session/SessionClients', () => ({
  getPublicAppviewClient: () => ({call: mockCall}),
}))
jest.mock('#/logger', () => ({logger: {debug: jest.fn()}}))

afterEach(() => {
  jest.restoreAllMocks()
  jest.useRealTimers()
  mockCall.mockReset()
})

test.each([404, 429, 503])(
  'provider resolution distinguishes actual absence from transient HTTP %s',
  async status => {
    const fetch = jest
      .spyOn(global, 'fetch')
      .mockResolvedValue(new Response(null, {status}))
    const pending = resolvePdsForIdentifier('did:plc:synthetic')
    if (status === 404) {
      await expect(pending).resolves.toBeNull()
    } else {
      await expect(pending).rejects.toThrow('Network request failed')
    }
    expect(fetch).toHaveBeenCalledTimes(1)
    expect(mockCall).not.toHaveBeenCalled()
  },
)

test('handle timeout rejects instead of falling back and clears its timer', async () => {
  jest.useFakeTimers()
  mockCall.mockImplementation(
    (_method: unknown, _input: unknown, {signal}: {signal: AbortSignal}) =>
      new Promise((_resolve, reject) =>
        signal.addEventListener('abort', () => reject(new Error('Aborted')), {
          once: true,
        }),
      ),
  )
  const fetch = jest
    .spyOn(global, 'fetch')
    .mockRejectedValue(new Error('unexpected fetch'))
  const result = expect(
    resolvePdsForIdentifier(' @Alice.Example.INVALID '),
  ).rejects.toThrow('Network request failed: resolution timed out')
  expect(mockCall).toHaveBeenCalledWith(
    expect.anything(),
    {handle: 'alice.example.invalid'},
    {signal: expect.anything()},
  )
  await jest.advanceTimersByTimeAsync(20_000)
  await result
  expect(fetch).not.toHaveBeenCalled()
  expect(jest.getTimerCount()).toBe(0)
})

test.each([true, false])(
  'guarded preparation preserves raw reason and native catch/finally order (%s)',
  async guardPreparation => {
    const reason = {
      get RE_EXN_ID() {
        throw new Error('must not inspect native reason')
      },
    }
    const events: string[] = []
    const run = createPreparedAwaitRecovery(
      (input: string) => input,
      () => () => {
        events.push('preparation')
        // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw JS rejection.
        return Promise.reject(reason)
      },
      () => events.push('prepared'),
      () => {
        events.push('start')
        return Promise.resolve('value')
      },
      (_context, value) => value,
      (_context, caught) => {
        expect(caught).toBe(reason)
        events.push('caught')
        return 'handled'
      },
      {guardPreparation, onFinally: () => events.push('finally')},
    )
    const pending = run('input')
    expect(events).toEqual(['preparation'])
    if (guardPreparation) {
      await Promise.resolve()
      expect(events).toEqual(['preparation', 'caught', 'finally'])
      await expect(pending).resolves.toBe('handled')
    } else {
      await expect(pending).rejects.toBe(reason)
      expect(events).toEqual(['preparation'])
    }
  },
)
