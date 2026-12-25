import * as Eligibility from './eligibility'

let mockNative = false
let mockE2E = false
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_E2E() {
    return mockE2E
  },
}))

type Analytics = Parameters<typeof Eligibility.isFollowingV2Eligible>[0]
const policies = [
  'isFollowingV2Eligible',
  'isFollowingV2HomeDotEnabled',
  'isFollowingV2HomeForkEnabled',
] as const
const cases = [false, true].flatMap(native =>
  [false, true].flatMap(e2e =>
    [false, true].flatMap(enabled =>
      policies.map(policy => ({native, e2e, enabled, policy})),
    ),
  ),
)

describe('Following v2 eligibility', () => {
  const api = Eligibility
  test.each(cases)(
    'keeps gate and exposure order $native $e2e $enabled $policy',
    ({native, e2e, enabled, policy}) => {
      mockNative = native
      mockE2E = e2e
      const trace: unknown[][] = []
      const features = {
        get enabled() {
          trace.push(['enabled getter'])
          return function (this: unknown, flag: string) {
            trace.push(['enabled call', this === features, flag])
            return enabled
          }
        },
        get FollowingV2Enable() {
          trace.push(['flag getter'])
          return 'following_v2:enable'
        },
      }
      const ax = {
        get features() {
          trace.push(['features getter'])
          return features
        },
      } as unknown as Analytics
      const platformBlocked = policy === 'isFollowingV2Eligible' && !native
      const expected = platformBlocked ? false : e2e || enabled
      expect(api[policy](ax)).toBe(expected)
      expect(trace).toEqual(
        platformBlocked || e2e
          ? []
          : [
              ['features getter'],
              ['enabled getter'],
              ['features getter'],
              ['flag getter'],
              ['enabled call', true, 'following_v2:enable'],
            ],
      )
    },
  )

  test('propagates actual getter errors only when the flag is evaluated', () => {
    const failure = new Error('flag access')
    const ax = {
      get features() {
        throw failure
      },
    } as unknown as Analytics
    mockNative = false
    mockE2E = false
    expect(api.isFollowingV2Eligible(ax)).toBe(false)
    expect(() => api.isFollowingV2HomeDotEnabled(ax)).toThrow(failure)
    expect(() => api.isFollowingV2HomeForkEnabled(ax)).toThrow(failure)
    mockNative = true
    expect(() => api.isFollowingV2Eligible(ax)).toThrow(failure)
    mockE2E = true
    for (const policy of policies) expect(api[policy](ax)).toBe(true)
  })
})
