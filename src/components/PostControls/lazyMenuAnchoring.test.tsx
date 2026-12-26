import {act, fireEvent, render} from '@testing-library/react-native'

import * as Links from '#/lib/routes/links'
import * as Sharing from '#/lib/sharing'
import * as UrlHelpers from '#/lib/strings/urlHelpers'
import * as Menu from '#/components/Menu'
import {PostMenuButton} from '#/components/PostControls/PostMenu/PostMenuButton'
import {ShareMenuButton} from '#/components/PostControls/ShareMenu/ShareMenuButton'
import * as Analytics from '#/analytics'

jest.mock('#/components/Menu', () => {
  const {View} = require('react-native')
  const open = jest.fn()
  const nativeControl = {open}
  const source = {sourceViewTag: 42}
  let currentControl:
    {open: (options: {sourceViewTag: number}) => void} | undefined

  return {
    __testOpen: open,
    __testControl: nativeControl,
    __testOptions: source,
    Root: ({
      children,
      control,
    }: {
      children: React.ReactNode
      control: unknown
    }) => {
      currentControl = control as typeof currentControl
      return <View>{children}</View>
    },
    Trigger: ({
      children,
    }: {
      children: (args: {
        props: {accessibilityLabel: string; onPress: () => void}
      }) => React.ReactNode
    }) => {
      if (!currentControl) throw new Error('Menu root has not rendered')
      return children({
        props: {
          accessibilityLabel: 'Open menu',
          onPress: () => currentControl?.open(source),
        },
      })
    },
    useMenuControl: () => nativeControl,
  }
})

jest.mock('#/components/PostControls/PostControlButton', () => {
  const {Pressable} = require('react-native')

  function PostControlButton({
    children,
    label,
    onPress,
    onLongPress,
    testID,
  }: React.PropsWithChildren<{
    label?: string
    onPress?: () => void
    onLongPress?: () => void
    testID?: string
  }>) {
    'use no memo'
    return (
      <Pressable
        accessibilityLabel={label}
        accessibilityHint=""
        onPress={onPress}
        onLongPress={onLongPress}
        testID={testID}>
        {children}
      </Pressable>
    )
  }
  return {
    PostControlButton,
    make: PostControlButton,
    PostControlButtonIcon: () => null,
  }
})

jest.mock('#/components/PostControls/PostMenu/PostMenuItems', () => {
  const {View} = require('react-native')
  const PostMenuItems = () => {
    'use no memo'
    return <View testID="lazy-post-menu-items" />
  }
  return {PostMenuItems, make: PostMenuItems}
})
jest.mock('#/components/PostControls/ShareMenu/ShareMenuItems', () => {
  const {View} = require('react-native')
  const ShareMenuItems = () => {
    'use no memo'
    return <View testID="lazy-share-menu-items" />
  }
  return {ShareMenuItems, make: ShareMenuItems}
})
jest.mock('#/view/com/util/EventStopper', () => {
  const EventStopper = ({children}: React.PropsWithChildren) => children
  return {EventStopper, make: EventStopper}
})
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid3x1_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconArrowShareRight', () => ({
  ArrowShareRight_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/PostControls/PostControlUtils', () => ({
  useFormatPostStatCount: () => String,
}))
jest.mock('#/analytics', () => {
  const metric = jest.fn()
  return {useAnalytics: () => ({metric}), __testMetric: metric}
})
jest.mock('#/features/feedFeedback/FeedFeedback', () => ({
  useFeedFeedbackContext: () => ({feedDescriptor: undefined}),
  useFeedItemFeedback: () => ({
    item: undefined,
    feedDescriptor: undefined,
    send: () => {},
    sendUnspecced: () => {},
  }),
}))
jest.mock('#/lib/routes/links', () => ({makeProfileLink: jest.fn()}))
jest.mock('#/lib/sharing', () => ({shareUrl: jest.fn()}))
jest.mock('#/lib/strings/urlHelpers', () => ({toShareUrl: jest.fn()}))
jest.mock('#/alf', () => ({
  native: (callback: () => void) => callback,
  useBreakpoints: () => ({gtMobile: false}),
}))
jest.mock('@lingui/react/macro', () => ({
  useLingui: () => ({t: (message: TemplateStringsArray) => message[0]}),
}))
jest.mock('@lingui/react', () => ({
  useLingui: () => ({_: () => 'Open share menu'}),
}))

const menuTest = Menu as unknown as {
  __testOpen: jest.Mock<void, [unknown]>
  __testControl: unknown
  __testOptions: unknown
}
const mockMenuOpen = menuTest.__testOpen
const mockMetric = (
  Analytics as unknown as {__testMetric: jest.Mock<void, [string, unknown]>}
).__testMetric

const post = {
  uri: 'at://did:plc:test/app.bsky.feed.post/test',
  author: {did: 'did:plc:test'},
}

afterEach(() => {
  jest.clearAllMocks()
  jest.useRealTimers()
})

describe('lazy post menu anchoring', () => {
  it('forwards the trigger source tag after mounting post menu items', () => {
    jest.useFakeTimers()
    const screen = render(
      <PostMenuButton
        testID="post"
        post={post as never}
        record={{} as never}
        richText={{} as never}
        timestamp="2026-09-27T00:00:00.000Z"
        logContext="Post"
        forceGoogleTranslate={false}
      />,
    )

    fireEvent.press(screen.getByTestId('postDropdownBtn'))

    expect(screen.getByTestId('lazy-post-menu-items')).toBeTruthy()
    expect(mockMenuOpen).not.toHaveBeenCalled()

    act(() => {
      jest.runOnlyPendingTimers()
    })

    expect(mockMenuOpen).toHaveBeenCalledWith({sourceViewTag: 42})
    expect(mockMenuOpen.mock.contexts[0]).toBe(menuTest.__testControl)
    expect(mockMenuOpen.mock.calls[0]?.[0]).toBe(menuTest.__testOptions)
  })

  it('forwards the trigger source tag after mounting share menu items', () => {
    jest.useFakeTimers()
    const screen = render(
      <ShareMenuButton
        testID="post"
        post={post as never}
        record={{} as never}
        richText={{} as never}
        timestamp="2026-09-27T00:00:00.000Z"
        onShare={jest.fn()}
        logContext="Post"
      />,
    )

    fireEvent.press(screen.getByTestId('postShareBtn'))

    expect(screen.getByTestId('lazy-share-menu-items')).toBeTruthy()
    expect(mockMenuOpen).not.toHaveBeenCalled()

    act(() => {
      jest.runOnlyPendingTimers()
    })

    expect(mockMenuOpen).toHaveBeenCalledWith({sourceViewTag: 42})
  })
})

it('native share long press reports the result only after the share promise settles', async () => {
  jest.mocked(Links.makeProfileLink).mockReturnValue('/profile/did/post/test')
  jest
    .mocked(UrlHelpers.toShareUrl)
    .mockReturnValue('https://bsky.app/post/test')
  let resolveShare!: (result: Sharing.ShareResult) => void
  jest.mocked(Sharing.shareUrl).mockImplementationOnce(
    () =>
      new Promise(resolve => {
        resolveShare = resolve
      }),
  )
  const onShare = jest.fn()
  const screen = render(
    <ShareMenuButton
      testID="post"
      post={
        {
          uri: 'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.feed.post/test',
          author: {did: 'did:plc:abcdefghijklmnopqrstuvwx'},
        } as never
      }
      record={{} as never}
      richText={{} as never}
      timestamp="2026-09-27T00:00:00.000Z"
      onShare={onShare}
      logContext="Post"
    />,
  )
  fireEvent(screen.getByTestId('postShareBtn'), 'longPress')
  expect(onShare).toHaveBeenCalledTimes(1)
  expect(mockMetric).toHaveBeenCalledTimes(1)
  expect(mockMetric.mock.calls[0]?.[0]).toBe('share:press:nativeShare')
  await act(async () => {
    resolveShare({status: 'shared', target: 'app'})
    await Promise.resolve()
  })
  expect(mockMetric).toHaveBeenCalledTimes(2)
  expect(mockMetric.mock.calls[1]).toEqual([
    'share:nativeShare:result',
    {
      uri: 'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.feed.post/test',
      authorDid: 'did:plc:abcdefghijklmnopqrstuvwx',
      entryPoint: 'LongPress',
      status: 'shared',
      target: 'app',
    },
  ])
})
