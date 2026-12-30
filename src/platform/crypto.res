// Preserve the legacy bare crypto alias for web dependencies. It exposes the
// original browser global, not a polyfill or a Node crypto implementation.
type t
@val external globalCrypto: t = "crypto"
let default = globalCrypto
