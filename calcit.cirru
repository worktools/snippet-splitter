
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states $ :states store
                state $ schema/read-draft-state states
                code $ draft->json $ :draft state
              div
                {} $ :style $ .merge ui/global ui/fullscreen ui/column
                div
                  {} $ :style $ .merge ui/row-parted
                    {} $ :padding |8px
                  span $ {}
                  button $ {} (:style ui/button) (:inner-text |Copy)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                      copy-code! code
                div
                  {} $ :style $ .merge ui/expand ui/row
                  textarea $ {}
                    :style $ .merge ui/expand ui/textarea $ {} (:font-family ui/font-code)
                    :value $ :draft state
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                      d! $ app.schema/Op :edit-draft $ decode-map-as (:value e) 'String
                    :placeholder "|code to split..."
                  textarea $ {}
                    :style $ .merge ui/expand ui/textarea $ {} (:font-family ui/font-code)
                    :disabled true
                    :value code
                if dev?
                  Some $ comp-inspect |Store store $ {}
                  , None
                if dev?
                  Some $ comp-controlled-reel reel ({}) on-control!
                  , None
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'copy-code! $ %{} 'CodeEntry
          :code $ quote $ defn copy-code! (code)
            let
                copy-fn! $ js-cast copy $ Fn String (-> Unit) (:features :js-ffi)
              copy-fn! code
            , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'draft->json $ %{} 'CodeEntry
          :code $ quote $ defn draft->json (draft)
            decode-map-as
              js/JSON.stringify
                calcit.js/to-js-data $ .split-lines draft
                , nil 2
              , 'String
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.core :as ui)
          respo.core :refer $ defcomp div button textarea span
          reel.comp.reel :refer $ comp-controlled-reel
          app.config :refer $ dev?
          app.schema :as schema
          respo.comp.inspect :refer $ comp-inspect
          |copy-text-to-clipboard :default copy
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main.css) (:cdn-url |http://cdn.tiye.me/snippet-splitter/) (:cdn-folder |tiye.me:cdn/snippet-splitter) (:title |Splitter) (:icon |http://cdn.tiye.me/logo/jimeng-360x360.png) (:storage-key |snippet-splitter) (:upload-folder |tiye.me:repo/jimengio/snippet-splitter/)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (host/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :state)
        'dispatch-event! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch-event! (op) (dispatch! op)
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            match
              browser/storage-get $ .unwrap $ get config/site :storage-key
              (:some raw)
                match
                  try-parse-cirru-edn-as raw $ Map Tag $ Option schema/StateData
                  (:ok fields)
                    dispatch! $ schema/Op :hydrate-storage $ schema/decode-store fields
                  (:err _) &unit
              (:none) &unit
            render-app!
            listen-devtools-toggle! |a $ fn () $ dispatch! (reel.typed/Control :toggle)
            browser/add-event-listener! |beforeunload $ fn (event) (persist-storage!)
            browser/set-interval! persist-storage! 60000
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ respo-dom/query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            browser/storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ schema/encode-store $ :store @*reel
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            let
                show-hud! $ js-cast hud! $ Fn String JsObject (-> Unit) (:features :js-ffi)
                show-hud-str! $ js-cast hud! $ Fn String String (-> Unit) (:features :js-ffi)
              if (js-nullish? build-errors)
                do (clear-cache!)
                  reset! *reel $ typed/refresh updater @*reel schema/store
                  render-app!
                  show-hud-str! |ok~ |Ok
                show-hud! |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch-event!
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools-toggle!
          reel.typed :as typed
          app.config :as config
          js-ffi.browser :as browser
          js-ffi.shared :as host
          |./calcit.build-errors.mjs :default build-errors
          |bottom-tip :default hud!
          respo.ffi.browser :as respo-dom
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'DraftState $ %{} 'CodeEntry
          :code $ quote $ defstruct DraftState (:draft String)
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op (:edit-draft String) (:hydrate-storage Store) (:input String)
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp app.schema/Op reel.typed/Control
          :schema $ quote UnionDef
        'StateData $ %{} 'CodeEntry
          :code $ quote $ defunion StateData Bool Number String Tag DraftState (List StateData) (Map Tag StateData)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :doc "|Typed component state with pass-through fields from the legacy archive."
          :code $ quote $ defstruct Store
            :states $ Map Tag StateData
            :extra $ Map Tag $ Option StateData
          :schema $ quote StructDef
        'decode-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-store (raw)
            let
                fields $ decode-map-as raw $ Map Tag (Option StateData)
                states $ decode-map-as
                  .unwrap $ .unwrap $ get fields :states
                  Map Tag StateData
              Store :states states :extra $ dissoc fields :states
          :schema $ quote $ Fn T (-> Store) (:generics T) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |retains-legacy-extra-fields)
            :code $ quote $ let
                raw $ {} (:content |old) (:custom None) (:snippet |example)
                  :states $ {}
                    :data $ {} $ :draft |saved
                    :reel $ {} $ :expanded false
                restored $ decode-store raw
                edited $ app.updater/updater restored (Op :edit-draft |updated) |edit 0
              assert= restored $ decode-store $ encode-store restored
              assert= (DraftState :draft |saved)
                read-draft-state $ :states restored
              assert= (:extra restored) (:extra edited)
              assert=
                get (:states restored) :reel
                get (:states edited) :reel
              assert= (DraftState :draft |updated)
                read-draft-state $ :states edited
            :tags $ #{} :unit
        'encode-store $ %{} 'CodeEntry
          :code $ quote $ defn encode-store (value)
            assoc (:extra value) :states $ Some $ :states value
          :schema $ quote $ Fn Store
            -> $ Map Tag $ Option StateData
        'initial-state $ %{} 'CodeEntry
          :code $ quote $ def initial-state (DraftState :draft |)
          :schema $ quote DraftState
        'normalize-state $ %{} 'CodeEntry
          :code $ quote $ defn normalize-state (data)
            match (try-struct->map data)
              (:some m) (decode-map-as m 'app.schema/DraftState)
              (:none) (decode-map-as data 'app.schema/DraftState)
          :schema $ quote $ Fn Input (-> DraftState) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |persisted-draft-roundtrip)
            :code $ quote $ let
                draft $ DraftState :draft "|031 合成文本 🐈\n\n\"quoted\"\n"
              assert= draft $ normalize-state $ .unwrap
                try-parse-cirru-edn-as (format-cirru-edn draft) 'app.schema/DraftState
        'read-draft-state $ %{} 'CodeEntry
          :code $ quote $ defn read-draft-state (states)
            match (get states :data)
              (:some data) (normalize-state data)
              (:none) initial-state
          :schema $ quote $ Fn (Map Tag V) (-> DraftState) (:generics V)
          :tests $ [] $ %{} 'TestEntry (:name |reads-empty-legacy-and-nominal-drafts)
            :code $ quote $ let
                draft $ DraftState :draft |saved
              assert= initial-state $ read-draft-state $ {}
              assert= draft $ read-draft-state $ {}
                :data $ {} $ :draft |saved
              assert= draft $ read-draft-state $ {} (:data draft)
            :tags $ #{} :unit
        'some-state-data $ %{} 'CodeEntry
          :code $ quote $ defn some-state-data (v) (Some v)
          :schema $ quote $ Fn StateData
            -> $ Option StateData
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states ({}) :extra $ {}
              :content $ some-state-data |
              :input $ some-state-data |
              :records $ some-state-data $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:edit-draft draft)
                struct-with store $ :states $ assoc (:states store) :data (app.schema/DraftState :draft draft)
              (:hydrate-storage data) data
              (:input value)
                struct-with store $ :extra $ assoc (:extra store) :snippet (Some value)
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |typed-draft-keeps-legacy-state)
            :code $ quote $ let
                draft "||文本 🐈\\n\""
                state $ app.schema/DraftState :draft draft
              assert=
                assoc (app.schema/encode-store app.schema/store) :states $ Some $ {} (:data state)
                app.schema/encode-store $ updater app.schema/store (app.schema/Op :edit-draft draft) |id 0
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater
