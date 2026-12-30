jest.unmock('multiformats/cid')
import {type PropsWithChildren} from 'react'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, renderHook} from '@testing-library/react-native'

import {messages as deMessages} from '#/locale/locales/de/messages'
import {messages} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {Provider, useWizardState} from './StarterPackWizardState'
import {StepDetails} from './StepDetails'

const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const target = {did: 'did:plc:abcdefghijklmnopqrstuvwx', handle: 'creator.test'}
const other = {did: 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz', handle: 'other.test'}
const uri = `at://${target.did}/app.bsky.graph.starterpack/pack`
const listUri = `at://${target.did}/app.bsky.graph.list/list`
const typedTarget = target as app.bsky.actor.defs.ProfileView
const typedOther = other as app.bsky.actor.defs.ProfileView
const feed = (i: number) =>
  ({
    uri: `at://${target.did}/app.bsky.feed.generator/feed${i}`,
    cid,
    did: other.did,
    creator: target,
    displayName: `Feed ${i}`,
    indexedAt: '2026-01-02T03:04:05.000Z',
  }) as app.bsky.feed.defs.GeneratorView
const mockToast = jest.fn((_message: string, _options: object) => {})
let mockLimit = 2
let mockCurrentProfile: object | undefined
let mockCurrentAccount: {did: string} | undefined
const mockProfileQuery = jest.fn((_args: object) => ({
  data: mockCurrentProfile,
}))
const mockDirection = jest.fn((_args: object) => {})
const mockSuffix = jest.fn((_label: string) => {})
const mockInput = jest.fn((_args: object) => {})
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    features: {
      StarterPacksConfig: 'starterPacksConfig',
      getValue: () => ({limit: mockLimit}),
    },
  }),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: Parameters<typeof mockToast>) => mockToast(...args),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockCurrentAccount}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (args: object) => mockProfileQuery(args),
}))
jest.mock('#/alf', () => ({
  atoms: {
    px_xl: {paddingHorizontal: 24},
    gap_xl: {gap: 24},
    mt_4xl: {marginTop: 48},
    gap_md: {gap: 12},
    align_center: {alignItems: 'center'},
    px_md: {paddingHorizontal: 12},
    mb_md: {marginBottom: 12},
    font_semi_bold: {fontWeight: '600'},
    text_3xl: {fontSize: 24},
    text_center: {textAlign: 'center'},
    text_md: {fontSize: 16},
  },
  useTheme: () => ({atoms: {text_contrast_medium: {color: 'gray'}}}),
}))
jest.mock('#/components/ScreenTransition', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ScreenTransition: ({
      children,
      ...props
    }: PropsWithChildren<Record<string, unknown>>) => {
      'use no memo'
      mockDirection(props)
      return <View>{children}</View>
    },
  }
})
jest.mock('#/components/forms/TextField', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Root: ({children}: PropsWithChildren) => {
      'use no memo'
      return <RN.View>{children}</RN.View>
    },
    LabelText: ({children}: PropsWithChildren) => {
      'use no memo'
      return <RN.Text>{children}</RN.Text>
    },
    Input: ({
      label,
      value,
      onChangeText,
      multiline,
      style,
    }: {
      label: string
      value?: string
      onChangeText: (v: string) => void
      multiline?: boolean
      style?: import('react-native').StyleProp<import('react-native').TextStyle>
    }) => {
      'use no memo'
      mockInput({label, value, multiline, style})
      return (
        <RN.TextInput
          accessibilityLabel={label}
          accessibilityHint=""
          value={value}
          onChangeText={onChangeText}
          multiline={multiline}
          style={style}
        />
      )
    },
    SuffixText: ({label, children}: PropsWithChildren<{label: string}>) => {
      'use no memo'
      mockSuffix(label)
      return (
        <RN.Text accessibilityLabel={label} accessibilityHint="">
          {children}
        </RN.Text>
      )
    },
  }
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/icons/brands/SvgIconBrandsStarterPack', () => ({
  StarterPackMultiPathLarge: () => null,
}))
beforeEach(() => {
  mockLimit = 2
  mockCurrentProfile = undefined
  mockCurrentAccount = undefined
  jest.clearAllMocks()
  i18n.loadAndActivate({locale: 'en', messages})
})
function wrapper({children}: PropsWithChildren) {
  return (
    <I18nProvider i18n={i18n}>
      <Provider targetProfile={typedTarget}>{children}</Provider>
    </I18nProvider>
  )
}
test('fallback and initial context retain native tuple shape, boundary no-ops, navigation and existing unused actions', () => {
  const outside = renderHook(() => useWizardState())
  expect(outside.result.current[0]).toEqual({})
  expect(outside.result.current[1]({type: 'Next'})).toBeUndefined()
  outside.unmount()
  const hook = renderHook(() => useWizardState(), {wrapper})
  const initial = hook.result.current[0]
  expect(initial).toEqual({
    canNext: true,
    currentStep: 'Details',
    profiles: [typedTarget],
    profileLimit: 2,
    feeds: [],
    processing: false,
    transitionDirection: 'Forward',
    targetDid: target.did,
  })
  expect(initial.profiles[0]).toBe(typedTarget)
  expect(Object.hasOwn(initial, 'name')).toBe(false)
  act(() => hook.result.current[1]({type: 'Back'}))
  expect(hook.result.current[0]).toBe(initial)
  act(() => hook.result.current[1]({type: 'SetCanNext', canNext: false}))
  act(() => hook.result.current[1]({type: 'SetError', error: 'ignored'}))
  expect(hook.result.current[0]).toBe(initial)
  for (const step of ['Profiles', 'Feeds'] as const) {
    act(() => hook.result.current[1]({type: 'Next'}))
    expect(hook.result.current[0].currentStep).toBe(step)
  }
  const last = hook.result.current[0]
  act(() => hook.result.current[1]({type: 'Next'}))
  expect(hook.result.current[0]).toBe(last)
  act(() => hook.result.current[1]({type: 'Back'}))
  expect(hook.result.current[0]).toMatchObject({
    currentStep: 'Profiles',
    transitionDirection: 'Backward',
  })
  const name = '🙂'.repeat(26)
  act(() => hook.result.current[1]({type: 'SetName', name}))
  expect(hook.result.current[0].name).toBe(name.slice(0, 50))
  act(() =>
    hook.result.current[1]({
      type: 'SetDescription',
      description: 'new description',
    }),
  )
  act(() => hook.result.current[1]({type: 'SetProcessing', processing: true}))
  expect(hook.result.current[0]).toMatchObject({
    description: 'new description',
    processing: true,
  })
  hook.unmount()
})
test('profile and feed limits preserve duplicate and identity behavior and raw original toast descriptor', () => {
  const hook = renderHook(() => useWizardState(), {wrapper})
  act(() => hook.result.current[1]({type: 'AddProfile', profile: typedTarget}))
  expect(hook.result.current[0].profiles).toEqual([typedTarget, typedTarget])
  expect(hook.result.current[0].profiles[1]).toBe(typedTarget)
  const full = hook.result.current[0]
  act(() => hook.result.current[1]({type: 'AddProfile', profile: typedOther}))
  expect(hook.result.current[0]).toBe(full)
  expect(mockToast).toHaveBeenLastCalledWith(
    'You may only add up to {0, plural, other {{1} profiles}}',
    {type: 'info'},
  )
  act(() =>
    hook.result.current[1]({type: 'RemoveProfile', profileDid: target.did}),
  )
  expect(hook.result.current[0].profiles).toEqual([])
  const first = feed(1),
    second = feed(2)
  for (const item of [first, first, second])
    act(() => hook.result.current[1]({type: 'AddFeed', feed: item}))
  expect(hook.result.current[0].feeds).toEqual([first, first, second])
  expect(hook.result.current[0].feeds[1]).toBe(first)
  const complete = hook.result.current[0]
  act(() => hook.result.current[1]({type: 'AddFeed', feed: feed(3)}))
  expect(hook.result.current[0]).toBe(complete)
  expect(mockToast).toHaveBeenLastCalledWith('You may only add up to 3 feeds', {
    type: 'info',
  })
  act(() => hook.result.current[1]({type: 'RemoveFeed', feedUri: first.uri}))
  expect(hook.result.current[0].feeds).toEqual([second])
  expect(hook.result.current[0].feeds[0]).toBe(second)
  hook.unmount()
})
test('valid edit initial state caps configured limit, filters opted-out profiles and retains raw feeds; later props do not reset reducer', () => {
  mockLimit = 999
  const initialFeeds = [feed(1)]
  const starterPack = {
    uri,
    cid,
    record: {
      $type: 'app.bsky.graph.starterpack',
      name: 'Existing',
      list: listUri,
      createdAt: '2026-01-02T03:04:05.000Z',
    },
    feeds: initialFeeds,
  } as unknown as app.bsky.graph.defs.StarterPackView
  const listItems = [
    {subject: typedTarget, subjectOptedOut: false},
    {subject: typedOther, subjectOptedOut: true},
  ] as unknown as app.bsky.graph.defs.ListItemView[]
  const updatedTarget = {
    ...typedTarget,
    handle: 'changed.test',
  } as app.bsky.actor.defs.ProfileView
  const EditWrapper = ({children}: PropsWithChildren) => (
    <Provider
      targetProfile={mockLimit === 999 ? typedTarget : updatedTarget}
      starterPack={starterPack}
      listItems={listItems}>
      {children}
    </Provider>
  )
  const hook = renderHook(() => useWizardState(), {wrapper: EditWrapper})
  expect(hook.result.current[0]).toEqual({
    canNext: true,
    currentStep: 'Details',
    name: 'Existing',
    description: undefined,
    profiles: [typedTarget],
    profileLimit: 500,
    feeds: initialFeeds,
    processing: false,
    transitionDirection: 'Forward',
    targetDid: target.did,
  })
  expect(Object.hasOwn(hook.result.current[0], 'description')).toBe(true)
  expect(hook.result.current[0].profiles[0]).toBe(typedTarget)
  expect(hook.result.current[0].feeds).toBe(initialFeeds)
  act(() => hook.result.current[1]({type: 'SetName', name: 'Dirty'}))
  mockLimit = 1
  hook.rerender({})
  expect(hook.result.current[0].name).toBe('Dirty')
  expect(hook.result.current[0].profileLimit).toBe(500)
  hook.unmount()
})
test('invalid edit record uses new-pack state with the actual target object', () => {
  const invalid = {
    record: {$type: 'app.bsky.graph.starterpack', name: 'Missing list'},
  } as unknown as app.bsky.graph.defs.StarterPackView
  const hook = renderHook(() => useWizardState(), {
    wrapper: ({children}: PropsWithChildren) => (
      <Provider targetProfile={typedOther} starterPack={invalid}>
        {children}
      </Provider>
    ),
  })
  expect(hook.result.current[0].name).toBeUndefined()
  expect(hook.result.current[0].profiles[0]).toBe(typedOther)
  hook.unmount()
})
test('details renders fallback and current-profile placeholders, exact count and dispatch with translated labels', () => {
  const ui = render(<StepDetails />, {wrapper})
  expect(mockProfileQuery).toHaveBeenLastCalledWith({
    did: undefined,
    staleTime: Infinity,
  })
  expect(mockDirection).toHaveBeenLastCalledWith({
    direction: 'Forward',
    enabledWeb: true,
  })
  expect(ui.getByText('Invites, but personal')).toBeTruthy()
  expect(ui.getByLabelText('My Starter Pack')).toBeTruthy()
  expect(
    ui.getByLabelText('My favorite feeds and people - join me!'),
  ).toBeTruthy()
  expect(ui.getByText('0/50')).toBeTruthy()
  fireEvent.changeText(ui.getByLabelText('My Starter Pack'), '🙂'.repeat(26))
  expect(ui.getByText('50/50')).toBeTruthy()
  expect(mockSuffix).toHaveBeenLastCalledWith('50 out of 50')
  mockCurrentAccount = {did: target.did}
  mockCurrentProfile = {...target, displayName: 'Creator'}
  ui.rerender(<StepDetails />)
  expect(mockProfileQuery).toHaveBeenLastCalledWith({
    did: target.did,
    staleTime: Infinity,
  })
  fireEvent.changeText(ui.getByLabelText('Creator’s Starter Pack'), 'new name')
  expect(ui.getByText('8/50')).toBeTruthy()
  fireEvent.changeText(
    ui.getByLabelText("Creator's favorite feeds and people - join me!"),
    'description',
  )
  expect(mockInput).toHaveBeenLastCalledWith(
    expect.objectContaining({
      value: 'description',
      multiline: true,
      style: {minHeight: 150},
    }),
  )
  act(() => i18n.loadAndActivate({locale: 'de', messages: deMessages}))
  expect(ui.queryByText('Invites, but personal')).toBeNull()
  expect(ui.getByText('8/50')).toBeTruthy()
  ui.unmount()
})
