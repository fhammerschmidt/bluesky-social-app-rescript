const {transformSync} = require('@babel/core')
const adapter = require('./rescript-worklet-imports.cjs')

const transform = (code, filename = 'example.res.js') =>
  transformSync(code, {
    filename,
    babelrc: false,
    configFile: false,
    plugins: [adapter],
    ast: true,
    sourceMaps: true,
  })
const namespace = 'import * as Worklets from "react-native-worklets";'

it('forwards only a direct scheduleOnRN call inside an explicit generated worklet', () => {
  const result = transform(
    `${namespace} function ordinary(fn) { Worklets.scheduleOnRN(fn) } function callback(fn) { 'worklet'; Worklets.scheduleOnRN(fn) }`,
  )
  const imports = result.ast.program.body.filter(
    node => node.type === 'ImportDeclaration',
  )
  expect(imports).toHaveLength(2)
  expect(imports[0].specifiers[0].type).toBe('ImportNamespaceSpecifier')
  const named = imports[1].specifiers[0]
  expect(named.imported.name).toBe('scheduleOnRN')
  expect(result.code).toContain('Worklets.scheduleOnRN(fn)')
  expect(result.code).toContain(`${named.local.name}(fn)`)
  expect(result.map.sources).toEqual(['example.res.js'])
})
it('replaces an otherwise unused namespace without changing the source location of its call', () => {
  const result = transform(
    `${namespace}\nfunction callback(fn) { 'worklet'; Worklets.scheduleOnRN(fn) }`,
  )
  const [imported, callback] = result.ast.program.body
  expect(imported.specifiers[0].type).toBe('ImportSpecifier')
  expect(callback.body.body[0].expression.callee.loc.start.line).toBe(2)
})
it.each([
  'Worklets["scheduleOnRN"](fn)',
  'Worklets.scheduleOnRN',
  'Worklets.other(fn)',
  'Worklets',
])('rejects unsupported worklet runtime namespace use %s', expression => {
  expect(() =>
    transform(
      `${namespace} function callback(fn) { 'worklet'; ${expression} }`,
    ),
  ).toThrow('Use a direct scheduleOnRN call')
})
it('leaves ordinary aliases alone but rejects capturing them in an explicit worklet', () => {
  const ordinary = transform(
    `${namespace} const schedule = Worklets.scheduleOnRN; schedule(fn);`,
  )
  expect(ordinary.code).toContain('const schedule = Worklets.scheduleOnRN')
  expect(() =>
    transform(
      `${namespace} const schedule = Worklets.scheduleOnRN; function callback(fn) { 'worklet'; schedule(fn) }`,
    ),
  ).toThrow('do not capture its runtime alias')
})
it.each([
  'const runtime = Worklets; function callback(fn) { "worklet"; runtime.scheduleOnRN(fn) }',
  'const schedule = Worklets["scheduleOnRN"]; function callback(fn) { "worklet"; schedule(fn) }',
])('rejects direct captured namespace and computed scheduler aliases', body => {
  expect(() => transform(namespace + body)).toThrow(
    'do not capture its runtime alias',
  )
})
it('leaves shadowed bindings, unrelated modules and non-ReScript files untouched', () => {
  const shadowed = `${namespace} function callback(Worklets) { 'worklet'; Worklets.scheduleOnRN(fn) }`
  expect(transform(shadowed).code).toContain('Worklets.scheduleOnRN(fn)')
  const unrelated =
    'import * as Worklets from "other"; function callback(fn) { "worklet"; Worklets.scheduleOnRN(fn) }'
  expect(transform(unrelated).code).toContain('Worklets.scheduleOnRN(fn)')
  const source = `${namespace} function callback(fn) { 'worklet'; Worklets.scheduleOnRN(fn) }`
  expect(transform(source, 'example.ts').code).toContain(
    'Worklets.scheduleOnRN(fn)',
  )
})
