import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {APP_LANGUAGES, LANGUAGES} from '#/locale/languages'
import {languageName} from '#/locale/localeHelpers'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {SearchLanguageDropdown} from '../../SearchLanguageDropdown'
import {FilterBlock} from '../FilterBlock'

let mockNative = true
let mockPrefs = {
  appLanguage: 'en',
  primaryLanguage: 'en',
  contentLanguages: ['de', 'en-GB'],
  postLanguageHistory: [],
}
const mockTarget = {
  accessibilityLabel: 'toggle',
  label: 'overridden',
  unknown: 'retained',
}
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: {icon: unknown}) => {})
type FieldProps = {
  label: string
  value: string
  onChangeText: (text: string) => void
  onSubmitEditing?: () => void
}
const mockAuto = jest.fn((_props: FieldProps) => {})
const mockClear = jest.fn((_props: FieldProps) => {})
const mockItem = jest.fn((_props: Record<string, unknown>) => {})

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({mockAtom: String(key)})}),
  useTheme: () => ({atoms: {border_contrast_low: {}}}),
  platform: (value: {native: unknown; default: unknown}) =>
    mockNative ? value.native : value.default,
  native: (value: unknown) => (mockNative ? value : undefined),
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLanguagePrefs: () => mockPrefs,
}))
jest.mock('#/state/preferences/LanguagePreferences', () => ({
  useLanguagePrefs: () => mockPrefs,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronTopBottom_Stroke2_Corner0_Rounded: () => null,
  ChevronBottom_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconGlobe', () => ({
  Earth_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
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
    children: (p: {props: typeof mockTarget}) => React.ReactNode
  }) => (
    <>
      <MockText testID="trigger-label">{label}</MockText>
      {children({props: mockTarget})}
    </>
  ),
  Outer: ({children}: PropsWithChildren) => children,
  Group: ({children}: PropsWithChildren) => children,
  Divider: () => null,
  Item: (props: PropsWithChildren<{label: string; onPress: () => void}>) => {
    mockItem(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemRadio: ({selected}: {selected: boolean}) => (
    <MockText>{selected ? 'selected' : 'unselected'}</MockText>
  ),
}))
jest.mock('../AutocompleteInput', () => ({
  AutocompleteInput: (props: FieldProps) => {
    mockAuto(props)
    return null
  },
}))
jest.mock('../ClearableInput', () => ({
  ClearableInput: (props: FieldProps) => {
    mockClear(props)
    return null
  },
}))

function provider(locale: 'en' | 'de') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = true
  mockPrefs = {
    appLanguage: 'en',
    primaryLanguage: 'en',
    contentLanguages: ['de', 'en-GB'],
    postLanguageHistory: [],
  }
})

describe('advanced search filters', () => {
  it('mode patches preserve value, field patches clear it, and selects input type', async () => {
    const onChange = jest.fn(),
      onRemove = jest.fn(),
      onSubmitEditing = jest.fn()
    const screen = await renderAsync(
      <FilterBlock
        filter={{
          id: 'row',
          field: 'authors',
          mode: 'exclude',
          value: 'alice.test',
        }}
        onChange={onChange}
        onRemove={onRemove}
        onSubmitEditing={onSubmitEditing}
      />,
      {wrapper: provider('en')},
    )
    expect(
      screen.getAllByTestId('trigger-label').map(el => el.props.children),
    ).toEqual([
      'Include or exclude matching posts (currently: Exclude)',
      'Select filter type (currently: From these people)',
    ])
    expect(mockAuto.mock.lastCall![0]).toMatchObject({
      label: 'bsky.app atproto.com',
      value: 'alice.test',
      onSubmitEditing,
    })
    expect(mockClear).not.toHaveBeenCalled()
    fireEvent.press(screen.getByRole('button', {name: 'Include'}))
    expect(onChange).toHaveBeenLastCalledWith({mode: 'include'})
    fireEvent.press(screen.getByRole('button', {name: 'These domains'}))
    expect(onChange).toHaveBeenLastCalledWith({field: 'domains', value: ''})
    mockAuto.mock.lastCall![0].onChangeText('bob.test')
    expect(onChange).toHaveBeenLastCalledWith({value: 'bob.test'})
    expect(
      mockButton.mock.calls.find(([v]) => v.label === 'Remove filter')?.[0]
        .onPress,
    ).toBe(onRemove)
    await screen.rerenderAsync(
      <FilterBlock
        filter={{
          id: 'row',
          field: 'domains',
          mode: 'include',
          value: 'site.test',
        }}
        onChange={onChange}
        onRemove={onRemove}
      />,
    )
    expect(mockClear.mock.lastCall![0]).toMatchObject({
      label: 'bsky.app atproto.com',
      value: 'site.test',
    })
    const patches = onChange.mock.calls.map(([patch]) => Object.keys(patch))
    expect(patches).toEqual([['mode'], ['field', 'value'], ['value']])
  })
  it('keeps German dynamic filter labels and original message IDs', async () => {
    const screen = await renderAsync(
      <FilterBlock
        filter={{id: 'row', field: 'authors', mode: 'exclude', value: ''}}
        onChange={() => {}}
        onRemove={() => {}}
      />,
      {wrapper: provider('de')},
    )
    const labels = screen
      .getAllByTestId('trigger-label')
      .map(el => el.props.children)
    expect(labels[0]).toContain('Ausschließen')
    expect(labels[1]).toContain('Von diesen Personen')
    expect(screen.getByRole('button', {name: 'Einschließen'})).toBeTruthy()
  })
  for (const native of [true, false]) {
    it(
      'language menu preserves list, priority, callbacks, icon and styles (native=' +
        native +
        ')',
      async () => {
        mockNative = native
        mockPrefs = native
          ? {
              appLanguage: 'de',
              primaryLanguage: 'de',
              contentLanguages: ['de', 'fr'],
              postLanguageHistory: [],
            }
          : {
              appLanguage: 'ja',
              primaryLanguage: 'sv',
              contentLanguages: ['as', 'en'],
              postLanguageHistory: [],
            }
        const onChange = jest.fn()
        const screen = await renderAsync(
          <SearchLanguageDropdown value="fr" onChange={onChange} />,
          {wrapper: provider('en')},
        )
        const rows = LANGUAGES.filter(
          (lang, index, self) =>
            Boolean(lang.code2) &&
            index === self.findIndex(t => t.code2 === lang.code2),
        )
          .map(lang => ({
            label: languageName(lang, mockPrefs.appLanguage),
            value: lang.code2,
          }))
          .sort((a, b) => {
            const au = mockPrefs.contentLanguages.includes(a.value),
              bu = mockPrefs.contentLanguages.includes(b.value)
            if (au && !bu) return -1
            if (bu && !au) return 1
            const ac = APP_LANGUAGES.some(
              lang =>
                String(lang.code2) !== 'ast' && lang.code2.startsWith(a.value),
            )
            const bc = APP_LANGUAGES.some(
              lang =>
                String(lang.code2) !== 'ast' && lang.code2.startsWith(b.value),
            )
            if (ac && !bc) return -1
            if (bc && !ac) return 1
            return a.label.localeCompare(b.label, mockPrefs.primaryLanguage)
          })
        expect(mockItem.mock.calls.map(([v]) => v.label)).toEqual([
          'No language filter',
          ...rows.map(row => row.label),
        ])
        expect(screen.getByTestId('trigger-label').props.children).toBe(
          'Filter search by language (currently: ' +
            rows.find(row => row.value === 'fr')?.label +
            ')',
        )
        expect(mockButton.mock.lastCall![0]).toMatchObject({
          label: 'toggle',
          size: 'small',
          color: 'secondary',
          variant: 'solid',
          style: native
            ? [{mockAtom: 'py_sm'}, {mockAtom: 'px_sm'}]
            : undefined,
          unknown: 'retained',
        })
        expect(mockIcon).toHaveBeenCalledTimes(2)
        fireEvent.press(
          screen.getByRole('button', {name: 'No language filter'}),
        )
        expect(onChange).toHaveBeenCalledWith('')
        const index = rows.findIndex(row => row.value === 'de')
        const row = mockItem.mock.calls[index + 1][0]
        fireEvent.press(screen.getAllByRole('button')[index + 1])
        expect(onChange).toHaveBeenLastCalledWith('de')
        expect(row.label).toBe(rows[index].label)
        await screen.rerenderAsync(
          <SearchLanguageDropdown
            showIcon={false}
            value="invalid"
            onChange={onChange}
          />,
        )
        expect(screen.getByTestId('trigger-label').props.children).toBe(
          'Filter search by language (currently: No language filter)',
        )
        expect(mockButton.mock.lastCall![0].style).toBeNull()
      },
    )
  }
})
