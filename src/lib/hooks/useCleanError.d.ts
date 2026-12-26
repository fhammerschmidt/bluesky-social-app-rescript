type CleanedError = {raw: string | undefined; clean: string | undefined}
export declare function useCleanError(): (error?: unknown) => CleanedError
