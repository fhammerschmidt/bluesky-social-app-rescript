/* Native registry tests operate on compiler output from the dedicated package. */
const {transformFileSync} = require('@babel/core')
const {
  widgetsPlugin,
} = require('babel-preset-expo/build/plugins/widgets-plugin')
const {checkWidgetLayout} = require('./check-widget-layouts.cjs')
const fs = require('node:fs')
const os = require('node:os')
const path = require('node:path')

it.each(['ios', 'android'])(
  'serializes generated %s widget without an adapter',
  platform => {
    const root = path.resolve(__dirname, '..')
    checkWidgetLayout(root, platform)
    const file = path.join(
      root,
      'packages/widgets/src',
      `TrendingTopicsWidget.${platform}.res.js`,
    )
    const source = fs.readFileSync(file, 'utf8')
    // The actual registry resolver stubs even Babel interop helpers, so no
    // namespace imports may survive in these compiler outputs.
    expect(source).not.toMatch(/^import\s/m)
    const result = transformFileSync(file, {
      babelrc: false,
      configFile: false,
      plugins: [widgetsPlugin, '@babel/plugin-transform-modules-commonjs'],
    })
    let layout
    const requireModule = name =>
      name === 'expo-widgets'
        ? {
            createWidget(widgetName, serialized, initialProps) {
              expect(widgetName).toBe('TrendingTopicsWidget')
              expect(initialProps).toEqual({})
              layout = serialized
              return {updateSnapshot() {}}
            },
          }
        : {}
    const moduleExports = {exports: {}}
    new Function('require', 'module', 'exports', result.code)(
      requireModule,
      moduleExports,
      moduleExports.exports,
    )
    expect(layout).toMatch(/^function\(props,environment\)/)
    expect(layout).toMatch(/\bjsxs?\(/)
    expect(layout).not.toMatch(
      /\b(?:React|JsxRuntime|ExpoWidgetSwiftUi|ExpoWidgetCompose)\./,
    )
    expect(typeof moduleExports.exports.default.updateSnapshot).toBe('function')
  },
)

it('refuses missing or stale compiler widget artifacts', () => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'widget-layout-test-'))
  try {
    const source = path.join(
      root,
      'packages/widgets/src/TrendingTopicsWidget.ios.res',
    )
    const output = source + '.js'
    fs.mkdirSync(path.dirname(source), {recursive: true})
    fs.writeFileSync(source, 'let layout = () => ()')
    expect(() => checkWidgetLayout(root, 'ios')).toThrow(
      'Missing ReScript widget layout',
    )
    fs.writeFileSync(output, 'function layout() {}')
    fs.writeFileSync(output + '.map', JSON.stringify({sourcesContent: ['old']}))
    expect(() => checkWidgetLayout(root, 'ios')).toThrow(
      'Stale ReScript widget layout',
    )
    fs.writeFileSync(
      output + '.map',
      JSON.stringify({sourcesContent: [fs.readFileSync(source, 'utf8')]}),
    )
    expect(() => checkWidgetLayout(root, 'ios')).not.toThrow()
  } finally {
    fs.rmSync(root, {recursive: true, force: true})
  }
})
