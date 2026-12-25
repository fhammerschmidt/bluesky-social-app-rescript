import {type AnalyticsContextType} from '#/analytics'

type AnalyticsFeatures = Pick<AnalyticsContextType, 'features'>
export function isFollowingV2Eligible(ax: AnalyticsFeatures): boolean
export function isFollowingV2HomeDotEnabled(ax: AnalyticsFeatures): boolean
export function isFollowingV2HomeForkEnabled(ax: AnalyticsFeatures): boolean
