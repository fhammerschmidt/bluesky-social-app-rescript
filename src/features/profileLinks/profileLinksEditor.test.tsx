import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type LinkFormDialog} from './components/LinkFormDialog'
import {ProfileLinksEditor} from './components/ProfileLinksEditor'
import {type SortablePillsProps} from './components/SortablePills/types'
import {type ProfileLink} from './profileLinkTypes'

const mockForm = jest.fn((_props: Parameters<typeof LinkFormDialog>[0]) => {})
const mockSortable = jest.fn((_props: SortablePillsProps) => {})
const mockOpen = jest.fn()
const mockControl = {open: mockOpen}
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockPill = jest.fn((_props: Record<string, unknown>) => {})
jest.mock('#/alf', () => ({
  useTheme: () => ({palette: {contrast_600: '#666'}}),
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/forms/TextField', () => ({
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusSmall_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...props
  }: PropsWithChildren<{
    testID?: string
    label?: string
    onPress?: () => void
  }>) => {
    'use no memo'
    mockButton(props)
    return (
      <MockPressable
        testID={props.testID}
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {children}
      </MockPressable>
    )
  },
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('./components/LinkPill', () => {
  const Pill = (props: Record<string, unknown>) => {
    'use no memo'
    mockPill(props)
    return (
      <MockText>{typeof props.label === 'string' ? props.label : ''}</MockText>
    )
  }
  return {
    ProfileLinkPill: Pill,
    make: Pill,
    linkLabel: (link: ProfileLink) => link.title || link.url,
  }
})
jest.mock('./components/SortablePills', () => {
  const Sortable = (props: SortablePillsProps) => {
    'use no memo'
    mockSortable(props)
    return (
      <MockView>
        {props.items.map(item => (
          <MockView key={item.key}>
            {item.node}
            {item.ghost}
          </MockView>
        ))}
        {props.trailing}
      </MockView>
    )
  }
  return {SortablePills: Sortable, make: Sortable}
})
jest.mock('./components/LinkFormDialog', () => {
  const Form = (props: Parameters<typeof LinkFormDialog>[0]) => {
    'use no memo'
    mockForm(props)
    return null
  }
  return {LinkFormDialog: Form, make: Form}
})
const links: ProfileLink[] = [
  {url: 'https://example.test/a', title: 'A'},
  {url: 'https://example.test/b', title: 'B'},
  {url: 'https://example.test/c', title: 'C'},
]
const saved: ProfileLink = {url: 'https://example.test/d', title: 'D'}
async function cases(C: typeof ProfileLinksEditor, locale: 'en' | 'de') {
  jest.clearAllMocks()
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const onChange = jest.fn((_links: ProfileLink[]) => {})
  const onDragStateChange = jest.fn((_dragging: boolean) => {})
  const wrap = (entries = links) => (
    <I18nProvider i18n={i18n}>
      <C
        did="did:plc:a"
        links={entries}
        onChange={onChange}
        onDragStateChange={onDragStateChange}
      />
    </I18nProvider>
  )
  const tree = await renderAsync(wrap())
  const first = mockSortable.mock.lastCall![0]
  expect(first.onDragStateChange).toBe(onDragStateChange)
  expect(first.items.map(item => item.label)).toEqual(['A', 'B', 'C'])
  const form = () => mockForm.mock.lastCall![0]
  expect(form().link).toBeNull()
  expect(form().existingUrls).toEqual(links.map(l => l.url))
  expect(form().onRemove).toBeUndefined()
  expect(form().control).toBe(mockControl)
  act(() => form().onSave(saved))
  expect(onChange.mock.lastCall?.[0]).toEqual([...links, saved])
  const pill = mockPill.mock.calls.filter(
    ([p]) => p.testID === 'profileLinkEditorPill',
  )[1][0]
  const actions = pill.a11yActions as {
    accessibilityActions: {name: string; label: string}[]
    onAccessibilityAction: (e: {nativeEvent: {actionName: string}}) => void
  }
  expect(actions.accessibilityActions.map(a => a.name)).toEqual([
    'moveEarlier',
    'moveLater',
  ])
  act(() =>
    actions.onAccessibilityAction({nativeEvent: {actionName: 'moveEarlier'}}),
  )
  expect(onChange.mock.lastCall?.[0]).toEqual([links[1], links[0], links[2]])
  act(() =>
    actions.onAccessibilityAction({nativeEvent: {actionName: 'moveLater'}}),
  )
  expect(onChange.mock.lastCall?.[0]).toEqual([links[0], links[2], links[1]])
  act(() =>
    first.onReorder([
      first.items[2].key,
      first.items[0].key,
      first.items[1].key,
    ]),
  )
  expect(onChange.mock.lastCall?.[0]).toEqual([links[2], links[0], links[1]])
  act(() => (pill.onPress as () => void)())
  expect(mockOpen).toHaveBeenCalledTimes(1)
  expect(form().link).toBe(links[1])
  expect(form().existingUrls).toEqual([links[0].url, links[2].url])
  act(() => form().onSave(saved))
  expect(onChange.mock.lastCall?.[0]).toEqual([links[0], saved, links[2]])
  act(() => form().onRemove?.())
  expect(onChange.mock.lastCall?.[0]).toEqual([links[0], links[2]])
  await tree.rerenderAsync(wrap([links[0]]))
  expect(form().link).toBeUndefined()
  const button = mockButton.mock.lastCall![0]
  act(() => (button.onPress as () => void)())
  expect(mockOpen).toHaveBeenCalledTimes(2)
  expect(form().link).toBeNull()
  await tree.rerenderAsync(
    wrap(
      Array.from({length: 10}, (_, i) => ({url: 'https://example.test/' + i})),
    ),
  )
  expect(mockSortable.mock.lastCall![0].trailing).toBeNull()
  await tree.unmountAsync()
  expect(button.style).toEqual({
    borderStyle: 'dashed',
    borderWidth: 1,
    borderColor: '#666',
    paddingVertical: 5,
    paddingLeft: 9,
    paddingRight: 11,
  })
  expect(button.label).toBe('Add a link')
  expect(pill.label).toBe(locale === 'en' ? 'Edit B' : 'B bearbeiten')
}
test.each(['en', 'de'] as const)(
  'editor preserves ordering, raw form state and callbacks (%s)',
  async locale => {
    await cases(ProfileLinksEditor, locale)
  },
)
