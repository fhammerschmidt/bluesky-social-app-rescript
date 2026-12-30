module Style = NativeStyle
type message = {id: int, text: string}

type scrollMetrics = {
  contentOffset: {"x": float, "y": float},
  layoutMeasurement: NativeEvents.size,
  contentSize: NativeEvents.size,
}

@react.component
let make = () => {
  let (animated, setAnimated) = React.useState(() => false)
  let ref = React.useRef(Nullable.null)
  let data = React.useMemo0(() =>
    Array.fromInitializer(~length=100, index => {id: index, text: `Message ${Int.toString(index)}`})
  )
  <>
    <NativeView
      style={Style.Object(
        dict{"width": JsValue.toUnknown("100%"), "height": JsValue.toUnknown(300.)},
      )}
    >
      <ScrollContext
        onScroll={@directive("'worklet'") (event, _) => {
          let metrics = {
            contentOffset: event.contentOffset,
            layoutMeasurement: event.layoutMeasurement,
            contentSize: event.contentSize,
          }
          Console.log(JsObject.stringify(JsValue.toUnknown(metrics)))
        }}
      >
        <AppList
          data={Null.make(data)}
          renderItem={Null.make((info: AppList.renderInfo<message>) =>
            <NativeView
              style={Style.Object(
                dict{
                  "padding": JsValue.toUnknown(10.),
                  "borderBottomWidth": JsValue.toUnknown(1.),
                  "borderBottomColor": JsValue.toUnknown("rgba(0,0,0,0.1)"),
                },
              )}
            >
              <Typography.TextView>{React.string(info.item.text)}</Typography.TextView>
            </NativeView>
          )}
          keyExtractor={(item, _) => Int.toString(item.id)}
          disableFullWindowScroll=true
          style={Style.Object(dict{"flex": JsValue.toUnknown(1.)})}
          onStartReached={_ => Console.log("Start Reached")}
          onEndReached={_ => Console.log("End Reached (threshold of 2)")}
          onEndReachedThreshold=2.
          ref={ReactRef.Object(ref)}
          disableVirtualization=true
        />
      </ScrollContext>
    </NativeView>
    <NativeView
      style={Style.Object(
        dict{
          "flexDirection": JsValue.toUnknown("row"),
          "gap": JsValue.toUnknown(10.),
          "alignItems": JsValue.toUnknown("center"),
        },
      )}
    >
      <ToggleItem
        name="a"
        label="Click me"
        value=animated
        onChange={_ => setAnimated(prev => !prev)}
        children={ReactElements.RenderChild.node(
          <>
            <ToggleChoice.CheckboxView />
            <ToggleChoice.LabelTextView>
              {React.string("Animated Scrolling")}
            </ToggleChoice.LabelTextView>
          </>,
        )}
      />
    </NativeView>
    <Button
      variant=#solid
      color=#primary
      size=#large
      label="Scroll to End"
      onPress={_ =>
        ref.current
        ->Nullable.toOption
        ->Option.forEach(handle =>
          handle.ViewsTypes.scrollToOffset({animated: Null.make(animated), offset: 0.})
        )}
    >
      <Button.Text>{React.string("Scroll to Top")}</Button.Text>
    </Button>
    <Button
      variant=#solid
      color=#primary
      size=#large
      label="Scroll to End"
      onPress={_ =>
        ref.current
        ->Nullable.toOption
        ->Option.forEach(handle =>
          handle.ViewsTypes.scrollToEnd(Some({animated: Null.make(animated)}))
        )}
    >
      <Button.Text>{React.string("Scroll to End")}</Button.Text>
    </Button>
    <Button
      variant=#solid
      color=#primary
      size=#large
      label="Scroll to Offset 100"
      onPress={_ =>
        ref.current
        ->Nullable.toOption
        ->Option.forEach(handle =>
          handle.ViewsTypes.scrollToOffset({animated: Null.make(animated), offset: 500.})
        )}
    >
      <Button.Text>{React.string("Scroll to Offset 500")}</Button.Text>
    </Button>
  </>
}

let \"ListContained" = make
