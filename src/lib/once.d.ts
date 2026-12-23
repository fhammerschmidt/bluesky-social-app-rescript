type Cb = () => void
export function callOnce(): (cb: Cb) => void
export function useCallOnce(cb: Cb): () => void
export function useCallOnce(cb?: undefined): (cb: Cb) => void
