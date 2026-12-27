let \"ACTIVE_POLL_INTERVAL" = 4000.0
let \"MESSAGE_SCREEN_POLL_INTERVAL" = 30000.0
let \"BACKGROUND_POLL_INTERVAL" = 60000.0

// How many messages each page of history loads.
let \"HISTORY_PAGE_SIZE" = AppEnv.isNative ? 30 : 60
let \"NETWORK_FAILURE_STATUSES" = [1, 408, 425, 429, 500, 502, 503, 504, 522, 524]
