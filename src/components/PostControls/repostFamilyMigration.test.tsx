import {type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as PortUtil from './PostControlUtils'
import * as Port from './RepostButton'

const mockEvents: string[] = []
const mockActions: Record<string, unknown>[] = []
const mockOuter: Record<string, unknown>[] = []
const mockPost: Record<string, unknown>[] = []
let mockPending: (() => unknown) | undefined
const mockCloseResult = {closed: true}
const mockControl = {
  open: () => {
    mockEvents.push('open')
    return 'open-result'
  },
  close: (fn?: () => unknown) => {
    mockEvents.push('close')
    mockPending = fn
    return mockCloseResult
  },
}
const mockHaptics = {confirm: () => mockEvents.push('confirm')}
const mockTheme = {
  palette: {positive_500: 'green', primary_500: 'blue'},
  atoms: {text_contrast_low: {color: 'grey'}},
}
const mockAtoms = {
  gap_xl: {gap: 20},
  gap_xs: {gap: 4},
  justify_start: {justifyContent: 'start'},
  px_md: {padding: 8},
  gap_sm: {gap: 6},
  font_semi_bold: {fontWeight: 600},
  text_xl: {fontSize: 24},
}
const mockQuoteRecord = jest.fn()
const mockAuth = (cb: () => unknown) => {
  mockEvents.push('auth')
  return cb()
}
jest.mock('#/env', () => ({IS_IPAD: false}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/state/session', () => ({
  useRequireAuth: () => mockAuth,
  useSession: () => ({hasSession: true}),
}))
jest.mock('#/features/postImage/useCanSharePostImage', () => ({
  getQuotedRecord: (p: unknown) => mockQuoteRecord(p),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  useDialogContext: () => mockControl,
  Outer: (props: Record<string, unknown>) => {
    mockOuter.push(props)
    return props.children
  },
  Handle: () => null,
  ScrollableInner: (props: Record<string, unknown>) => props.children,
}))
jest.mock('#/components/Dialog/DialogPresentation', () => ({
  OuterView$make: jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  ).Outer,
}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {
    HandleView$make: dialog.Handle,
    ScrollableInnerView$make: dialog.ScrollableInner,
  }
})

jest.mock('#/components/PostControls/PostControlButton', () => {
  const Button = (props: Record<string, unknown>) => {
    mockPost.push(props)
    return props.children
  }
  return {
    PostControlButton: Button,
    make: Button,
    PostControlButtonIcon: () => null,
    PostControlButtonText: (props: Record<string, unknown>) => props.children,
  }
})
jest.mock('#/components/Button', () => {
  const ButtonText = (props: Record<string, unknown>) => props.children
  return {
    Button: (props: Record<string, unknown>) => {
      mockActions.push(props)
      return props.children
    },
    ButtonText,
    Text$make: ButtonText,
  }
})
jest.mock('#/components/Typography', () => {
  const Text = (props: Record<string, unknown>) => props.children
  return {Text, make: Text}
})
jest.mock('#/components/icons/SvgIconRepost', () => ({
  Repost_Stroke2_Corner3_Rounded: () => null,
  Repost_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconQuote', () => ({
  CloseQuote_Stroke2_Corner1_Rounded: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const reset = () => {
  mockEvents.length = 0
  mockActions.length = 0
  mockPost.length = 0
  mockOuter.length = 0
  mockPending = undefined
}
const props = {
  onRepost: () => {
    mockEvents.push('repost')
    return 'repost-result'
  },
  onQuote: () => {
    mockEvents.push('quote')
    return 'quote-result'
  },
}
test('localized native repost dialog keeps auth, haptics, and queued close actions', () => {
  reset()
  i18n.activate('de')
  const p = {
    ...props,
    isReposted: false,
    embeddingDisabled: false,
    repostCount: 2,
    big: true,
  }
  const screen = render(
    <I18nProvider i18n={i18n}>
      <Port.RepostButton {...p} />
    </I18nProvider>,
  )
  const post = mockPost.at(-1)!
  const outer = mockOuter.at(-1)!
  const [repost, quote, cancel] = mockActions
  // Assert actual provider output without adding a test call to the message catalog.
  expect(post.label).toBe('Reposten (2 Reposts)')
  expect(outer.nativeOptions).toEqual({preventExpansion: true})
  const invoke = (a: Record<string, unknown>, key = 'onPress') =>
    (a[key] as () => unknown)()
  expect(invoke(post)).toBe('open-result')
  expect(invoke(post, 'onLongPress')).toBeUndefined()
  expect(mockEvents).toEqual(['auth', 'open', 'auth', 'quote'])
  mockEvents.length = 0
  expect(invoke(repost)).toBeUndefined()
  expect(mockEvents).toEqual(['confirm', 'close'])
  expect(mockPending?.()).toBeUndefined()
  expect(mockEvents).toEqual(['confirm', 'close', 'repost'])
  mockEvents.length = 0
  expect(invoke(quote)).toBeUndefined()
  expect(mockEvents).toEqual(['confirm', 'close'])
  expect(mockPending?.()).toBeUndefined()
  expect(mockEvents).toEqual(['confirm', 'close', 'quote'])
  expect(invoke(cancel)).toBe(mockCloseResult)
  screen.unmount()
  i18n.activate('en')
})
test('compact counters truncate, and quote classification visits both sources eagerly', () => {
  const wrapper = ({children}: {children: ReactNode}) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
  const hook = renderHook(PortUtil.useFormatPostStatCount, {wrapper})
  expect(hook.result.current(12999)).toBe('12K')
  expect(hook.result.current(1234.99)).toBe('1.2K')
  const before = hook.result.current
  hook.rerender(undefined)
  expect(hook.result.current).toBe(before)
  hook.unmount()
  const traces: string[] = []
  const post = {
    get author() {
      traces.push('author')
      return {
        get labels() {
          traces.push('direct labels')
          return [{val: '!no-unauthenticated'}]
        },
      }
    },
  }
  mockQuoteRecord.mockImplementation(() => {
    traces.push('quote')
    return {
      get author() {
        traces.push('quote author')
        return {
          get labels() {
            traces.push('quote labels')
            return []
          },
        }
      },
    }
  })
  expect(PortUtil.isPostLoggedInOnly(post as never)).toBe(true)
  expect(traces).toEqual(['author', 'quote', 'quote author', 'direct labels'])
})
