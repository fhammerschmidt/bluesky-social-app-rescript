import {type ComponentProps, type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {make as ListChoices} from './PostInteractionListChoices'

jest.mock('#/alf', () => ({atoms: {}}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => ({})}))
jest.mock('#/components/forms/Toggle/Panel', () => ({
  make: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Text$make: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Icon$make: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronTop_Stroke2_Corner0_Rounded: () => null,
  ChevronBottom_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({make: () => null}))

it('keeps the rich selected-list plural and pending/error/empty precedence', () => {
  const i18n = setupI18n({locale: 'en', messages: {en: messages}})
  const haptics = {
    tap: jest.fn(),
    confirm: jest.fn(),
    longPress: jest.fn(),
    toggle: jest.fn(),
    selection: jest.fn(),
    threshold: jest.fn(),
    dragStart: jest.fn(),
    success: jest.fn(),
    error: jest.fn(),
    platform: jest.fn(),
  }
  const props: ComponentProps<typeof ListChoices> = {
    showLists: true,
    numberOfListsSelected: 3,
    lists: undefined,
    isListsPending: true,
    isListsError: true,
    translate: i18n._.bind(i18n),
    haptics,
    setShowLists: jest.fn(),
  }
  const renderChoices = (next: typeof props) => (
    <I18nProvider i18n={i18n}>
      <ListChoices {...next} />
    </I18nProvider>
  )
  const view = render(renderChoices(props))
  expect(view.getByText('Select from your lists (3 selected)')).toBeTruthy()
  expect(view.getByText('Loading lists...')).toBeTruthy()
  view.rerender(renderChoices({...props, isListsPending: false}))
  expect(
    view.getByText('An error occurred while loading your lists :/'),
  ).toBeTruthy()
  view.rerender(
    renderChoices({
      ...props,
      isListsPending: false,
      isListsError: false,
      lists: [],
    }),
  )
  expect(view.getByText("You don't have any lists yet.")).toBeTruthy()
})
