import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ExploreInterestsCard} from '../modules/ExploreInterestsCard'

let mockPrefs: {interests?: {tags?: string[]}} | undefined
let mockReject: (reason: unknown) => void
const mockSave = jest.fn(
  (_props: Record<string, unknown>) =>
    new Promise<unknown>((_, reject) => {
      mockReject = reject
    }),
)
const mockOpen = jest.fn()
const mockPrompt = jest.fn((_props: Record<string, unknown>) => {})
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockControl = {open: mockOpen}
const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) =>
      key === 'pt_sm'
        ? {paddingTop: 8}
        : key === 'pr_sm'
          ? {paddingRight: 8}
          : {atom: String(key)},
  },
)
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({
    atoms: {
      border_contrast_medium: {borderColor: 'silver'},
      text: {color: 'black'},
      bg_contrast_25: {backgroundColor: 'grey'},
      text_contrast_high: {color: 'dark'},
    },
  }),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPrefs}),
}))
jest.mock('#/state/queries/nuxs/nuxQueries', () => ({
  Nux: {ExploreInterestsCard: 'ExploreInterestsCard'},
  useSaveNux: () => ({mutateAsync: mockSave}),
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockControl,
  Basic: (props: Record<string, unknown> & {onConfirm: () => void}) => {
    mockPrompt(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel="confirm"
        accessibilityHint=""
        onPress={props.onConfirm}
      />
    )
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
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
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: (props: PropsWithChildren<Record<string, unknown>>) => {
    mockLink(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/icons/SvgIconShapes', () => ({
  Shapes_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockPrefs = undefined
  i18n.activate('en')
})

test('actual interest translations and unknown tag omission, edit route and confirmation order', async () => {
  mockPrefs = {interests: {tags: ['animals', 'books', 'unknown-tag']}}
  const shell = await renderAsync(<ExploreInterestsCard />, {wrapper: Wrapper})
  expect(shell.getByText('Your interests')).toBeTruthy()
  expect(shell.getByText('Animals')).toBeTruthy()
  expect(shell.getByText('Books')).toBeTruthy()
  expect(shell.queryByText('unknown-tag')).toBeNull()
  expect(mockLink.mock.calls.at(-1)?.[0]).toMatchObject({
    to: '/settings/interests',
    label: 'Edit interests',
  })
  expect(mockPrompt.mock.calls.at(-1)?.[0]).toMatchObject({
    title: 'Dismiss interests',
    confirmButtonCta: 'OK',
    control: mockControl,
  })
  await fireEventAsync.press(
    shell.getByRole('button', {name: 'Hide this card'}),
  )
  expect(mockOpen).toHaveBeenCalledTimes(1)
  expect(mockSave).not.toHaveBeenCalled()
  await fireEventAsync.press(shell.getByRole('button', {name: 'confirm'}))
  expect(mockSave).toHaveBeenLastCalledWith({
    id: 'ExploreInterestsCard',
    completed: true,
    data: undefined,
  })
  expect(shell.queryByText('Your interests')).toBeNull()
  await act(async () => {
    mockReject({unexpected: 'raw rejection'})
    await Promise.resolve()
  })
  expect(shell.queryByText('Your interests')).toBeNull()
})
test('real German catalog and absent preferences do not render tag rows', async () => {
  i18n.activate('de')
  const shell = await renderAsync(<ExploreInterestsCard />, {wrapper: Wrapper})
  expect(shell.queryByText('Animals')).toBeNull()
  mockPrefs = {interests: {tags: ['animals', 'books']}}
  await shell.rerenderAsync(<ExploreInterestsCard />)
  expect(shell.getByText('Tiere')).toBeTruthy()
  expect(shell.getByText('Bücher')).toBeTruthy()
})
