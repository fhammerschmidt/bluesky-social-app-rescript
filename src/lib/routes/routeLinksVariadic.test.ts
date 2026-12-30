import {makeListLink, makeProfileLink} from '#/lib/routes/links'

it('keeps the native variadic profile link ABI', () => {
  const profile = {
    did: 'did:plc:aaaaaaaaaaaaaaaaaaaaaaaa',
    handle: 'example.invalid',
  }
  expect(makeProfileLink.length).toBe(1)
  expect(makeProfileLink(profile)).toBe('/profile/example.invalid')
  expect(makeProfileLink(profile, 'post', '日本語', '')).toBe(
    '/profile/example.invalid/post/日本語/',
  )
  expect(
    makeProfileLink({...profile, handle: 'handle.invalid'}, 'followers'),
  ).toBe('/profile/did:plc:aaaaaaaaaaaaaaaaaaaaaaaa/followers')
})

it('keeps the native variadic list link ABI', () => {
  expect(makeListLink.length).toBe(2)
  expect(makeListLink('did:plc:a', 'list')).toBe(
    '/profile/did:plc:a/lists/list',
  )
  expect(makeListLink('did:plc:a', 'list', 'members', '日本語', '')).toBe(
    '/profile/did:plc:a/lists/list/members/日本語/',
  )
})
