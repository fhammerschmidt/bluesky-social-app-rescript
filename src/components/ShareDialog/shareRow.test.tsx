import {type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {ShareRow} from './ShareRow'

const mockTrace: unknown[][] = []
let mockButtons: Record<string, Record<string, unknown>>
const mockAtoms = {
  relative: {position: 'relative'},
  gap_lg: {gap: 16},
  pb_md: {paddingBottom: 12},
  pt_2xs: {paddingTop: 2},
  flex_col: {flexDirection: 'column'},
  gap_xs: {gap: 4},
  justify_start: {justifyContent: 'flex-start'},
  align_center: {alignItems: 'center'},
  justify_center: {justifyContent: 'center'},
  rounded_full: {borderRadius: 999},
  w_full: {width: '100%'},
  text_xs: {fontSize: 12},
  leading_snug: {lineHeight: 14},
  text_center: {textAlign: 'center'},
}
const mockTheme = {
  palette: {
    primary_100: 'blue100',
    primary_50: 'blue50',
    primary_500: 'blue500',
  },
  atoms: {
    bg_contrast_100: {backgroundColor: 'gray100'},
    bg_contrast_50: {backgroundColor: 'gray50'},
    text: {color: 'black'},
  },
}
const mockControl = {
  close(cb: () => unknown) {
    mockTrace.push(['close', this === mockControl])
    cb()
  },
}
jest.mock('#/env', () => ({
  IS_IOS: true,
  IS_ANDROID: false,
  IS_LIQUID_GLASS: false,
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  tokens: {space: {sm: 8, xl: 16, _2xl: 24}},
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (event: unknown, data: unknown) =>
      mockTrace.push(['metric', event, data]),
  }),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockTrace.push(['toast', ...args]),
}))
jest.mock('#/components/Dialog', () => ({useDialogContext: () => mockControl}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: {children: ReactNode}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        children,
      ),
}))
jest.mock('#/components/Button', () => ({
  Button: (p: Record<string, unknown>) => {
    'use no memo'
    mockButtons[String(p.testID)] = p
    return (p.children as (mockArg: {pressed: boolean}) => ReactNode)({
      pressed: false,
    })
  },
}))
jest.mock('./SharePlatformIcon', () => {
  const C = () => null
  return {
    SharePlatformIcon: C,
    make: C,
    BrandIcon: C,
    Brand$make: C,
    useSharePlatformLabel: (id: string) => id,
  }
})
jest.mock('./share', () => ({
  ...jest.requireActual('./share'),
  openSharePlatform: (id: unknown, content: unknown, opts: unknown) => {
    mockTrace.push(['open', id, content, opts])
    return Promise.resolve({copiedLink: false})
  },
}))
const subject = {
  type: 'post' as const,
  uri: 'at://did:plc:owner/app.bsky.feed.post/abc',
  authorDid: 'did:plc:owner',
  url: 'https://example.test/abc',
  title: 'Example title',
}
const i18n = setupI18n({locale: 'en', messages: {en}})
const wrapper = ({children}: {children: ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
function mount() {
  mockTrace.length = 0
  mockButtons = {}
  return render(
    <ShareRow
      platformIds={['discord', 'whatsapp']}
      subject={subject}
      actions={[
        {
          id: 'copy',
          label: 'Copy',
          icon: () => null,
          onPress: () => {
            mockTrace.push(['copy'])
          },
        },
      ]}
      onShare={() => {
        mockTrace.push(['onShare'])
      }}
      onPasteHint={message => {
        mockTrace.push(['hint', message])
      }}
    />,
    {wrapper},
  )
}
function press(id: string) {
  act(() => {
    ;(mockButtons[id].onPress as () => unknown)()
  })
}

test('paste hint blocks immediate repeated taps and unmount cancels the queued app launch', async () => {
  jest.useFakeTimers()
  try {
    const view = mount()
    press('sharePlatform-discord')
    press('sharePlatform-whatsapp')
    expect(mockTrace.map(e => e[0])).toEqual(['metric', 'hint', 'onShare'])
    view.unmount()
    await act(async () => {
      jest.advanceTimersByTime(800)
      await Promise.resolve()
    })
    expect(mockTrace.some(e => e[0] === 'open')).toBe(false)
  } finally {
    jest.useRealTimers()
  }
})

test('choosing a neutral action cancels the queued paste launch and invokes the action after close', async () => {
  jest.useFakeTimers()
  try {
    const view = mount()
    press('sharePlatform-discord')
    press('shareAction-copy')
    await act(async () => {
      jest.advanceTimersByTime(800)
      await Promise.resolve()
    })
    expect(mockTrace.map(e => e[0])).toEqual([
      'metric',
      'hint',
      'onShare',
      'close',
      'copy',
    ])
    view.unmount()
  } finally {
    jest.useRealTimers()
  }
})
