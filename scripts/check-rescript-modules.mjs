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
import {parseLinkingUrl} from '#/lib/parseLinkingUrl'
import {getAppQrContext, getAppQrUrl} from '#/features/appQrCard/appQrUrls'
import {getInviteShareUrl} from '#/features/inviteFriends/inviteFriendsUrls'
import {createWidgetTopicUrl, parseWidgetTopicClick} from '#/features/trendingWidget/trendingWidgetLinks'
import {getProfileTabIndex} from '#/lib/routes/profileTabs'
import {makeActivityListLink, parseActivityListUris} from '#/screens/Atmosphere/ActivityTab/data/activityListLinks'
import {parseStarterPackUri} from '#/lib/strings/starterPack'
const qr = getAppQrContext('Profile', {name:'alice.test'})
const widget = new URL(createWidgetTopicUrl('/search', {rank: 2}))
const activity = makeActivityListLink(['at://alice.test/app.bsky.feed.post/3abc', 'nope'])
globalThis.routingSmoke = [parseLinkingUrl('bluesky://intent/x').href, getAppQrUrl(qr), getInviteShareUrl('@alice.test'), parseWidgetTopicClick(widget), getProfileTabIndex('posts', Object.create({posts:1}), 4), parseActivityListUris(activity.split('?uris=')[1]), parseStarterPackUri('at://alice.test/app.bsky.graph.starterpack/3abc')]
import {clamp} from '#/lib/numbers'
import {formatTime} from '#/lib/media/video/formatTime'
import {planParts} from '#/lib/media/video/multipart/planParts'
import {createProgressAggregator} from '#/lib/media/video/multipart/aggregateProgress'
import {createQualitySearch} from '#/lib/media/image/qualitySearch'
const search = createQualitySearch(1000)
const progress = []
createProgressAggregator(1000, p => progress.push(p))(1,500)
search.record(search.nextQuality(), 950, 'payload')
let planError
try {planParts(1, 0)} catch (e) {planError = e.message}
globalThis.mediaSmoke = [clamp(2, 0, 1), formatTime(65), planParts(3, 2), progress, search.best, search.nextQuality(), planError]
import {isEmailMaybeInvalid} from '#/lib/strings/email'
import {checkAndFormatResetCode} from '#/lib/strings/password'
import {combinedDisplayName} from '#/lib/strings/displayNames'
globalThis.accountSmoke = [isEmailMaybeInvalid('a@gnail.com', {parse: () => ({isIcann: true})}), checkAndFormatResetCode('abcdef1234'), checkAndFormatResetCode('---'), combinedDisplayName({handle:'a.test', displayName:'✅Alice'})]
globalThis.composerSmoke = [getMentionAt('🦋 @', 4), insertMentionAt('🦋 @', 4, 'alice.com'), topicKey('E\u0301cole')]
globalThis.textDirectionSmoke = [isRTLText('עברית'), isRTLText('English'), isRTLText('🦋 123'), isRTLText('𞤀 English')]
import {timeout} from '#/lib/async/timeout'
import {wait} from '#/lib/async/wait'
import {createLimit} from '#/lib/async/limit'
import {accumulate} from '#/lib/async/accumulate'
globalThis.asyncSmoke = (async () => {
  const limit = createLimit(1)
  const started = []
  const first = limit(async () => {started.push('a'); await timeout(1); return 42})
  const second = limit(async () => {started.push('b'); return 7})
  const value = await wait(1, Promise.all([first, second]))
  const pages = await accumulate(async cursor => cursor ? {items:[2]} : {cursor:'next',items:[1]})
  return [started, value, pages]
})()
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
    ]
      .map(file => path.join(root, 'src/lib/strings', file))
      .concat(
        [
          'numbers.res.js',
          'async/timeout.res.js',
          'async/wait.res.js',
          'async/limit.res.js',
          'async/accumulate.res.js',
          'media/video/formatTime.res.js',
          'media/video/multipart/planParts.res.js',
          'media/video/multipart/aggregateProgress.res.js',
          'media/image/qualitySearch.res.js',
        ].map(file => path.join(root, 'src/lib', file)),
      )
      .concat(
        [
          'lib/parseLinkingUrl.res.js',
          'features/appQrCard/appQrUrls.res.js',
          'features/inviteFriends/inviteFriendsUrls.res.js',
          'features/trendingWidget/trendingWidgetLinks.res.js',
          'lib/routes/profileTabs.res.js',
          'screens/Atmosphere/ActivityTab/data/activityListLinks.res.js',
          'lib/strings/starterPack.res.js',
        ].map(file => path.join(root, 'src', file)),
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
            if (
              /\/(textDirection|mentionManip|topics|email|password|displayNames|numbers|formatTime|planParts|aggregateProgress|qualitySearch|parseLinkingUrl|appQrUrls|inviteFriendsUrls|trendingWidgetLinks|profileTabs|activityListLinks|starterPack|timeout|wait|limit|accumulate)$/.test(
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
    const context = {
      console,
      setTimeout,
      clearTimeout,
      URL,
      URLSearchParams,
      TextEncoder,
      TextDecoder,
    }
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
    assert.deepEqual(JSON.parse(JSON.stringify(context.mediaSmoke)), [
      1,
      '1:05',
      [
        {partNumber: 1, offset: 0, size: 2},
        {partNumber: 2, offset: 2, size: 1},
      ],
      [0.5],
      {quality: 90, size: 950, payload: 'payload'},
      null,
      'partSize must be positive',
    ])
    assert.deepEqual(JSON.parse(JSON.stringify(context.routingSmoke)), [
      'bluesky:///intent/x',
      'https://bsky.app/profile/alice.test?ref=web_qr',
      'https://bsky.app/profile/alice.test',
      {path: '/search', rank: 2},
      4,
      ['at://alice.test/app.bsky.feed.post/3abc'],
      {name: 'alice.test', rkey: '3abc'},
    ])
    assert.deepEqual(JSON.parse(JSON.stringify(await context.asyncSmoke)), [
      ['a', 'b'],
      [42, 7],
      [1, 2],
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
