module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
let obj = fields => Style.Object(fields)
@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external hFullVh: Style.t = "h_full_vh"
@module("#/alf") @scope("atoms") external gap5xl: Style.t = "gap_5xl"
type breakpoints = {gtMobile: bool, gtTablet: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
@module("#/lib/strings/errors") external cleanError: string => string = "cleanError"
type retry = unit => promise<unknown>
type emptyStateIcon = TEMPLATE.icon

type emptyStateButton = {
  label: string,
  text: string,
  color: [#secondary | #primary],
  size: [#small | #tiny],
  onPress: unit => unit,
}

module RetryButton = {
  type props = {
    variant: [#solid],
    label: string,
    style: Style.t,
    onPress: option<retry>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module CenteredView = {
  type props = {style: Style.t, sideBorders: bool, topBorder?: bool, children: React.element}
  @module("#/view/com/util/Views") external make: React.component<props> = "CenteredView"
}

module Error = {
  type props = {
    title: string,
    message: string,
    onRetry: option<retry>,
    onGoBack: option<unit => unit>,
    hideBackButton: option<bool>,
  }

  @module("#/components/Error") external make: React.component<props> = "Error"
}

module EmptyState = {
  type props = {icon: option<emptyStateIcon>, message: string, button: option<emptyStateButton>}
  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module ListFooterMaybeError = {
  @react.component
  let make = (~error, ~onRetry: option<retry>) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    error == ""
      ? React.null
      : <View style={Style.Array([Ui.wFull, DmRequestListUi.pxLg])}>
          <View
            style={Style.Array([
              Ui.flexRow,
              Ui.gapMd,
              Ui.pMd,
              roundedSm,
              Ui.alignCenter,
              Style.Object(t.atoms.bg_contrast_25),
            ])}
          >
            <Ui.Text
              style={Style.Array([Ui.flex1, Ui.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              numberOfLines=2.
            >
              {error != ""
                ? React.string(cleanError(error))
                : Lingui.trans(Lingui.msg({message: "Oops, something went wrong!"}))}
            </Ui.Text>
            <RetryButton
              variant=#solid
              label={l(Lingui.msg({message: "Press to retry"}))}
              style={Style.Array([
                Ui.alignCenter,
                Ui.justifyCenter,
                roundedSm,
                Ui.overflowHidden,
                Ui.pxMd,
                Ui.pySm,
              ])}
              onPress=onRetry
            >
              <DmRequestListUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Retry"}))}
              </DmRequestListUi.ButtonText>
            </RetryButton>
          </View>
        </View>
  }
}

type footerProps = {
  isFetchingNextPage?: bool,
  hasNextPage?: bool,
  error?: Nullable.t<string>,
  onRetry?: retry,
  height?: Nullable.t<float>,
  style?: Style.t,
  showEndMessage?: bool,
  endMessageText?: Nullable.t<string>,
  renderEndMessage?: unit => React.element,
}

let \"ListFooter" = (
  {
    ?isFetchingNextPage,
    ?hasNextPage,
    ?error,
    ?onRetry,
    ?height,
    ?style,
    ?showEndMessage,
    ?endMessageText,
    ?renderEndMessage,
  }: footerProps,
) => {
  let t = Ui.useTheme()
  let error = error->Option.getOr(Nullable.undefined)
  let height = height->Option.getOr(Nullable.undefined)
  let endMessageText = endMessageText->Option.getOr(Nullable.undefined)
  <View
    style={Style.Array([
      Ui.wFull,
      Ui.alignCenter,
      borderT,
      Ui.pbLg,
      Style.Object(t.atoms.border_contrast_low),
      obj(
        dict{
          "height": V.toUnknown(height->Nullable.toOption->Option.getOr(180.)),
          "paddingTop": V.toUnknown(30.),
        },
      ),
      style->Option.getOr(Style.Undefined),
    ])}
  >
    {if isFetchingNextPage->Option.getOr(false) {
      <AddMembersFlowUi.Loader size=#xl />
    } else {
      switch error {
      | Nullable.Value(error) if error != "" => <ListFooterMaybeError error onRetry />
      | _ if !(hasNextPage->Option.getOr(false)) && showEndMessage->Option.getOr(false) =>
        switch renderEndMessage {
        | Some(render) => render()
        | None =>
          <Ui.Text
            style={Style.Array([Ui.textSm, Style.Object(t.atoms->InviteLinkUi.lowContrast)])}
          >
            {switch endMessageText {
            | Nullable.Value(s) => React.string(s)
            | _ => Lingui.trans(Lingui.msg({message: "You have reached the end"}))
            }}
          </Ui.Text>
        }
      | _ => React.null
      }
    }}
  </View>
}

let \"ListFooter" = React.component(\"ListFooter")

type placeholderProps = {
  isLoading: bool,
  noEmpty?: bool,
  isError?: bool,
  emptyTitle?: Nullable.t<string>,
  emptyMessage?: Nullable.t<string>,
  errorTitle?: Nullable.t<string>,
  errorMessage?: Nullable.t<string>,
  emptyType?: [#page | #results],
  onRetry?: retry,
  onGoBack?: unit => unit,
  hideBackButton?: bool,
  sideBorders?: Nullable.t<bool>,
  topBorder?: bool,
  emptyStateIcon?: emptyStateIcon,
  emptyStateButton?: emptyStateButton,
  useEmptyState?: bool,
}

let \"ListMaybePlaceholder" = (
  {
    isLoading,
    ?noEmpty,
    ?isError,
    ?emptyTitle,
    ?emptyMessage,
    ?errorTitle,
    ?errorMessage,
    ?emptyType,
    ?onRetry,
    ?onGoBack,
    ?hideBackButton,
    ?sideBorders,
    ?topBorder,
    ?emptyStateIcon,
    ?emptyStateButton,
    ?useEmptyState,
  }: placeholderProps,
) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let {gtMobile, gtTablet} = useBreakpoints()
  let emptyTitle = emptyTitle->Option.getOr(Nullable.undefined)
  let emptyMessage = emptyMessage->Option.getOr(Nullable.undefined)
  let errorTitle = errorTitle->Option.getOr(Nullable.undefined)
  let errorMessage = errorMessage->Option.getOr(Nullable.undefined)
  let sideBorders = sideBorders->Option.getOr(Nullable.undefined)
  if isLoading {
    <CenteredView
      style={Style.Array([
        hFullVh,
        Ui.alignCenter,
        !gtMobile ? InviteTextButtonUi.justifyBetween : gap5xl,
        Style.Object(t.atoms.border_contrast_low),
        obj(dict{"paddingTop": V.toUnknown(175.), "paddingBottom": V.toUnknown(110.)}),
      ])}
      sideBorders={sideBorders->Nullable.toOption->Option.getOr(gtMobile)}
      topBorder={topBorder->Option.getOr(false) && !gtTablet}
    >
      <View style={Style.Array([Ui.wFull, Ui.alignCenter, obj(dict{"top": V.toUnknown(100.)})])}>
        <AddMembersFlowUi.Loader size=#xl />
      </View>
    </CenteredView>
  } else if isError->Option.getOr(false) {
    <Error
      title={switch errorTitle {
      | Nullable.Value(title) => title
      | _ => l(Lingui.msg({message: "Oops!"}))
      }}
      message={switch errorMessage {
      | Nullable.Value(message) => message
      | _ => l(Lingui.msg({message: "Something went wrong!"}))
      }}
      onRetry
      onGoBack
      hideBackButton
    />
  } else if useEmptyState->Option.getOr(false) {
    <CenteredView
      style={Style.Array([Style.Object(t.atoms.border_contrast_low)])}
      sideBorders={sideBorders->Nullable.toOption->Option.getOr(gtMobile)}
    >
      <EmptyState
        icon=emptyStateIcon
        message={switch emptyMessage {
        | Nullable.Value(message) => message
        | _ =>
          emptyType == Some(#results)
            ? l(Lingui.msg({message: "No results found"}))
            : l(Lingui.msg({message: "Page not found"}))
        }}
        button=emptyStateButton
      />
    </CenteredView>
  } else if !(noEmpty->Option.getOr(false)) {
    <Error
      title={switch emptyTitle {
      | Nullable.Value(title) => title
      | _ =>
        emptyType == Some(#results)
          ? l(Lingui.msg({message: "No results found"}))
          : l(Lingui.msg({message: "Page not found"}))
      }}
      message={switch emptyMessage {
      | Nullable.Value(message) => message
      | _ => l(Lingui.msg({message: "We're sorry! We can't find the page you were looking for."}))
      }}
      onRetry
      onGoBack
      hideBackButton
    />
  } else {
    React.null
  }
}

let \"ListMaybePlaceholder" = React.memo(React.component(\"ListMaybePlaceholder"))

module Footer = {
  let make = \"ListFooter"
}

module Placeholder = {
  let make = \"ListMaybePlaceholder"
}
