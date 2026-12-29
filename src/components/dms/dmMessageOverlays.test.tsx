import {
  createContext as mockCreateContext,
  useContext as mockUseContext,
  useEffect as mockUseEffect,
  useRef as mockUseRef,
} from 'react'
import {LayoutAnimation, Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type chat} from '#/lexicons'
import type * as bsky from '#/types/bsky'
import {MessageOverlays, useMessageDialogs} from './MessageOverlays'

const mockEvents: unknown[] = []
const control = (id: string) => ({
  id,
  ref: {current: null},
  open: () => mockEvents.push(['open', id]),
  close: jest.fn(),
})
const mockControls = ['delete', 'report', 'after', 'reactions'].map(control)
let mockPromptCount = 0
const mockQuery = {}
const mockCache = jest.fn((...args: unknown[]) =>
  mockEvents.push(['cache', ...args]),
)
let mockPromise = () => Promise.resolve<unknown>(undefined)
const mockDelete = jest.fn(function (this: unknown, id: string) {
  mockEvents.push(['delete', this, id])
  return mockPromise()
})
type Message = chat.bsky.convo.defs.MessageView
const message: Message = {
  id: 'm',
  rev: 'r',
  sender: {did: 'did:plc:other'},
  text: 'hello',
  sentAt: '2026-01-01T12:00:00Z',
}
const profile: bsky.profile.AnyProfileView = {
  did: 'did:plc:other',
  handle: 'other.test',
}
type item = {type: string; message: Message}
const mockConvo = {
  convo: {view: {id: 'conversation'}},
  items: [] as item[],
  relatedProfiles: new Map([[profile.did, profile]]),
  deleteMessage: mockDelete,
}
const mockConvoContext = mockCreateContext(mockConvo)
type Props = {control: unknown; onClose: () => void}
type ReportProps = Props & {subject: unknown; onAfterSubmit: () => void}
type AfterProps = Props & {currentScreen: string; params: unknown}
type ReactionProps = Props & {relatedProfiles: unknown; message: Message}
type PromptProps = Props & {
  onConfirm: () => void
  title: string
  description: string
  confirmButtonCta: string
  confirmButtonColor: string
}
const mockReport = jest.fn((_props: ReportProps) => {})
const mockAfter = jest.fn((_props: AfterProps) => {})
const mockReactions = jest.fn((_props: ReactionProps) => {})
const mockBasic = jest.fn((_props: PromptProps) => {})
const mockToast = jest.fn((text: string) => mockEvents.push(['toast', text]))
jest.mock('#/state/messages/convo/convoProvider', () => ({
  useConvoActive: () => mockUseContext(mockConvoContext),
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/state/queries/unstableProfileCache', () => ({
  unstableCacheProfileView: (...args: unknown[]) => mockCache(...args),
}))
jest.mock('#/components/Toast', () => ({
  show: (text: string) => mockToast(text),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControls[3],
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => {
    const ref = mockUseRef<(typeof mockControls)[number] | null>(null)
    if (ref.current === null) ref.current = mockControls[mockPromptCount++]
    return ref.current
  },
  Basic: (props: PromptProps) => {
    mockBasic(props)
    return null
  },
}))
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    ReportDialog: (props: ReportProps) => {
      mockReport(props)
      return null
    },
  }
  return {...mock, make: mock.ReportDialog}
})
jest.mock('#/components/dms/AfterReportDialog', () => ({
  AfterReportDialog: (props: AfterProps) => {
    mockAfter(props)
    mockUseEffect(() => {
      mockEvents.push(['mount', 'after'])
    }, [])
    return null
  },
}))
jest.mock('#/components/dms/ReactionsDialog', () => ({
  ReactionsDialog: (props: ReactionProps) => {
    mockReactions(props)
    mockUseEffect(() => {
      mockEvents.push(['mount', 'reactions'])
    }, [])
    return null
  },
}))
let context: ReturnType<typeof useMessageDialogs>
function Probe() {
  const value = useMessageDialogs()
  mockUseEffect(() => {
    context = value
  }, [value])
  return <MockText>consumer</MockText>
}
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const expectedTranslation = i18n._.bind(i18n)
const App = ({convo = mockConvo}: {convo?: typeof mockConvo}) => (
  <mockConvoContext.Provider value={convo}>
    <I18nProvider i18n={i18n}>
      <MessageOverlays>
        <Probe />
      </MessageOverlays>
    </I18nProvider>
  </mockConvoContext.Provider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockPromptCount = 0
  mockConvo.items = []
  mockPromise = () => Promise.resolve()
  i18n.activate('en')
  jest.spyOn(LayoutAnimation, 'configureNext').mockImplementation(() => {
    mockEvents.push(['layout'])
  })
})
afterEach(() => jest.restoreAllMocks())

it('opens mounted report and delete controls immediately; opens conditional dialogs after mounting and follows live message identity', async () => {
  const r = await renderAsync(<App />)
  const first = context
  expect(mockReport.mock.calls.at(-1)![0].subject).toBeUndefined()
  act(() => context.openReportMessage(message, profile))
  expect(mockEvents).toEqual([['open', 'report']])
  expect(mockReport.mock.calls.at(-1)![0].subject).toEqual({
    view: 'message',
    convoId: 'conversation',
    message,
  })
  expect(
    (mockReport.mock.calls.at(-1)![0].subject as {message: Message}).message,
  ).toBe(message)
  act(() => mockReport.mock.calls.at(-1)![0].onAfterSubmit())
  expect(mockEvents.slice(1)).toEqual([
    ['cache', mockQuery, profile],
    ['mount', 'after'],
    ['open', 'after'],
  ])
  expect(mockAfter.mock.calls.at(-1)![0]).toMatchObject({
    currentScreen: 'conversation',
    params: {convoId: 'conversation', did: profile.did},
  })
  act(() => mockAfter.mock.calls.at(-1)![0].onClose())
  act(() => mockReport.mock.calls.at(-1)![0].onClose())
  expect(mockReport.mock.calls.at(-1)![0].subject).toBeUndefined()
  act(() => context.openReactions(message))
  expect(mockEvents.slice(-2)).toEqual([
    ['mount', 'reactions'],
    ['open', 'reactions'],
  ])
  expect(mockReactions.mock.calls.at(-1)![0].message).toBe(message)
  expect(mockReactions.mock.calls.at(-1)![0].relatedProfiles).toBe(
    mockConvo.relatedProfiles,
  )
  const live = {...message, text: 'updated'}
  mockConvo.items = [
    {type: 'other', message},
    {type: 'pending-message', message: live},
  ]
  await r.rerenderAsync(<App convo={{...mockConvo}} />)
  expect(mockReactions.mock.calls.at(-1)![0].message).toBe(live)
  expect(context).toBe(first)
  mockConvo.items = []
  await r.rerenderAsync(<App convo={{...mockConvo}} />)
  expect(mockReactions.mock.calls.at(-1)![0].message).toBe(message)
  act(() => mockReactions.mock.calls.at(-1)![0].onClose())
  expect(
    mockEvents.filter(
      v => Array.isArray(v) && v[0] === 'open' && v[1] === 'reactions',
    ),
  ).toHaveLength(1)
  await r.unmountAsync()
})

it('preserves delete promise receiver, layout, immediate undefined and translated success/failure order', async () => {
  for (const locale of ['en', 'de']) {
    i18n.activate(locale)
    mockPromptCount = 0
    const r = await renderAsync(<App />)
    for (const fails of [false, true]) {
      mockEvents.length = 0
      const reason = new Error('original')
      mockPromise = () => (fails ? Promise.reject(reason) : Promise.resolve())
      act(() => context.openDeleteMessage(message))
      const callback = mockBasic.mock.calls.at(-1)![0].onConfirm
      expect(callback()).toBeUndefined()
      expect(mockEvents).toEqual([
        ['open', 'delete'],
        ['layout'],
        ['delete', mockConvo, message.id],
      ])
      await act(async () => {
        await Promise.resolve()
      })
      expect(mockEvents.at(-1)).toEqual([
        'toast',
        expectedTranslation(fails ? 'DRNLR9' : 'CVz5nt'),
      ])
      act(() => mockBasic.mock.calls.at(-1)![0].onClose())
      mockEvents.length = 0
      expect(mockBasic.mock.calls.at(-1)![0].onConfirm()).toBeUndefined()
      expect(mockEvents).toEqual([])
    }
    await r.unmountAsync()
  }
})
