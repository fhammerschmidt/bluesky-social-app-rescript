let enabledLogLevels: dict<array<LoggerTypes.level>> = dict{
  "debug": [#debug, #info, #log, #warn, #error],
  "info": [#info, #log, #warn, #error],
  "log": [#log, #warn, #error],
  "warn": [#warn, #error],
  "error": [#error],
}

let prepareMetadata = (metadata: LoggerTypes.metadata): LoggerTypes.metadata => {
  let result = dict{}
  for key of Array.asIterable(Dict.keysToArray(metadata)) {
    let value = Dict.getUnsafe(metadata, key)
    let value = if JsObject.isError(value) {
      JsValue.methodToStringNullable(value)->JsValue.toUnknown
    } else {
      value
    }
    if (
      !(
        typeof(value) === #object &&
        value !== JsValue.toUnknown(Nullable.null) &&
        JsObject.ownEnumerableKeys(value)->Array.length === 0 &&
        JsObject.constructorOf(value) === JsObject.objectConstructor
      )
    ) {
      JsObject.defineTypedProperty(
        result,
        key,
        {
          value,
          enumerable: true,
          configurable: true,
          writable: true,
        },
      )->ignore
    }
  }
  result
}
