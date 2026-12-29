type hasher
type digest
type cid
type hasherConfig = {name: string, code: int, encode: Uint8Array.t => Uint8Array.t}

@module("js-sha256") @scope("sha256")
external sha256Buffer: Uint8Array.t => ArrayBuffer.t = "arrayBuffer"

@module("multiformats/hashes/hasher") external makeHasher: hasherConfig => hasher = "from"
@send external digest: (hasher, Uint8Array.t) => promise<digest> = "digest"
@module("multiformats/cid") @scope("CID") external createV1: (int, digest) => cid = "createV1"
@send external toString: cid => string = "toString"

// Imported dynamically by the caller, so cborg remains out of the initial bundle.
@module("@ipld/dag-cbor") external encodeDagCbor: unknown => Uint8Array.t = "encode"

// A raw JavaScript object can have an ordinary or null prototype, or be an
// array, a class instance, or a primitive. Only plain objects/arrays recurse.
@unboxed
type rec hashValue =
  | Array(array<hashValue>)
  | Object(dict<hashValue>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

// Exhaustive runtime view; all JavaScript representations are covered.
external hashValue: 'a => hashValue = "%identity"
