import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {MissingFeed} from './MissingFeed'

const mockButtons = jest.fn((_props: Record<string, unknown>) => {})
const mockScrollable = jest.fn((_props: Record<string, unknown>) => {})
const mockLinks = jest.fn((_props: Record<string, unknown>) => {})
const mockAvatars = jest.fn((_props: Record<string, unknown>) => {})
const mockNames = jest.fn((_props: Record<string, unknown>) => {})
const mockUseProfile = jest.fn((_params: {did: string}) => ({
  data: mockProfile,
  isError: mockProfileError,
}))
const mockCleanError = jest.fn((message: string) => 'cleaned: ' + message)
const mockControl = {open: jest.fn(), close: jest.fn()}
let mockProfile: object | undefined
let mockModeration: object | null | undefined
let mockProfileError = false
let mockIsWeb = true

jest.mock('#/alf', () => {
  const atoms = new Proxy({}, {get: (_target, key) => ({[String(key)]: true})})
  return {
    atoms,
    useTheme: () => ({atoms}),
    web: (style: unknown) => (mockIsWeb ? style : false),
  }
})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockIsWeb
  },
  get IS_NATIVE() {
    return !mockIsWeb
  },
}))
jest.mock('#/state/queries/feedSourceInfo', () => ({
  getFeedTypeFromUri: (uri: string) =>
    uri.includes('/app.bsky.graph.list/') ? 'list' : 'feed',
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (params: {did: string}) => mockUseProfile(params),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (message: string) => mockCleanError(message),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockControl,
  useDialogControl: () => mockControl,
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockScrollable(props)
    return <MockView>{children}</MockView>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockButtons(props)
    return <MockView>{children}</MockView>
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Divider', () => ({Divider: () => null}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Link: ({children, ...props}: PropsWithChildren<Record<string, unknown>>) => {
    'use no memo'
    mockLinks(props)
    return <MockView>{children}</MockView>
  },
  Header: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Avatar: (props: Record<string, unknown>) => {
    'use no memo'
    mockAvatars(props)
    return null
  },
  NameAndHandle: (props: Record<string, unknown>) => {
    'use no memo'
    mockNames(props)
    return null
  },
}))

const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const feed = `at://${did}/app.bsky.feed.generator/example`
const list = `at://${did}/app.bsky.graph.list/example`
const creator = {did, handle: 'creator.test'}
const moderation = {adultContentEnabled: false}
const style = {marginTop: 7}

describe('MissingFeed', () => {
  const C = MissingFeed
  beforeEach(() => {
    jest.clearAllMocks()
    mockProfile = creator
    mockModeration = moderation
    mockProfileError = false
    mockIsWeb = true
    i18n.loadAndActivate({locale: 'en', messages: en})
  })

  test.each([false, true])(
    'feed, native controls, and border slot: %s',
    async hideTopBorder => {
      mockIsWeb = false
      const err = new Error('server down')
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <C
            uri={feed}
            style={style}
            hideTopBorder={hideTopBorder}
            error={err}
          />
        </I18nProvider>,
      )
      expect(mockUseProfile).toHaveBeenLastCalledWith({did})
      const button = mockButtons.mock.calls.find(
        ([p]) => p.label === 'Could not connect to custom feed',
      )![0]
      expect(button.onPress).toBe(mockControl.open)
      expect(button.accessibilityHint).toBe('Tap for more information')
      expect(button.style).toEqual([
        {flex_1: true},
        {p_lg: true},
        {gap_md: true},
        false,
        {border_contrast_low: true},
        {justify_start: true},
        style,
      ])
      expect(tree.getByText('Feed unavailable')).toBeTruthy()
      expect(tree.getByText('Tap for information')).toBeTruthy()
      expect(tree.getByText('Feed identifier')).toBeTruthy()
      expect(tree.getByText('example')).toBeTruthy()
      expect(tree.getByText('Error message')).toBeTruthy()
      expect(tree.getByText('cleaned: server down')).toBeTruthy()
      expect(mockCleanError).toHaveBeenLastCalledWith('server down')
      expect(mockScrollable.mock.lastCall![0]).toEqual({
        label: 'Unavailable feed information',
        style: false,
      })
      expect(mockAvatars.mock.lastCall![0]).toEqual({
        profile: creator,
        moderationOpts: moderation,
        disabledPreview: true,
      })
      expect(mockNames.mock.lastCall![0]).toEqual({
        profile: creator,
        moderationOpts: moderation,
      })
      act(() => (button.onPress as () => void)())
      act(() => (mockLinks.mock.lastCall![0].onPress as () => void)())
      expect(mockControl.open).toHaveBeenCalledTimes(1)
      expect(mockControl.close).toHaveBeenCalledTimes(1)
      const close = mockButtons.mock.calls.find(
        ([p]) => p.label === 'Close',
      )![0]
      expect(close).toMatchObject({
        size: 'small',
        variant: 'solid',
        color: 'secondary',
      })
      act(() => (close.onPress as () => void)())
      expect(mockControl.close).toHaveBeenCalledTimes(2)
      await tree.unmountAsync()
    },
  )

  test.each([null, undefined, 'server down', {message: 'server down'}])(
    'list, web, rejected profile, and non-Error value %p',
    async error => {
      mockProfileError = true
      mockModeration = null
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <C uri={list} error={error} />
        </I18nProvider>,
      )
      expect(tree.getAllByText('Deleted list').length).toBeGreaterThan(0)
      expect(tree.getByText('Click for information')).toBeTruthy()
      expect(tree.getByText('Could not find profile')).toBeTruthy()
      expect(tree.queryByText('Feed identifier')).toBeNull()
      expect(tree.queryByText('Error message')).toBeNull()
      expect(mockCleanError).not.toHaveBeenCalled()
      expect(mockLinks).not.toHaveBeenCalled()
      expect(mockAvatars).not.toHaveBeenCalled()
      expect(mockNames).not.toHaveBeenCalled()
      expect(mockScrollable.mock.lastCall![0]).toEqual({
        label: 'Deleted list',
        style: {maxWidth: 500},
      })
      expect(mockButtons.mock.calls).toHaveLength(1)
      await tree.unmountAsync()
    },
  )

  test('localized labels and actual Error subclass', async () => {
    i18n.loadAndActivate({locale: 'de', messages: de})
    mockProfile = undefined
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <C uri={feed} error={new TypeError('subclass')} />
      </I18nProvider>,
    )
    expect(mockButtons.mock.lastCall![0].label).not.toBe(
      'Could not connect to custom feed',
    )
    expect(mockCleanError).toHaveBeenLastCalledWith('subclass')
    expect(mockLinks).not.toHaveBeenCalled()
    expect(tree.getByText('cleaned: subclass')).toBeTruthy()
    await tree.unmountAsync()
  })
})
