import {type app} from '#/lexicons'
import {type SharePlatformId} from './catalog'
export declare function getInstalledSharePlatforms(options?: {
  associated?: app.bsky.actor.defs.ProfileAssociated
}): Promise<SharePlatformId[]>
