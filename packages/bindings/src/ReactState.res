// A direct setter for an optional string-valued polymorphic variant.
// Unlike a general value setter, this cannot mistake a function for an updater.
@module("react")
external useOptionalVariantState: option<[> ] as 'a> => (option<'a>, option<'a> => unit) =
  "useState"

@module("react")
external useNullStringState: Null.t<string> => (Null.t<string>, Null.t<string> => unit) = "useState"

@module("react")
external useStringArrayState: array<string> => (array<string>, array<string> => unit) = "useState"

// No dependency array: refresh the imperative handle after every committed render.
@module("react")
external useImperativeHandleEveryRender: (
  option<React.ref<Null.t<'value>>>,
  unit => 'value,
) => unit = "useImperativeHandle"

@module("react")
external useBoolState: bool => (bool, bool => unit) = "useState"

@module("react")
external useStringState: string => (string, string => unit) = "useState"

@module("react")
external useVariantState: ([> ] as 'a) => ('a, 'a => unit) = "useState"

@module("react")
external useLazyIntState: (unit => int) => (int, int => unit) = "useState"

@module("react")
external useFloatState: float => (float, float => unit) = "useState"

@module("react") external useArrayState: array<'a> => (array<'a>, array<'a> => unit) = "useState"

@module("react")
external useNullFloatState: Null.t<float> => (Null.t<float>, Null.t<float> => unit) = "useState"

@module("react")
external useIntState: int => (int, int => unit) = "useState"

@set external setContextDisplayName: (React.Context.t<'a>, string) => unit = "displayName"

@module("react")
external useLazyStringState: (unit => string) => (string, string => unit) = "useState"

@module("react") external useLazyBoolState: (unit => bool) => (bool, bool => unit) = "useState"

@module("react")
external useEmptyStringState: unit => (option<string>, option<string> => unit) = "useState"

@module("react")
external useLazyOptionalDateState: (unit => option<Date.t>) => (option<Date.t>, Date.t => unit) =
  "useState"

@module("react")
external useNullVariantState: Null.t<[> ] as 'a> => (Null.t<'a>, Null.t<'a> => unit) = "useState"

@module("react")
external useLazySetState: (unit => Set.t<'a>) => (Set.t<'a>, Set.t<'a> => unit) = "useState"

module OptionalString = {
  @unboxed
  type update = Set(string) | @as(undefined) Clear | Modify(option<string> => option<string>)

  @module("react")
  external useLazyState: (unit => option<string>) => (option<string>, update => unit) = "useState"
}

module NullString = {
  @unboxed
  type update = Set(string) | @as(null) Clear | Modify(Null.t<string> => Null.t<string>)

  @module("react")
  external useState: Null.t<string> => (Null.t<string>, update => unit) = "useState"
}

@module("react")
external useDictState: dict<'a> => (dict<'a>, (dict<'a> => dict<'a>) => unit) = "useState"

@module("react")
external useStringEffectEvent: (string => unit) => string => unit = "useEffectEvent"

@module("react")
external useNullIntState: Null.t<int> => (Null.t<int>, Null.t<int> => unit) = "useState"

@module("react")
external useFloatUpdaterState: float => (float, (float => float) => unit) = "useState"

module StringUpdate = {
  @unboxed type update = Set(string) | Modify(string => string)
  @module("react") external useState: string => (string, update => unit) = "useState"
}

@module("react")
external useLazyArrayState: (unit => array<'a>) => (array<'a>, array<'a> => unit) = "useState"

@module("react")
external useNullArrayState: Null.t<array<'a>> => (Null.t<array<'a>>, Null.t<array<'a>> => unit) =
  "useState"

@module("react") external useDictValueState: dict<'a> => (dict<'a>, dict<'a> => unit) = "useState"

@module("react")
external useEffect8: (unit => option<unit => unit>, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h)) => unit =
  "useEffect"

@module("react")
external useCallback8: ('fn, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h)) => 'fn = "useCallback"

@module("react")
external useMemo8: (unit => 'result, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h)) => 'result = "useMemo"

// A nullable native state can receive a present string-valued status directly.
@module("react")
external useNullableVariantValueState: Nullable.t<[> ] as 'a> => (Nullable.t<'a>, 'a => unit) =
  "useState"

@module("react")
external useNullableStringState: Nullable.t<string> => (
  Nullable.t<string>,
  Nullable.t<string> => unit,
) = "useState"

@module("react")
external useEmptyArrayState: unit => (option<array<'a>>, array<'a> => unit) = "useState"

@module("react")
external useCallback9: ('fn, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i)) => 'fn = "useCallback"

// React 19 accepts both object and cleanup-capable callback refs.
@module("react")
external useImperativeHandleEveryRenderRef: (ReactRef.t<'value>, unit => 'value) => unit =
  "useImperativeHandle"

// Native React 19 forwardRef supports object and cleanup-capable callback refs.
@module("react")
external forwardRefWithRefs: (('props, ReactRef.t<'value>) => React.element) => React.component<
  'props,
> = "forwardRef"

module NullUpdate = {
  @unboxed
  type update<'a> = | @as(null) Clear | Modify(Null.t<'a> => Null.t<'a>)

  @module("react")
  external useState: Null.t<'a> => (Null.t<'a>, update<'a> => unit) = "useState"
}

@module("react")
external useLazyOptionalFloatState: (unit => option<float>) => (
  option<float>,
  option<float> => unit,
) = "useState"

@module("react")
external useImperativeHandleRef: (option<ReactRef.t<'value>>, unit => 'value, array<'dep>) => unit =
  "useImperativeHandle"

@module("react")
external useNullRectState: Null.t<NativeDimensions.rect> => (
  Null.t<NativeDimensions.rect>,
  Null.t<NativeDimensions.rect> => unit,
) = "useState"

module IntUpdate = {
  @unboxed type update = Set(int) | Modify(int => int)
  @module("react") external useState: int => (int, update => unit) = "useState"
}

module BoolUpdate = {
  @unboxed type update = Set(bool) | Modify(bool => bool)
  @module("react") external useState: bool => (bool, update => unit) = "useState"
}

// For nullable record state, and for state that starts null but is updated
// directly by a native callback supplying only the non-null record.
@module("react")
external useNullRecordState: Null.t<'a> => (Null.t<'a>, Null.t<'a> => unit) = "useState"

@module("react")
external useNullStateValueSetter: Null.t<'a> => (Null.t<'a>, 'a => unit) = "useState"

module FloatUpdate = {
  @unboxed type update = Set(float) | Modify(float => float)
  @module("react") external useState: float => (float, update => unit) = "useState"
}

// React treats a function-valued state argument as an updater, so retain the
// original lazy updater when storing a dynamically loaded class/function.
@module("react")
external useEmptyFunctionState: unit => (option<'fn>, (unit => 'fn) => unit) = "useState"

module ArrayUpdate = {
  @unboxed type update<'a> = Set(array<'a>) | Modify(array<'a> => array<'a>)
  @module("react") external useState: array<'a> => (array<'a>, update<'a> => unit) = "useState"

  @module("react")
  external useLazyState: (unit => array<'a>) => (array<'a>, update<'a> => unit) = "useState"
}

// For plain non-function data values such as a selected SDK record, preserve
// React's direct value setter rather than introducing a functional updater.
@module("react")
external useOptionalDataState: option<'a> => (option<'a>, option<'a> => unit) = "useState"

@module("react")
external useLazyVariantState: (unit => ([> ] as 'a)) => ('a, 'a => unit) = "useState"

@module("react")
external useCallback12: ('fn, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l)) => 'fn =
  "useCallback"

@module("react")
external useMemo12: (unit => 'result, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l)) => 'result =
  "useMemo"

@module("react")
external useLazyNullableStringState: (unit => Nullable.t<string>) => (
  Nullable.t<string>,
  Nullable.t<string> => unit,
) = "useState"

@module("react")
external useEmptyIntState: unit => (option<int>, option<int> => unit) = "useState"

@module("react")
external useMemo9: (unit => 'result, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i)) => 'result = "useMemo"

@module("react")
external useMemo10: (unit => 'result, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j)) => 'result =
  "useMemo"

@module("react")
external useMemo17: (
  unit => 'result,
  ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm, 'n, 'o, 'p, 'q),
) => 'result = "useMemo"

@module("react")
external useLazyNullableBoolState: (unit => Nullable.t<bool>) => (
  Nullable.t<bool>,
  Nullable.t<bool> => unit,
) = "useState"

@module("react")
external useSizeState: NativeEvents.size => (NativeEvents.size, NativeEvents.size => unit) =
  "useState"

@module("react")
external useEffectEveryRender: (unit => unit) => unit = "useEffect"

module DictUpdate = {
  @unboxed type update<'a> = Set(dict<'a>) | Modify(dict<'a> => dict<'a>)
  @module("react") external useState: dict<'a> => (dict<'a>, update<'a> => unit) = "useState"
}

@module("react") external useLazyFloatState: (unit => float) => (float, float => unit) = "useState"

@module("react") external useEmptyFloatState: unit => (option<float>, float => unit) = "useState"

// Original JS useState(undefined) may later receive a raw nullish width.
@module("react")
external useNullableFloatState: Nullable.t<float> => (Nullable.t<float>, float => unit) = "useState"

@module("react")
external useSetUpdaterState: Set.t<'a> => (Set.t<'a>, (Set.t<'a> => Set.t<'a>) => unit) = "useState"

@module("react")
external useBoolUpdaterState: bool => (bool, (bool => bool) => unit) = "useState"

// State starts as undefined; the consumer forwards the native direct setter.
@module("react")
external useUninitializedDataState: unit => (option<'a>, 'a => unit) = "useState"

@module("react")
external useCallback11: ('fn, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k)) => 'fn = "useCallback"

@module("react")
external useImperativeHandleRef3: (
  option<ReactRef.t<'value>>,
  unit => 'value,
  ('a, 'b, 'c),
) => unit = "useImperativeHandle"

module HorizontalPosition = {
  type position = {x: float, width: float}
  @unboxed type update = Set(position) | Modify(Null.t<position> => Null.t<position>)

  @module("react")
  external useState: Null.t<position> => (Null.t<position>, update => unit) = "useState"
}

// React 19 use() may subscribe to a context conditionally, unlike useContext.
@module("react") external useContextConditionally: React.Context.t<'value> => 'value = "use"

@module("react")
external useLazyOptionalVariantState: (unit => option<[> ] as 'a>) => (
  option<'a>,
  option<'a> => unit,
) = "useState"

// Native React.Dispatch has value and functional-update overloads. The
// typed views retain the single native setter function identity.
type dispatcher<'value>
external dispatchValue: dispatcher<'value> => 'value => unit = "%identity"
external dispatchUpdate: dispatcher<'value> => ('value => 'value) => unit = "%identity"
external asDispatcher: ('value => unit) => dispatcher<'value> = "%identity"

@module("react")
external useOptionalDispatchState: unit => (option<'a>, dispatcher<option<'a>>) = "useState"

@module("react")
external useMemo11: (unit => 'result, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k)) => 'result =
  "useMemo"

// A concrete data initial state with the original native dispatcher.
@module("react")
external useDataDispatchState: 'value => ('value, dispatcher<'value>) = "useState"

@module("react")
external useOptionalBoolState: option<bool> => (option<bool>, option<bool> => unit) = "useState"

@module("react")
external useLazyOptionalBoolState: (unit => option<bool>) => (option<bool>, option<bool> => unit) =
  "useState"

@module("react")
external useOptionalArrayState: option<array<'a>> => (
  option<array<'a>>,
  option<array<'a>> => unit,
) = "useState"

module OptionalDictUpdate = {
  @unboxed
  type update<'a> =
    Set(dict<'a>) | @as(undefined) Clear | Modify(option<dict<'a>> => option<dict<'a>>)

  @module("react")
  external useState: option<dict<'a>> => (option<dict<'a>>, update<'a> => unit) = "useState"
}

@module("react")
external useLazyDataDispatchState: (unit => 'value) => ('value, dispatcher<'value>) = "useState"

// Legacy feed planner and row callback retain the original measured memo dependencies.
@module("react")
external useMemo21: (
  unit => 'result,
  ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm, 'n, 'o, 'p, 'q, 'r, 's, 't, 'u),
) => 'result = "useMemo"

@module("react")
external useCallback14: ('fn, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm, 'n)) => 'fn =
  "useCallback"

@module("react")
external useEffect9: (unit => option<unit => unit>, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i)) => unit =
  "useEffect"

@set external setComponentDisplayName: (React.component<'props>, string) => unit = "displayName"

@module("react")
external useLazyMapState: (unit => Map.t<'key, 'value>) => (
  Map.t<'key, 'value>,
  Map.t<'key, 'value> => unit,
) = "useState"

@module("react")
external useImperativeHandleRef2: (ReactRef.t<'value>, unit => 'value, ('a, 'b)) => unit =
  "useImperativeHandle"

@module("react")
external useCallback10: ('fn, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j)) => 'fn = "useCallback"

@module("react")
external useEffect12: (
  unit => option<unit => unit>,
  ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l),
) => unit = "useEffect"

@module("react") external useEffectEvent2: (('a, 'b) => unit) => ('a, 'b) => unit = "useEffectEvent"

@module("react-dom") external flushSync: (unit => unit) => unit = "flushSync"

@module("react")
external useMemo14: (
  unit => 'result,
  ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm, 'n),
) => 'result = "useMemo"

// Native useState setters accept the stored JS value directly. In an
// optional-data state, do not box a raw undefined assignment as Some(undefined).
external dispatchOptionalData: dispatcher<option<'value>> => 'value => unit = "%identity"

@module("react")
external useImperativeHandleRef4: (
  option<ReactRef.t<'value>>,
  unit => 'value,
  ('a, 'b, 'c, 'd),
) => unit = "useImperativeHandle"

@module("react")
external useCallback27: (
  'fn,
  (
    'a,
    'b,
    'c,
    'd,
    'e,
    'f,
    'g,
    'h,
    'i,
    'j,
    'k,
    'l,
    'm,
    'n,
    'o,
    'p,
    'q,
    'r,
    's,
    't,
    'u,
    'v,
    'w,
    'x,
    'y,
    'z,
    'aa,
  ),
) => 'fn = "useCallback"

@module("react")
external useMemo13: (
  unit => 'result,
  ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm),
) => 'result = "useMemo"

@module("react")
external useCallback13: ('fn, ('a, 'b, 'c, 'd, 'e, 'f, 'g, 'h, 'i, 'j, 'k, 'l, 'm)) => 'fn =
  "useCallback"
