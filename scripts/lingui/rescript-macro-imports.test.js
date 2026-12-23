const {execFileSync} = require('node:child_process')
const path = require('node:path')
const {transformSync} = require('@babel/core')
const linguiMacro = require('@lingui/babel-plugin-lingui-macro')
const adapter = require('./rescript-macro-imports.cjs')

const transform = (code, filename = 'example.res.js', plugins = [adapter]) =>
  transformSync(code, {filename, babelrc: false, configFile: false, plugins})
    .code

it('expands compiler namespace macro calls with the original Lingui IDs', () => {
  const named =
    'import {t,msg} from "@lingui/core/macro"; export function hello(name){return t`Hello ${name}`}; export const message=msg({message:"Hello",context:"context",comment:"Test"});'
  const namespace =
    'import * as Macro from "@lingui/core/macro"; export function hello(name){return Macro.t`Hello ${name}`}; export const message=Macro.msg({message:"Hello",context:"context",comment:"Test"});'
  expect(transform(namespace, 'example.res.js', [adapter, linguiMacro])).toBe(
    transform(named, 'example.ts', [linguiMacro]),
  )
})

it.each(['Macro["t"]("Hello")', 'Macro.t', 'Macro.unknown("Hello")', 'Macro'])(
  'rejects unsupported macro namespace access %s',
  expression => {
    expect(() =>
      transform(`import * as Macro from "@lingui/core/macro"; ${expression};`),
    ).toThrow('Use direct supported Lingui macro calls or tags')
  },
)

it('does not rewrite unrelated imports or ordinary JS/TS files', () => {
  const unrelated = 'import * as Other from "other"; Other.t("Hello");'
  const ordinary =
    'import * as Macro from "@lingui/core/macro"; Macro.t`Hello`;'
  expect(transform(unrelated)).toBe(transform(unrelated, 'example.js', []))
  expect(transform(ordinary, 'example.js')).toBe(
    transform(ordinary, 'example.js', []),
  )
})

it('extracts actual compiled messages with original ReScript paths and rejects stale or missing output', () => {
  const script = `
    const fs = require('node:fs/promises')
    const path = require('node:path')
    const assert = require('node:assert/strict')
    const [extractor] = require('./scripts/lingui/rescript-extractor.cjs')
    const linguiConfig = require('@lingui/conf').getConfig()
    async function main() {
      const messages = []
      const emit = message => messages.push(message)
      for (const name of ['feedNames', 'handles']) {
        const file = path.resolve('src/lib/strings', name + '.res')
        const source = await fs.readFile(file, 'utf8')
        await extractor.extract(file, source, emit, {linguiConfig})
        if (name === 'feedNames') {
          await assert.rejects(extractor.extract(file, source + '\\n', emit, {linguiConfig}), /Rebuild ReScript/)
        }
      }
      await assert.rejects(extractor.extract(path.resolve('missing.res'), '', emit, {linguiConfig}), /Build ReScript/)
      assert.deepEqual(messages.map(x => x.id).sort(), ['2IK+0d','5b/z6G','CF9uW8'])
      assert.ok(messages.every(m => m.origin[0].startsWith(process.cwd() + path.sep) && m.origin[0].endsWith('.res') && m.origin[1] > 0))
    }
    main().catch(error => { console.error(error); process.exitCode = 1 })
  `
  execFileSync(process.execPath, ['-e', script], {
    cwd: path.resolve(__dirname, '../..'),
    stdio: 'pipe',
  })
})
