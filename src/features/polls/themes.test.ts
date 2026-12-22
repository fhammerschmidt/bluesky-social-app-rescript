import {
  contrastRatio,
  getPollThemeColors,
  pollThemeColors as POLL_THEME_COLORS,
  pollThemes as POLL_THEMES,
  withContrast,
} from '#/features/polls/pollThemes'

describe('withContrast', () => {
  it('keeps a color that already passes', () => {
    expect(withContrast('#000000', '#ffffff')).toBe('#000000')
  })

  it.each(['#EFF2F6', '#222E3F', '#19222E'])(
    'reaches 4.5:1 for every theme on %s',
    bg => {
      for (const theme of POLL_THEMES) {
        const {icon, bright} = POLL_THEME_COLORS[theme]
        for (const color of [icon, bright]) {
          expect(
            contrastRatio(withContrast(color, bg), bg),
          ).toBeGreaterThanOrEqual(4.5)
        }
      }
    },
  )
})

it('falls back for unknown themes, even inherited object property names', () => {
  for (const theme of [
    undefined,
    '',
    'default',
    'future',
    'constructor',
    'toString',
    '__proto__',
  ]) {
    expect(getPollThemeColors(theme)).toBeUndefined()
  }
  expect(getPollThemeColors('red')).toBe(POLL_THEME_COLORS.red)
})
