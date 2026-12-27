// Expo's native registry Metro config ignores the application's Babel config.
// Prepare only the compiler-generated widget layout before Expo's own widget
// serialization. These artifacts are not authored JS or app runtime inputs.
/* oxlint-disable typescript/no-require-imports -- Expo config mods load this synchronous CommonJS helper. */
const fs = require('node:fs')
const path = require('node:path')
const {transformFileSync} = require('@babel/core')
const widgetImports = require('./rescript-widget-imports.cjs')

/** @param {string} root @param {'ios'|'android'} platform @param {boolean} check */
function prepareWidgetRegistry(root, platform, check = false) {
  const source = path.join(
    root,
    'src/features/trendingWidget',
    `TrendingTopicsWidget.${platform}.res`,
  )
  const generated = source + '.js'
  const output = source.replace(/\.res$/, '.registry.res.js')
  const rebuild =
    'Run pnpm res:build before building the native widget registry.'
  if (!fs.existsSync(generated) || !fs.existsSync(generated + '.map'))
    throw new Error(`Missing ReScript widget layout: ${generated}. ${rebuild}`)
  /** @type {unknown} */
  const compilerMap = JSON.parse(fs.readFileSync(generated + '.map', 'utf8'))
  if (
    typeof compilerMap !== 'object' ||
    compilerMap === null ||
    !('sourcesContent' in compilerMap) ||
    !Array.isArray(compilerMap.sourcesContent) ||
    compilerMap.sourcesContent[0] !== fs.readFileSync(source, 'utf8')
  )
    throw new Error(`Stale ReScript widget layout: ${source}. ${rebuild}`)
  const result = transformFileSync(generated, {
    babelrc: false,
    configFile: false,
    plugins: [widgetImports],
    sourceMaps: true,
  })
  if (!result?.code || !result.map)
    throw new Error(`Could not prepare widget registry layout: ${generated}`)
  for (const [file, content] of [
    [
      output,
      result.code +
        '\n//# sourceMappingURL=' +
        path.basename(output) +
        '.map\n',
    ],
    [output + '.map', JSON.stringify(result.map) + '\n'],
  ]) {
    if (fs.existsSync(file) && fs.readFileSync(file, 'utf8') === content)
      continue
    if (check)
      throw new Error(
        `Missing or stale widget registry artifact: ${file}. ${rebuild}`,
      )
    fs.writeFileSync(file, content)
  }
}
module.exports = {prepareWidgetRegistry}
if (require.main === module) {
  const root = path.resolve(__dirname, '..')
  for (const platform of /** @type {const} */ (['ios', 'android'])) {
    prepareWidgetRegistry(root, platform, process.argv.includes('--check'))
  }
}
