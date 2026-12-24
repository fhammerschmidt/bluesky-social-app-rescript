import {type PropsWithChildren, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {PRONOUN_SUGGESTIONS, PronounsDialog} from './PronounsDialog'
import * as helpers from './pronounSuggestions'

const mockButtons = jest.fn((_props: Record<string, unknown>) => {})
const mockInputs = jest.fn((_props: Record<string, unknown>) => {})
const mockSuffix = jest.fn((_label: string) => {})
const mockCheck = jest.fn((_props: Record<string, unknown>) => {})
const mockTrace: unknown[][] = []
let mockClosed: (() => void) | undefined
const mockControl = {
  close: (cb?: () => void) => {
    mockTrace.push(['close'])
    mockClosed = cb
  },
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  tokens: {space: {xl: 20, _2xl: 24}},
  useTheme: () => ({
    atoms: {
      text: {color: '#111'},
      text_contrast_high: {color: '#333'},
      text_contrast_low: {color: '#999'},
    },
    palette: {negative_400: '#b00'},
  }),
  web: (style: unknown) => style,
}))
jest.mock('#/env', () => ({IS_LIQUID_GLASS: false}))
jest.mock('#/components/icons/SvgIconCheck', () => ({
  CheckThick_Stroke2_Corner0_Rounded: (props: Record<string, unknown>) => {
    'use no memo'
    mockCheck(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconTimesLarge', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockControl,
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  Input: (props: Record<string, unknown>) => {
    'use no memo'
    mockInputs(props)
    return <MockText>{String(props.value)}</MockText>
  },
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  SuffixText: ({children, label}: PropsWithChildren<{label: string}>) => {
    'use no memo'
    mockSuffix(label)
    return <MockText>{children}</MockText>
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
  ButtonIcon: ({
    icon: Icon,
  }: {
    icon: (props: {width: string; color: string}) => ReactNode
  }) => <Icon width="12" color="red" />,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))

const button = (id: string) =>
  mockButtons.mock.calls
    .map(([p]) => p)
    .filter(p => p.testID === id)
    .at(-1)!
const input = () => mockInputs.mock.lastCall![0]
const press = (id: string) => act(() => (button(id).onPress as () => void)())
const change = (v: string) =>
  act(() => (input().onChangeText as (v: string) => void)(v))

async function cases(C: typeof PronounsDialog, locale: 'en' | 'de') {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockClosed = undefined
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const save = jest.fn((v: string) => mockTrace.push(['save', v]))
  const control = mockControl as Parameters<typeof C>[0]['control']
  const tree = await renderAsync(
    <I18nProvider i18n={i18n}>
      <C control={control} pronouns="custom" onSave={save} />
    </I18nProvider>,
  )
  const picks = [0, 1, 2].map(i => String(button('profilePronouns-' + i).label))
  expect(input().value).toBe('custom')
  expect(mockSuffix).not.toHaveBeenCalled()
  press('profilePronouns-0')
  expect(input().value).toBe(picks[0])
  expect(button('profilePronouns-0')['aria-checked']).toBe(true)
  expect(mockCheck).toHaveBeenLastCalledWith({width: 10, color: 'red'})
  press('profilePronouns-2')
  expect(input().value).toBe(
    picks[0].split('/')[0] + '/' + picks[2].split('/')[0],
  )
  expect(button('profilePronouns-2')['aria-checked']).toBe(true)
  press('profilePronouns-0')
  expect(input().value).toBe(picks[2])
  const grapheme = '👩‍👩‍👧‍👦'
  change(grapheme.repeat(12))
  expect(button('editProfilePronounsDoneBtn').disabled).toBe(false)
  const count = mockSuffix.mock.lastCall![0]
  expect(count).toContain('12')
  expect(count).toContain('20')
  change(grapheme.repeat(21))
  expect(button('editProfilePronounsDoneBtn').disabled).toBe(true)
  expect(tree.getByText('21/20')).toBeTruthy()
  press('editProfilePronounsDoneBtn')
  act(() => (input().onSubmitEditing as () => void)())
  expect(mockTrace).toEqual([])
  change('   custom   ')
  press('editProfilePronounsDoneBtn')
  expect(mockTrace).toEqual([['close']])
  act(() => mockClosed!())
  expect(mockTrace).toEqual([['close'], ['save', 'custom']])
  change(grapheme.repeat(21))
  press('editProfilePronounsRemoveBtn')
  act(() => mockClosed!())
  expect(mockTrace.slice(-2)).toEqual([['close'], ['save', '']])
  const result = {picks, count, trace: [...mockTrace], rendered: tree.toJSON()}
  await tree.unmountAsync()
  return result
}
test.each(['en', 'de'] as const)(
  'localized quick picks, grapheme limit and close/save/remove (%s)',
  async locale => {
    expect(PRONOUN_SUGGESTIONS).toHaveLength(3)
    await cases(PronounsDialog, locale)
  },
)
test('pure helpers preserve ordered picks and private metric source/action', () => {
  expect(helpers.parsePronouns(' ÉL / elle ', ['ella', 'elle', 'él'])).toEqual([
    2, 1,
  ])
  expect(helpers.parsePronouns('a/b', ['a/a', 'a/b', 'b/b'])).toEqual([1])
  expect(helpers.parsePronouns('a / a', ['a/a', 'a/b', 'b/b'])).toBeNull()
  expect(helpers.togglePronoun('custom', 1, ['İ/ß', 'ß', 'あ'])).toBe('ß')
  expect(helpers.describePronounsChange('previous', 'new', [])).toEqual({
    action: 'edit',
    source: 'custom',
  })
  expect(helpers.describePronounsChange('previous', '', [])).toEqual({
    action: 'remove',
  })
})
