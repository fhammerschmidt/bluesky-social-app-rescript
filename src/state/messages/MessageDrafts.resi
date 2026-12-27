type draft = {getDraft: unit => string, clearDraft: unit => unit}
let useMessageDraft: unit => draft
let useSaveMessageDraft: string => unit
type props = {children: React.element}
let make: React.component<props>
let \"MessageDraftsProvider": React.component<props>
