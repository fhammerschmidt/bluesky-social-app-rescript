// Use the actual cross-platform SHA-256 implementation, not Node's crypto API.
let sha256 = ContentHash.makeHasher({
  name: "sha2-256",
  code: 0x12,
  encode: bytes => Uint8Array.fromBuffer(ContentHash.sha256Buffer(bytes)),
})

let isLexBlob = value =>
  JsValue.isTruthy(value) &&
  typeof(value) == #object &&
  JsObject.get(value, "$type") === JsValue.toUnknown("blob") &&
  JsObject.hasProperty(value, "ref") &&
  JsObject.hasProperty(value, "mimeType")

let isPlainObject = object => {
  let proto = JsObject.getPrototypeOf(object)
  switch proto {
  | Null.Value(value) => value === JsObject.objectPrototype
  | Null => true
  }
}

let rec prepareForHashing = (value: ContentHash.hashValue) =>
  if isLexBlob(JsValue.toUnknown(value)) {
    value
  } else {
    switch value {
    | ContentHash.Array(values) =>
      let pure = ref(true)
      let mapped = values->Array.map(current => {
        let next = prepareForHashing(current)
        if current !== next {
          pure.contents = false
        }
        next
      })
      pure.contents ? value : Array(mapped)
    | Object(fields) if isPlainObject(fields) =>
      let pure = ref(true)
      let result = dict{}
      NativeControl.forInKeys(fields, key => {
        let current = fields->Dict.getUnsafe(key)
        switch current {
        | Undefined => pure.contents = false
        | _ =>
          let next = prepareForHashing(current)
          if current !== next {
            pure.contents = false
          }
          result->Dict.set(key, next)
        }
      })
      pure.contents ? value : Object(result)
    | _ => value
    }
  }

let computeCid = async record => {
  // Load DAG-CBOR only when publishing a thread; hashing preserves IPLD blobs.
  let encode = await import(ContentHash.encodeDagCbor)
  let prepared = prepareForHashing(ContentHash.hashValue(record))
  let encoded = encode(JsValue.toUnknown(prepared))
  let digest = await ContentHash.digest(sha256, encoded)
  ContentHash.createV1(0x71, digest)->ContentHash.toString
}
