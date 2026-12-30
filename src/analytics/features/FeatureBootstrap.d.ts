import {type FeatureApiResponse} from '@growthbook/growthbook'
export function readFeatureBootstrap(options: {
  apiHost: string
  clientKey: string
}): FeatureApiResponse | undefined
