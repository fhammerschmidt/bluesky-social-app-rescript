import {type FeedTunerFn} from '#/lib/api/FeedTuner'
import {type FeedDescriptor} from '#/state/queries/post-feed'
export function useFeedTuners(feedDesc: FeedDescriptor): FeedTunerFn[]
