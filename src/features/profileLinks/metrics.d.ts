import {type useAnalytics} from '#/analytics'
import {type ProfileLink} from './profileLinkTypes'
export function logProfileLinkChanges(
  ax: ReturnType<typeof useAnalytics>,
  before: ProfileLink[],
  after: ProfileLink[],
): void
