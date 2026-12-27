import {type PropsWithChildren} from 'react'
import {Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {DetectedLanguagesAdmonition} from '../components/DetectedLanguagesAdmonition'
import {type SearchFilters} from '../searchParams'

let mockAppLanguage = 'en'
type Page = {detectedQueryLanguages?: string[]}
let mockData: {pages: (Page | null)[]} | undefined
const mockQuery = jest.fn((_params: Record<string, unknown>) => ({
  data: mockData,
}))
const mockPress = jest.fn<void, [string]>()
jest.mock('#/state/preferences/LanguagePreferences', () => ({
  useLanguagePrefs: () => ({appLanguage: mockAppLanguage}),
}))
jest.mock('#/state/queries/search-posts-v2', () => ({
  useSearchPostsV2Query: (params: Record<string, unknown>) => mockQuery(params),
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText testID="prompt">{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  createStaticClick: (onPress: () => void) => ({onPress}),
  InlineLinkText: ({
    children,
    label,
    onPress,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockText
      accessibilityRole="link"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockText>
  ),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const renderTip = (filters: SearchFilters = {}) =>
  renderAsync(
    <DetectedLanguagesAdmonition
      query="“hello”"
      filters={filters}
      sort="latest"
      enabled
      onPressLanguage={mockPress}
    />,
    {wrapper: Wrapper},
  )
beforeEach(() => {
  jest.clearAllMocks()
  mockData = undefined
  mockAppLanguage = 'en'
  i18n.activate('en')
})
test('query parameters and empty or missing first-page languages', async () => {
  const shell = await renderTip()
  expect(mockQuery.mock.calls.at(-1)?.[0]).toStrictEqual({
    query: '"hello"',
    filters: {},
    sort: 'latest',
    enabled: true,
  })
  expect(shell.queryByTestId('prompt')).toBeNull()
  mockData = {pages: [null, {detectedQueryLanguages: ['de']}]}
  await shell.rerenderAsync(
    <DetectedLanguagesAdmonition
      query=""
      filters={{}}
      enabled={false}
      onPressLanguage={mockPress}
    />,
  )
  expect(mockQuery.mock.calls.at(-1)?.[0]).toStrictEqual({
    query: '',
    filters: {},
    sort: undefined,
    enabled: false,
  })
  expect(shell.queryByTestId('prompt')).toBeNull()
})
test('one/two/many language templates and individually pressable actual translated names', async () => {
  mockData = {
    pages: [{detectedQueryLanguages: ['de']}, {detectedQueryLanguages: ['en']}],
  }
  const shell = await renderTip()
  expect(shell.getByTestId('prompt')).toHaveTextContent(
    'Are you searching for posts in German?',
  )
  await fireEventAsync.press(
    shell.getByRole('link', {name: 'Filter this search by German'}),
  )
  expect(mockPress).toHaveBeenLastCalledWith('de')
  mockData = {pages: [{detectedQueryLanguages: ['de', 'fr']}]}
  await shell.rerenderAsync(
    <DetectedLanguagesAdmonition
      query=""
      filters={{}}
      enabled
      onPressLanguage={mockPress}
    />,
  )
  expect(shell.getByTestId('prompt')).toHaveTextContent(
    'Are you searching for posts in German or French?',
  )
  mockData = {pages: [{detectedQueryLanguages: ['de', 'fr', 'ja']}]}
  await shell.rerenderAsync(
    <DetectedLanguagesAdmonition
      query=""
      filters={{}}
      enabled
      onPressLanguage={mockPress}
    />,
  )
  expect(shell.getByTestId('prompt')).toHaveTextContent(
    'Are you searching for posts in German, French, or Japanese?',
  )
  await fireEventAsync.press(
    shell.getByRole('link', {name: 'Filter this search by Japanese'}),
  )
  expect(mockPress).toHaveBeenLastCalledWith('ja')
  await shell.rerenderAsync(
    <DetectedLanguagesAdmonition
      query=""
      filters={{lang: 'fr'}}
      enabled
      onPressLanguage={mockPress}
    />,
  )
  expect(shell.queryByTestId('prompt')).toBeNull()
})
test('real German catalog and language-name changes preserve link order', async () => {
  mockAppLanguage = 'de'
  i18n.activate('de')
  mockData = {pages: [{detectedQueryLanguages: ['en', 'fr', 'ja', 'de', 'es']}]}
  const shell = await renderTip({lang: 'it'})
  const links = shell.getAllByRole('link')
  expect(links).toHaveLength(5)
  expect(links.map(link => link.props.children)).toEqual([
    'Englisch',
    'Französisch',
    'Japanisch',
    'Deutsch',
    'Spanisch',
  ])
  for (const link of links) await fireEventAsync.press(link)
  expect(mockPress.mock.calls).toEqual([['en'], ['fr'], ['ja'], ['de'], ['es']])
})
