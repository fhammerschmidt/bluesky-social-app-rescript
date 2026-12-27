// Native Expo registry inputs are ordinary compiler output from the dedicated
// widgets package. Refuse missing/stale sources instead of rewriting them.
/* oxlint-disable typescript/no-require-imports -- native Expo config mods load this synchronous CommonJS helper. */
const fs = require('node:fs')
const path = require('node:path')

/** @param {string} root @param {'ios'|'android'} platform */
function checkWidgetLayout(root, platform) {
  const source = path.join(
    root,
    'packages/widgets/src',
    `TrendingTopicsWidget.${platform}.res`,
  )
  const generated = source + '.js'
  const rebuild =
    'Run pnpm res:build before building the native widget registry.'
  if (!fs.existsSync(generated) || !fs.existsSync(generated + '.map'))
    throw new Error(`Missing ReScript widget layout: ${generated}. ${rebuild}`)
  const map = JSON.parse(fs.readFileSync(generated + '.map', 'utf8'))
  if (
    !Array.isArray(map?.sourcesContent) ||
    map.sourcesContent[0] !== fs.readFileSync(source, 'utf8')
  )
    throw new Error(`Stale ReScript widget layout: ${source}. ${rebuild}`)
}

module.exports = {checkWidgetLayout}
if (require.main === module) {
  const root = path.resolve(__dirname, '..')
  for (const platform of /** @type {const} */ (['ios', 'android']))
    checkWidgetLayout(root, platform)
}
