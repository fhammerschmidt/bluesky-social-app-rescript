import {initialPage, visible} from './ProfileScreenTabPlan'

const defaults = {
  hasLabeler: false,
  showReplies: false,
  isMe: false,
  showFeeds: false,
  showStarterPacks: false,
  showLists: false,
}

it('keeps logged-out deep links and private tabs in the original order', () => {
  expect(visible(defaults)).toEqual(['Posts', 'Media', 'Videos'])
  const tabs = visible({...defaults, showReplies: true, showLists: true})
  expect(tabs).toEqual(['Posts', 'Replies', 'Media', 'Videos', 'Lists'])
  expect(initialPage(tabs, 'replies')).toBe(1)
  expect(initialPage(tabs, 'lists')).toBe(4)
  expect(initialPage(tabs, 'likes')).toBe(0)
})

it('puts moderation lists beside labels and preserves the existing route fallback', () => {
  const tabs = visible({
    ...defaults,
    hasLabeler: true,
    showReplies: true,
    isMe: true,
    showFeeds: true,
    showStarterPacks: true,
    showLists: true,
  })
  expect(tabs).toEqual([
    'Labels',
    'Lists',
    'Posts',
    'Replies',
    'Likes',
    'Feeds',
    'StarterPacks',
  ])
  expect(initialPage(tabs, 'posts')).toBe(2)
  expect(initialPage(tabs, 'starter-packs')).toBe(6)
  expect(initialPage(tabs, 'media')).toBe(0)
  expect(initialPage(tabs, undefined)).toBe(0)
})
