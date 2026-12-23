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
      const timeFile = path.resolve('src/lib/hooks/useTimeAgo.res')
      const timeMessages = []
      await extractor.extract(timeFile, await fs.readFile(timeFile, 'utf8'), message => timeMessages.push(message), {linguiConfig})
      const narrow = timeMessages.find(message => message.id === 'NnRCUm')
      assert.equal(narrow.message, '{0}s')
      assert.equal(narrow.comment, 'How many seconds have passed, displayed in a narrow form')
      assert.deepEqual(narrow.placeholders, {'0': 'diff.value'})
      const plural = timeMessages.find(message => message.id === 'RRgNMe')
      assert.deepEqual(plural.placeholders, {'0': 'diff.value'})
      assert.ok(timeMessages.every(message => message.origin[0] === timeFile))

    }
    main().catch(error => { console.error(error); process.exitCode = 1 })
  `
  execFileSync(process.execPath, ['-e', script], {
    cwd: path.resolve(__dirname, '../..'),
    stdio: 'pipe',
  })
})

it('preserves numeric placeholder expressions and translator comments', () => {
  const named =
    'import {defineMessage,plural} from "@lingui/core/macro"; export function f(diff){return defineMessage({message:`${diff.value}s`,comment:"test"})}; export function months(diff){return defineMessage({message:plural(diff.value,{one:"#mo",other:"#mo"}),comment:"months"})}'
  const namespace =
    'import * as Macro from "@lingui/core/macro"; export function f(diff){return Macro.defineMessage({message:String.raw`${diff.value}s`,comment:"test"})}; export function months(diff){return Macro.defineMessage({message:Macro.plural(diff.value,{one:"#mo",other:"#mo"}),comment:"months"})}'
  expect(transform(namespace, 'example.res.js', [adapter, linguiMacro])).toBe(
    transform(named, 'example.ts', [linguiMacro]),
  )
})

it('rejects escaped or shadowed String.raw in literal macro messages', () => {
  const escaped =
    'import * as Macro from "@lingui/core/macro"; Macro.defineMessage({message:String.raw`a\\n${1}`,comment:"test"})'
  const shadowed =
    'import * as Macro from "@lingui/core/macro"; function f(String){return Macro.defineMessage({message:String.raw`${1}s`,comment:"test"})}'
  for (const input of [escaped, shadowed]) {
    expect(() => transform(input)).toThrow('Use unshadowed String.raw')
  }
})

it('does not alter ordinary String.raw or a non-message macro property', () => {
  const code =
    'import * as Macro from "@lingui/core/macro"; export const raw=String.raw`x\\ny`; export const msg=Macro.msg({message:"Hello",comment:String.raw`x\\ny`})'
  const output = transform(code)
  expect(output.match(/String\.raw/g)).toHaveLength(2)
})
