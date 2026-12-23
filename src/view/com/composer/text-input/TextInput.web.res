module U = ComposerTextInputUi
module RichText = Bindings.RichText
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module View = Bindings.NativeView
module A = Bindings.Reanimated
module UI = RescriptUi
module Model = Bindings.TiptapModel
module Editor = Bindings.TiptapEditor
module Browser = Bindings.BrowserMedia
module Emitter = Bindings.EventEmitter3
module Convert = ComposerEditorUtil
module Link = ComposerTextInputUtil
module Lingui = Bindings.Lingui
let a = U.atoms
let styles = U.styles
let unknown = V.toUnknown
let emitter = TextInputWebEmitter.textInputWebEmitter

@module("#/state/queries/actor-autocomplete")
external useActorAutocomplete: unit => ComposerAutocompleteUi.autocomplete =
  "useActorAutocompleteFn"

@module("#/lib/hooks/useColorSchemeStyle")
external useColorSchemeStyle: (string, string) => string = "useColorSchemeStyle"

@module("./web/LinkDecorator") external linkDecorator: Model.extension = "LinkDecorator"
@module("./web/TagDecorator") external tagDecorator: Model.extension = "TagDecorator"

type mentionOptions = {
  @as("HTMLAttributes") htmlAttributes: Editor.attributes,
  suggestion: ComposerAutocompleteUi.suggestionOptions,
}

type emoji = {native: string}

module Portal = {
  type props = {children: React.element}
  @module("#/components/Portal") external make: React.component<props> = "Portal"
}

let webStyles = Bindings.NativeApi.StyleSheet.create({
  "container": Style.Object(
    dict{
      "flex": unknown(1.),
      "alignSelf": unknown("flex-start"),
      "padding": unknown(5.),
      "marginLeft": unknown(8.),
      "marginBottom": unknown(10.),
    },
  ),
  "rightPadding": Style.Object(dict{"paddingRight": unknown(32.)}),
  "dropContainer": Style.Object(
    dict{
      "backgroundColor": unknown("#0007"),
      "pointerEvents": unknown("none"),
      "alignItems": unknown("center"),
      "justifyContent": unknown("center"),
      "position": unknown("fixed"),
      "padding": unknown(16.),
      "top": unknown(0.),
      "bottom": unknown(0.),
      "left": unknown(0.),
      "right": unknown(0.),
    },
  ),
  "dropModal": Style.Object(
    dict{
      "boxShadow": unknown("rgba(0, 0, 0, 0.3) 0px 5px 20px"),
      "padding": unknown(8.),
      "borderWidth": unknown(1.),
      "borderRadius": unknown(16.),
    },
  ),
  "dropText": Style.Object(
    dict{
      "paddingVertical": unknown(44.),
      "paddingHorizontal": unknown(36.),
      "borderStyle": unknown("dashed"),
      "borderRadius": unknown(8.),
      "borderWidth": unknown(2.),
    },
  ),
})

let mediaPasted = uri => emitter->Emitter.emit("media-pasted", uri)->ignore

let \"TextInput" = (
  {
    ref: inputApi,
    ?header,
    richtext,
    ?placeholder,
    webForceMinHeight,
    hasRightPadding,
    isActive,
    setRichText,
    onPhotoPasted,
    onPressPublish,
    onNewLink,
    onFocus,
    ?autoFocus,
  }: U.props,
) => {
  let {U.theme: t, fonts} = U.useAlf()
  let autocomplete = useActorAutocomplete()
  let modeClass = useColorSchemeStyle("ProseMirror-light", "ProseMirror-dark")
  let (isDropping, setIsDropping) = U.useValueState(false)
  let autocompleteRef = React.useRef(Nullable.null)
  let extensions = React.useMemo2(() => [
    Model.document,
    linkDecorator,
    tagDecorator,
    Model.mention->Model.configure({
      htmlAttributes: {className: "mention"},
      suggestion: ComposerWebAutocomplete.createSuggestion({
        autocomplete,
        autocompleteRef: ComposerAutocompleteUi.Object(autocompleteRef),
      }),
    }),
    Model.paragraph,
    Model.placeholder->Model.configure({Model.placeholder: placeholder}),
    Model.text,
    Model.history,
    Model.hardbreak,
  ], (autocomplete, placeholder))
  React.useEffect2(() =>
    if isActive {
      emitter->Emitter.addListener("publish", onPressPublish)->ignore
      Some(() => emitter->Emitter.removeListener("publish", onPressPublish)->ignore)
    } else {
      None
    }
  , (onPressPublish, isActive))
  React.useEffect2(() =>
    if isActive {
      emitter->Emitter.addListener("media-pasted", onPhotoPasted)->ignore
      Some(() => emitter->Emitter.removeListener("media-pasted", onPhotoPasted)->ignore)
    } else {
      None
    }
  , (isActive, onPhotoPasted))
  React.useEffect2(() => {
    if isActive {
      let handleDrop = (event: Browser.dragEvent) => {
        switch event->Browser.dataTransfer {
        | Some(transfer) => Convert.getImageOrVideoFromUri(transfer.items, mediaPasted)
        | _ => ()
        }
        event->Browser.preventDefault
        setIsDropping(false)
      }
      let handleDragEnter = (event: Browser.dragEvent) => {
        let transfer = event->Browser.dataTransfer
        event->Browser.preventDefault
        switch transfer {
        | Some(transfer) if transfer.types->Array.includes("Files") => setIsDropping(true)
        | _ => ()
        }
      }
      let handleDragLeave = event => {
        event->Browser.preventDefault
        setIsDropping(false)
      }
      Browser.documentBody->Browser.addDragListener("drop", handleDrop)
      Browser.documentBody->Browser.addDragListener("dragenter", handleDragEnter)
      Browser.documentBody->Browser.addDragListener("dragover", handleDragEnter)
      Browser.documentBody->Browser.addDragListener("dragleave", handleDragLeave)
      Some(
        () => {
          Browser.documentBody->Browser.removeDragListener("drop", handleDrop)
          Browser.documentBody->Browser.removeDragListener("dragenter", handleDragEnter)
          Browser.documentBody->Browser.removeDragListener("dragover", handleDragEnter)
          Browser.documentBody->Browser.removeDragListener("dragleave", handleDragLeave)
        },
      )
    } else {
      None
    }
  }, (setIsDropping, isActive))

  let pastSuggestedUris = React.useRef(Set.make())
  let prevDetectedUris = React.useRef(Map.make())
  // Per-render lexical editor slot; callbacks are invoked after useEditor.
  let editorSlot = ref(Nullable.null)
  let editor = Editor.useEditor(
    {
      extensions,
      coreExtensionOptions: {clipboardTextSerializer: {blockSeparator: "\n"}},
      onFocus: () => {
        if V.isTruthy(onFocus) {
          onFocus()->ignore
        }
      },
      editorProps: {
        attributes: {className: modeClass},
        clipboardTextParser: (text, context) =>
          text
          ->String.splitByRegExp(/(?:\r\n?|\n)/)
          ->Array.map(line => {
            let line = line->Option.getOr("")
            let content = line == "" ? [] : [dict{"type": unknown("text"), "text": unknown(line)}]
            Model.fromJSON(
              (context.doc->Model.nodeType).schema,
              dict{
                "type": unknown("paragraph"),
                "content": unknown(content),
              },
            )
          })
          ->Model.fromArray
          ->Model.maxOpen,
        handlePaste: (view, event) =>
          switch event->Browser.clipboardData {
          | Some(clipboardData) =>
            let preventDefault = clipboardData.types->Array.includes("text/html")
            if preventDefault {
              view->Editor.pasteText(clipboardData->Browser.getData("text/plain"))->ignore
            }
            Convert.getImageOrVideoFromUri(clipboardData.items, mediaPasted)
            preventDefault ? Some(true) : None
          | _ => None
          },
        handleKeyDown: (view, event) => {
          if (event.metaKey || event.ctrlKey) && event.code == "Enter" {
            emitter->Emitter.emitEmpty("publish")->ignore
            Some(true)
          } else if event.code == "Backspace" && !(event.metaKey || event.altKey || event.ctrlKey) {
            let state = view->Editor.viewState
            if state.selection.empty {
              let cursorPosition = state.selection.anchor.pos
              let textBefore = state.doc->Model.textBetween(0, cursorPosition, "\n")
              let graphemes = textBefore->Bindings.Grapheme.split->Array.fromIterable
              switch graphemes->Array.get(graphemes->Array.length - 1) {
              | Some(lastGrapheme) if lastGrapheme != "\n" && lastGrapheme->String.length > 1 =>
                switch editorSlot.contents {
                | Nullable.Value(editor) =>
                  editor
                  ->Editor.commands
                  ->Editor.deleteRange({
                    from: cursorPosition - lastGrapheme->String.length,
                    to: cursorPosition,
                  })
                  ->ignore
                | _ => ()
                }
                Some(true)
              | _ => None
              }
            } else {
              None
            }
          } else {
            None
          }
        },
      },
      content: Convert.richTextToEditorJson(richtext, extensions),
      autofocus: V.isTruthy(autoFocus) ? Null.make("end") : Null.null,
      editable: true,
      injectCSS: true,
      shouldRerenderOnTransaction: false,
      onUpdate: ({editor: editorProp}) => {
        let newText = Convert.editorJsonToText(editorProp->Editor.getJSON, None)
        let isPaste = switch Browser.currentEvent {
        | Nullable.Value(event) => event.kind == "paste"
        | _ => false
        }
        let newRt = RichText.makeText({text: newText})
        newRt->RichText.detectFacetsWithoutResolution
        setRichText(newRt)
        let nextDetectedUris = Map.make()
        switch newRt->RichText.facets {
        | Nullable.Value(facets) =>
          facets->Array.forEach(facet =>
            facet.features->Array.forEach(feature =>
              U.facetUri(feature)->Option.forEach(
                uri => nextDetectedUris->Map.set(uri, {Link.facet, rt: newRt}),
              )
            )
          )
        | _ => ()
        }
        let suggestedUri = Link.suggestLinkCardUri(
          isPaste,
          nextDetectedUris,
          prevDetectedUris.current,
          pastSuggestedUris.current,
        )
        prevDetectedUris.current = nextDetectedUris
        suggestedUri->Option.forEach(uri => onNewLink(uri)->ignore)
      },
    },
    [modeClass],
  )
  editorSlot.contents = editor

  // Keep the editor instance; update the placeholder decoration in place.
  React.useEffect2(() => {
    switch editor {
    | Nullable.Value(editor) if !(editor->Editor.destroyed) =>
      switch (editor->Editor.extensionManager).extensions->Array.find(extension =>
        extension->Model.extensionName == Model.placeholder->Model.extensionName
      ) {
      | Some(ext) =>
        let options = ext->Model.placeholderOptions
        if options.placeholder !== placeholder {
          options.placeholder = Some(placeholder->Option.getOr(""))
          editor
          ->Editor.view
          ->Editor.dispatch((editor->Editor.state).tr->Editor.setMeta("addToHistory", false))
        }
      | None => ()
      }
    | _ => ()
    }
    None
  }, (editor, placeholder))

  let onEmojiInserted = React.useCallback1((emoji: emoji) =>
    switch editor {
    | Nullable.Value(editor) =>
      editor
      ->Editor.chain
      ->Editor.chainFocus
      ->Editor.insertContent(emoji.native)
      ->Editor.run
      ->ignore
    | _ => ()
    }
  , [editor])
  React.useEffect2(() =>
    if isActive {
      emitter->Emitter.addListener("emoji-inserted", onEmojiInserted)->ignore
      Some(() => emitter->Emitter.removeListener("emoji-inserted", onEmojiInserted)->ignore)
    } else {
      None
    }
  , (onEmojiInserted, isActive))

  ComposerAutocompleteUi.useImperativeHandle(inputApi, () => {
    U.focus: () =>
      switch editor {
      | Nullable.Value(editor) => editor->Editor.commands->Editor.focus->ignore
      | _ => ()
      },
    blur: () =>
      switch editor {
      | Nullable.Value(editor) => editor->Editor.chain->Editor.chainBlur->ignore
      | _ => ()
      },
    getCursorPosition: () =>
      switch editor {
      | Nullable.Value(editor) =>
        let pos = (editor->Editor.state).selection.anchor.pos
        if pos != 0 {
          Some(editor->Editor.view->Editor.coordsAtPos(pos))
        } else {
          None
        }
      | _ => None
      },
    maybeClosePopup: () =>
      switch autocompleteRef.current {
      | Nullable.Value(api) => api.maybeClose()
      | _ => false
      },
  })
  let inputStyle = React.useMemo3(() => {
    let style = U.normalizeInputStyle(t, fonts)
    style->U.setLineHeight(
      switch style->U.lineHeight {
      | Some(height) if V.isTruthy(height) => Some(Float.toString(height) ++ "px")
      | _ => None
      },
    )
    style->U.setMinHeight(webForceMinHeight ? Some(140.) : None)
    style
  }, (t, fonts, webForceMinHeight))

  <>
    <View
      style={styles([
        webStyles["container"],
        hasRightPadding ? webStyles["rightPadding"] : Style.False,
      ])}
    >
      {header->Option.getOr(React.null)}
      <Editor.Content editor style={inputStyle} />
    </View>
    {isDropping
      ? <Portal>
          <A.TransitionView
            style={webStyles["dropContainer"]}
            entering={A.fadeIn->A.duration(80.)}
            exiting={A.fadeOut->A.duration(80.)}
          >
            <View
              style={styles([
                Style.Object(t.atoms.bg),
                Style.Object(t.atoms.border_contrast_low),
                webStyles["dropModal"],
              ])}
            >
              <UI.Text
                style={styles([
                  a.text_lg,
                  a.font_semi_bold,
                  Style.Object(t.atoms.text_contrast_medium),
                  Style.Object(t.atoms->U.borderContrastHigh),
                  webStyles["dropText"],
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "Drop to add images"}))}
              </UI.Text>
            </View>
          </A.TransitionView>
        </Portal>
      : React.null}
  </>
}

let make = React.component(\"TextInput")
