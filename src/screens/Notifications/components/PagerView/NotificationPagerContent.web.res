module Style = NativeStyle
module Pager = NotificationPagerContext

type props = {
  children: React.element,
  manageDrawerGesture?: bool,
  scrollEnabled?: bool,
  style?: Style.t,
  testID?: string,
}

@react.componentWithProps
let make = ({children, ?style, ?testID}: props) => {
  let {selectedPage, dragProgress, dragState, onPageSelected} = Pager.usePagerContext()
  let pages = React.Children.toArray(children)
  let activityName = React.useId()
  let previousPage = React.useRef(selectedPage)
  let (visitedPages, setVisitedPages) = React.useState(() => Set.fromArray([selectedPage]))
  NotificationWindowScroll.useWindowScrollPerPage(selectedPage)
  React.useEffect4(() => {
    if selectedPage !== previousPage.current {
      previousPage.current = selectedPage
      Reanimated.set(dragState, #settling)
      Reanimated.set(
        dragProgress,
        Reanimated.withTimingMotionFinished(
          Int.toFloat(selectedPage),
          {duration: 200.0, reduceMotion: Reanimated.reduceMotionSystem},
          @directive("'worklet'") finished => {
            if finished === Some(true) {
              Reanimated.set(dragState, #idle)
            }
          },
        ),
      )
      onPageSelected(selectedPage)
    }
    setVisitedPages(current => {
      if current->Set.has(selectedPage) {
        current
      } else {
        let next = Set.fromArray(Set.toArray(current))
        next->Set.add(selectedPage)->ignore
        next
      }
    })
    None
  }, (selectedPage, dragProgress, dragState, onPageSelected))
  <NativeView
    testID=?testID style={Style.Array([RescriptUi.flex1, style->Option.getOr(Style.Undefined)])}
  >
    {React.array(
      Array.mapWithIndex(pages, (page, pageIndex) =>
        if !(visitedPages->Set.has(pageIndex)) && selectedPage !== pageIndex {
          React.null
        } else {
          <React.Activity
            key={Int.toString(pageIndex)}
            name={activityName ++ "-" ++ Int.toString(pageIndex)}
            mode={selectedPage === pageIndex ? React.Activity.Visible : Hidden}
          >
            {page}
          </React.Activity>
        }
      ),
    )}
  </NativeView>
}
