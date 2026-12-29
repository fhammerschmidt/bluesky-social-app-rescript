export {isNetworkError} from '#/lib/networkError'
export declare function cleanError(e: unknown): string
/**
 * The PDS answers an app-password-scope rejection with the lexicon code
 * `InvalidToken` and a message of 'Bad token scope' or 'Bad token method'
 * (pipethrough), so the typed path matches the code AND the message. The
 * pre-migration check compared against 'TokenInvalid', which the PDS never
 * sends - the string fallback was doing all the work.
 */
export declare function isErrorMaybeAppPasswordPermissions(e: unknown): boolean
/**
 * Intended to capture "User cancelled" or "Crop cancelled" errors
 * that we often get from expo modules such @bsky.app/expo-image-crop-tool
 *
 * The exact name has changed in the past so let's just see if the string
 * contains "cancel"
 */
export declare function isCancelledError(e: unknown): boolean
export declare function isRetryableHttpStatus(status: number): boolean
export declare function shouldRetryError(e: unknown): boolean
