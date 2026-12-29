import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {type SharedValue} from 'react-native-reanimated'
import {act, renderAsync} from '@testing-library/react-native'

import {PagerHeaderProvider} from '#/view/com/pager/PagerHeaderContext'
import {ProfileHeader, ProfileHeaderLoading} from '../Header'

type Props = Parameters<typeof ProfileHeader>[0]
let mockNative = true
let mockWide = false
let mockFocused = true
let mockTop = 30
let mockY = 0
let mockOpts: object | null | undefined = {}
const mockDecision = {moderation: true}
const mockModerate = jest.fn(
  (_profile: unknown, _opts: unknown) => mockDecision,
)
const mockShadow = jest.fn((profile: unknown) => profile)
const mockStatusBar = jest.fn((_light: boolean) => {})
const mockReaction = jest.fn(
  (
    _prepare: () => boolean,
    _react: (v: boolean, prev: boolean | null) => void,
  ) => {},
)
const mockTiming = jest.fn((value: number, _config: unknown) => value)
const mockSchedule = jest.fn((fn: (v: boolean) => void, val: boolean) =>
  fn(val),
)
const mockAnimated = jest.fn((_p: Record<string, unknown>) => {})
const mockPlaceholder = jest.fn((_p: Record<string, unknown>) => {})
const mockStandard = jest.fn((_p: Record<string, unknown>) => {})
const mockLabeler = jest.fn((_p: Record<string, unknown>) => {})
const mockStandardButtons = jest.fn((_p: Record<string, unknown>) => {})
const mockLabelerButtons = jest.fn((_p: Record<string, unknown>) => {})
const mockName = jest.fn((_p: Record<string, unknown>) => {})
const mockScrollY = {get: () => mockY} as SharedValue<number>

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({atoms: {bg: {backgroundColor: '#fff'}}}),
  useBreakpoints: () => ({gtMobile: mockWide}),
}))
jest.mock('@react-navigation/native', () => ({useIsFocused: () => mockFocused}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({top: mockTop, bottom: 0}),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: unknown) => mockShadow(profile),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/state/shell/lightStatusBar', () => ({
  useSetLightStatusBar: (light: boolean) => mockStatusBar(light),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (profile: unknown, opts: unknown) =>
    mockModerate(profile, opts),
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (fn: (v: boolean) => void, val: boolean) =>
    mockSchedule(fn, val),
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: ({
      children,
      ...props
    }: PropsWithChildren<Record<string, unknown>>) => {
      'use no memo'
      mockAnimated(props)
      return <MockView>{children}</MockView>
    },
  },
  useSharedValue: <T,>(v: T) => {
    const ref = mockUseRef({
      value: v,
      get: () => ref.current.value,
      set: (x: T) => {
        ref.current.value = x
      },
    })
    return ref.current
  },
  useDerivedValue: (fn: () => unknown) => ({get: fn}),
  useAnimatedStyle: (fn: () => unknown) => fn(),
  useAnimatedReaction: (
    prepare: () => boolean,
    react: (v: boolean, prev: boolean | null) => void,
  ) => mockReaction(prepare, react),
  withTiming: (value: number, config: unknown) => mockTiming(value, config),
}))
jest.mock('#/components/Layout', () => ({
  Header: {
    Outer: ({children}: PropsWithChildren) => {
      'use no memo'
      return <MockView>{children}</MockView>
    },
    Content: ({children}: PropsWithChildren) => {
      'use no memo'
      return <MockView>{children}</MockView>
    },
    BackButton: () => {
      'use no memo'
      return <MockText>BACK</MockText>
    },
    MenuButton: () => {
      'use no memo'
      return <MockText>MENU</MockText>
    },
    SubtitleText: ({children}: PropsWithChildren) => {
      'use no memo'
      return <MockText>{children}</MockText>
    },
  },
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Name: (props: Record<string, unknown>) => {
    'use no memo'
    mockName(props)
    return <MockText>NAME</MockText>
  },
  NamePlaceholder: () => {
    'use no memo'
    return <MockText>NAME-PLACEHOLDER</MockText>
  },
}))
jest.mock('#/view/com/util/LoadingPlaceholder', () => {
  const C = (props: Record<string, unknown>) => {
    'use no memo'
    mockPlaceholder(props)
    return <MockText>LOADING</MockText>
  }
  return {LoadingPlaceholder: C, make: C}
})
jest.mock('./ProfileHeaderStandard', () => {
  const ProfileHeaderStandard = (p: Record<string, unknown>) => {
    'use no memo'
    mockStandard(p)
    return <MockText>STANDARD</MockText>
  }
  const HeaderStandardButtons = (p: Record<string, unknown>) => {
    'use no memo'
    mockStandardButtons(p)
    return <MockText>STANDARD-BUTTONS</MockText>
  }
  return {
    ProfileHeaderStandard,
    make: ProfileHeaderStandard,
    HeaderStandardButtons,
    Buttons$make: HeaderStandardButtons,
  }
})
jest.mock('./ProfileHeaderLabeler', () => {
  const ProfileHeaderLabeler = (p: Record<string, unknown>) => {
    'use no memo'
    mockLabeler(p)
    return <MockText>LABELER</MockText>
  }
  const HeaderLabelerButtons = (p: Record<string, unknown>) => {
    'use no memo'
    mockLabelerButtons(p)
    return <MockText>LABELER-BUTTONS</MockText>
  }
  return {
    ProfileHeaderLabeler,
    make: ProfileHeaderLabeler,
    HeaderLabelerButtons,
    Buttons$make: HeaderLabelerButtons,
  }
})

const profile = {did: 'did:plc:owner', handle: 'owner.test'} as Props['profile']
const labeler = {
  uri: 'at://did:plc:owner/app.bsky.labeler.service/self',
  cid: 'cid',
} as unknown as Props['labeler']
const rootOptions = {} as Props['moderationOpts']
const marker = Symbol('extra')
const globalOld = Object.getOwnPropertyDescriptor(globalThis, '_WORKLET')
beforeAll(() =>
  Object.defineProperty(globalThis, '_WORKLET', {
    value: false,
    writable: true,
    configurable: true,
  }),
)
afterAll(() => {
  if (globalOld) Object.defineProperty(globalThis, '_WORKLET', globalOld)
  else Reflect.deleteProperty(globalThis, '_WORKLET')
})
const latest = () => mockAnimated.mock.lastCall![0]
const layout = (height: number) => ({
  nativeEvent: {layout: {height, width: 400, x: 0, y: 0}},
})
type LayoutFn = (e: ReturnType<typeof layout>) => void
type Scope = {
  native: boolean
  isLabeler: boolean
  loaded: boolean
  opts: boolean
  wide: boolean
  focused: boolean
  hide: boolean
}
const scopes: Scope[] = [
  {
    native: true,
    isLabeler: false,
    loaded: false,
    opts: true,
    wide: false,
    focused: true,
    hide: false,
  },
  {
    native: true,
    isLabeler: false,
    loaded: false,
    opts: false,
    wide: true,
    focused: true,
    hide: true,
  },
  {
    native: true,
    isLabeler: true,
    loaded: false,
    opts: true,
    wide: false,
    focused: false,
    hide: false,
  },
  {
    native: true,
    isLabeler: true,
    loaded: true,
    opts: true,
    wide: false,
    focused: true,
    hide: true,
  },
  {
    native: false,
    isLabeler: false,
    loaded: false,
    opts: true,
    wide: false,
    focused: true,
    hide: false,
  },
  {
    native: false,
    isLabeler: true,
    loaded: true,
    opts: true,
    wide: false,
    focused: true,
    hide: false,
  },
]
async function cases(C: typeof ProfileHeader) {
  const result: unknown[] = []
  for (const config of scopes) {
    jest.clearAllMocks()
    mockNative = config.native
    mockWide = config.wide
    mockFocused = config.focused
    mockOpts = config.opts ? rootOptions : undefined
    mockTop = 30
    mockY = 0
    Reflect.set(globalThis, '_WORKLET', false)
    const p = {
      ...profile,
      associated: config.isLabeler ? {labeler: true} : undefined,
    } as Props['profile']
    const height = jest.fn()
    const props = {
      profile: p,
      labeler: config.loaded ? labeler : undefined,
      descriptionRT: null,
      moderationOpts: rootOptions,
      hideBackButton: config.hide,
      setMinimumHeight: height,
      extra: 'keep',
      [marker]: true,
    }
    const view = () =>
      config.native ? (
        <PagerHeaderProvider scrollY={mockScrollY} headerHeight={300}>
          <C {...props} />
        </PagerHeaderProvider>
      ) : (
        <C {...props} />
      )
    const tree = await renderAsync(view())
    expect(!!tree.queryByText('STANDARD')).toBe(!config.isLabeler)
    expect(!!tree.queryByText('LABELER')).toBe(
      config.isLabeler && config.loaded,
    )
    expect(!!tree.queryAllByText('LOADING').length).toBe(
      config.isLabeler && !config.loaded,
    )
    const child = (config.isLabeler ? mockLabeler : mockStandard).mock
      .lastCall?.[0]
    if (child) {
      expect(child.profile).toBe(p)
      expect(child.extra).toBe('keep')
      expect(Reflect.get(child, marker)).toBe(true)
      expect(Object.hasOwn(child, 'setMinimumHeight')).toBe(false)
      expect(child.descriptionRT).toBeNull()
      if (config.loaded) expect(child.labeler).toBe(labeler)
    }
    const initial = JSON.stringify(tree.toJSON())
    const states: unknown[] = []
    if (config.native) {
      expect(
        !!tree.queryByText(config.hide ? 'MENU' : 'BACK', {
          includeHiddenElements: true,
        }),
      ).toBe(true)
      expect(
        !!tree.queryByText(config.opts ? 'NAME' : 'NAME-PLACEHOLDER', {
          includeHiddenElements: true,
        }),
      ).toBe(true)
      expect(
        !!tree.queryByText('STANDARD-BUTTONS', {includeHiddenElements: true}),
      ).toBe(!config.isLabeler && config.opts)
      expect(
        !!tree.queryByText('LABELER-BUTTONS', {includeHiddenElements: true}),
      ).toBe(config.isLabeler && config.loaded)
      expect(mockShadow).toHaveBeenLastCalledWith(p)
      expect(latest()['aria-hidden']).toBe(true)
      expect(latest().pointerEvents).toBe('none')
      expect(latest().accessibilityElementsHidden).toBe(true)
      expect(latest().importantForAccessibility).toBe('no-hide-descendants')
      expect(mockStatusBar).toHaveBeenLastCalledWith(
        !config.wide && config.focused,
      )
      const capture = () => ({
        props: {...latest(), onLayout: undefined},
        light: mockStatusBar.mock.lastCall![0],
      })
      states.push(capture())
      act(() => (latest().onLayout as LayoutFn)(layout(80)))
      expect(height).toHaveBeenLastCalledWith(80)
      Reflect.set(globalThis, '_WORKLET', true)
      mockY = 100
      const reaction = (prev: boolean | null) => {
        const [prepare, run] = mockReaction.mock.lastCall!
        act(() => run(prepare(), prev))
      }
      reaction(false)
      expect(mockTiming).not.toHaveBeenCalled()
      mockY = 101
      reaction(false)
      expect(mockTiming).toHaveBeenLastCalledWith(1, {duration: 75})
      expect(latest()['aria-hidden']).toBe(false)
      expect(latest().pointerEvents).toBe('auto')
      expect(latest().accessibilityElementsHidden).toBe(false)
      expect(latest().importantForAccessibility).toBe('auto')
      expect(mockStatusBar).toHaveBeenLastCalledWith(false)
      states.push(capture())
      mockY = 100
      reaction(true)
      expect(mockTiming).toHaveBeenLastCalledWith(0, {duration: 75})
      expect(latest()['aria-hidden']).toBe(true)
      expect(mockStatusBar).toHaveBeenLastCalledWith(
        !config.wide && config.focused,
      )
      states.push(capture())
      expect(mockSchedule.mock.calls.map(([, v]) => v)).toEqual([true, false])
    } else {
      expect(mockAnimated).not.toHaveBeenCalled()
      expect(mockStatusBar).not.toHaveBeenCalled()
    }
    result.push({
      initial,
      states,
      timing: mockTiming.mock.calls,
      layout: height.mock.calls,
      symbol: child ? Reflect.get(child, marker) : undefined,
    })
    await tree.unmountAsync()
  }
  return result
}
test('root profile dispatch, open props, minimal sticky-header visibility, layout and status-bar behavior', async () => {
  await cases(ProfileHeader)
})
test('actual loading placeholder dimensions and memoized root', async () => {
  {
    const C = ProfileHeaderLoading
    jest.clearAllMocks()
    const tree = await renderAsync(<C />)
    expect(
      mockPlaceholder.mock.calls.map(([p]) => [p.width, p.height]),
    ).toEqual([
      ['100%', 150],
      [90, 90],
      [140, 34],
    ])
    expect(tree.getAllByText('LOADING')).toHaveLength(3)
    await tree.unmountAsync()
  }
})
