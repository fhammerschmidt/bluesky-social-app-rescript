const {transformSync} = require('@babel/core')
const {
  widgetsPlugin,
} = require('babel-preset-expo/build/plugins/widgets-plugin')
const adapter = require('./rescript-widget-imports.cjs')

const transform = (code, filename = 'widget.res.js', plugins = [adapter]) =>
  transformSync(code, {
    filename,
    babelrc: false,
    configFile: false,
    plugins,
    ast: true,
    sourceMaps: true,
  })
const runtime = 'import * as JSX from "react/jsx-runtime";'
const swift = 'import * as UI from "@expo/ui/swift-ui";'
const compose = 'import * as UI from "@expo/ui/jetpack-compose";'
const layout =
  'function layout(props) { "widget"; return JSX.jsx(UI.Text,{children:props.title}) }'

it.each([swift, compose])(
  'serializes a typed generated widget against the actual Expo transform',
  source => {
    const result = transform(
      `${runtime}${source}\n${layout}`,
      'widget.res.js',
      [adapter, widgetsPlugin],
    )
    expect(result.code).toContain('var layout = `function(props)')
    expect(result.code).toContain('globalThis.jsx(globalThis.Text')
    expect(result.code).not.toContain('JSX.jsx')
    expect(result.code).not.toContain('UI.Text')
    expect(result.map.sources).toEqual(['widget.res.js'])
  },
)
it('does not alter ordinary code or non-generated layouts', () => {
  const source = `${runtime}${swift} ${layout.replace('"widget";', '')}`
  expect(transform(source).code).toContain('JSX.jsx(UI.Text')
  expect(transform(runtime + swift + layout, 'widget.tsx').code).toContain(
    'JSX.jsx(UI.Text',
  )
})
it.each([
  'UI[props.title]',
  'UI.Unsupported',
  'UI',
  'helper(props)',
  'globalThis.Unknown',
])('rejects unsupported extracted references %s', expression => {
  expect(() =>
    transform(
      `${runtime}${swift} function helper(x){return x} function layout(props){"widget";return ${expression}}`,
    ),
  ).toThrow(/Widget layout (cannot capture|has an unsupported)/)
})
it('allows local helper closures and refuses shadowing of injected globals', () => {
  expect(
    transform(
      `${runtime}${swift} function layout(props){"widget";function render(x){return JSX.jsx(UI.Text,{children:x})}return render(props.title)}`,
    ).code,
  ).toContain('globalThis.jsx(globalThis.Text')
  expect(() =>
    transform(
      `${runtime}${swift} function layout(globalThis){"widget";return JSX.jsx(UI.Text,{})}`,
    ),
  ).toThrow('cannot shadow globalThis')
})

it('keeps namespace import side effects and registers a marked widget through a named import', () => {
  const source = `${runtime}${swift} import * as Widgets from "expo-widgets"; ${layout}; export default Widgets.createWidget("Widget",layout,{})`
  const result = transform(source)
  expect(result.code).toContain('import "react/jsx-runtime"')
  expect(result.code).toContain('import "@expo/ui/swift-ui"')
  expect(result.code).toMatch(
    /import \{ createWidget as (\w+) \} from "expo-widgets"/,
  )
  expect(result.code).not.toContain('import * as')
  expect(result.code).not.toContain('Widgets.createWidget')
})
it('fails rather than retaining unexpected module imports in the registry', () => {
  expect(() =>
    transform(`${runtime}${swift} import * as Other from "other"; ${layout}`),
  ).toThrow('unsupported registry import')
  expect(() => transform(`${runtime}${swift} ${layout}; UI.Text({})`)).toThrow(
    'cannot retain a namespace import',
  )
})

/* oxlint-disable import/no-nodejs-modules -- Node test creates isolated temporary compiler artifacts. */
it('prepares deterministic ignored registry artifacts and detects stale inputs', () => {
  const fs = require('node:fs')
  const os = require('node:os')
  const path = require('node:path')
  const {prepareWidgetRegistry} = require('./prepare-widget-registry.cjs')
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'widget-registry-test-'))
  const source = 'src/features/trendingWidget/TrendingTopicsWidget.ios.res'
  const artifact = path.join(root, source.replace(/\.res$/, '.registry.res.js'))
  try {
    fs.mkdirSync(path.dirname(artifact), {recursive: true})
    for (const suffix of ['', '.js', '.js.map']) {
      fs.copyFileSync(
        path.resolve(source + suffix),
        path.join(root, source + suffix),
      )
    }
    expect(() => prepareWidgetRegistry(root, 'ios', true)).toThrow(
      'Missing or stale widget registry artifact',
    )
    prepareWidgetRegistry(root, 'ios')
    const content = fs.readFileSync(artifact, 'utf8')
    expect(content).toContain('globalThis.jsx')
    expect(content).toContain("'widget'")
    expect(content).not.toContain('import * as')
    prepareWidgetRegistry(root, 'ios', true)
    prepareWidgetRegistry(root, 'ios')
    expect(fs.readFileSync(artifact, 'utf8')).toBe(content)
    fs.appendFileSync(artifact, '// stale')
    expect(() => prepareWidgetRegistry(root, 'ios', true)).toThrow(
      'Missing or stale widget registry artifact',
    )
    prepareWidgetRegistry(root, 'ios')
    fs.appendFileSync(path.join(root, source), '\n// stale source')
    expect(() => prepareWidgetRegistry(root, 'ios')).toThrow(
      'Stale ReScript widget layout',
    )
    fs.rmSync(path.join(root, source + '.js.map'))
    expect(() => prepareWidgetRegistry(root, 'ios')).toThrow(
      'Missing ReScript widget layout',
    )
  } finally {
    fs.rmSync(root, {recursive: true, force: true})
  }
})
