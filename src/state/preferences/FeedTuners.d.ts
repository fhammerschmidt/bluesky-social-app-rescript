import {type FeedTunerFn} from '#/lib/api/FeedTuner'
import {type FeedDescriptor} from '#/state/queries/LegacyPostFeedQuery'
export function useFeedTuners(feedDesc: FeedDescriptor): FeedTunerFn[]
