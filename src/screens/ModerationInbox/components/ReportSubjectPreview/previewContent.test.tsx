import {Text} from 'react-native'
import {type ModerationUI} from '@bsky/sdk/moderation'
import {render} from '@testing-library/react-native'

import {type Link} from '#/components/Link'
import {PreviewContent} from './PreviewContent'
let mockAccount: unknown
const mockLink = jest.fn<void, [React.ComponentProps<typeof Link>]>()
const mockHider = jest.fn<
  void,
  [{children: React.ReactNode; modui?: ModerationUI}]
>()
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => ({atoms: {text_contrast_medium: {}}}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Button', () => ({
  ButtonText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        'Loading',
      ),
}))
jest.mock('#/components/Link', () => ({
  Link: (props: React.ComponentProps<typeof Link>) => {
    mockLink(props)
    if (typeof props.children === 'function')
      throw new Error('Expected fixed preview children')
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        {testID: props.testID},
        props.children,
      )
  },
}))
jest.mock('#/components/moderation/ContentHider', () => {
  const ContentHider = (props: {
    children: React.ReactNode
    modui?: ModerationUI
  }) => {
    mockHider(props)
    const React = jest.requireActual<typeof import('react')>('react')
    return React.createElement(React.Fragment, null, props.children)
  }
  return {ContentHider, make: ContentHider}
})
it('preserves leading content, loader priority and raw link/moderation forwarding', () => {
  const to: React.ComponentProps<typeof Link>['to'] = {
    screen: 'Profile',
    params: {name: 'alice.example'},
  }
  const moderation = {blur: true} as ModerationUI
  const props = {
    testID: 'preview',
    title: 'Title',
    leading: <Text>Leading</Text>,
    children: <Text>Body</Text>,
    metadataText: ['One', 'Two'],
    moderation,
    to,
    openLabel: 'Open',
  }
  mockAccount = null
  const result = render(<PreviewContent {...props} />)
  expect(result.getByText('Body')).toBeTruthy()
  expect(result.getByText('Leading')).toBeTruthy()
  expect(result.getByText('One')).toBeTruthy()
  expect(result.getByTestId('previewOpen')).toBeTruthy()
  expect(mockLink.mock.calls.at(-1)![0].to).toBe(to)
  expect(mockHider.mock.calls.at(-1)![0].modui).toBe(moderation)
  result.rerender(<PreviewContent {...props} loading />)
  expect(result.getByText('Loading')).toBeTruthy()
  expect(result.queryByText('Body')).toBeNull()
  expect(result.queryByText('One')).toBeNull()
  expect(result.queryByTestId('previewOpen')).toBeNull()
})
