import {router} from '#/routes'
import {getProfileTabIndex} from './profileTabs'

describe('getProfileTabIndex', () => {
  const indexes = {
    posts: 2,
    replies: 3,
    media: 4,
    videos: 5,
    feeds: 6,
    'starter-packs': 7,
    lists: 8,
  }

  it.each([
    ['posts', 2],
    ['replies', 3],
    ['media', 4],
    ['videos', 5],
    ['feeds', 6],
    ['starter-packs', 7],
    ['lists', 8],
  ])('resolves the %s tab', (tab, index) => {
    expect(getProfileTabIndex(tab, indexes, 0)).toBe(index)
  })

  it.each([undefined, '', 'unknown'])('defaults %s to posts', tab => {
    expect(getProfileTabIndex(tab, indexes, 2)).toBe(2)
  })

  it('defaults to posts when the requested tab is not available', () => {
    expect(getProfileTabIndex('replies', {posts: 2, replies: null}, 2)).toBe(2)
  })

  it('defaults inherited property names to posts', () => {
    expect(getProfileTabIndex('toString', indexes, 2)).toBe(2)
  })

  it.each([
    'posts',
    'replies',
    'media',
    'videos',
    'feeds',
    'starter-packs',
    'lists',
  ])('parses profile links with tab=%s', tab => {
    expect(router.matchPath(`/profile/alice.test?tab=${tab}`)).toEqual([
      'Profile',
      {name: 'alice.test', tab},
    ])
  })
})

it('does not access inherited getter properties', () => {
  const indexes = Object.create({
    get posts() {
      throw new Error('inherited getter must not run')
    },
  })
  expect(getProfileTabIndex('posts', indexes, 10)).toBe(10)
  Object.defineProperty(indexes, 'posts', {value: 0})
  expect(getProfileTabIndex('posts', indexes, 10)).toBe(0)
})
