module U = ConversationSettingsUi
module Style = NativeStyle
module Ui = RescriptUi
module View = NativeView
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

type props = {
  convo: Util.convoWithDetails,
  requestCount: float,
  hasMoreRequests: bool,
  isOwner: bool,
}

let \"MembersAndRequests" = ({convo, requestCount, hasMoreRequests, isOwner}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let navigation = DmInfoPanelUi.useNavigation()
  let {memberCount, memberLimit} = convo->U.details
  <View
    style={Style.Array([
      Ui.flexRow,
      InviteTextButtonUi.justifyBetween,
      U.pxXl,
      U.ptXl,
      InviteTextButtonUi.padBottomSm,
    ])}
  >
    <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs])}>
      <Ui.Text style={Style.Array([U.textLg, Ui.fontSemiBold, Style.Object(t.atoms.text)])}>
        {Lingui.trans(
          Lingui.msg({message: "Members", comment: "The heading above the list of chat members."}),
        )}
      </Ui.Text>
      <Ui.Text
        style={Style.Array([Ui.textXs, Ui.fontMedium, Style.Object(t.atoms.text_contrast_medium)])}
      >
        {React.string(
          l(
            Lingui.msg({
              message: Lingui.macroTemplate`${Lingui.Number(memberCount)}/${Lingui.Number(
                memberLimit,
              )}`,
              comment: "The number of group chat members out of the total number of permitted users.",
            }),
          ),
        )}
      </Ui.Text>
    </View>
    {isOwner && requestCount > 0.
      ? React.jsx(
          U.inlineLink,
          dict{
            "label": JsValue.toUnknown(
              l(Lingui.msg({message: "View incoming group chat requests"})),
            ),
            "style": JsValue.toUnknown(Style.Array([Ui.textSm, U.textRight, Ui.fontSemiBold])),
            ...DmStatusUi.createStaticClick(() =>
              navigation->U.navigateRequests(#MessagesJoinRequests, {conversation: convo.view.id})
            ),
            "children": JsValue.toUnknown(
              React.string(
                hasMoreRequests
                  ? l(
                      Lingui.msg({
                        message: Lingui.macroTemplate`${Lingui.Number(requestCount)}+ requests`,
                        comment: "Displayed when there are more than 20 requests to join a group chat",
                      }),
                    )
                  : l(
                      Lingui.msg({
                        message: Lingui.pluralText(
                          requestCount,
                          {one: "# request", other: "# requests"},
                        ),
                        comment: "The number of requests to join a group chat.",
                      }),
                    ),
              ),
            ),
          },
        )
      : React.null}
  </View>
}

let \"MembersAndRequests" = React.component(\"MembersAndRequests")

let make = \"MembersAndRequests"
