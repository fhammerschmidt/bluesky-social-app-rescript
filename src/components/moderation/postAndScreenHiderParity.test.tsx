import {type ComponentType, isValidElement, type ReactNode} from 'react'
import {LayoutAnimation, Text} from 'react-native'
import {LABELS, type ModerationCause, ModerationUI} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {type com} from '#/lexicons'
import {PostHider as actualPost} from './PostHider'
import {ScreenHider as actualScreen} from './ScreenHider'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockOpen = jest.fn()
const mockControl = {open: mockOpen, close: jest.fn()}
const mockTheme = {
  atoms: {
    bg: {backgroundColor: '#123'},
    bg_contrast_975: {backgroundColor: '#999'},
    text: {color: '#111'},
    bg_contrast_25: {backgroundColor: '#123'},
    bg_contrast_50: {backgroundColor: '#234'},
    text_contrast_medium: {color: '#345'},
    text_contrast_high: {color: '#456'},
    text_link: {color: '#567'},
  },
  palette: {primary_500: '#123456'},
}
let mockNative = true
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(
      View,
      {testID: typeof props.testID === 'string' ? props.testID : kind},
      props.children,
    )
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  web: (value: unknown) => (mockNative ? undefined : value),
}))
jest.mock('#/lib/moderation/useModerationCauseDescription', () => ({
  useModerationCauseDescription: (cause: ModerationCause | undefined) => {
    mockCapture('description', {cause})
    const source = cause?.source
    return {
      icon: mockComponent('icon'),
      name: 'Content warning',
      description: 'Description',
      source: cause?.type === 'label' ? 'Example labeler' : undefined,
      sourceType: source?.type,
      isSubjectAccount:
        cause?.type === 'label' && cause.label.uri.startsWith('did:'),
    }
  },
}))
jest.mock('#/components/moderation/ModerationDetailsDialog', () => {
  const ModerationDetailsDialog = mockComponent('details')
  return {
    ModerationDetailsDialog,
    make: ModerationDetailsDialog,
    useModerationDetailsDialogControl: () => mockControl,
  }
})
jest.mock('#/components/Button', () => ({
  Button: mockComponent('button'),
  ButtonText: mockComponent('buttonText'),
}))
jest.mock('#/view/com/util/LegacyLink', () => ({Link: mockComponent('link')}))
jest.mock('#/view/com/util/Views', () => {
  const centeredView = mockComponent('centered')
  return {CenteredView: centeredView, Centered$make: centeredView}
})
const mockNavigation = {
  canGoBack: jest.fn(),
  goBack: jest.fn(),
  getState: jest.fn(),
  dispatch: jest.fn(),
}
const mockHomeAction = {type: 'NAVIGATE', payload: {name: 'Home'}}
const mockGetHomeAction = jest.fn(
  (_state: unknown, _action: string) => mockHomeAction,
)
let mockMobile = true
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (state: unknown, action: string) =>
    mockGetHomeAction(state, action),
}))
jest.mock('#/lib/hooks/useWebMediaQueries', () => ({
  useWebMediaQueries: () => ({isMobile: mockMobile}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
function captured(
  kind: string,
  predicate: (props: Captured) => boolean = () => true,
) {
  const found = mockCapture.mock.calls
    .filter(([name, props]) => name === kind && predicate(props))
    .at(-1)
  expect(found).toBeDefined()
  return found![1]
}
const owner = 'did:plc:owner',
  labeler = 'did:plc:labels'
const recordUri = 'at://did:plc:owner/app.bsky.feed.post/abc'
function cause(
  val: keyof typeof LABELS,
  source: 'user' | 'labeler' = 'user',
  uri: com.atproto.label.defs.Label['uri'] = recordUri,
): ModerationCause {
  const label = {
    val,
    src: source === 'user' ? owner : labeler,
    uri,
    cts: '2020-01-01T00:00:00Z',
  } satisfies com.atproto.label.defs.Label
  return {
    type: 'label',
    source:
      source === 'user' ? {type: 'user'} : {type: 'labeler', did: labeler},
    label,
    labelDef: LABELS[val],
    target: 'content',
    setting: 'warn',
    behavior: {contentView: 'blur'},
    priority: 7,
    noOverride: false,
  }
}
function ui(blurs: ModerationCause[] = [], noOverride = false) {
  const value = new ModerationUI()
  value.blurs.push(...blurs)
  value.noOverride = noOverride
  return value
}
function wrapped(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}

const mockProfile = {
  did: owner,
  handle: 'owner.test',
  displayName: 'Owner',
  extra: {},
} as const
const renderPost = (
  Post: typeof actualPost,
  modui: ModerationUI,
  props: Partial<React.ComponentProps<typeof actualPost>> = {},
) => {
  const query = new QueryClient({defaultOptions: {queries: {retry: false}}})
  const result = render(
    wrapped(
      <QueryClientProvider client={query}>
        <Post
          disabled={false}
          modui={modui}
          iconSize={34}
          iconStyles={{opacity: 0.5}}
          profile={mockProfile}
          {...props}>
          <Text>Body</Text>
        </Post>
      </QueryClientProvider>,
    ),
  )
  return {query, ...result}
}
function renderScreen(
  Screen: typeof actualScreen,
  modui: ModerationUI,
  props: Partial<React.ComponentProps<typeof actualScreen>> = {},
) {
  return render(
    wrapped(
      <Screen screenDescription="profile" modui={modui} {...props}>
        <Text>Body</Text>
      </Screen>,
    ),
  )
}
function activateButton(label: string) {
  act(() =>
    (
      captured('button', props => props.label === label).onPress as () => void
    )(),
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockMobile = true
  mockNative = true
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
describe('PostHider and ScreenHider', () => {
  const Post = actualPost,
    Screen = actualScreen
  it('passes through raw rest props, addon handler can override the native cache default', () => {
    const custom = jest.fn()
    const style = [{opacity: 0.3}]
    const modui = ui()
    const first = renderPost(Post, modui, {
      href: '/profile/owner.test',
      style,
      accessibilityLabel: 'Raw link',
      accessible: true,
      onBeforePress: custom,
    })
    let link = captured('link')
    expect(link.style).toBe(style)
    expect(link.accessible).toBe(true)
    expect(link.accessibilityLabel).toBe('Raw link')
    expect(link.onBeforePress).toBe(custom)
    expect(screen.getByText('Body')).toBeTruthy()
    first.unmount()
    const second = renderPost(Post, modui)
    link = captured('link')
    expect(link).toHaveProperty('style', undefined)
    expect(link).toHaveProperty('testID', undefined)
    expect(link).toHaveProperty('href', undefined)
    expect(link.accessible).toBe(false)
    act(() => (link.onBeforePress as () => void)())
    expect(second.query.getQueryData(['unstableProfileViewCache', owner])).toBe(
      mockProfile,
    )
    expect(
      second.query.getQueryData([
        'unstableProfileViewCache',
        mockProfile.handle,
      ]),
    ).toBe(mockProfile)
    second.unmount()
  })
  it('ignores downgraded-only filters, selects first non-downgraded filter and honors blur before filter', () => {
    const downgraded = {...cause('porn'), downgraded: true}
    const eligible = cause('sexual')
    const data = ui()
    data.filters.push(downgraded)
    const a = renderPost(Post, data, {interpretFilterAsBlur: true})
    expect(screen.getByText('Body')).toBeTruthy()
    expect(captured('description').cause).toBeUndefined()
    a.unmount()
    data.filters.push(eligible)
    const b = renderPost(Post, data, {interpretFilterAsBlur: true})
    expect(screen.queryByText('Body')).toBeNull()
    expect(captured('details').modcause).toBe(eligible)
    b.unmount()
    const blur = cause('nudity')
    data.blurs.push(blur)
    const c = renderPost(Post, data, {interpretFilterAsBlur: true})
    expect(captured('details').modcause).toBe(blur)
    c.unmount()
    data.blurs.length = 0
    renderPost(Post, data)
    expect(screen.getByText('Body')).toBeTruthy()
  })
  it('reveals only when allowed, applies original flattened style and no default cache callback to revealed link', () => {
    const configure = jest
      .spyOn(LayoutAnimation, 'configureNext')
      .mockImplementation(() => {})
    const originalStyles = [{opacity: 0.6}]
    const warning = ui([cause('porn')])
    const first = renderPost(Post, warning, {style: originalStyles})
    expect(screen.queryByText('Body')).toBeNull()
    fireEvent.press(screen.getByLabelText('Learn more about this warning'))
    expect(mockOpen).toHaveBeenCalledTimes(1)
    fireEvent.press(screen.getByLabelText('Shows the content'))
    expect(configure).toHaveBeenCalledWith(
      LayoutAnimation.Presets.easeInEaseOut,
    )
    expect(screen.getByText('Body')).toBeTruthy()
    const link = captured('link')
    expect(link.style).toEqual([
      ...originalStyles,
      {borderWidth: 0, borderTopWidth: 0, borderRadius: 8},
    ])
    expect(link).not.toHaveProperty('onBeforePress')
    first.unmount()
    const second = renderPost(Post, ui([cause('porn')], true), {disabled: true})
    expect(screen.queryByText('Body')).toBeNull()
    expect(screen.queryByText('Show')).toBeNull()
    configure.mockClear()
    fireEvent.press(screen.getByLabelText('Shows the content'))
    expect(configure).not.toHaveBeenCalled()
    expect(screen.queryByText('Body')).toBeNull()
    second.unmount()
    renderPost(Post, warning, {disabled: true})
    expect(screen.getByText('Body')).toBeTruthy()
    configure.mockRestore()
  })
  it('screen renders unblocked raw children or reveal only if allowed, and opens context details', () => {
    const plain = renderScreen(Screen, ui(), {
      testID: 'plain',
      style: {paddingTop: 3},
    })
    expect(screen.getByTestId('plain')).toBeTruthy()
    expect(screen.getByText('Body')).toBeTruthy()
    plain.unmount()
    const data = ui([cause('porn')])
    const masked = renderScreen(Screen, data)
    expect(screen.queryByText('Body')).toBeNull()
    expect(screen.getByText('Content Warning')).toBeTruthy()
    expect(
      screen.getByText('This profile has been flagged:', {exact: false}),
    ).toBeTruthy()
    expect(captured('details').modcause).toBe(data.blurs[0])
    fireEvent.press(screen.getByLabelText('Learn more about this warning'))
    expect(mockOpen).toHaveBeenCalledTimes(1)
    activateButton('Show anyway')
    expect(screen.getByText('Body')).toBeTruthy()
    masked.unmount()
    renderScreen(Screen, ui([cause('porn')], true))
    expect(screen.queryByText('Show anyway')).toBeNull()
    expect(screen.queryByText('Body')).toBeNull()
  })
  it('preserves web cursor style and mobile-only flex spacer', () => {
    const data = ui([cause('porn')])
    const mobile = renderScreen(Screen, data)
    const mobileChildren = captured('centered').children
    expect(
      Array.isArray(mobileChildren) && isValidElement(mobileChildren[3]),
    ).toBe(true)
    expect(screen.getByText('Learn More').props.style).toContain(undefined)
    mobile.unmount()
    mockMobile = false
    mockNative = false
    renderScreen(Screen, data)
    const desktopChildren = captured('centered').children
    expect(Array.isArray(desktopChildren) && desktopChildren[3]).toBe(false)
    expect(screen.getByText('Learn More').props.style).toContainEqual({
      cursor: 'pointer',
    })
  })
  it('no-PWI screen omits warning dialog and navigates back or dispatches exact fallback', () => {
    const state = {key: 'screen', routes: []}
    mockNavigation.getState.mockReturnValue(state)
    mockNavigation.canGoBack
      .mockReturnValueOnce(true)
      .mockReturnValueOnce(false)
    renderScreen(Screen, ui([cause('!no-unauthenticated')], true))
    expect(screen.getByText('Sign-in Required')).toBeTruthy()
    expect(screen.queryByLabelText('Learn more about this warning')).toBeNull()
    expect(screen.queryByText('Show anyway')).toBeNull()
    expect(screen.queryByTestId('details')).toBeNull()
    activateButton('Go back')
    expect(mockNavigation.goBack).toHaveBeenCalledTimes(1)
    expect(mockNavigation.dispatch).not.toHaveBeenCalled()
    activateButton('Go back')
    expect(mockGetHomeAction).toHaveBeenCalledWith(state, 'navigate')
    expect(mockNavigation.dispatch).toHaveBeenCalledWith(mockHomeAction)
    expect(
      mockNavigation.canGoBack.mock.contexts.every(
        receiver => receiver === mockNavigation,
      ),
    ).toBe(true)
  })
})
