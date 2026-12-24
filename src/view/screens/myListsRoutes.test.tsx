import {type PropsWithChildren, type ReactElement} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ListsScreen} from './ListsScreen'
import {ModerationModlistsScreen} from './ModerationModlists'

type P = Record<string, unknown>
type ButtonProps = PropsWithChildren<{
  testID: string
  label: string
  color: string
  variant?: string
  size: string
  onPress: () => void
}>
type EditorProps = {
  purpose: string
  control: unknown
  onSave: (uri: string) => void
}
type VerificationOptions = {instructions: ReactElement[]}
const mockTrace: unknown[][] = []
const mockOpen = jest.fn(() => mockTrace.push(['open']))
const mockControl = {open: mockOpen}
const mockNavigate = jest.fn((...args: unknown[]) =>
  mockTrace.push(['navigate', ...args]),
)
const mockNavigation = {navigate: mockNavigate}
const mockButton = jest.fn((_p: ButtonProps) => {})
const mockScreen = jest.fn((_p: P) => {})
const mockEditor = jest.fn((_p: EditorProps) => {})
const mockMyLists = jest.fn((_p: {filter: string; style: unknown}) => {})
const mockVerify = jest.fn((_cb: () => void, _opts: VerificationOptions) => {})
const mockFlexGrow = {flexGrow: 1}
let mockVerified = false
jest.mock('#/alf', () => ({
  get atoms() {
    return {flex_grow: mockFlexGrow}
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/lib/hooks/useRequireEmailVerification', () => ({
  useRequireEmailVerification:
    () => (cb: () => void, opts: VerificationOptions) => {
      mockVerify(cb, opts)
      return () => {
        if (mockVerified) cb()
        else mockTrace.push(['verify'])
      }
    },
}))
jest.mock('#/components/Layout', () => ({
  Screen: (p: PropsWithChildren<P>) => {
    mockScreen(p)
    return <MockView>{p.children}</MockView>
  },
  Header: {
    Outer: (p: PropsWithChildren) => <MockView>{p.children}</MockView>,
    BackButton: () => <MockText>back</MockText>,
    Content: (p: PropsWithChildren) => <MockView>{p.children}</MockView>,
    TitleText: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps) => {
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonIcon: () => <MockText>icon</MockText>,
  ButtonText: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/view/com/lists/MyLists', () => {
  const component = (p: {filter: string; style: unknown}) => {
    'use no memo'
    mockMyLists(p)
    return null
  }
  return {MyLists: component, make: component}
})
jest.mock('#/components/dialogs/lists/CreateOrEditListDialog', () => {
  const component = (p: EditorProps) => {
    'use no memo'
    mockEditor(p)
    return null
  }
  return {CreateOrEditListDialog: component, make: component}
})
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusLarge_Stroke2_Corner0_Rounded: () => null,
}))

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockVerified = false
  i18n.load({en, de})
  i18n.activate('en')
})

test.each([
  {
    renderScreen: () => (
      <ListsScreen {...({} as Parameters<typeof ListsScreen>[0])} />
    ),
    screenID: 'listsScreen',
    buttonID: 'newUserListBtn',
    title: 'Lists',
    key: 'lists',
    filter: 'curate',
    purpose: 'curatelist',
    variant: undefined,
  },
  {
    renderScreen: () => (
      <ModerationModlistsScreen
        {...({} as Parameters<typeof ModerationModlistsScreen>[0])}
      />
    ),
    screenID: 'moderationModlistsScreen',
    buttonID: 'newModListBtn',
    title: 'Moderation Lists',
    key: 'modlist',
    filter: 'mod',
    purpose: 'modlist',
    variant: 'solid',
  },
])(
  '$title retains exact email gate, route identity, dialog and navigation behavior',
  async ({
    renderScreen,
    screenID,
    buttonID,
    title,
    key,
    filter,
    purpose,
    variant,
  }) => {
    const rendered = await renderAsync(
      <I18nProvider i18n={i18n}>{renderScreen()}</I18nProvider>,
    )
    expect(mockScreen.mock.lastCall?.[0].testID).toBe(screenID)
    expect(rendered.getByText(title)).toBeTruthy()
    const p = mockButton.mock.lastCall![0]
    expect(p).toMatchObject({
      testID: buttonID,
      label: 'New list',
      color: 'secondary',
      size: 'small',
    })
    expect(p.variant).toBe(variant)
    expect(mockMyLists.mock.lastCall?.[0]).toEqual({
      filter,
      style: mockFlexGrow,
    })
    expect(mockMyLists.mock.lastCall?.[0].style).toBe(mockFlexGrow)
    expect(mockEditor.mock.lastCall?.[0]).toMatchObject({
      control: mockControl,
      purpose: 'app.bsky.graph.defs#' + purpose,
    })
    const opts = mockVerify.mock.lastCall![1]
    expect(opts.instructions).toHaveLength(1)
    expect(opts.instructions[0]?.key).toBe(key)
    const prompt = await renderAsync(
      <I18nProvider i18n={i18n}>
        <MockText>{opts.instructions[0]}</MockText>
      </I18nProvider>,
    )
    expect(
      prompt.getByText(
        'Before creating a list, you must first verify your email.',
      ),
    ).toBeTruthy()
    p.onPress()
    expect(mockTrace).toEqual([['verify']])
    mockVerified = true
    p.onPress()
    expect(mockTrace).toEqual([['verify'], ['open']])
    const onSave = mockEditor.mock.lastCall![0].onSave
    onSave('at://did:plc:a/app.bsky.graph.list/list123')
    expect(mockNavigate).toHaveBeenLastCalledWith('ProfileList', {
      name: 'did:plc:a',
      rkey: 'list123',
    })
    onSave('malformed uri')
    expect(mockNavigate).toHaveBeenCalledTimes(1)
    mockNavigate.mockImplementationOnce(() => {
      // oxlint-disable-next-line typescript/only-throw-error -- The original route catch ignores native arbitrary JS throws.
      throw Symbol('navigation failure')
    })
    expect(() =>
      onSave('at://did:plc:a/app.bsky.graph.list/list124'),
    ).not.toThrow()
    await prompt.unmountAsync()
    await rendered.unmountAsync()
  },
)
