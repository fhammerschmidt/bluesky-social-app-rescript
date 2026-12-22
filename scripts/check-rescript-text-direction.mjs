import assert from 'node:assert/strict'
import {mkdtemp, readFile, rm, writeFile} from 'node:fs/promises'
import path from 'node:path'
import {runInNewContext} from 'node:vm'
import Metro from 'metro'

import config from '../metro.config.ts'

const root = config.projectRoot
const temporary = await mkdtemp(path.join(root, 'rescript-smoke-'))
const entry = path.join(temporary, 'entry.js')

try {
  await writeFile(
    entry,
    `import {isRTLText} from '#/lib/strings/textDirection'
globalThis.textDirectionSmoke = [isRTLText('עברית'), isRTLText('English'), isRTLText('🦋 123'), isRTLText('𞤀 English')]
`,
  )

  for (const platform of ['android', 'ios', 'web']) {
    const variant = platform === 'web' ? 'web' : 'native'
    const expectedFile = path.join(
      root,
      'src/lib/strings',
      `textDirection.${variant}.res.js`,
    )
    const resolved = new Set()
    const originalResolver = config.resolver.resolveRequest
    const bundle = await Metro.runBuild(
      {
        ...config,
        maxWorkers: 1,
        watchFolders: [...new Set([root, ...config.watchFolders])],
        resolver: {
          ...config.resolver,
          useWatchman: false,
          resolveRequest(context, name, platform) {
            const result = originalResolver(context, name, platform)
            if (name.endsWith('/textDirection')) {
              assert.equal(result.type, 'sourceFile')
              resolved.add(result.filePath)
            }
            return result
          },
        },
      },
      {
        entry,
        platform,
        dev: false,
        minify: false,
        sourceMap: true,
        sourceMapUrl: 'bundle.js.map',
      },
    )
    assert.deepEqual([...resolved], [expectedFile])
    const context = {console, setTimeout, clearTimeout}
    runInNewContext(bundle.code, context)
    assert.deepEqual(
      Array.from(context.textDirectionSmoke),
      platform === 'web'
        ? [false, false, false, false]
        : [true, false, false, true],
    )
    const sourceMap = JSON.parse(await readFile(expectedFile + '.map', 'utf8'))
    assert.ok(
      sourceMap.sources.some(source =>
        source.endsWith(`textDirection.${variant}.res`),
      ),
    )
    console.log(`${platform}: ${path.relative(root, expectedFile)}`)
  }
} finally {
  await rm(temporary, {recursive: true, force: true})
}
