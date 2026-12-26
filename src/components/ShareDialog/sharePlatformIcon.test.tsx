import {Image} from 'react-native'
import {Circle, Stop} from 'react-native-svg'
import {render} from '@testing-library/react-native'

import {
  BrandIcon,
  INSTAGRAM_APPEARANCE,
  SharePlatformIcon,
} from './SharePlatformIcon'

const mockAtoms = {
  rounded_full: {borderRadius: 999},
  align_center: {alignItems: 'center'},
  justify_center: {justifyContent: 'center'},
  border: {borderWidth: 1},
  absolute: {position: 'absolute'},
  inset_0: {top: 0, bottom: 0, left: 0, right: 0},
}
const mockTheme = {
  atoms: {border_contrast_medium: {borderColor: 'red'}, text: {color: 'black'}},
  palette: {},
  scheme: 'light',
}
jest.mock('#/env', () => ({IS_IOS: true}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  tokens: {gradients: {}},
}))

test('email gradient retains the calibrated colors and dimensions; the full-color story image remains accessible', () => {
  const email = render(<SharePlatformIcon id="email" size={48} pressed />)
  const stops = email.UNSAFE_getAllByType(Stop)
  expect(stops.map(stop => stop.props.stopColor)).toEqual([
    '#21C4FF',
    '#1E6CF0',
  ])
  expect(email.UNSAFE_getByType(Circle).props).toMatchObject({
    cx: 24,
    cy: 24,
    r: 24,
    fill: 'url(#share-platform-email)',
  })
  email.unmount()
  const story = render(
    <BrandIcon
      appearance={INSTAGRAM_APPEARANCE}
      gradientId="story"
      size={60}
      pressed
    />,
  )
  expect(story.UNSAFE_getByType(Image).props).toMatchObject({
    source: require('../../../assets/images/share_instagram.png'),
    accessibilityIgnoresInvertColors: true,
    style: [mockAtoms.rounded_full, {width: 60, height: 60, opacity: 0.8}],
  })
  story.unmount()
})
