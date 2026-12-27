let layout =
  @directive("'widget'") (
    props: TrendingWidgetTypes.layoutProps,
    environment: ExpoWidgets.iosEnvironment,
  ) => {
    let isDark = environment.colorScheme === "dark"
    let isSmall = environment.widgetFamily === "systemSmall"
    let isMedium = environment.widgetFamily === "systemMedium"
    let topicLimit = isSmall || isMedium ? 3.0 : 5.0
    let topics = switch TrendingWidgetTypes.layoutTopics(props) {
    | Nullable.Value(topics) => topics
    | _ => []
    }->JsArray.slice(0.0, topicLimit)
    let leadingWidth = isSmall ? 12.0 : 14.0
    let backgroundColor = isDark ? "#10161F" : "#FFFFFF"
    let textColor = isDark ? "#F1F3F5" : "#0A0A0A"
    let secondaryTextColor = isDark ? "#AEBBC9" : "#536471"
    let borderColor = isDark ? "#2E4052" : "#E5E7EB"
    let rootDestination = `https://bsky.app/search?ref_src=widget&ref_size=${environment.widgetFamily}`
    let topicRow = (topic: TrendingWidgetTypes.topic, rank: float) => {
      let row = if isSmall {
        <ExpoWidgetSwiftUi.HStack
          alignment=#top spacing=5.0 modifiers={[ExpoWidgetSwiftUi.padding({vertical: 3.0})]}
        >
          <ExpoWidgetSwiftUi.Text
            modifiers={[
              ExpoWidgetSwiftUi.frame({width: leadingWidth, alignment: #leading}),
              ExpoWidgetSwiftUi.font({size: 12.0, weight: #medium}),
              ExpoWidgetSwiftUi.foregroundStyle(secondaryTextColor),
            ]}
          >
            {React.float(rank)}
            {React.string(".")}
          </ExpoWidgetSwiftUi.Text>
          <ExpoWidgetSwiftUi.Text
            modifiers={[
              ExpoWidgetSwiftUi.font({size: 12.0, weight: #semibold}),
              ExpoWidgetSwiftUi.foregroundStyle(textColor),
              ExpoWidgetSwiftUi.lineLimit(3.),
              ExpoWidgetSwiftUi.minimumScaleFactor(0.8),
            ]}
          >
            {React.string(topic.displayName)}
          </ExpoWidgetSwiftUi.Text>
          <ExpoWidgetSwiftUi.Spacer minLength=0.0 />
        </ExpoWidgetSwiftUi.HStack>
      } else {
        <ExpoWidgetSwiftUi.HStack
          alignment=#top
          spacing=6.0
          modifiers={[ExpoWidgetSwiftUi.padding({vertical: isMedium ? 3. : 7.})]}
        >
          <ExpoWidgetSwiftUi.Text
            modifiers={[
              ExpoWidgetSwiftUi.frame({width: leadingWidth, alignment: #leading}),
              ExpoWidgetSwiftUi.font({size: isMedium ? 13. : 14., weight: #medium}),
              ExpoWidgetSwiftUi.foregroundStyle(secondaryTextColor),
            ]}
          >
            {React.float(rank)}
            {React.string(".")}
          </ExpoWidgetSwiftUi.Text>
          <ExpoWidgetSwiftUi.VStack alignment=#leading spacing=2.0>
            <ExpoWidgetSwiftUi.Text
              modifiers={[
                ExpoWidgetSwiftUi.font({size: isMedium ? 13. : 14., weight: #semibold}),
                ExpoWidgetSwiftUi.foregroundStyle(textColor),
                ExpoWidgetSwiftUi.lineLimit(1.),
                ExpoWidgetSwiftUi.minimumScaleFactor(0.8),
              ]}
            >
              {React.string(topic.displayName)}
            </ExpoWidgetSwiftUi.Text>
            {switch topic.description {
            | Nullable.Value(description) if description != "" =>
              <ExpoWidgetSwiftUi.Text
                modifiers={[
                  ExpoWidgetSwiftUi.font({size: isMedium ? 10. : 11.}),
                  ExpoWidgetSwiftUi.foregroundStyle(secondaryTextColor),
                  ExpoWidgetSwiftUi.lineLimit(2.),
                ]}
              >
                {React.string(description)}
              </ExpoWidgetSwiftUi.Text>
            | _ => React.null
            }}
          </ExpoWidgetSwiftUi.VStack>
          <ExpoWidgetSwiftUi.Spacer minLength=0.0 />
        </ExpoWidgetSwiftUi.HStack>
      }
      isSmall
        ? row
        : <ExpoWidgetSwiftUi.Link destination=topic.destination>{row}</ExpoWidgetSwiftUi.Link>
    }
    <ExpoWidgetSwiftUi.VStack
      alignment=#leading
      spacing=0.0
      modifiers={[
        ExpoWidgetSwiftUi.containerBackground(backgroundColor, #widget),
        ExpoWidgetSwiftUi.frame({maxWidth: 1000.0, maxHeight: 1000.0, alignment: #topLeading}),
        ExpoWidgetSwiftUi.padding({all: isSmall ? 14. : 18.}),
        ExpoWidgetSwiftUi.widgetURL(rootDestination),
      ]}
    >
      <ExpoWidgetSwiftUi.HStack
        spacing={isSmall ? 5. : 6.}
        modifiers={[ExpoWidgetSwiftUi.padding({bottom: isSmall ? 2. : 4.})]}
      >
        <ExpoWidgetSwiftUi.Image
          assetName="BlueskyButterfly"
          color="#0085FF"
          modifiers={[
            ExpoWidgetSwiftUi.resizable(),
            ExpoWidgetSwiftUi.frame({width: leadingWidth, height: leadingWidth}),
          ]}
        />
        <ExpoWidgetSwiftUi.Text
          modifiers={[
            ExpoWidgetSwiftUi.font({size: isSmall || isMedium ? 13. : 15., weight: #bold}),
            ExpoWidgetSwiftUi.foregroundStyle(textColor),
            ExpoWidgetSwiftUi.lineLimit(1.),
          ]}
        >
          {React.string(
            if isSmall {
              switch TrendingWidgetTypes.layoutShortTitle(props) {
              | Nullable.Value(title) => title
              | _ => "Trending"
              }
            } else {
              switch TrendingWidgetTypes.layoutTitle(props) {
              | Nullable.Value(title) => title
              | _ => "Trending on Bluesky"
              }
            },
          )}
        </ExpoWidgetSwiftUi.Text>
        <ExpoWidgetSwiftUi.Spacer minLength=0.0 />
      </ExpoWidgetSwiftUi.HStack>
      <ExpoWidgetSwiftUi.Spacer
        minLength=0.0 modifiers={[ExpoWidgetSwiftUi.frame({maxHeight: 6.0})]}
      />
      {if JsArray.rawLength(topics) > 0.0 {
        <ExpoWidgetSwiftUi.VStack
          alignment=#leading spacing=0.0 modifiers={[ExpoWidgetSwiftUi.layoutPriority(1.0)]}
        >
          {React.array(
            topics->JsArray.mapWithIndex((topic: TrendingWidgetTypes.topic, index) =>
              <ExpoWidgetSwiftUi.VStack key=topic.destination alignment=#leading spacing=0.0>
                {topicRow(topic, Int.toFloat(index) + 1.0)}
                {if Int.toFloat(index) < JsArray.rawLength(topics) - 1.0 {
                  <ExpoWidgetSwiftUi.Divider
                    modifiers={[ExpoWidgetSwiftUi.foregroundStyle(borderColor)]}
                  />
                } else {
                  React.null
                }}
              </ExpoWidgetSwiftUi.VStack>
            ),
          )}
        </ExpoWidgetSwiftUi.VStack>
      } else {
        <ExpoWidgetSwiftUi.VStack
          alignment=#leading spacing=4.0 modifiers={[ExpoWidgetSwiftUi.padding({top: 12.0})]}
        >
          <ExpoWidgetSwiftUi.Text
            modifiers={[
              ExpoWidgetSwiftUi.font({size: 13.0}),
              ExpoWidgetSwiftUi.foregroundStyle(secondaryTextColor),
              ExpoWidgetSwiftUi.lineLimit(3.0),
            ]}
          >
            {React.string(
              switch TrendingWidgetTypes.layoutEmptyMessage(props) {
              | Nullable.Value(message) => message
              | _ => "Open Bluesky to load trending topics."
              },
            )}
          </ExpoWidgetSwiftUi.Text>
          {switch TrendingWidgetTypes.layoutTopics(props) {
          | Nullable.Value(_) => React.null
          | _ =>
            <ExpoWidgetSwiftUi.Text
              modifiers={[
                ExpoWidgetSwiftUi.font({size: 13.0, weight: #semibold}),
                ExpoWidgetSwiftUi.foregroundStyle("#FFFFFF"),
                ExpoWidgetSwiftUi.padding({horizontal: 14.0, vertical: 7.0}),
                ExpoWidgetSwiftUi.background("#0085FF"),
                ExpoWidgetSwiftUi.clipShape(#capsule),
                ExpoWidgetSwiftUi.padding({top: 6.0}),
              ]}
            >
              {React.string("Open Bluesky")}
            </ExpoWidgetSwiftUi.Text>
          }}
        </ExpoWidgetSwiftUi.VStack>
      }}
    </ExpoWidgetSwiftUi.VStack>
  }

let default = ExpoWidgets.createWidget("TrendingTopicsWidget", layout, {})
