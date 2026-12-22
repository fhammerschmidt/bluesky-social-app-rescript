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
import {getMentionAt, insertMentionAt} from '#/lib/strings/mentionManip'
import {topicKey} from '#/lib/strings/topics'
import {isEmailMaybeInvalid} from '#/lib/strings/email'
import {checkAndFormatResetCode} from '#/lib/strings/password'
import {combinedDisplayName} from '#/lib/strings/displayNames'
globalThis.accountSmoke = [isEmailMaybeInvalid('a@gnail.com', {parse: () => ({isIcann: true})}), checkAndFormatResetCode('abcdef1234'), checkAndFormatResetCode('---'), combinedDisplayName({handle:'a.test', displayName:'✅Alice'})]
globalThis.composerSmoke = [getMentionAt('🦋 @', 4), insertMentionAt('🦋 @', 4, 'alice.com'), topicKey('E\u0301cole')]
globalThis.textDirectionSmoke = [isRTLText('עברית'), isRTLText('English'), isRTLText('🦋 123'), isRTLText('𞤀 English')]
`,
  )

  for (const platform of ['android', 'ios', 'web']) {
    const variant = platform === 'web' ? 'web' : 'native'
    const expectedFiles = [
      `textDirection.${variant}.res.js`,
      'mentionManip.res.js',
      'topics.res.js',
      'email.res.js',
      'password.res.js',
      'displayNames.res.js',
    ].map(file => path.join(root, 'src/lib/strings', file))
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
            if (
              /\/(textDirection|mentionManip|topics|email|password|displayNames)$/.test(
                name,
              )
            ) {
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
    assert.deepEqual([...resolved].sort(), expectedFiles.slice().sort())
    const context = {console, setTimeout, clearTimeout}
    runInNewContext(bundle.code, context)
    assert.deepEqual(
      Array.from(context.textDirectionSmoke),
      platform === 'web'
        ? [false, false, false, false]
        : [true, false, false, true],
    )
    assert.deepEqual(JSON.parse(JSON.stringify(context.composerSmoke)), [
      {value: '', index: 3},
      '🦋 @alice.com ',
      'école',
    ])
    assert.deepEqual(Array.from(context.accountSmoke), [
      true,
      'ABCDE-F1234',
      false,
      'Alice (@a.test)',
    ])
    for (const expectedFile of expectedFiles) {
      const sourceMap = JSON.parse(
        await readFile(expectedFile + '.map', 'utf8'),
      )
      assert.ok(
        sourceMap.sources.some(source =>
          source.endsWith(path.basename(expectedFile, '.js')),
        ),
      )
    }
    console.log(
      `${platform}: ${expectedFiles.map(file => path.relative(root, file)).join(', ')}`,
    )
  }
} finally {
  await rm(temporary, {recursive: true, force: true})
}
