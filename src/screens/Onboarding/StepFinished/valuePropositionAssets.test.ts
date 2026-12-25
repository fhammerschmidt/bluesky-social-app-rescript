let mockWeb = false
jest.mock('#/alf', () => ({
  platform: ({native, web}: {native: unknown; web: unknown}) =>
    mockWeb ? web : native,
}))
jest.mock(
  '../../../../assets/images/onboarding/value_prop_1_light.webp',
  () => ({uri: 'value_prop_1_light.webp'}),
)
jest.mock(
  '../../../../assets/images/onboarding/value_prop_1_light_borderless.webp',
  () => ({uri: 'value_prop_1_light_borderless.webp'}),
)
jest.mock('../../../../assets/images/onboarding/value_prop_1_dim.webp', () => ({
  uri: 'value_prop_1_dim.webp',
}))
jest.mock(
  '../../../../assets/images/onboarding/value_prop_1_dim_borderless.webp',
  () => ({uri: 'value_prop_1_dim_borderless.webp'}),
)
jest.mock(
  '../../../../assets/images/onboarding/value_prop_1_dark.webp',
  () => ({uri: 'value_prop_1_dark.webp'}),
)
jest.mock(
  '../../../../assets/images/onboarding/value_prop_1_dark_borderless.webp',
  () => ({uri: 'value_prop_1_dark_borderless.webp'}),
)
jest.mock(
  '../../../../assets/images/onboarding/value_prop_2_light.webp',
  () => ({uri: 'value_prop_2_light.webp'}),
)
jest.mock('../../../../assets/images/onboarding/value_prop_2_dim.webp', () => ({
  uri: 'value_prop_2_dim.webp',
}))
jest.mock(
  '../../../../assets/images/onboarding/value_prop_2_dark.webp',
  () => ({uri: 'value_prop_2_dark.webp'}),
)
jest.mock(
  '../../../../assets/images/onboarding/value_prop_3_light.webp',
  () => ({uri: 'value_prop_3_light.webp'}),
)
jest.mock('../../../../assets/images/onboarding/value_prop_3_dim.webp', () => ({
  uri: 'value_prop_3_dim.webp',
}))
jest.mock(
  '../../../../assets/images/onboarding/value_prop_3_dark.webp',
  () => ({uri: 'value_prop_3_dark.webp'}),
)
test.each([false, true])(
  'select exact assets and retain object identity; web=%s',
  web => {
    mockWeb = web
    jest.isolateModules(() => {
      type Theme = 'light' | 'dim' | 'dark'
      const images =
        jest.requireActual<Record<string, Record<Theme, object>>>(
          './images.res.js',
        )
      const expected = [
        [
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_1_light.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_1_dim.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_1_dark.webp',
          ),
        ],
        [
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_2_light.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_2_dim.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_2_dark.webp',
          ),
        ],
        [
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_3_light.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_3_dim.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_3_dark.webp',
          ),
        ],
      ]
      if (web)
        expected[0] = [
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_1_light_borderless.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_1_dim_borderless.webp',
          ),
          jest.requireMock(
            '../../../../assets/images/onboarding/value_prop_1_dark_borderless.webp',
          ),
        ]
      const themes = ['light', 'dim', 'dark'] as const
      expect(new Set(expected.flat()).size).toBe(9)
      for (const page of [1, 2, 3])
        for (const [i, theme] of themes.entries())
          expect(images['PROP_' + page][theme]).toBe(expected[page - 1][i])
    })
  },
)
