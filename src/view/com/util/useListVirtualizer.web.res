module Geometry = BrowserGeometry
let estimatedRowHeight = 200.0
let overscan = 1.5
let minOverscan = 0.5
let cacheLimit = 5000

type cachedHeight = {width: float, height: float}
let heightCache: Map.t<string, cachedHeight> = Map.make()
let textCache: Map.t<string, string> = Map.make()

let putBounded = (cache, key, value) => {
  cache->Map.delete(key)->ignore
  cache->Map.set(key, value)
  if Map.size(cache) > cacheLimit {
    switch cache->Map.keys->IteratorObject.next {
    | Iterator.Yield({value}) => cache->Map.delete(value)->ignore
    | Return(_) => ()
    }
  }
}

let supportsFindInPage = ref(None)
let supportsScrollAnchoring = ref(None)

let canFindHiddenText = () =>
  switch supportsFindInPage.contents {
  | Some(supported) => supported
  | None =>
    let supported =
      typeof(Geometry.document) !== #undefined &&
        JsObject.hasProperty(BrowserMedia.body(Geometry.document), "onbeforematch")
    supportsFindInPage.contents = Some(supported)
    supported
  }

let hasNativeScrollAnchoring = node => {
  let supported = switch supportsScrollAnchoring.contents {
  | Some(supported) => supported
  | None =>
    let supported =
      typeof(Geometry.css) !== #undefined &&
        Geometry.supports(Geometry.css, "overflow-anchor", "auto")
    supportsScrollAnchoring.contents = Some(supported)
    supported
  }
  if !supported {
    false
  } else {
    let rec allowed = node =>
      if Geometry.overflowAnchor(Geometry.computedStyle(node)) === "none" {
        false
      } else {
        switch BrowserNavigation.parentElement(node)->Nullable.toOption {
        | None => true
        | Some(parent) => allowed(parent)
        }
      }
    allowed(node)
  }
}

let isHidden = node => Geometry.clientRects(node).length === 0

let getEstimate = heights => {
  let size = Map.size(heights)
  if size === 0 {
    estimatedRowHeight
  } else {
    let total = ref(0.0)
    for height of heights->Map.values->IteratorObject.asIterable {
      total.contents = total.contents + height
    }
    total.contents / Int.toFloat(size)
  }
}

let copyMap = source => source->Map.asIterable->Map.fromIterable

let seedMissing = (source, keys: array<string>, lookup) => {
  let next = ref(None)
  for key of keys {
    if source->Map.has(key) {
      continue
    }
    switch lookup(key) {
    | None => ()
    | Some(value) =>
      let target = switch next.contents {
      | Some(target) => target
      | None =>
        let target = copyMap(source)
        next.contents = Some(target)
        target
      }
      target->Map.set(key, value)
    }
  }
  next.contents->Option.getOr(source)
}

let seedHeights = (heights, keys, width) =>
  seedMissing(heights, keys, key =>
    switch heightCache->Map.get(key) {
    | Some({height, width: cachedWidth}) if width === None || width === Some(cachedWidth) =>
      Some(height)
    | _ => None
    }
  )

let seedTexts = (texts, keys) =>
  canFindHiddenText() ? seedMissing(texts, keys, key => textCache->Map.get(key)) : texts

type placeholder = {key: string, height: float, text: string}
type placeholders = {before: array<placeholder>, after: array<placeholder>}
type range = {start: int, end: int, startKey: option<string>}
type bounds = {start: int, end: int}
type viewport = {top: float, bottom: float, scrollPos: float}
type anchor = {key: string, top: float, scrollPos: float}
type scrollRoot = Null.t<React.ref<Nullable.t<Dom.element>>>

type args = {
  enabled: bool,
  keys: array<string>,
  initialNumToRender?: int,
  scrollRootRef: scrollRoot,
  isActive: bool,
}

type result = {
  start: int,
  end: int,
  topSpacerHeight: float,
  bottomSpacerHeight: float,
  placeholders: option<placeholders>,
  markerRef: React.ref<Nullable.t<Dom.element>>,
  observeRow: option<(string, Nullable.t<Dom.element>) => unit>,
  getScrollOffsetForIndex: int => Null.t<float>,
}

let getRoot = (root: scrollRoot) =>
  root->Null.toOption->Option.flatMap(ref => ref.current->Nullable.toOption)

let minInt = (a: int, b: int) => a < b ? a : b
let maxInt = (a: int, b: int) => a > b ? a : b

let useListVirtualizer = (
  {enabled, keys, ?initialNumToRender, scrollRootRef, isActive}: args,
): result => {
  let itemCount = Array.length(keys)
  let initialNumToRender = initialNumToRender->Option.getOr(10)
  let markerRef = React.useRef(Nullable.null)
  let (heights, setHeights) = ReactState.useLazyMapState(() => seedHeights(Map.make(), keys, None))
  let (texts, setTexts) = ReactState.useLazyMapState(() => seedTexts(Map.make(), keys))
  let (range, setRange) = React.useState((): option<range> => None)
  // The original production React Compiler retains these two potentially
  // expensive calculations across unrelated list rerenders.
  let (start, end) = React.useMemo5(() => {
    let (start, end) = switch range {
    | None => (0, minInt(itemCount, initialNumToRender))
    | Some({start, end, startKey}) =>
      switch startKey->Option.flatMap(key => keys->Array.indexOfOpt(key)) {
      | Some(shifted) if shifted !== start => (shifted, end + shifted - start)
      | _ => (start, end)
      }
    }
    let start = maxInt(0, minInt(start, itemCount))
    let end = maxInt(start, minInt(end, itemCount))
    enabled ? (start, end) : (0, itemCount)
  }, (enabled, initialNumToRender, itemCount, keys, range))
  let estimate = React.useMemo1(() => getEstimate(heights), [heights])
  let findable = enabled && canFindHiddenText()
  let topSpacerHeight = ref(0.0)
  let bottomSpacerHeight = ref(0.0)
  let before = []
  let after = []
  if enabled {
    for i in 0 to start - 1 {
      let key = keys->Array.getUnsafe(i)
      let height = heights->Map.get(key)->Option.getOr(estimate)
      topSpacerHeight.contents = topSpacerHeight.contents + height
      if findable {
        before->Array.push({key, height, text: texts->Map.get(key)->Option.getOr("")})
      }
    }
    for i in end to itemCount - 1 {
      let key = keys->Array.getUnsafe(i)
      let height = heights->Map.get(key)->Option.getOr(estimate)
      bottomSpacerHeight.contents = bottomSpacerHeight.contents + height
      if findable {
        after->Array.push({key, height, text: texts->Map.get(key)->Option.getOr("")})
      }
    }
  }

  let keysRef = React.useRef(keys)
  let heightsRef = React.useRef(heights)
  let textsRef = React.useRef(texts)
  let pendingTextsRef = React.useRef(None)
  let rangeRef = React.useRef(({start, end}: bounds))
  let enabledRef = React.useRef(enabled)
  let widthRef = React.useRef(None)
  let keyToNodeRef = React.useRef(Map.make())
  let nodeToKeyRef = React.useRef(Map.make())
  let resizeObserverRef = React.useRef(None)
  let manualAnchoringRef = React.useRef(None)
  let anchorRef = React.useRef(None)
  let recomputeFrameRef = React.useRef(None)
  React.useLayoutEffectOnEveryRender(() => {
    keysRef.current = keys
    heightsRef.current = heights
    if pendingTextsRef.current === None {
      textsRef.current = texts
    }
    rangeRef.current = {start, end}
    enabledRef.current = enabled
    None
  })

  let getViewport = React.useCallback1((): viewport =>
    switch getRoot(scrollRootRef) {
    | Some(root) =>
      let rect = Geometry.verticalRect(root)
      {top: rect.top, bottom: rect.bottom, scrollPos: Geometry.scrollTop(root)}
    | None => {top: 0.0, bottom: Geometry.innerHeight, scrollPos: BrowserNavigation.scrollY}
    }
  , [scrollRootRef])
  let getOffsets = React.useCallback0(() => {
    let currentKeys = keysRef.current
    let currentHeights = heightsRef.current
    let fallback = getEstimate(currentHeights)
    let offsets: array<float> = JsArray.newSparse(Array.length(currentKeys) + 1)
    offsets[0] = 0.0
    for i in 0 to Array.length(currentKeys) - 1 {
      offsets[
        i + 1
      ] =
        offsets->Array.getUnsafe(i) +
          currentHeights->Map.get(currentKeys->Array.getUnsafe(i))->Option.getOr(fallback)
    }
    offsets
  })
  let maintainAnchor = React.useCallback2(() => {
    if manualAnchoringRef.current === Some(true) {
      let viewport = getViewport()
      switch anchorRef.current {
      | Some(anchor) =>
        switch keyToNodeRef.current->Map.get(anchor.key) {
        | Some(node) if !isHidden(node) && viewport.scrollPos > 0.0 =>
          let expectedTop = anchor.top - (viewport.scrollPos - anchor.scrollPos)
          let delta = Geometry.verticalRect(node).top - expectedTop
          if Math.abs(delta) >= 1.0 {
            let options: Geometry.scrollOptions = {top: delta, behavior: #instant}
            switch getRoot(scrollRootRef) {
            | Some(root) => Geometry.scrollBy(root, options)
            | None => Geometry.windowScrollBy(options)
            }
          }
        | _ => ()
        }
      | None => ()
      }
      anchorRef.current = None
      let {start, end} = rangeRef.current
      let currentKeys = keysRef.current
      let scrollPos = getViewport().scrollPos
      for i in start to end - 1 {
        let key = currentKeys->Array.getUnsafe(i)
        switch keyToNodeRef.current->Map.get(key) {
        | Some(node) if !isHidden(node) =>
          let rect = Geometry.verticalRect(node)
          if rect.bottom > viewport.top {
            anchorRef.current = Some({key, top: rect.top, scrollPos})
            break
          }
        | _ => ()
        }
      }
    }
  }, (getViewport, scrollRootRef))
  let recompute = React.useCallback2(() => {
    switch markerRef.current->Nullable.toOption {
    | Some(marker) if enabledRef.current && !isHidden(marker) =>
      if manualAnchoringRef.current === None {
        manualAnchoringRef.current = Some(!hasNativeScrollAnchoring(marker))
      }
      let currentKeys = keysRef.current
      let count = Array.length(currentKeys)
      let offsets = getOffsets()
      let viewport = getViewport()
      let listTop = Geometry.verticalRect(marker).top
      let height = viewport.bottom - viewport.top
      let viewTop = viewport.top - listTop
      let viewBottom = viewport.bottom - listTop
      let current = rangeRef.current
      setRange(prev => {
        let covered = switch prev {
        | None => false
        | Some(_) =>
          let coveredTop =
            current.start === 0
              ? Float.Constants.negativeInfinity
              : offsets->Array.getUnsafe(current.start)
          let coveredBottom =
            current.end === count
              ? Float.Constants.positiveInfinity
              : offsets->Array.getUnsafe(current.end)
          coveredTop <= viewTop - height * minOverscan &&
            coveredBottom >= viewBottom + height * minOverscan
        }
        if covered {
          prev
        } else {
          let targetTop = viewTop - height * overscan
          let targetBottom = viewBottom + height * overscan
          let nextStart = ref(0)
          while (
            nextStart.contents < count &&
              offsets->Array.getUnsafe(nextStart.contents + 1) <= targetTop
          ) {
            nextStart.contents = nextStart.contents + 1
          }
          let nextEnd = ref(nextStart.contents)
          while (
            nextEnd.contents < count && offsets->Array.getUnsafe(nextEnd.contents) < targetBottom
          ) {
            nextEnd.contents = nextEnd.contents + 1
          }
          let start = nextStart.contents
          let end = nextEnd.contents
          let startKey = currentKeys[start]
          switch prev {
          | Some(previous)
            if current.start === start &&
            current.end === end &&
            previous.startKey === startKey => prev
          | _ => Some({start, end, startKey})
          }
        }
      })
    | _ => ()
    }
  }, (getOffsets, getViewport))
  let scheduleRecompute = React.useCallback2(() => {
    if recomputeFrameRef.current === None {
      recomputeFrameRef.current = Some(
        Timer.requestFrame(_ => {
          recomputeFrameRef.current = None
          maintainAnchor()
          recompute()
        }),
      )
    }
  }, (maintainAnchor, recompute))
  let handleResize = React.useCallback2((entries: array<BrowserPointer.resizeEntry>) => {
    let next = ref(None)
    for entry of entries {
      let target = entry.target
      switch nodeToKeyRef.current->Map.get(target) {
      | Some(key) if !isHidden(target) =>
        let (height, width) = switch BrowserPointer.borderBoxSize(entry)->Option.flatMap(sizes =>
          JsArray.getOptional(sizes, 0)
        ) {
        | Some(box) => (box.blockSize, box.inlineSize)
        | None => (BrowserPointer.offsetHeight(target), BrowserPointer.offsetWidth(target))
        }
        if widthRef.current !== None && widthRef.current !== Some(width) {
          let resized = Map.make()
          for currentKey of keysRef.current {
            switch heightCache->Map.get(currentKey) {
            | Some(cached) if cached.width === width => resized->Map.set(currentKey, cached.height)
            | _ => ()
            }
          }
          next.contents = Some(resized)
        }
        widthRef.current = Some(width)
        putBounded(heightCache, key, {width, height})
        let current = next.contents->Option.getOr(heightsRef.current)
        if current->Map.get(key) !== Some(height) {
          let target = switch next.contents {
          | Some(target) => target
          | None =>
            let target = copyMap(heightsRef.current)
            next.contents = Some(target)
            target
          }
          target->Map.set(key, height)
        }
      | _ => ()
      }
    }
    next.contents->Option.forEach(next => {
      heightsRef.current = next
      setHeights(next)
    })
    maintainAnchor()
    scheduleRecompute()
  }, (maintainAnchor, scheduleRecompute))
  let rememberText = React.useCallback0((key, node) => {
    if canFindHiddenText() {
      let text = Geometry.textContent(node)->Option.getOr("")
      putBounded(textCache, key, text)
      let current = pendingTextsRef.current->Option.getOr(textsRef.current)
      if current->Map.get(key) !== Some(text) {
        let pending = switch pendingTextsRef.current {
        | Some(pending) => pending
        | None =>
          let pending = copyMap(textsRef.current)
          pendingTextsRef.current = Some(pending)
          Timer.queueMicrotask(() => {
            let next = pendingTextsRef.current
            pendingTextsRef.current = None
            next->Option.forEach(
              next => {
                textsRef.current = next
                setTexts(next)
              },
            )
          })
          pending
        }
        pending->Map.set(key, text)
      }
    }
  })
  let observeRow = React.useCallback2((key, node) => {
    let resizeObserver = switch resizeObserverRef.current {
    | Some(observer) => observer
    | None =>
      let observer = BrowserPointer.resizeObserverEntries(handleResize)
      resizeObserverRef.current = Some(observer)
      observer
    }
    switch keyToNodeRef.current->Map.get(key) {
    | Some(previous) if Nullable.make(previous) !== node =>
      rememberText(key, previous)
      BrowserPointer.unobserve(resizeObserver, previous)
      nodeToKeyRef.current->Map.delete(previous)->ignore
      keyToNodeRef.current->Map.delete(key)->ignore
    | _ => ()
    }
    node
    ->Nullable.toOption
    ->Option.forEach(node => {
      keyToNodeRef.current->Map.set(key, node)
      nodeToKeyRef.current->Map.set(node, key)
      BrowserPointer.observe(resizeObserver, node)
    })
  }, (handleResize, rememberText))
  React.useEffect0(() => Some(
    () => {
      resizeObserverRef.current->Option.forEach(BrowserPointer.disconnect)
      recomputeFrameRef.current->Option.forEach(NativeView.cancelAnimationFrame)
    },
  ))
  React.useLayoutEffect2(() => {
    if enabled {
      let seeded = seedHeights(heightsRef.current, keys, widthRef.current)
      if seeded !== heightsRef.current {
        heightsRef.current = seeded
        setHeights(seeded)
      }
      if canFindHiddenText() && pendingTextsRef.current === None {
        let seededTexts = seedTexts(textsRef.current, keys)
        if seededTexts !== textsRef.current {
          textsRef.current = seededTexts
          setTexts(seededTexts)
        }
      }
    }
    None
  }, (enabled, keys))
  React.useLayoutEffectOnEveryRender(() => {
    if enabled {
      maintainAnchor()
      recompute()
    }
    None
  })
  React.useEffect4(() => {
    if !enabled || !isActive {
      None
    } else {
      let root = getRoot(scrollRootRef)
      switch root {
      | Some(root) =>
        BrowserNavigation.addPassiveSimpleListener(
          root,
          #scroll,
          scheduleRecompute,
          {passive: true},
        )
      | None => Geometry.addWindowScroll(scheduleRecompute, {passive: true})
      }
      Geometry.addWindowResize(scheduleRecompute)
      scheduleRecompute()
      Some(
        () => {
          switch root {
          | Some(root) => BrowserNavigation.removeSimpleListener(root, #scroll, scheduleRecompute)
          | None => Geometry.removeWindowScroll(scheduleRecompute)
          }
          Geometry.removeWindowResize(scheduleRecompute)
        },
      )
    }
  }, (enabled, isActive, scheduleRecompute, scrollRootRef))
  let getScrollOffsetForIndex = React.useCallback2(index => {
    switch markerRef.current->Nullable.toOption {
    | Some(marker) if index >= 0 && index < Array.length(keysRef.current) =>
      let offsets = getOffsets()
      let viewport = getViewport()
      let listTopInScroll = viewport.scrollPos + Geometry.verticalRect(marker).top - viewport.top
      let rowCenter = (offsets->Array.getUnsafe(index) + offsets->Array.getUnsafe(index + 1)) / 2.0
      Null.make(Math.max(0.0, listTopInScroll + rowCenter - (viewport.bottom - viewport.top) / 2.0))
    | _ => Null.null
    }
  }, (getOffsets, getViewport))
  {
    start,
    end,
    topSpacerHeight: topSpacerHeight.contents,
    bottomSpacerHeight: bottomSpacerHeight.contents,
    placeholders: findable ? Some({before, after}) : None,
    markerRef,
    observeRow: enabled ? Some(observeRow) : None,
    getScrollOffsetForIndex,
  }
}
