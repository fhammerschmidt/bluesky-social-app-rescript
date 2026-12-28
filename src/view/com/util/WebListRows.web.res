open WebListRowsTypes
module Style = NativeStyle

@module("#/lib/hooks/useNonReactiveCallback")
external useResizeCallback: ((float, float) => unit) => (float, float) => unit =
  "useNonReactiveCallback"

@module("#/lib/hooks/useNonReactiveCallback")
external useIntersectionCallback: (array<IntersectionObserver.entry> => unit) => array<
  IntersectionObserver.entry,
> => unit = "useNonReactiveCallback"

let useResizeObserver = (ref: domRef, onResize) => {
  let handleResize = useResizeCallback(onResize->Option.getOr((_, _) => ()))
  let isActive = Option.isSome(onResize)
  React.useEffect3(() => {
    if isActive {
      let observer = BrowserPointer.resizeObserverEntries(entries =>
        BatchedUpdates.batchedUpdates(
          () => {
            for entry of Array.asIterable(entries) {
              let rect = entry->BrowserPointer.contentRect
              handleResize(rect.width, rect.height)
            }
          },
        )
      )
      let node = ref.current->Nullable.getUnsafe
      observer->BrowserPointer.observe(node)
      Some(() => observer->BrowserPointer.unobserve(node))
    } else {
      None
    }
  }, (handleResize, isActive, ref))
}

let visibilityStyle = NativeApi.StyleSheet.create({
  "visibilityDetector": Style.Object(
    dict{"pointerEvents": JsValue.toUnknown("none"), "zIndex": JsValue.toUnknown(-1)},
  ),
})["visibilityDetector"]

@react.componentWithProps
let visibilityImpl = (
  {?root, ?topMargin, ?bottomMargin, onVisibleChange, ?style}: visibilityProps,
) => {
  let topMargin = topMargin->Option.getOr("0px")
  let bottomMargin = bottomMargin->Option.getOr("0px")
  let tailRef = React.useRef(Nullable.null)
  let isIntersecting = React.useRef(false)
  let handleIntersection = useIntersectionCallback(entries =>
    BatchedUpdates.batchedUpdates(() => {
      for entry of Array.asIterable(entries) {
        if entry.isIntersecting !== isIntersecting.current {
          isIntersecting.current = entry.isIntersecting
          onVisibleChange(entry.isIntersecting)
        }
      }
    })
  )
  React.useEffect4(() => {
    let root = switch root {
    | Some(Null.Value(ref)) => ref.current->Nullable.toOption->Null.fromOption
    | _ => Null.null
    }
    let observer = IntersectionObserver.makeMargin(
      handleIntersection,
      {root, rootMargin: topMargin ++ " 0px " ++ bottomMargin ++ " 0px"},
    )
    let tail = tailRef.current
    switch tail {
    | Nullable.Value(node) => observer->IntersectionObserver.observeDom(node)
    | _ => ()
    }
    Some(
      () =>
        switch tail {
        | Nullable.Value(node) => observer->IntersectionObserver.unobserveDom(node)
        | _ => ()
        },
    )
  }, (bottomMargin, handleIntersection, topMargin, root))
  <NativeView.WebRefView
    ref=tailRef style={Styles.addStyle(visibilityStyle, ViewsTypes.style(style))}
  />
}

module Visibility = {
  let make = React.memo(visibilityImpl)
}

@react.componentWithProps
let edgeVisibility = (
  {?root, ?topMargin, ?bottomMargin, containerRef, onVisibleChange}: edgeProps,
) => {
  let (containerHeight, setContainerHeight) = ReactState.useLazyFloatState(() => 0.0)
  useResizeObserver(containerRef, Some((_, height) => setContainerHeight(height)))
  <Visibility
    key={JsValue.toString(containerHeight)} ?root ?topMargin ?bottomMargin onVisibleChange
  />
}

module EdgeVisibility = {
  let make = edgeVisibility
}

@react.componentWithProps
let rowImpl = (
  {rowKey, item, index, renderItem, onItemSeen, registerRowNode, observeRow}: rowProps,
) => {
  let rowRef = React.useRef(Nullable.null)
  let intersectionTimeout = React.useRef(None)
  let handleIntersection = useIntersectionCallback(entries =>
    BatchedUpdates.batchedUpdates(() => {
      switch onItemSeen {
      | None => ()
      | Some(onItemSeen) =>
        for entry of Array.asIterable(entries) {
          if entry.isIntersecting {
            switch intersectionTimeout.current {
            | None =>
              intersectionTimeout.current = Some(
                Timer.setTimeout(
                  () => {
                    intersectionTimeout.current = None
                    onItemSeen(item, Some(index))
                  },
                  500.0,
                ),
              )
            | Some(_) => ()
            }
          } else {
            switch intersectionTimeout.current {
            | Some(timer) =>
              Timer.clearTimeout(timer)
              intersectionTimeout.current = None
            | None => ()
            }
          }
        }
      }
    })
  )
  React.useEffect2(() => {
    switch onItemSeen {
    | None => None
    | Some(_) =>
      let observer = IntersectionObserver.makeMargin(
        handleIntersection,
        {rootMargin: "0px 0px -200px 0px"},
      )
      let row = rowRef.current
      switch row {
      | Nullable.Value(node) => observer->IntersectionObserver.observeDom(node)
      | _ => ()
      }
      Some(
        () => {
          switch intersectionTimeout.current {
          | Some(timer) =>
            Timer.clearTimeout(timer)
            intersectionTimeout.current = None
          | None => ()
          }
          switch row {
          | Nullable.Value(node) => observer->IntersectionObserver.unobserveDom(node)
          | _ => ()
          }
        },
      )
    }
  }, (handleIntersection, onItemSeen))
  // Index registry for scrolling to a mounted row.
  React.useEffect2(() => {
    registerRowNode(index, rowRef.current)
    Some(() => registerRowNode(index, Nullable.null))
  }, (index, registerRowNode))
  React.useEffect2(() => {
    switch observeRow {
    | None => None
    | Some(observeRow) =>
      observeRow(rowKey, rowRef.current)
      Some(() => observeRow(rowKey, Nullable.null))
    }
  }, (rowKey, observeRow))
  // Match the original React Compiler cache across extraData-only row renders.
  let child = React.useMemo3(() =>
    switch renderItem {
    | Nullable.Value(render) => render({item, index, separators: Null.null})
    | _ => React.null
    }
  , (renderItem, item, index))
  switch renderItem {
  | Nullable.Value(_) =>
    <NativeView.WebListRow ref=rowRef dataSet={{listRow: ""}}>{child}</NativeView.WebListRow>
  | _ => React.null
  }
}

module Row = {
  let make = React.memo(rowImpl)
}

// React only types the hidden attribute as a boolean; the browser supports until-found.
let setHiddenUntilFound = ReactDOM.Ref.callbackDomRef(node => {
  switch node {
  | Nullable.Value(node) => node->BrowserGeometry.setAttribute("hidden", "until-found")
  | _ => ()
  }
  None
})

@react.componentWithProps
let placeholderImpl = ({height, text}: placeholderProps) =>
  <div
    ref=setHiddenUntilFound
    style={ReactDOM.Style.unsafeAddStyle(
      {},
      {"height": height, "overflow": "hidden", "color": "transparent"},
    )}
  >
    {React.string(text)}
  </div>

module FindablePlaceholder = {
  let make = React.memo(placeholderImpl)
}
