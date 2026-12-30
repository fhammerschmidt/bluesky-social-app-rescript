type sort = [#top | #oldest | #newest]
type view = [#linear | #tree]
type props = {sort: sort, view: view, setSort: sort => unknown, setView: view => unknown}

let renderTrigger = (analytics, translate, trigger: ThreadHeaderUi.InlineMenu.triggerProps) => {
  let triggerProps = ThreadHeaderUi.InlineMenu.rawTriggerProps(trigger)
  let onPress = ThreadHeaderUi.InlineMenu.triggerPress(triggerProps)
  // The actual native target lowers rest to Babel's helper; web retains
  // native own-property spread.
  let rest = ThreadHeaderUi.isWeb
    ? JsObject.omitOwnEnumerable(triggerProps, ["onPress"])
    : JsObject.restProps(triggerProps, ["onPress"])
  let prefix = dict{
    "label": JsValue.toUnknown(translate(Lingui.msgTag`Thread options`)),
    "size": JsValue.toUnknown("small"),
    "variant": JsValue.toUnknown("ghost"),
    "color": JsValue.toUnknown("secondary"),
    "shape": JsValue.toUnknown("round"),
    "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop10),
    "onPress": JsValue.toUnknown(() => {
      PostUi.metricEvent(analytics, MetricEvent.threadClickHeaderMenuOpen, {})
      onPress()->ignore
    }),
  }
  let children = () =>
    <ThreadHeaderUi.HeaderIcon
      icon={SvgIconSettingsSlider.\"SettingsSliderVertical_Stroke2_Corner0_Rounded"} size=#md
    />
  let props = if ThreadHeaderUi.isWeb {
    // Object spread defines data properties, including enumerable symbols.
    rest
    ->JsObject.ownKeys
    ->Array.forEach(key =>
      JsObject.defineProperty(
        prefix,
        key,
        {
          value: JsObject.getOwnValue(rest, key),
          enumerable: true,
          configurable: true,
          writable: true,
        },
      )->ignore
    )
    JsObject.defineProperty(
      prefix,
      JsObject.String("children"),
      {
        value: JsValue.toUnknown(children()),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )
  } else {
    JsObject.assignTwo(prefix, rest, dict{"children": JsValue.toUnknown(children())})
  }
  React.jsx(RescriptUi.rawButton, props)
}

@get external sort: props => sort = "sort"
@get external view: props => view = "view"
@get external setSort: props => sort => unknown = "setSort"
@get external setView: props => view => unknown = "setView"

let \"HeaderDropdown" = React.component((props: props) => {
  let sort = sort(props)
  let view = view(props)
  let setSort = setSort(props)
  let setView = setView(props)
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  <ThreadHeaderUi.InlineMenu.Root>
    <ThreadHeaderUi.InlineMenu.Trigger label={translate(Lingui.msgTag`Thread options`)}>
      {renderTrigger(analytics, translate, _)}
    </ThreadHeaderUi.InlineMenu.Trigger>
    <ThreadHeaderUi.InlineMenu.Outer>
      <ThreadHeaderUi.InlineMenu.LabelText>
        {translate(Lingui.msgTag`Show replies as`)}
      </ThreadHeaderUi.InlineMenu.LabelText>
      <ThreadHeaderUi.InlineMenu.Item
        label={translate(Lingui.msgTag`Linear`)} onPress={() => setView(#linear)}
      >
        <ThreadHeaderUi.InlineMenu.ItemText>
          {translate(Lingui.msgTag`Linear`)}
        </ThreadHeaderUi.InlineMenu.ItemText>
        <ThreadHeaderUi.InlineMenu.ItemRadio selected={view == #linear} />
      </ThreadHeaderUi.InlineMenu.Item>
      <ThreadHeaderUi.InlineMenu.Item
        label={translate(Lingui.msgTag`Threaded`)} onPress={() => setView(#tree)}
      >
        <ThreadHeaderUi.InlineMenu.ItemText>
          {translate(Lingui.msgTag`Threaded`)}
        </ThreadHeaderUi.InlineMenu.ItemText>
        <ThreadHeaderUi.InlineMenu.ItemRadio selected={view == #tree} />
      </ThreadHeaderUi.InlineMenu.Item>
      <ThreadHeaderUi.InlineMenu.LabelText>
        {translate(Lingui.msgTag`Reply sorting`)}
      </ThreadHeaderUi.InlineMenu.LabelText>
      <ThreadHeaderUi.InlineMenu.Item
        label={translate(Lingui.msgTag`Top replies first`)} onPress={() => setSort(#top)}
      >
        <ThreadHeaderUi.InlineMenu.ItemText>
          {translate(Lingui.msgTag`Top replies first`)}
        </ThreadHeaderUi.InlineMenu.ItemText>
        <ThreadHeaderUi.InlineMenu.ItemRadio selected={sort == #top} />
      </ThreadHeaderUi.InlineMenu.Item>
      <ThreadHeaderUi.InlineMenu.Item
        label={translate(Lingui.msgTag`Oldest replies first`)} onPress={() => setSort(#oldest)}
      >
        <ThreadHeaderUi.InlineMenu.ItemText>
          {translate(Lingui.msgTag`Oldest replies first`)}
        </ThreadHeaderUi.InlineMenu.ItemText>
        <ThreadHeaderUi.InlineMenu.ItemRadio selected={sort == #oldest} />
      </ThreadHeaderUi.InlineMenu.Item>
      <ThreadHeaderUi.InlineMenu.Item
        label={translate(Lingui.msgTag`Newest replies first`)} onPress={() => setSort(#newest)}
      >
        <ThreadHeaderUi.InlineMenu.ItemText>
          {translate(Lingui.msgTag`Newest replies first`)}
        </ThreadHeaderUi.InlineMenu.ItemText>
        <ThreadHeaderUi.InlineMenu.ItemRadio selected={sort == #newest} />
      </ThreadHeaderUi.InlineMenu.Item>
    </ThreadHeaderUi.InlineMenu.Outer>
  </ThreadHeaderUi.InlineMenu.Root>
})

let make = \"HeaderDropdown"
