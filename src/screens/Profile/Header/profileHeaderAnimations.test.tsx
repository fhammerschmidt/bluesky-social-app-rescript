import {type PropsWithChildren, type ReactElement} from 'react'
import {Text, View as MockView} from 'react-native'
import {type AnimatedRef, type SharedValue} from 'react-native-reanimated'
import {
  act,
  fireEventAsync,
  renderAsync,
  renderHook,
} from '@testing-library/react-native'

import {
  PagerHeaderContext,
  PagerHeaderProvider,
  usePagerHeaderContext,
} from '#/view/com/pager/PagerHeaderContext'
import {GrowableAvatar} from './GrowableAvatar'
import {GrowableBanner} from './GrowableBanner'
import {make as StatusBarShadowMake, StatusBarShadow} from './StatusBarShadow'

let mockIos = true
let mockNative = true
let mockFetching = 0
let mockScroll = 0
const mockQuery = jest.fn((_key: string[]) => mockFetching)
const mockAnimated = jest.fn((_p: Record<string, unknown>) => {})
const mockGradient = jest.fn((_p: Record<string, unknown>) => {})
const mockBlur = jest.fn((_p: Record<string, unknown>) => {})
const mockSpinner = jest.fn((_p: Record<string, unknown>) => {})
const mockReaction = jest.fn(
  (
    _prepare: () => boolean,
    _react: (v: boolean, prev: boolean | null) => void,
  ) => {},
)
const mockSchedule = jest.fn((fn: (value: boolean) => void, value: boolean) =>
  fn(value),
)
const mockScrollY = {get: () => mockScroll} as SharedValue<number>
const mockRef = (() => null) as unknown as AnimatedRef

jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
}))
jest.mock('#/state/queries/actorStarterPacksQueries', () => ({
  RQKEY_ROOT: 'actor-starter-packs',
}))
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  RQKEY_ROOT: 'post-feed',
}))
jest.mock('#/state/queries/profileFeedgensQueries', () => ({
  RQKEY_ROOT: 'profile-feedgens',
}))
jest.mock('#/state/queries/profileListsQueries', () => ({
  RQKEY_ROOT: 'profile-lists',
}))
jest.mock('@tanstack/react-query', () => ({
  useIsFetching: ({queryKey}: {queryKey: string[]}) => mockQuery(queryKey),
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({top: 30, bottom: 0}),
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (fn: (value: boolean) => void, value: boolean) =>
    mockSchedule(fn, value),
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: Record<string, unknown>) => {
    'use no memo'
    mockGradient(props)
    return <MockView testID="gradient" />
  },
}))
jest.mock('expo-blur', () => ({
  BlurView: (props: Record<string, unknown>) => {
    'use no memo'
    mockBlur(props)
    return <MockView testID="blur" />
  },
}))
jest.mock('react-native-reanimated', () => {
  const values = jest.requireActual<typeof import('react-native-reanimated')>(
    'react-native-reanimated/lib/module/interpolation.js',
  )
  return {
    ...values,
    __esModule: true,
    default: {
      createAnimatedComponent: (c: unknown) => c,
      View: ({
        children,
        ...props
      }: PropsWithChildren<Record<string, unknown>>) => {
        'use no memo'
        mockAnimated(props)
        return <MockView>{children}</MockView>
      },
    },
    useDerivedValue: (fn: () => unknown) => ({get: fn}),
    useAnimatedStyle: (fn: () => unknown) => fn(),
    useAnimatedProps: (fn: () => unknown) => fn(),
    useAnimatedReaction: (
      prepare: () => boolean,
      react: (v: boolean, prev: boolean | null) => void,
    ) => mockReaction(prepare, react),
  }
})
jest.mock('react-native', () => {
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      ActivityIndicator: {
        enumerable: true,
        value: (props: Record<string, unknown>) => {
          'use no memo'
          mockSpinner(props)
          return <MockView testID="indicator" />
        },
      },
    },
  )
})

type components = {
  Provider: typeof PagerHeaderProvider
  Banner: typeof GrowableBanner
  Avatar: typeof GrowableAvatar
  Shadow: typeof StatusBarShadow
}
const port = {
  Provider: PagerHeaderProvider,
  Banner: GrowableBanner,
  Avatar: GrowableAvatar,
  Shadow: StatusBarShadow,
}
async function cases(
  {Provider, Banner, Avatar, Shadow}: components,
  platform: 'ios' | 'android' | 'web',
) {
  jest.useFakeTimers()
  jest.clearAllMocks()
  mockIos = platform === 'ios'
  mockNative = platform !== 'web'
  mockScroll = -100
  mockFetching = 0
  const onPress = jest.fn()
  const wrap = (children: ReactElement) =>
    mockNative ? (
      <Provider scrollY={mockScrollY} headerHeight={150}>
        {children}
      </Provider>
    ) : (
      children
    )
  const content = () =>
    wrap(
      <>
        <Banner
          bannerRef={mockRef}
          backButton={<Text>back</Text>}
          testID="banner"
          label="Image"
          onPress={onPress}>
          <Text>banner</Text>
        </Banner>
        <Avatar style={{width: 50}}>
          <Text>avatar</Text>
        </Avatar>
        <Shadow />
      </>,
    )
  const tree = await renderAsync(content())
  const trace: unknown[] = []
  const latest = (f: typeof mockBlur) => f.mock.lastCall?.[0]
  const capture = () => {
    const styles = mockAnimated.mock.calls.map(([p]) => ({
      style: p.style,
      collapsable: p.collapsable,
      ref: p.ref === mockRef,
    }))
    return {
      styles,
      gradient: latest(mockGradient),
      blur: latest(mockBlur),
      spinner: latest(mockSpinner),
    }
  }
  const rerender = async () => {
    mockAnimated.mockClear()
    await tree.rerenderAsync(content())
  }
  expect(tree.getByText('banner')).toBeTruthy()
  expect(tree.getByText('avatar')).toBeTruthy()
  expect(tree.getByText('back')).toBeTruthy()
  await fireEventAsync.press(tree.getByTestId('banner'))
  expect(onPress).toHaveBeenCalledTimes(1)
  trace.push(capture())
  if (platform === 'ios') {
    expect(mockQuery.mock.calls.slice(-4)).toEqual([
      [['post-feed']],
      [['profile-feedgens']],
      [['profile-lists']],
      [['actor-starter-packs']],
    ])
    expect(latest(mockBlur)?.animatedProps).toEqual({
      intensity: expect.any(Number),
    })
    expect(latest(mockSpinner)?.animating).toBe(false)
    // Overscroll enters, profile fetch starts, and the spinner survives a short
    // false edge after fetch completion until the original 10ms timer expires.
    const reaction = (prev: boolean | null) => {
      const [prepare, effect] = mockReaction.mock.lastCall!
      act(() => effect(prepare(), prev))
    }
    reaction(null)
    mockFetching = 1
    await rerender()
    expect(latest(mockSpinner)?.animating).toBe(true)
    trace.push({spinner: latest(mockSpinner)})
    mockScroll = 0
    reaction(true)
    mockFetching = 0
    await rerender()
    expect(latest(mockSpinner)?.animating).toBe(true)
    act(() => jest.advanceTimersByTime(9))
    expect(latest(mockSpinner)?.animating).toBe(true)
    act(() => jest.advanceTimersByTime(1))
    expect(latest(mockSpinner)?.animating).toBe(false)
    trace.push({spinner: latest(mockSpinner)})
    expect(mockSchedule.mock.calls.map(([, v]) => v)).toEqual([true, false])
    expect((trace[0] as ReturnType<typeof capture>).gradient?.style).toEqual([
      {transform: [{translateY: -100}]},
      {absolute: true},
      {z_10: true},
      {height: 30, top: 0, left: 0, right: 0},
    ])
  } else {
    expect(mockQuery).not.toHaveBeenCalled()
    expect(mockBlur).not.toHaveBeenCalled()
    expect(mockSpinner).not.toHaveBeenCalled()
    expect(latest(mockGradient)?.style).toEqual([
      {absolute: true},
      {z_10: true},
      {height: 30, top: 0, left: 0, right: 0},
    ])
  }
  await tree.unmountAsync()
  jest.useRealTimers()
  return trace
}
test.each(['ios', 'android', 'web'] as const)(
  'header animation and press behavior (%s)',
  async platform => {
    // For web this explicitly checks the native implementation's fallback; the
    // separate web shadow export has no native imports and renders null.
    await cases(port, platform)
  },
)
test('pager context memoizes by the two original dependencies and has an exact native missing-provider Error', () => {
  expect(PagerHeaderContext.displayName).toBe('PagerHeaderContext')
  {
    const Provider = PagerHeaderProvider
    const useCtx = usePagerHeaderContext
    mockNative = true
    const wrap = ({children}: PropsWithChildren) => (
      <Provider scrollY={mockScrollY} headerHeight={150}>
        {children}
      </Provider>
    )
    const hook = renderHook(() => useCtx(), {wrapper: wrap})
    const before = hook.result.current
    expect(before).toEqual({scrollY: mockScrollY, headerHeight: 150})
    hook.rerender(undefined)
    expect(hook.result.current).toBe(before)
    hook.unmount()
    expect(() => renderHook(() => useCtx())).toThrow(
      'usePagerHeaderContext must be used within a HeaderProvider',
    )
    mockNative = false
    const web = renderHook(() => useCtx())
    expect(web.result.current).toBeNull()
    web.unmount()
  }
})

test('the actual native and web status shadow variants retain one named component', async () => {
  expect(StatusBarShadowMake).toBe(StatusBarShadow)
  const Web = jest.requireActual<typeof import('./StatusBarShadow')>(
    './StatusBarShadow.web.res.js',
  )
  expect(Web.make).toBe(Web.StatusBarShadow)
  const tree = await renderAsync(<Web.make />)
  expect(tree.toJSON()).toBeNull()
  await tree.unmountAsync()
})
