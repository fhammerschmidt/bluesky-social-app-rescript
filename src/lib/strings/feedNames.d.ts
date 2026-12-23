import {type I18n} from '@lingui/core'

type FeedNameSource = {
  displayName: string
  uri: string
}

export function getLocalizedFeedName(feed: FeedNameSource, i18n: I18n): string
