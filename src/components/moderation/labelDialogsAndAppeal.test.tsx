import {type ComponentType, type ReactNode} from 'react'
import {XrpcResponseError} from '@atproto/lex'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, render, screen, waitFor} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type DialogOuterProps, useDialogControl} from '#/components/Dialog'
import {type com, tools} from '#/lexicons'
import {AppealForm} from './AppealForm'
import {LabelsOnMe} from './LabelsOnMe'
import {LabelsOnMeDialog, useLabelsOnMeDialogControl} from './LabelsOnMeDialog'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockClose = jest.fn()
const mockOpen = jest.fn()
const mockToast = jest.fn()
const mockError = jest.fn<void, [string, {message: unknown}]>()
type Call = (
  method: unknown,
  params: unknown,
  options: unknown,
) => Promise<unknown>
const mockCall = jest.fn<ReturnType<Call>, Parameters<Call>>()
const mockProxy = {
  call: function (
    this: unknown,
    method: unknown,
    params: unknown,
    options: unknown,
  ) {
    expect(this).toBe(mockProxy)
    return mockCall(method, params, options)
  },
}
const mockUseProxy = jest.fn((_src: string) => mockProxy)
const mockTimeDiff = jest.fn((_now: unknown, _exp: unknown) => 'three days')
const mockLabeler = {creator: {did: 'did:plc:labels', handle: 'labels.test'}}
let mockAccount: {did: string} | null | undefined
let mockHasLabeler = true
let mockGtMobile = true
let mockAndroid = false
const mockControl = {open: mockOpen, close: mockClose}
const control = mockControl as unknown as DialogOuterProps['control']
const owner = 'did:plc:owner',
  labeler = 'did:plc:labels'
const uri = 'at://did:plc:owner/app.bsky.feed.post/abc'
const cid = 'bafyreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku'
const indexedAt = '2020-01-01T00:00:00Z'
function rawLabel(
  val: string,
  src: com.atproto.label.defs.Label['src'] = labeler,
  labelUri: com.atproto.label.defs.Label['uri'] = uri,
): com.atproto.label.defs.Label {
  return {val, src, uri: labelUri, cts: indexedAt}
}
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(
      View,
      {testID: typeof props.testID === 'string' ? props.testID : kind},
      props.children,
    )
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: '#123'},
      text_contrast_medium: {color: '#345'},
      bg_contrast_25: {backgroundColor: '#456'},
    },
  }),
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  useLabelerProxyClient: (src: string) => mockUseProxy(src),
}))
jest.mock('#/lib/moderation/useLabelInfo', () => ({
  useLabelInfo: (label: com.atproto.label.defs.Label) => {
    mockCapture('info', {label})
    return {
      labeler: mockHasLabeler ? mockLabeler : undefined,
      strings: {name: label.val, description: 'Description: ' + label.val},
    }
  },
}))
jest.mock('#/lib/hooks/useTimeAgo', () => ({useGetTimeAgo: () => mockTimeDiff}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: {did: string; handle: string}) => {
    mockCapture('profile', {profile: p})
    return '/profile/' + (p.handle || p.did)
  },
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: {message: unknown}) =>
      mockError(message, details),
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Dialog', () => ({
  Outer: mockComponent('outer'),
  Handle: mockComponent('handle'),
  Close: mockComponent('close'),
  ScrollableInner: mockComponent('scroll'),
  Input: mockComponent('input'),
  useDialogControl: () => mockControl,
}))
jest.mock('#/components/Button', () => ({
  Button: mockComponent('button'),
  ButtonIcon: mockComponent('button-icon'),
  ButtonText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: (props: Captured) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
    mockCapture('admonition', props)
    return createElement(Text, {testID: 'admonition'}, props.children)
  },
}))
jest.mock('#/components/Link', () => ({InlineLinkText: mockComponent('link')}))
jest.mock('#/components/Loader', () => ({Loader: mockComponent('spinner')}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: mockComponent('circle-info'),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Divider', () => ({
  make: mockComponent('divider'),
  Divider: mockComponent('divider'),
}))
jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return mockAndroid
  },
}))
function captured(
  kind: string,
  predicate: (props: Captured) => boolean = () => true,
) {
  const found = mockCapture.mock.calls
    .filter(([name, props]) => name === kind && predicate(props))
    .at(-1)
  expect(found).toBeDefined()
  return found![1]
}
function press(label: string) {
  act(() => {
    ;(
      captured('button', props => props.label === label).onPress as () => void
    )()
  })
}
async function pressAsync(label: string) {
  await act(async () => {
    ;(
      captured('button', props => props.label === label).onPress as () => void
    )()
    await new Promise<void>(resolve => setTimeout(resolve, 0))
  })
}
let client: QueryClient
function context(children: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockCall.mockReset()
  mockCall.mockResolvedValue(undefined)
  mockAccount = {did: owner}
  mockHasLabeler = true
  mockGtMobile = true
  mockAndroid = false
  i18n.loadAndActivate({locale: 'en', messages: {}})
  client = new QueryClient({defaultOptions: {mutations: {retry: false}}})
})
afterEach(() => client.clear())
describe('labels dialog', () => {
  const Dialog = LabelsOnMeDialog,
    hook = useLabelsOnMeDialogControl
  test('shared hook identity, self-label gating, exact raw appeal state and back flow', () => {
    expect(hook).toBe(useDialogControl)
    const self = rawLabel('self', owner),
      account = rawLabel('account', labeler, owner)
    const external = {
      ...rawLabel('external'),
      exp: '2028-01-01T00:00:00Z' as const,
    }
    render(
      context(
        <Dialog
          control={control}
          labels={[self, account, external]}
          type="content"
        />,
      ),
    )
    expect(screen.getByText('Labels applied to this post')).toBeTruthy()
    expect(
      screen.getByText(
        'You may appeal non-self labels if you feel they were placed in error.',
      ),
    ).toBeTruthy()
    expect(screen.getByText('This label was applied by you.')).toBeTruthy()
    expect(
      screen.getByText(
        'This label was applied to the entire user account and will appear on all posts.',
      ),
    ).toBeTruthy()
    expect(screen.getByText('Expires in three days')).toBeTruthy()
    expect(mockTimeDiff.mock.calls.at(-1)?.slice(0, 2)).toEqual([
      expect.any(Number),
      external.exp,
    ])
    const buttons = mockCapture.mock.calls.filter(
      ([name, props]) => name === 'button' && props.label === 'Appeal',
    )
    expect(buttons).toHaveLength(2)
    expect(captured('profile').profile).toBe(mockLabeler.creator)
    press('Appeal')
    expect(screen.getByText('Appeal "external" label')).toBeTruthy()
    expect(captured('info').label).toBe(external)
    expect(mockUseProxy).toHaveBeenCalledWith(labeler)
    press('Back')
    expect(screen.getByText('Labels applied to this post')).toBeTruthy()
  })
})
describe('account labels', () => {
  const Labels = LabelsOnMe
  test('uses the independent German provider for plural account count', () => {
    const local = setupI18n({locale: 'de', messages: {de}})
    const translate = local._.bind(local)
    const expected = translate('WQ13Z1', {0: 1})
    expect(expected).not.toBe('1 account label')
    render(
      <I18nProvider i18n={local}>
        <QueryClientProvider client={client}>
          <Labels labels={[rawLabel('visible')]} />
        </QueryClientProvider>
      </I18nProvider>,
    )
    expect(screen.getByText(expected)).toBeTruthy()
  })
  test('filter own bot and system labels, keep raw external label and correct count/open control', () => {
    const external = rawLabel('visible'),
      selfBot = rawLabel('bot', owner),
      system = rawLabel('!hide')
    const result = render(
      context(<Labels labels={[external, selfBot, system]} size="large" />),
    )
    expect(screen.getByText('1 account label')).toBeTruthy()
    expect(captured('info').label).toBe(external)
    press('View information about these labels')
    expect(mockOpen).toHaveBeenCalledTimes(1)
    result.rerender(context(<Labels labels={[selfBot, system]} />))
    expect(result.toJSON()).toBeNull()
  })
})
describe('appeal', () => {
  const Form = AppealForm
  test('record appeal sends exact raw method, label action, ref, reason and service; pending then close/toast', async () => {
    const label = {...rawLabel('sample'), cid}
    let resolve!: (value: unknown) => void
    mockCall.mockImplementationOnce(
      () =>
        new Promise(r => {
          resolve = r
        }),
    )
    const onPressBack = jest.fn()
    render(
      context(
        <Form label={label} control={control} onPressBack={onPressBack} />,
      ),
    )
    expect(captured('profile').profile).toBe(mockLabeler.creator)
    const input = captured('input')
    expect(input).toMatchObject({
      label: 'Text input field',
      autoFocus: true,
      numberOfLines: 3,
      multiline: true,
      maxLength: 300,
    })
    act(() => {
      ;(input.onChangeText as (s: string) => void)('Please review')
    })
    await pressAsync('Submit')
    await waitFor(() =>
      expect(mockCall).toHaveBeenCalledWith(
        tools.ozone.inbox.appealActionedSubject,
        {
          action: {
            $type: 'tools.ozone.inbox.appealActionedSubject#labelRef',
            val: label.val,
          },
          subject: {$type: 'com.atproto.repo.strongRef', uri, cid},
          reason: 'Please review',
        },
        {service: labeler + '#atproto_labeler'},
      ),
    )
    await waitFor(() => expect(captured('button-icon').icon).toBeDefined())
    await act(async () => {
      resolve(undefined)
      await Promise.resolve()
    })
    await waitFor(() =>
      expect(mockToast).toHaveBeenCalledWith('Appeal submitted'),
    )
    expect(mockClose).toHaveBeenCalledTimes(1)
    expect(mockClose.mock.invocationCallOrder[0]).toBeLessThan(
      mockToast.mock.invocationCallOrder[0],
    )
    press('Back')
    expect(onPressBack).toHaveBeenCalledTimes(1)
  })
  test('account appeal and exact method-scoped AlreadyAppealed vs arbitrary rejection identity', async () => {
    mockHasLabeler = false
    const label = rawLabel('account', labeler, owner)
    const err = new XrpcResponseError(
      tools.ozone.inbox.appealActionedSubject.main,
      new Response(null, {status: 400}),
      {encoding: 'application/json', body: {error: 'AlreadyAppealed'}},
    )
    mockCall.mockRejectedValueOnce(err)
    render(
      context(<Form label={label} control={control} onPressBack={() => {}} />),
    )
    expect(captured('profile').profile).toEqual({did: labeler, handle: ''})
    await pressAsync('Submit')
    await waitFor(() =>
      expect(
        screen.getByText(
          "You've already appealed this label and it's being reviewed by our moderation team.",
        ),
      ).toBeTruthy(),
    )
    expect(mockCall).toHaveBeenCalledWith(
      tools.ozone.inbox.appealActionedSubject,
      {
        action: {
          $type: 'tools.ozone.inbox.appealActionedSubject#labelRef',
          val: label.val,
        },
        subject: {$type: 'com.atproto.admin.defs#repoRef', did: owner},
        reason: '',
      },
      {service: labeler + '#atproto_labeler'},
    )
    expect(mockError).toHaveBeenCalledWith('Failed to submit label appeal', {
      message: err,
    })
    expect(mockError.mock.calls.at(-1)?.[1].message).toBe(err)
    expect(mockClose).not.toHaveBeenCalled()
    const rejection = {opaque: Symbol('raw rejection')}
    mockCall.mockRejectedValueOnce(rejection)
    await pressAsync('Submit')
    await waitFor(() =>
      expect(
        screen.getByText('Failed to submit appeal, please try again.'),
      ).toBeTruthy(),
    )
    expect(mockError.mock.calls.at(-1)?.[1].message).toBe(rejection)
  })
})
