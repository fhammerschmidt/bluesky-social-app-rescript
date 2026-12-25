import {type ComponentType, type ReactNode} from 'react'
import {LABELS, type ModerationCause} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {listUriToHref} from '#/lib/strings/urlHelpers'
import {type DialogOuterProps, useDialogControl} from '#/components/Dialog'
import {type AppModerationCause} from '#/components/Pills'
import {type app, type com} from '#/lexicons'
import {
  ModerationDetailsDialog,
  useModerationDetailsDialogControl,
} from './ModerationDetailsDialog'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockClose = jest.fn()
const mockControl = {close: mockClose, open: jest.fn()}
const control = mockControl as unknown as DialogOuterProps['control']
const mockTimeDiff = jest.fn((_now: unknown, _date: unknown) => 'two hours')
let mockAccount: {did: string} | null | undefined
let mockNative = true
let mockGtPhone = true
let mockSource: string | undefined
let mockSourceDisplayName: string | undefined
function mockComponent(kind: string, text = false): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const Native =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return text
      ? createElement(Native.Text, {testID: kind}, props.children)
      : createElement(Native.View, {testID: kind}, props.children)
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {rounded_md: {borderRadius: 8}},
    {get: (target, key) => Reflect.get(target, key) ?? {[String(key)]: true}},
  ),
  useTheme: () => ({
    atoms: {
      text: {color: '#111'},
      text_contrast_medium: {color: '#345'},
      border_contrast_low: {borderColor: '#123'},
      bg_contrast_25: {backgroundColor: '#456'},
    },
  }),
  useBreakpoints: () => ({gtPhone: mockGtPhone}),
  useGutters: (value: unknown) => {
    mockCapture('gutters', {value})
    return {paddingHorizontal: 9}
  },
  web: (value: unknown) => (mockNative ? undefined : value),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/lib/hooks/useTimeAgo', () => ({useGetTimeAgo: () => mockTimeDiff}))
jest.mock('#/lib/moderation/useModerationCauseDescription', () => ({
  useModerationCauseDescription: (cause: AppModerationCause | undefined) => {
    mockCapture('description', {cause})
    return {
      name: 'Label title',
      description: 'Label description',
      source: mockSource,
      sourceDisplayName: mockSourceDisplayName,
      isSubjectAccount:
        cause?.type === 'label' && cause.label.uri.startsWith('did:'),
    }
  },
}))
jest.mock('#/components/Dialog', () => ({
  Outer: mockComponent('outer'),
  Handle: mockComponent('handle'),
  Close: mockComponent('close'),
  ScrollableInner: mockComponent('scroll'),
  useDialogControl: () => mockControl,
}))
jest.mock('#/components/Button', () => ({
  Button: mockComponent('button'),
  ButtonText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: mockComponent('admonition', true),
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText: mockComponent('link', true),
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: {did: string; handle: string}) => {
    mockCapture('profile', {profile: p})
    return '/profile/' + (p.handle || p.did)
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/moderation/AppealForm', () => {
  const AppealForm = mockComponent('appeal')
  return {AppealForm, make: AppealForm}
})
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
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
const owner = 'did:plc:owner',
  labeler = 'did:plc:labels'
const list = {
  uri: 'at://did:plc:owner/app.bsky.graph.list/abc',
  cid: 'bafyreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku',
  name: 'List title',
  purpose: 'app.bsky.graph.defs#modlist',
} satisfies app.bsky.graph.defs.ListViewBasic
function labelCause(
  uri: com.atproto.label.defs.Label['uri'],
  src: com.atproto.label.defs.Label['src'] = labeler,
): ModerationCause {
  const label = {
    val: 'sample',
    src,
    uri,
    cts: '2020-01-01T00:00:00Z',
    exp: '2028-01-01T00:00:00Z',
  } satisfies com.atproto.label.defs.Label
  return {
    type: 'label',
    source: {type: 'labeler', did: src},
    label,
    labelDef: LABELS.porn,
    target: 'content',
    setting: 'warn',
    behavior: {contentView: 'inform'},
    priority: 7,
    noOverride: false,
  }
}
function wrapped(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockAccount = {did: owner}
  mockNative = true
  mockGtPhone = true
  mockSource = undefined
  mockSourceDisplayName = 'Source display'
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
describe('moderation details', () => {
  const Dialog = ModerationDetailsDialog,
    hook = useModerationDetailsDialogControl
  test('exact hook export, all cause titles and list links', () => {
    expect(hook).toBe(useDialogControl)
    const cases: [AppModerationCause | undefined, string][] = [
      [undefined, 'Content Warning'],
      [{type: 'blocking', source: {type: 'user'}, priority: 3}, 'User Blocked'],
      [
        {type: 'blocking', source: {type: 'list', list}, priority: 3},
        'User Blocked by List',
      ],
      [
        {type: 'blocked-by', source: {type: 'user'}, priority: 4},
        'User Blocks You',
      ],
      [
        {type: 'block-other', source: {type: 'user'}, priority: 4},
        'Content Not Available',
      ],
      [{type: 'muted', source: {type: 'user'}, priority: 6}, 'Account Muted'],
      [
        {type: 'muted', source: {type: 'list', list}, priority: 6},
        'Account Muted by List',
      ],
      [
        {type: 'mute-word', source: {type: 'user'}, priority: 6, matches: []},
        'Post Hidden by Muted Word',
      ],
      [
        {type: 'hidden', source: {type: 'user'}, priority: 6},
        'Post Hidden by You',
      ],
      [
        {type: 'reply-hidden', source: {type: 'user', did: owner}, priority: 6},
        'Reply Hidden by You',
      ],
      [
        {
          type: 'reply-hidden',
          source: {type: 'user', did: labeler},
          priority: 6,
        },
        'Reply Hidden by Thread Author',
      ],
    ]
    for (const [cause, title] of cases) {
      mockCapture.mockClear()
      const result = render(
        wrapped(<Dialog control={control} modcause={cause} />),
      )
      expect(screen.getByText(title)).toBeTruthy()
      expect(captured('description').cause).toBe(cause)
      expect(captured('gutters').value).toEqual([0, 'base'])
      if (cause?.source.type === 'list') {
        expect(captured('link')).toMatchObject({
          label: list.name,
          to: listUriToHref(list.uri),
        })
      }
      result.unmount()
    }
  })
  test('appeal eligibility is only own account or exact owner record and non-self label; raw label and back preserved', () => {
    const cases: [ModerationCause, boolean][] = [
      [labelCause(owner), true],
      [labelCause('at://did:plc:owner/app.bsky.feed.post/abc'), true],
      [labelCause('at://did:plc:owner-other/app.bsky.feed.post/abc'), false],
      [labelCause('did:plc:other'), false],
      [labelCause(owner, owner), false],
    ]
    for (const [cause, expected] of cases) {
      mockCapture.mockClear()
      const result = render(
        wrapped(<Dialog control={control} modcause={cause} />),
      )
      const button = mockCapture.mock.calls.find(
        ([kind, props]) =>
          kind === 'button' && props.label === 'Appeal this label',
      )
      expect(Boolean(button)).toBe(expected)
      if (button && cause.type === 'label') {
        act(() => {
          ;(button[1].onPress as () => void)()
        })
        expect(captured('scroll').label).toBe('Appeal label')
        expect(captured('appeal').label).toBe(cause.label)
        expect(captured('appeal').control).toBe(control)
        act(() => {
          ;(captured('appeal').onPressBack as () => void)()
        })
        expect(captured('scroll').label).toBe('Moderation details')
      }
      result.unmount()
    }
    mockCapture.mockClear()
    mockAccount = null
    render(wrapped(<Dialog control={control} modcause={labelCause(owner)} />))
    expect(mockCapture).not.toHaveBeenCalledWith('button', expect.anything())
  })
  test('label account callout, source fallback and expiry, web width and author-only footer', () => {
    mockNative = false
    mockGtPhone = false
    const cause = labelCause(owner)
    const result = render(
      wrapped(<Dialog control={control} modcause={cause} />),
    )
    expect(screen.getByText('Label title')).toBeTruthy()
    expect(screen.getByText('Label description')).toBeTruthy()
    expect(
      screen.getByText(
        'This label was applied to the entire user account and will appear on all posts.',
      ),
    ).toBeTruthy()
    expect(screen.getByText('Expires in two hours')).toBeTruthy()
    expect(captured('scroll')).toMatchObject({
      style: {maxWidth: 460},
      contentContainerStyle: {
        paddingLeft: 0,
        paddingRight: 0,
        paddingBottom: 0,
      },
    })
    expect(captured('link')).toMatchObject({
      label: 'Source display',
      to: '/profile/did:plc:labels',
    })
    act(() => {
      ;(captured('link').onPress as () => void)()
    })
    expect(mockClose).toHaveBeenCalledTimes(1)
    result.unmount()
    mockCapture.mockClear()
    mockSource = undefined
    mockSourceDisplayName = undefined
    const fallback = render(
      wrapped(<Dialog control={control} modcause={cause} />),
    )
    expect(captured('link').label).toBe('an unknown labeler')
    fallback.unmount()
    mockCapture.mockClear()
    const self = labelCause(owner, owner)
    render(
      wrapped(
        <Dialog
          control={control}
          modcause={{...self, source: {type: 'user'}}}
        />,
      ),
    )
    expect(
      screen.getByText('This label was applied by the author.'),
    ).toBeTruthy()
    expect(mockCapture).not.toHaveBeenCalledWith('link', expect.anything())
  })
})
