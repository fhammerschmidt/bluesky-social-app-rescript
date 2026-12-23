import {RichText} from '@bsky/sdk/richtext'

import {richTextToString} from './richTextHelpers'
import {shortenLinks, stripInvalidMentions} from './richTextManip'

test.each([undefined, null, []])(
  'treats each absent/empty SDK facets value identically without changing the object: %s',
  facets => {
    const rt = new RichText({text: 'plain 🦋'})
    const getter = jest.fn(() => facets)
    Object.defineProperty(rt, 'facets', {get: getter, configurable: true})
    expect(shortenLinks(rt)).toBe(rt)
    expect(getter).toHaveBeenCalledTimes(1)
    expect(stripInvalidMentions(rt)).toBe(rt)
    expect(getter).toHaveBeenCalledTimes(2)
    expect(richTextToString(rt, false)).toBe('plain 🦋')
    expect(getter).toHaveBeenCalledTimes(3)
  },
)
