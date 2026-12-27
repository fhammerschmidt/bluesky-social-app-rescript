export declare const DEFAULT_POLL_INTERVAL: number
export declare const BACKGROUND_POLL_INTERVAL: number

/** The most logs `chat.bsky.convo.getLog` returns in one call. */
export declare const LOG_PAGE_SIZE: number

/**
 * How many full pages of logs one poll fetches before deciding it's too far
 * behind to replay them, and skipping ahead to the present instead.
 */
export declare const MAX_CATCH_UP_PAGES: number
