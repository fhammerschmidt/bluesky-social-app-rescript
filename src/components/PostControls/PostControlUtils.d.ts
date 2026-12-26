import {type app} from '#/lexicons'

export declare function isPostLoggedInOnly(
  post: app.bsky.feed.defs.PostView,
): boolean
export declare function useFormatPostStatCount(): (
  postStatCount: number,
) => string
