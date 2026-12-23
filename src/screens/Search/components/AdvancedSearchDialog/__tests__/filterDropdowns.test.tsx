import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEvent,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  ChevronBottom_Stroke2_Corner0_Rounded as mockDown,
  ChevronTopBottom_Stroke2_Corner0_Rounded as mockUpDown,
} from '#/components/icons/SvgIconChevron'
import {useFilterFieldLabels} from '../advancedSearchHooks'
import {FromDropdown} from '../FromDropdown'
import {MediaDropdown} from '../MediaDropdown'
import {RepliesDropdown} from '../RepliesDropdown'

let mockNative = true
const mockTriggerPress = jest.fn()
const mockTriggerProps = {
  accessibilityLabel: 'trigger accessibility',
  label: 'must be overridden',
  size: 'must be overridden',
  color: 'must be overridden',
  onPress: mockTriggerPress,
  unknownMarker: 'retained',
}
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: {icon: unknown}) => {})

jest.mock('#/alf', () => ({
  platform: (v: {native: unknown; default: unknown}) =>
    mockNative ? v.native : v.default,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronTopBottom_Stroke2_Corner0_Rounded: () => null,
  ChevronBottom_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: PropsWithChildren<Record<string, unknown>>) => {
    mockButton(props)
    return props.children
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: (props: {icon: unknown}) => {
    mockIcon(props)
    return null
  },
}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => children,
  Trigger: ({
    label,
    children,
  }: {
    label: string
    children: (v: {props: typeof mockTriggerProps}) => React.ReactNode
  }) => (
    <>
      <MockText testID="trigger-label">{label}</MockText>
      {children({props: mockTriggerProps})}
    </>
  ),
  Outer: ({children}: PropsWithChildren) => children,
  Group: ({children}: PropsWithChildren) => children,
  Divider: () => <MockText>divider</MockText>,
  Item: ({
    children,
    label,
    onPress,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemRadio: ({selected}: {selected: boolean}) => (
    <MockText>{selected ? 'selected' : 'not selected'}</MockText>
  ),
}))

function provider(locale: 'en' | 'de') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
}

describe('advanced search dropdowns', () => {
  for (const native of [true, false]) {
    it(
      'keeps menu order, selected row, callbacks and trigger props (native=' +
        native +
        ')',
      async () => {
        mockNative = native
        const onFrom = jest.fn()
        const onMedia = jest.fn()
        const onReplies = jest.fn()
        const screen = await renderAsync(
          <>
            <FromDropdown value="following" onChange={onFrom} />
            <MediaDropdown value="video" onChange={onMedia} />
            <RepliesDropdown value="only" onChange={onReplies} />
          </>,
          {wrapper: provider('en')},
        )
        expect(
          screen.getAllByRole('button').map(el => el.props.accessibilityLabel),
        ).toEqual([
          'No author filter',
          'People I follow',
          'Me',
          'No media filter',
          'Only posts with media',
          'Only posts with videos',
          'No post filter',
          'Only posts',
          'Only replies',
        ])
        expect(screen.getAllByText('selected')).toHaveLength(3)
        expect(screen.getAllByText('not selected')).toHaveLength(6)
        expect(screen.getAllByText('divider')).toHaveLength(3)
        expect(
          screen.getAllByTestId('trigger-label').map(el => el.props.children),
        ).toEqual([
          'Filter by author (currently: People I follow)',
          'Filter search by media (currently: Only posts with videos)',
          'Include posts and/or replies (currently: Only replies)',
        ])
        expect(
          mockButton.mock.calls.slice(-3).map(([v]) => {
            const {children: _children, ...rest} = v
            return rest
          }),
        ).toEqual(
          Array(3).fill({
            ...mockTriggerProps,
            label: 'trigger accessibility',
            size: 'small',
            color: 'secondary',
          }),
        )
        expect(mockIcon.mock.calls.slice(-3).map(([v]) => v.icon)).toEqual(
          Array(3).fill(native ? mockUpDown : mockDown),
        )
        act(() => {
          fireEvent.press(screen.getByRole('button', {name: 'Me'}))
          fireEvent.press(screen.getByRole('button', {name: 'No media filter'}))
          fireEvent.press(screen.getByRole('button', {name: 'Only posts'}))
        })
        expect(onFrom).toHaveBeenCalledWith('me')
        expect(onMedia).toHaveBeenCalledWith('all')
        expect(onReplies).toHaveBeenCalledWith('none')
      },
    )
  }
  it('uses the existing localized labels and interpolation', async () => {
    const screen = await renderAsync(
      <>
        <FromDropdown value="following" onChange={() => {}} />
        <MediaDropdown value="video" onChange={() => {}} />
        <RepliesDropdown value="only" onChange={() => {}} />
      </>,
      {wrapper: provider('de')},
    )
    expect(
      screen.getAllByTestId('trigger-label').map(el => el.props.children),
    ).toEqual([
      'Nach Autor filtern (aktuell: Personen, denen ich folge)',
      'Suche nach Medien filtern (aktuell: Nur Posts mit Videos)',
      'Posts und/oder Antworten einschließen (aktuell: Nur Antworten)',
    ])
    const hook = await renderHookAsync(useFilterFieldLabels, {
      wrapper: provider('de'),
    })
    expect(hook.result.current.tags.title).toBe('Diese Hashtags')
  })
  it('retains the chosen hashtag example on rerender', async () => {
    const random = jest.spyOn(Math, 'random').mockReturnValue(0.9)
    try {
      const hook = await renderHookAsync(useFilterFieldLabels, {
        wrapper: provider('en'),
      })
      expect(hook.result.current.tags).toEqual({
        title: 'These hashtags',
        label: 'bloomscrolling booksky',
      })
      random.mockReturnValue(0.1)
      await hook.rerenderAsync(undefined)
      expect(hook.result.current.tags.label).toBe('bloomscrolling booksky')
    } finally {
      random.mockRestore()
    }
  })
})
