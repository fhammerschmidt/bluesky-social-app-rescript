@@jsxConfig({version: 4, module_: "WidgetRuntime"})

let registry = WidgetNative.registryModule()
let () = WidgetNative.importCompose()
let () = WidgetNative.importComposeModifiers()
let () = WidgetNative.importJsxRuntime()

let layout =
  @directive("'widget'") (
    props: LayoutTypes.layoutProps,
    environment: WidgetNative.androidEnvironment,
  ) => {
    let isDark = environment.colorScheme === "dark"
    let topics = switch LayoutTypes.layoutTopics(props) {
    | Nullable.Value(topics) => topics
    | _ => []
    }
    let backgroundColor = isDark ? "#10161F" : "#FFFFFF"
    let textColor = isDark ? "#F1F3F5" : "#0A0A0A"
    let secondaryTextColor = isDark ? "#AEBBC9" : "#536471"
    let borderColor = isDark ? "#2E4052" : "#E5E7EB"
    let rootDestination = "https://bsky.app/search?ref_src=widget"
    <ExpoWidgetCompose.Column
      modifiers={[
        ExpoWidgetCompose.fillMaxSize(),
        ExpoWidgetCompose.cornerRadius(20.0),
        ExpoWidgetCompose.background(backgroundColor),
        ExpoWidgetCompose.paddingAll(16.0),
      ]}
    >
      <ExpoWidgetCompose.Button url=rootDestination modifiers={[ExpoWidgetCompose.fillMaxWidth()]}>
        <ExpoWidgetCompose.Row
          verticalAlignment=#center
          modifiers={[ExpoWidgetCompose.fillMaxWidth(), ExpoWidgetCompose.padding(0., 0., 0., 6.)]}
        >
          <ExpoWidgetCompose.Image
            source={{uri: "notification_icon"}}
            tint="#0085FF"
            modifiers={[ExpoWidgetCompose.size(16., 16.)]}
          />
          <ExpoWidgetCompose.Spacer modifiers={[ExpoWidgetCompose.width(6.)]} />
          <ExpoWidgetCompose.Text
            color=textColor maxLines=1.0 style={{fontSize: 15., fontWeight: Bold}}
          >
            {WidgetRuntime.string(
              switch LayoutTypes.layoutTitle(props) {
              | Nullable.Value(title) => title
              | _ => "Trending on Bluesky"
              },
            )}
          </ExpoWidgetCompose.Text>
        </ExpoWidgetCompose.Row>
      </ExpoWidgetCompose.Button>
      {if Array.length(topics)->Int.toFloat > 0.0 {
        <ExpoWidgetCompose.LazyColumn modifiers={[ExpoWidgetCompose.fillMaxSize()]}>
          {WidgetRuntime.array(
            topics->Array.mapWithIndex((topic: LayoutTypes.topic, index) =>
              <ExpoWidgetCompose.Column
                key=topic.destination modifiers={[ExpoWidgetCompose.fillMaxWidth()]}
              >
                <ExpoWidgetCompose.Button
                  url=topic.destination modifiers={[ExpoWidgetCompose.fillMaxWidth()]}
                >
                  <ExpoWidgetCompose.Row
                    modifiers={[
                      ExpoWidgetCompose.fillMaxWidth(),
                      ExpoWidgetCompose.padding(0., 5., 0., 5.),
                    ]}
                  >
                    <ExpoWidgetCompose.Text
                      color=secondaryTextColor
                      style={{fontSize: 14., fontWeight: Medium}}
                      modifiers={[ExpoWidgetCompose.width(22.)]}
                    >
                      {WidgetRuntime.string(Float.toString(Int.toFloat(index) + 1.0) ++ ".")}
                    </ExpoWidgetCompose.Text>
                    <ExpoWidgetCompose.Column modifiers={[ExpoWidgetCompose.fillMaxWidth()]}>
                      <ExpoWidgetCompose.Text
                        color=textColor style={{fontSize: 14., fontWeight: Bold}}
                      >
                        {WidgetRuntime.string(topic.displayName)}
                      </ExpoWidgetCompose.Text>
                      {switch topic.description {
                      | Nullable.Value(description) if description != "" =>
                        <ExpoWidgetCompose.Text
                          color=secondaryTextColor maxLines=1.0 style={{fontSize: 12.}}
                        >
                          {WidgetRuntime.string(description)}
                        </ExpoWidgetCompose.Text>
                      | _ => WidgetRuntime.null
                      }}
                    </ExpoWidgetCompose.Column>
                  </ExpoWidgetCompose.Row>
                </ExpoWidgetCompose.Button>
                {if Int.toFloat(index) < Array.length(topics)->Int.toFloat - 1.0 {
                  <ExpoWidgetCompose.Box
                    modifiers={[
                      ExpoWidgetCompose.fillMaxWidth(),
                      ExpoWidgetCompose.height(1.),
                      ExpoWidgetCompose.background(borderColor),
                    ]}
                  />
                } else {
                  WidgetRuntime.null
                }}
              </ExpoWidgetCompose.Column>
            ),
          )}
        </ExpoWidgetCompose.LazyColumn>
      } else {
        <ExpoWidgetCompose.Button url=rootDestination modifiers={[ExpoWidgetCompose.fillMaxSize()]}>
          <ExpoWidgetCompose.Column
            modifiers={[
              ExpoWidgetCompose.fillMaxSize(),
              ExpoWidgetCompose.padding(0., 12., 0., 0.),
            ]}
          >
            <ExpoWidgetCompose.Text color=secondaryTextColor maxLines=3.0 style={{fontSize: 13.}}>
              {WidgetRuntime.string(
                switch LayoutTypes.layoutEmptyMessage(props) {
                | Nullable.Value(message) => message
                | _ => "Open Bluesky to load trending topics."
                },
              )}
            </ExpoWidgetCompose.Text>
            {switch LayoutTypes.layoutTopics(props) {
            | Nullable.Value(_) => WidgetRuntime.null
            | _ =>
              <ExpoWidgetCompose.Column>
                <ExpoWidgetCompose.Spacer modifiers={[ExpoWidgetCompose.height(12.)]} />
                <ExpoWidgetCompose.Row
                  modifiers={[
                    ExpoWidgetCompose.cornerRadius(16.),
                    ExpoWidgetCompose.background("#0085FF"),
                    ExpoWidgetCompose.padding(14., 7., 14., 7.),
                  ]}
                >
                  <ExpoWidgetCompose.Text
                    color="#FFFFFF" maxLines=1.0 style={{fontSize: 13., fontWeight: Bold}}
                  >
                    {WidgetRuntime.string("Open Bluesky")}
                  </ExpoWidgetCompose.Text>
                </ExpoWidgetCompose.Row>
              </ExpoWidgetCompose.Column>
            }}
          </ExpoWidgetCompose.Column>
        </ExpoWidgetCompose.Button>
      }}
    </ExpoWidgetCompose.Column>
  }

let default = WidgetNative.createWidget(registry, "TrendingTopicsWidget", layout, {})
