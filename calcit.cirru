
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |respo-markdown.calcit/ |alerts.calcit/ |respo-feather.calcit/ |cumulo-reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/ViewDispatch
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :js) (:reload-fn 'app.server/reload!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |recollect/ |ws-edn.calcit/ |cumulo-util.calcit/ |cumulo-reel.calcit/
      :type-slots $ {}
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            {} $ :states $ {}
          :examples $ []
          :schema $ quote $ Ref (Map Tag Dynamic)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store nil
          :examples $ []
          :schema $ quote $ Ref
            JsNullish $ Map Tag Dynamic
        'ServerMessage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ServerMessage
            :patch $ List recollect.schema/change-op
            :unknown
          :examples $ []
          :schema $ quote EnumDef
        'UrlParseQuery $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait UrlParseQuery
            :host $ JsNullish String
            :port $ JsNullish String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'UrlParseResult $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait UrlParseResult (:query 'app.client/UrlParseQuery)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! ()
            let
                url-obj $ js-cast
                  url-parse (browser/location-href) true
                  , 'app.client/UrlParseResult
                query $ url-obj :query
                port $ .unwrap-or
                  js-nullish->option $ query :port
                  str $ :port config/site
                host $ .unwrap-or
                  js-nullish->option $ query :host
                  :ws-host config/site
                opened $ fn (event) (simulate-login!)
                  dispatch! $ app.schema/EffectOp :effect/read-branches
                  , &unit
                closed $ fn (event) (reset! *store nil) (js/console.error "|Lost connection!") &unit
              ws-edn.client/ws-connect-typed! (str |ws:// host |: port)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper $ {}
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some on-server-data
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'decode-server-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-server-message (raw)
            let
                message $ decode-map-as raw $ Map Tag Dynamic
              match
                .unwrap-or (get message :kind) :unknown
                :patch $ ServerMessage :patch $ decode-changes
                  .unwrap-or (get message :data) ([])
                _ $ ServerMessage :unknown
          :examples $ []
          :schema $ quote $ Fn T (-> ServerMessage) (:generics T)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            match op
              (app.schema/LocalOp action)
                match action
                  (:states cursor s)
                    reset! *states $ decode-map-as (update-states @*states cursor s) (Map Tag Dynamic)
                  (:effect/connect) (connect!)
              (app.schema/DomainOp action)
                ws-send! $ app.schema/server-op-to-wire action
              (app.schema/EffectOp action)
                ws-send! $ app.schema/server-op-to-wire action
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn schema/UiOp (-> Unit) (:features :io :js-ffi :state)
        'dispatch-from-view! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-from-view! (raw)
            if (enum? raw)
              cond
                  = (enum-definition raw) (Some app.schema/LocalOp)
                  dispatch! $ decode-map-as raw 'app.schema/LocalOp
                (= (enum-definition raw) (Some app.schema/DomainOp))
                  dispatch! $ decode-map-as raw 'app.schema/DomainOp
                (= (enum-definition raw) (Some app.schema/EffectOp))
                  dispatch! $ decode-map-as raw 'app.schema/EffectOp
                true $ match raw
                  (:states cursor state)
                    dispatch! $ app.schema/LocalOp :states
                      decode-map-as cursor $ List respo.schema/CoordKey
                      , state
                  _ $ raise "|Unknown Rebase Hell view operation"
              raise "|Unknown Rebase Hell view operation"
          :examples $ []
          :schema $ quote $ Fn Input (-> Unit) (:generics Input) (:features :io :js-ffi :state) (:open :reflect)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            connect!
            add-watch! *store :changes $ fn (s p)
              hint-fn $ Fn
                JsNullish $ Map Tag Dynamic
                JsNullish $ Map Tag Dynamic
                -> Unit
                :features :js-ffi
              render-app!
              , &unit
            add-watch! *states :changes $ fn (s p)
              hint-fn $ Fn (Map Tag Dynamic) (Map Tag Dynamic) (-> Unit) (:features :js-ffi)
              render-app!
              , &unit
            add-watch! *store :upstream $ fn (new-store old-store)
              hint-fn $ Fn
                JsNullish $ Map Tag Dynamic
                JsNullish $ Map Tag Dynamic
                -> Unit
                :features :js-ffi
              let
                  new-upstream $ store-upstream new-store
                  old-upstream $ store-upstream old-store
                when (not= new-upstream old-upstream)
                  println "|switching to" $ .unwrap-or new-upstream |
                  calcit.js/set! js/document.title $ if (js-nullish? new-store) "|(offline)" $ .unwrap-or new-upstream |
              , &unit
            on-page-touch $ fn ()
              hint-fn $ Fn (-> Unit) (:features :js-ffi)
              if (js-nullish? @*store) (connect!)
                dispatch! $ app.schema/EffectOp :effect/read-branches
              , &unit
            browser/add-event-listener! |keydown $ fn (event)
              hint-fn $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
              on-keydown $ browser/keyboard-event-host event
              , &unit
            println "|App started!"
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target (read-mount-target!)
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote respo.dom/DomElement
        'on-keydown $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-keydown (event)
            when
              and (event :meta-key?)
                = |k $ event :key
              dispatch! $ app.schema/DomainOp :process/clear-logs
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn browser/KeyboardEventHost (-> Unit) (:features :io :js-ffi :state)
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (data)
            match (decode-server-message data)
              (:patch changes)
                let
                    next-store $ match (js-nullish->option @*store)
                      (:some value) (patch-twig value changes)
                      (:none) (patch-twig nil changes)
                  when config/dev? $ js/console.log |Changes changes
                  if (nil? next-store) (reset! *store nil)
                    reset! *store $ decode-map-as next-store $ Map Tag Dynamic
              (:unknown) (println "|unknown server data kind:" data)
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn Input (-> Unit) (:generics Input) (:features :io :js-ffi :state) (:open :decode)
        'read-mount-target! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-mount-target! ()
            match (dom/query-selector |.app)
              (:some element) element
              (:none) (raise "|Missing .app mount element")
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> respo.dom/DomElement)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if
              or
                match (try-decode-map-as client-errors Nil)
                  (:ok _) false
                  (:err _) true
                match (try-decode-map-as server-errors Nil)
                  (:ok _) false
                  (:err _) true
              hud! |error $ str client-errors &newline server-errors
              do (hud! |ok~ nil) (remove-watch! *store :changes) (remove-watch! *states :changes) (clear-cache!) (render-app!)
                add-watch! *store :changes $ fn (store prev)
                  hint-fn $ Fn
                    JsNullish $ Map Tag Dynamic
                    JsNullish $ Map Tag Dynamic
                    -> Unit
                    :features :js-ffi
                  render-app!
                  , &unit
                add-watch! *states :changes $ fn (states prev)
                  hint-fn $ Fn (Map Tag Dynamic) (Map Tag Dynamic) (-> Unit) (:features :js-ffi)
                  render-app!
                  , &unit
                println "|Code updated."
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container
                decode-map-as
                  .unwrap-or (get @*states :states) ({})
                  Map Tag Dynamic
                if (js-nullish? @*store) None $ Some $ decode-map-as @*store (Map Tag Dynamic)
              , dispatch-from-view!
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ :storage-key config/site
              (:some raw)
                do (println "|Found storage.")
                  dispatch! $ app.schema/DomainOp :user/log-in $ decode-map-as (parse-cirru-edn raw) (List String)
              (:none) (println "|Found no storage.")
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'store-upstream $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn store-upstream (store)
            match (js-nullish->option store)
              (:none) None
              (:some data)
                match
                  get-in data $ [] :repo :upstream
                  (:err _) None
                  (:ok value)
                    if (nil? value) None $ Some $ decode-map-as value 'String
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn
            JsNullish $ Map Tag Dynamic
            -> $ Option String
            :features :js-ffi
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            respo.core :refer $ render-with! clear-cache! realize-ssr!
            respo.cursor :refer $ update-states
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            recollect.patch :refer $ patch-twig
            cumulo-util.core :refer $ on-page-touch
            |url-parse :default url-parse
            |bottom-tip :default hud!
            |./calcit.build-errors :default client-errors
            |../js-out/calcit.build-errors :default server-errors
            js-ffi.browser :as browser
            respo.ffi.browser :as dom
            recollect.schema :refer $ decode-changes
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states maybe-store)
            match maybe-store
              (:none) (comp-offline)
              (:some store)
                let
                    router $ decode-map-as
                      .unwrap-or (get store :router) {}
                      Map Tag Dynamic
                    router-data $ .unwrap-or (get router :data) {}
                    repo $ decode-map-as
                      .unwrap-or (get store :repo) {}
                      Map Tag Dynamic
                    logged-in? $ decode-map-as
                      .unwrap-or (get store :logged-in?) false
                      , 'Bool
                    member-count $ decode-map-as
                      .unwrap-or (get store :count) 0
                      , 'Number
                  div
                    {} $ :class-name $ str-spaced css/global css/fullscreen css/column
                    comp-navigation (>> states :nav) logged-in? member-count $ app.comp.navigation/read-navigation-origin repo
                    match
                      .unwrap-or (get router :name) :unknown
                      :home $ comp-home (>> states :home) repo
                        decode-map-as
                          .unwrap-or (get store :logs) ({})
                          Map String $ Map Tag Dynamic
                        app.schema/read-running-processes $ .unwrap-or (get store :process-status) ({})
                        decode-map-as
                          .unwrap-or (get store :footprints) ({})
                          Map String String
                      :profile $ comp-profile
                        decode-map-as
                          .unwrap-or (get store :user) ({})
                          Map Tag Dynamic
                        decode-map-as router-data $ Map String String
                      _ $ <> $ str router
                    comp-status-color $ match (get store :color)
                      (:none) None
                      (:some raw)
                        if
                          match (try-decode-map-as raw Nil)
                            (:ok _) true
                            (:err _) false
                          , None $ Some $ decode-map-as raw 'String
                    if dev?
                      Some $ comp-inspect |Store store $ {} (:bottom 0) (:left 0) (:max-width |100%)
                      , None
                    comp-messages
                      decode-map-as
                        .unwrap-or
                          get-in store $ [] :session :messages
                          {}
                        Map String Dynamic
                      {}
                      fn (info d!)
                        hint-fn $ Fn (Map Tag Dynamic)
                          Fn AnyEnum (-> Unit) (:open :reflect)
                          -> Unit
                        d! $ app.schema/DomainOp :session/remove-message $ decode-map-as
                          .unwrap $ get info :id
                          , 'String
                    if dev?
                      Some $ comp-reel
                        decode-map-as
                          .unwrap-or (get store :reel-length) 0
                          , 'Number
                        {}
                      , None
          :examples $ []
          :schema $ quote $ Fn (Map StateKey Dynamic)
            Option $ Map Tag Dynamic
            -> respo.schema/Component
            :generics StateKey
            :features :io :js-ffi :state
          :tests $ [] $ %{} 'TestEntry
            :name |checks-reel-length-only-when-the-development-view-consumes-it
            :code $ quote $ let
                store $ {}
                  :router $ {} $ :name :other
                  :repo $ {} (:upstream |owner/repo) (:address |git@github.com:owner/repo.git) (:host-kind :github)
                  :logged-in? false
                  :count 1
                  :session $ {} $ :messages ({})
                  :reel-length 2
                present $ comp-container ({}) (Some store)
                absent $ comp-container ({})
                  Some $ dissoc store :reel-length
                bad $ assoc store :reel-length |wrong-number
              assert= true $ .some? $ :tree present
              assert= true $ .some? $ :tree absent
              if dev?
                calcit.test/is-throws $ comp-container ({}) (Some bad)
                assert= true $ .some? $ :tree
                  comp-container ({}) (Some bad)
            :tags $ #{} :js :migration :unit
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline ()
            div
              {}
                :class-name $ str-spaced css/global css/fullscreen css/column-dispersive
                :style $ {} $ :background-color (:theme config/site)
              div $ {} $ :style
                {} $ :height 0
              div $ {} $ :style
                {}
                  :background-image $ str "|url(" (:icon config/site) "|)"
                  :width 128
                  :height 128
                  :background-size :contain
              div
                {} (:class-name css/center)
                  :style $ {} (:cursor :pointer) (:line-height |32px)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn schema/LocalOp $ -> Unit
                      -> Unit
                    d! $ app.schema/LocalOp :effect/connect
                <> "|No connection..." $ {} (:font-family ui/font-fancy) (:font-size 24)
                comp-md "|A Git web tool. [Found more on GitHub](https://github.com/jimengio/rebase-hell).\n" $ {}
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component) (:features :js-ffi :state)
          :tests $ [] $ %{} 'TestEntry
            :name |renders-description-with-explicit-default-markdown-options
            :code $ quote $ let
                component $ comp-offline
              assert= true $ .some? $ :tree component
            :tags $ #{} :js :migration :unit
        'comp-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status-color (color)
            div $ {} (:class-name css-status-color)
              :style $ let
                  size 24
                match color
                  (:some value)
                    {} (:width size) (:height size) (:background-color value)
                  (:none)
                    {} (:width size) (:height size)
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-present-and-missing-status-colors)
            :code $ quote $ let
                present $ comp-status-color $ Some |rebeccapurple
                absent $ comp-status-color None
                style-of $ fn (component)
                  hint-fn $ Fn respo.schema/Component $ ->
                    List $ Tuple respo.schema/StyleKey respo.schema/CssValue
                  match (:tree component)
                    (:some node)
                      match node
                        (:element element) (:style element)
                        (:component _) (raise "|unexpected nested component")
                    (:none) (raise "|missing status-color element")
              assert=
                [] ([] :background-color |rebeccapurple) ([] :height 24) ([] :width 24)
                style-of present
              assert=
                [] ([] :height 24) ([] :width 24)
                style-of absent
            :tags $ #{} :js :migration :unit
        'css-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-status-color
            {} $ |$0 $ {} (:position :absolute) (:bottom 60) (:left 8) (:border-radius |50%) (:opacity 0.6) (:pointer-events :none)
          :examples $ []
          :schema $ quote String
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            hsl.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> div span >> button
            respo.comp.inspect :refer $ comp-inspect
            respo.comp.space :refer $ =<
            app.comp.navigation :refer $ comp-navigation
            app.comp.profile :refer $ comp-profile
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            app.schema :as schema
            app.config :as config
            app.comp.home :refer $ comp-home
            respo-md.comp.md :refer $ comp-md
            respo.css :refer $ defstyle
            respo-ui.css :as css
    'app.comp.home $ %{} 'FileEntry
      :defs $ {}
        'commit-message-prefix $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn commit-message-prefix (current)
            let
                matched $ calcit.js/to-calcit-data $ js/String.prototype.match.call current (calcit.js/new js/RegExp "|\\w+-\\d+(?=-)")
              if
                match (try-decode-map-as matched Nil)
                  (:ok _) true
                  (:err _) false
                , | $ let
                    parts $ decode-map-as matched $ List String
                  str
                    .unwrap-or (first parts) |
                    , "| "
          :examples $ []
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'comp-branch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-branch (branch current remote?)
            div
              {}
                :class-name $ str-spaced |hoverable css/row-parted css-branch
                :style $ merge
                  if (= current branch)
                    {}
                      :background-color $ hsl 0 0 100
                      :border-radius |4px
                      :box-shadow $ str "|0px 0px 2px " $ hsl 0 0 0 (Some 0.1)
                    {}
                  if remote?
                    {}
                      :color $ hsl 0 0 80
                      :line-height |26px
                      :font-size 13
                    {}
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/EffectOp $ -> Unit
                    -> Unit
                  if remote?
                    d! $ app.schema/EffectOp :effect/switch-remote-branch $ .unwrap-or
                      last $ .split branch |/
                      , |
                    d! $ app.schema/EffectOp :effect/switch-branch branch
              <> branch
              if
                and (not= current branch)
                  not $ default-branch? branch
                  not remote?
                Some $ a
                  {} $ :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/remove-branch branch
                  comp-i :x 14 $ hsl 20 80 80
                , None
          :examples $ []
          :schema $ quote $ Fn String String Bool (-> respo.schema/Component)
        'comp-commit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-commit (states current)
            let
                commit-plugin $ use-prompt (>> states :prompt)
                  {}
                    :initial $ commit-message-prefix current
                    :text "|Commit message"
                    :style-trigger $ {} (:margin "|0 8px") (:display :inline-block)
              div
                {} $ :style $ {} (:display :inline-block)
                span
                  {} $ :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn AnyEnum (-> Unit) (:open :reflect)
                      -> Unit
                    .show commit-plugin d! $ fn (result)
                      hint-fn $ Fn String $ -> Unit
                      if
                        not $ .blank? result
                        d! $ app.schema/EffectOp :effect/commit result
                      , &unit
                    , &unit
                  render-button |Commit false None
                .render commit-plugin
          :examples $ []
          :schema $ quote $ Fn (Map StateKey Dynamic) String (-> respo.schema/Component) (:generics StateKey) (:features :io :state)
        'comp-footprints $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-footprints (footprints current)
            keyed->
              {} $ :style $ {} (:max-width 280)
              -> footprints map-entries
                .filter $ fn (entry)
                  hint-fn $ Fn (MapEntry String String) (-> Bool)
                  not $ = (:value entry) current
                .sort-by $ fn (entry)
                  hint-fn $ Fn (MapEntry String String) (-> String) (:features :js-ffi)
                  decode-map-as
                    .!toLowerCase $ :value entry
                    , 'String
                .map $ fn (entry)
                  hint-fn $ Fn (MapEntry String String) (-> respo.schema/ChildPair) (:features :js-ffi)
                  let
                      k $ :key entry
                      v $ :value entry
                    keyed-element k $ div
                      {}
                        :class-name $ str-spaced css/row |hoverable css-footprint
                        :style $ {} $ :justify-content :flex-end
                        :on-click $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn app.schema/EffectOp $ -> Unit
                            -> Unit
                          d! $ app.schema/EffectOp :effect/switch-path k
                        :title k
                        :tab-index 0
                      <> v
                      span
                        {} $ :class-name style-close-icon
                        comp-icon :x
                          {} (:font-size 14)
                            :color $ hsl 0 90 70
                          fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn app.schema/DomainOp $ -> Unit
                              -> Unit
                            d! $ app.schema/DomainOp :session/drop-footprint k
          :examples $ []
          :schema $ quote $ Fn (Map String String) String (-> respo.schema/Component) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |typed-entries-retain-filter-order-and-path-keys)
            :code $ quote $ let
                input $ {} (|/current |main) (|/z |Zoo) (|/a |apple) (|/b |Bee) (|/u "|中文")
                children $ match
                  :tree $ comp-footprints input |main
                  (:some node)
                    match node
                      (:element element) (:children element)
                      (:component _) (raise "|expected footprint list element")
                  (:none) (raise "|missing footprint list element")
                entry-keys $ map children $ fn (child)
                  hint-fn $ Fn respo.schema/ChildPair $ -> respo.schema/CoordKey
                  :key child
              assert= ([] |/a |/b |/z |/u) entry-keys
              assert= 5 $ .len input
            :tags $ #{} :js :migration :unit
        'comp-home $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-home (states repo logs status footprints)
            let
                current-branch $ decode-map-as
                  .unwrap-or (get repo :current) |
                  , 'String
                branches $ decode-map-as
                  .unwrap-or (get repo :branches) (#{})
                  Set String
                remote-branches $ ->
                  decode-map-as
                    .unwrap-or (get repo :remote-branches) ([])
                    List String
                  filter $ fn (branch-path)
                    hint-fn $ Fn String $ -> Bool
                    let
                        short-name $ .unwrap-or
                          last $ .split branch-path |/
                          , |
                      and
                        not $ contains? branches short-name
                        not= short-name |HEAD
                  sort &compare
                  map $ fn (branch)
                    hint-fn $ Fn String $ -> (Map Tag String)
                    {} (:value branch) (:display branch)
                menu-branch $ use-modal-menu (>> states :remote-branches)
                  {} (:title |Demo)
                    :style $ {} $ :width 300
                    :items remote-branches
                    :on-result $ fn (result d!)
                      hint-fn $ Fn Dynamic
                        Fn app.schema/EffectOp $ -> Unit
                        -> Unit
                      when-not
                        match (try-decode-map-as result Nil)
                          (:ok _) true
                          (:err _) false
                        match result $
                          :item raw-value _label
                          let
                              value $ decode-map-as raw-value 'String
                            d! $ app.schema/EffectOp :effect/switch-remote-branch $ .join-string
                              rest $ .split value |/
                              , |/
                      , &unit
              div
                {}
                  :class-name $ str-spaced css/row css/flex
                  :style $ {} (:padding 16) (:overflow :auto)
                div
                  {} $ :class-name $ str-spaced css/flex css/column
                  comp-quick-ops $ >> states :quick-ops
                  space-y 16
                  div
                    {} $ :class-name $ str-spaced css/flex css/row
                    div
                      {} $ :class-name css/column
                      keyed-> ({})
                        -> branches .to-list (sort &compare)
                          map $ fn (branch)
                            hint-fn $ Fn String $ -> respo.schema/ChildPair
                            keyed-component branch $ comp-branch branch current-branch false
                      space-y 4
                      div
                        {}
                          :style $ {} $ :padding-left 4
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn AnyEnum (-> Unit) (:open :reflect)
                              -> Unit
                            .show menu-branch d!
                            , &unit
                        <> "|Remote branches" css-remote
                      space-y 12
                      div $ {} $ :class-name css/expand
                      comp-footprints footprints $ decode-map-as
                        .unwrap-or (get repo :upstream) |
                        , 'String
                    comp-thin-divider
                    comp-operations (>> states :operations) current-branch
                comp-thin-divider
                comp-logs logs status
                .render menu-branch
          :examples $ []
          :schema $ quote $ Fn (Map StateKey Dynamic) (Map Tag Dynamic)
            Map String $ Map Tag Dynamic
            List app.schema/RunningProcess
            Map String String
            -> respo.schema/Component
            :generics StateKey
            :features :io :js-ffi :state
        'comp-log-chunk $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-log-chunk (log)
            let
                text $ decode-map-as
                  .unwrap-or (get log :text) |
                  , 'String
                kind $ .unwrap-or (get log :kind) :unknown
                urls $ let
                    matched $ calcit.js/to-calcit-data $ js/String.prototype.match.call text (calcit.js/new js/RegExp |https?://\S+)
                  decode-map-as
                    if
                      match (try-decode-map-as matched Nil)
                        (:ok _) true
                        (:err _) false
                      []
                      , matched
                    List String
              div
                {} $ :style $ {} (:position :relative)
                pre $ {} (:class-name css-log) (:inner-text text)
                if-not (empty? urls)
                  Some $ keyed-> ({})
                    -> urls $ map $ fn (url)
                      hint-fn $ Fn String $ -> respo.schema/ChildPair
                      keyed-element url $ a $ {} (:href url) (:inner-text url) (:target |_blank) (:class-name css/link)
                        :style $ {} (:line-height |16px) (:height |16px)
                  , None
                if
                  match (try-decode-map-as kind Tag)
                    (:ok typed-kind) (= :command typed-kind)
                    (:err _) false
                  Some $ div
                    {} $ :style $ {} (:position :absolute) (:top 12) (:right 12)
                    comp-icon :copy
                      {} (:font-size 16)
                        :color $ hsl 200 80 64
                        :cursor :pointer
                      fn (_e _d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/UiOp $ -> Unit
                          -> Unit
                        copy! text
                        , &unit
                  , None
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (Map Tag Dynamic) (-> respo.schema/Component) (:features :js-ffi)
        'comp-logs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-logs (logs status)
            div
              {} $ :class-name $ str-spaced css/flex css/column
              div
                {} (:class-name css/row-middle)
                  :style $ {} $ :height 32
                <> |Logs
                space-x 16
                button $ {} (:class-name css-button) (:inner-text |Status)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/status
                space-x 16
                if
                  not $ empty? logs
                  Some $ button $ {} (:class-name css-button) (:inner-text |Clear)
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/DomainOp $ -> Unit
                        -> Unit
                      d! $ app.schema/DomainOp :process/clear-logs
                  , None
              if
                not $ empty? status
                Some $ div
                  {} (:class-name css/row-middle)
                    :style $ {} $ :padding 16
                  span
                    {}
                      :class-name $ str-spaced |rotating css/center
                      :style $ {} (:width 24) (:height 24) (:line-height |0px)
                    comp-icon :loader
                      &{} :font-size 24 :color
                        hsl 0 0 0 $ Some 0.5
                        , :height 24
                      , nil
                  space-x 16
                  keyed->
                    {} $ :class-name css/expand
                    .map status $ fn (process)
                      let
                          pid $ :pid process
                          key $ decode-map-as
                            match pid
                              (:some value) value
                              (:none) :unknown-pid
                            , respo.schema/CoordKey
                        keyed-element key $ div
                          {} $ :class-name css-command
                          <>
                            match pid
                              (:some value) (str value)
                              (:none) |nil
                            {} $ :color $ hsl 0 0 80
                          space-x 4
                          match pid
                            (:some value)
                              Some $ comp-icon :x
                                {} (:font-size 12)
                                  :color $ hsl 0 80 88
                                  :cursor :pointer
                                  :margin-top 4
                                fn (e d!)
                                  hint-fn $ Fn respo.schema/RespoEvent
                                    Fn app.schema/EffectOp $ -> Unit
                                    -> Unit
                                  d! $ app.schema/EffectOp :effect/kill-process value
                            (:none) None
                          space-x 12
                          div
                            {} $ :class-name css/expand
                            <> $ :command process
                , None
              keyed->
                {} (:class-name css/flex)
                  :style $ {} $ :overflow :auto
                -> logs map-entries
                  .sort-by $ fn (entry)
                    hint-fn $ Fn
                      MapEntry String $ Map Tag Dynamic
                      -> Number
                    let
                        item $ :value entry
                        time $ decode-map-as
                          .unwrap-or (get item :time) 0
                          , 'Number
                      negate time
                  .map $ fn (entry)
                    hint-fn $ Fn
                      MapEntry String $ Map Tag Dynamic
                      -> respo.schema/ChildPair
                    let
                        id $ :key entry
                        log $ :value entry
                      keyed-component id $ comp-log-chunk log
          :examples $ []
          :schema $ quote $ Fn
            Map String $ Map Tag Dynamic
            List app.schema/RunningProcess
            -> respo.schema/Component
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry
            :name |typed-log-entries-retain-newest-first-and-numeric-status-key
            :code $ quote $ let
                logs $ {}
                  |old $ {} (:text "|旧日志") (:time 1) (:kind :stdout)
                  |new $ {} (:text "|新日志") (:time 2) (:kind :stdout)
                component $ comp-logs logs $ []
                  app.schema/RunningProcess :pid (Some 7) :command "|git status"
                children-of $ fn (maybe-node)
                  hint-fn $ Fn (Option respo.schema/RenderNode)
                    -> $ List respo.schema/ChildPair
                  match maybe-node
                    (:some node)
                      match node
                        (:element element) (:children element)
                        (:component _) (raise "|expected log list element")
                    (:none) (raise "|missing log list element")
                root-children $ children-of $ :tree component
                log-list $ .unwrap $ last root-children
                items $ children-of $ :node log-list
                entry-keys $ map items $ fn (child)
                  hint-fn $ Fn respo.schema/ChildPair $ -> respo.schema/CoordKey
                  :key child
              assert= ([] |new |old) entry-keys
              assert= 2 $ .len logs
            :tags $ #{} :js :migration :unit
        'comp-new-branch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-new-branch (states)
            let
                branch-plugin $ use-prompt (>> states :new-branch)
                  {} (:initial |) (:text "|Branch name")
                    :style-trigger $ {} (:margin "|0 8px") (:display :inline-block)
                    :validator $ fn (x)
                      hint-fn $ Fn String $ -> String
                      if (.includes? x "| ") "|text with blanks is not a branch name!" |
              div
                {} $ :style $ {} (:display :inline-block)
                span
                  {} $ :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn AnyEnum (-> Unit) (:open :reflect)
                      -> Unit
                    .show branch-plugin d! $ fn (result)
                      hint-fn $ Fn String $ -> Unit
                      if
                        not $ .blank? result
                        d! $ app.schema/EffectOp :effect/new-branch result
                      , &unit
                    , &unit
                  render-button "|New Branch" false None
                  .render branch-plugin
          :examples $ []
          :schema $ quote $ Fn (Map StateKey Dynamic) (-> respo.schema/Component) (:generics StateKey) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |builds-branch-controls-with-generic-state-keys)
            :code $ quote $ let
                baseline $ comp-new-branch $ {}
                tagged $ comp-new-branch $ {} (:unused 1)
                string-keyed $ comp-new-branch $ {} (|row 1)
                number-keyed $ comp-new-branch $ {} (7 1)
                mixed $ {}
                  :cursor $ [] :root |row 7
                  :new-branch $ {} $ 7
                    {} $ :data |number-key
                mixed-control $ comp-new-branch mixed
              assert= (:name baseline) (:name tagged)
              assert= (:name baseline) (:name string-keyed)
              assert= (:name baseline) (:name number-keyed)
              assert= (:name baseline) (:name mixed-control)
              assert= true $ .some? $ :tree mixed-control
              assert=
                Some $ [] :root |row 7
                get mixed :cursor
              assert=
                Result :ok $ {} $ :data |number-key
                get-in mixed $ [] :new-branch 7
            :tags $ #{} :js :migration :unit
        'comp-operations $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-operations (states current)
            div
              {} $ :class-name $ str-spaced css/flex css/column
              if (default-branch? current)
                div ({}) (comp-title |Basic)
                  div
                    {} $ :class-name css/row
                    render-button |Pull false $ Some $ app.schema/EffectOp :effect/pull-current
                  comp-title |Others
                  div
                    {} $ :class-name css/row
                    comp-new-branch $ >> states :branch
                div ({}) (comp-title |Basic)
                  div ({})
                    render-button |Push false $ Some $ app.schema/EffectOp :effect/push-current
                    render-button |Pull false $ Some $ app.schema/EffectOp :effect/pull-current
                    render-button |Finish false $ Some $ app.schema/EffectOp :effect/finish-branch
                    render-button |RmRemote false $ Some $ app.schema/EffectOp :effect/rm-remote
                  comp-title |Other
                  div ({})
                    comp-new-branch $ >> states :branch
                    comp-commit (>> states :commit) current
                  comp-title |Forced
                  div ({})
                    render-button "|Rebase main" true $ Some $ app.schema/EffectOp :effect/rebase-master
                    render-button "|Force push" true $ Some $ app.schema/EffectOp :effect/force-push
              space-y 24
              comp-title |Editor
              div ({})
                render-button "|code ./" false $ Some $ app.schema/EffectOp :effect/edit-with |code
                render-button "|subl ./" false $ Some $ app.schema/EffectOp :effect/edit-with |subl
          :examples $ []
          :schema $ quote $ Fn (Map StateKey Dynamic) String (-> respo.schema/Component) (:generics StateKey) (:features :io :state)
        'comp-quick-ops $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-quick-ops (states)
            let
                tag-plugin $ use-prompt (>> states :tag)
                  {} (:initial |) (:text "|New tag version:")
                    :style $ {} $ :vertical-align :middle
                    :input-style $ {} $ :font-family ui/font-code
                    :placeholder "|x.x.x or x.x.x-yx..."
                    :button-text "|提交 tag"
              div ({})
                a $ {}
                  :style $ {} (:cursor :pointer) (:font-family ui/font-fancy)
                  :inner-text |Branches
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/read-branches
                space-x 24
                button $ {} (:class-name css-button) (:inner-text |Fetch)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/fetch-origin
                space-x 16
                button $ {} (:inner-text |Stash) (:class-name css-button)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/stash
                space-x 16
                button $ {} (:inner-text "|Stash Apply") (:class-name css-button)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/stash-apply
                space-x 16
                button $ {} (:class-name css-button) (:inner-text |Tag)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn AnyEnum (-> Unit) (:open :reflect)
                      -> Unit
                    d! $ app.schema/EffectOp :effect/show-version
                    .show tag-plugin d! $ fn (result)
                      hint-fn $ Fn String $ -> Unit
                      if-not (.blank? result)
                        let
                            tag $ .trim result
                          when-not (.blank? tag)
                            d! $ app.schema/EffectOp :effect/add-tag tag
                      , &unit
                    , &unit
                .render tag-plugin
          :examples $ []
          :schema $ quote $ Fn (Map StateKey Dynamic) (-> respo.schema/Component) (:generics StateKey) (:features :io :js-ffi :state)
        'comp-thin-divider $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-thin-divider ()
            div $ {} $ :class-name css-thin-divider
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Element)
        'comp-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-title (title)
            div
              {} $ :class-name css-section-title
              <> title
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'css-branch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-branch
            {} $ |$0 $ {} (:cursor :pointer) (:line-height |32px) (:padding "|0 8px") (:min-width 200) (:font-family ui/font-code)
          :examples $ []
          :schema $ quote String
        'css-button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-button
            {}
              |& $ merge ui/button $ {} (:border-radius |4px) (:min-width |48px) (:font-size 14) (:line-height |28px) (:font-family ui/font-fancy)
                :border-color $ hsl 200 80 88
                :color $ hsl 200 80 60
                :background-color $ hsl 200 40 98
                :transition-duration |200ms
              |&:hover $ {} $ :box-shadow
                str "|1px 1px 4px " $ hsl 0 0 0 $ Some 0.2
              |&:active $ {} (:transform "|scale(1.06)") (:transition-duration |0ms)
          :examples $ []
          :schema $ quote String
        'css-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-command
            {} $ |$0 $ merge ui/row
              {} (:font-family ui/font-code) (:font-size 13) (:line-height |20px)
          :examples $ []
          :schema $ quote String
        'css-footprint $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-footprint
            {}
              |& $ {} (:line-height |1.4em) (:padding "|6px 6px") (:font-size 13) (:cursor :pointer) (:overflow :hidden) (:cursor :pointer)
                :color $ hsl 0 0 50
                :position :relative
                :overflow :visible
              |&:hover $ {} $ :color :black
              |&:active $ {} $ :color :black
          :examples $ []
          :schema $ quote String
        'css-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-log
            {} $ |$0 $ {} (:line-height |20px) (:font-size 13)
              :border $ str "|1px solid " $ hsl 0 0 92
              :padding |12px
              :overflow :auto
              :font-family ui/font-code
              :background-color $ hsl 260 10 100
              :color $ hsl 0 0 40
              :white-space :pre-line
              :margin-bottom 4
          :examples $ []
          :schema $ quote String
        'css-remote $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-remote
            {}
              |& $ {} (:font-family ui/font-fancy) (:cursor :pointer) (:font-size 12)
                :color $ hsl 0 0 60 $ Some 0.4
                :transition-duration |200ms
              |&:hover $ {} $ :color
                hsl 0 0 60 $ Some 0.8
          :examples $ []
          :schema $ quote String
        'css-section-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-section-title
            {} $ |$0 $ {} (:font-family ui/font-fancy) (:margin "|8px 0 4px 0")
          :examples $ []
          :schema $ quote String
        'css-thin-divider $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-thin-divider
            {} $ |$0 $ {} (:height |80%) (:width 1) (:margin "|auto 12px")
              :background-color $ hsl 0 0 92
          :examples $ []
          :schema $ quote String
        'render-button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-button (text danger? action)
            let
                props $ {} (:class-name css-button) (:inner-text text)
                  :style $ if danger?
                    {} (:margin "|4px 4px") (:color :red) (:border-color :red)
                    {} $ :margin "|4px 4px"
              button $ match action
                (:none) props
                (:some op)
                  assoc props :on-click $ fn (_event dispatch!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    dispatch! op
          :examples $ []
          :schema $ quote $ Fn String Bool (Option app.schema/EffectOp) (-> respo.schema/Element)
        'style-close-icon $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-close-icon
            {}
              |& $ {} (:opacity 0) (:cursor :pointer) (:position :absolute) (:right -10)
              (str |. css-footprint "|:hover &:hover")
                {} $ :opacity 1
              (str |. css-footprint "|:hover &")
                {} $ :opacity 0.5
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.home
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp <> >> keyed-> keyed-component keyed-element span div button pre a
            respo-alerts.core :refer $ use-prompt use-modal-menu
            feather.core :refer $ comp-icon comp-i
            |copy-text-to-clipboard :default copy!
            app.util.string :refer $ default-branch?
            respo.css :refer $ defstyle
    'app.comp.navigation $ %{} 'FileEntry
      :defs $ {}
        'comp-navigation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navigation (states logged-in? count-members repo)
            let
                upstream $ :upstream repo
                address $ :address repo
                git-url $ match (:host-kind repo)
                  :github $ str |https://github.com/ upstream
                  _ $ if (.starts-with? address |git@) (replace-git-at-url address) (str |https://github.com/ upstream)
              div
                {} $ :class-name css-navigation
                div ({})
                  ; span $ {}
                    :inner-text $ :title config/site
                    :on-click $ fn (e d!)
                      d! :router/change $ {} $ :name :home
                  a $ {} (:class-name css-nav-title) (:inner-text upstream) (:href git-url) (:target |_blank)
                  space-x 16
                  if (.includes? git-url |nevint)
                    Some $ a $ {} (:inner-text "|Fx⤴")
                      :style $ {} $ :font-size 13
                      :class-name $ str-spaced css/font-fancy css-nav-title
                      :target |_blank
                      :href $ str |https://fx.nioint.com/?jumpGitRepo= git-url
                    , None
                ; div
                  {}
                    :style $ {} $ :cursor |pointer
                    :on-click $ fn (e d!)
                      d! :router/change $ {} $ :name :profile
                  <> $ if logged-in? |Me |Guest
                  space-x 8
                  <> count-members
          :examples $ []
          :schema $ quote $ Fn (Map StateKey Dynamic) Bool Number app.schema/Origin (-> respo.schema/Component) (:generics StateKey)
          :tests $ [] $ %{} 'TestEntry
            :name |accepts-state-maps-without-assuming-tag-only-keys
            :code $ quote $ let
                repo $ app.schema/Origin :upstream |owner/repo :address |git@github.com:owner/repo.git :host-kind :github
                baseline $ comp-navigation ({}) false 1 repo
                mixed $ {}
                  :cursor $ [] :root |row 7
                  |row $ {}
                  7 $ {} $ :data |number-key
              assert= baseline $ comp-navigation
                {} $ :unused 1
                , false 1 repo
              assert= baseline $ comp-navigation
                {} $ |row 1
                , false 1 repo
              assert= baseline $ comp-navigation
                {} $ 7 1
                , false 1 repo
              assert= baseline $ comp-navigation mixed false 1 repo
              assert=
                Some $ {} $ :data |number-key
                get mixed 7
              assert= None $ get mixed |7
            :tags $ #{} :js :migration :unit
        'css-nav-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-label
            {} $ |$0 $ {}
              :color $ hsl 0 0 90
              :font-family ui/font-code
              :font-size 14
          :examples $ []
          :schema $ quote String
        'css-nav-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-title
            {} $ |$0 $ {}
              :color $ hsl 200 60 66
              :font-size 20
              :font-family ui/font-fancy
              :text-decoration :none
          :examples $ []
          :schema $ quote String
        'css-navigation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-navigation
            {} $ |$0 $ merge ui/row-center
              {} (:height 48) (:justify-content :space-between) (:padding "|0 16px") (:font-size 16)
                :background-color $ hsl 0 0 98
                :border-bottom $ str "|1px solid " $ hsl 0 0 50 (Some 0.1)
          :examples $ []
          :schema $ quote String
        'read-navigation-origin $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-navigation-origin (repo)
            let
                upstream $ match (get repo :upstream)
                  (:some value) (decode-map-as value String)
                  (:none) |
                address $ match (get repo :address)
                  (:some value) (decode-map-as value String)
                  (:none) |
                host-kind $ match (get repo :host-kind)
                  (:some value) (decode-map-as value Tag)
                  (:none) :unknown
              app.schema/Origin :upstream upstream :address address :host-kind host-kind
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> app.schema/Origin) (:generics V)
        'replace-git-at-url $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn replace-git-at-url (address)
            -> address (.replace |git@ |https://) (.replace |.com: |.com/)
          :examples $ []
          :schema $ quote $ Fn String (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.navigation
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp <> >> span div a
            app.config :as config
            respo-alerts.core :refer $ use-prompt
            respo-ui.css :as css
            respo.css :refer $ defstyle
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {} $ 'comp-profile
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user members)
            div
              {} (:class-name css/flex)
                :style $ {} $ :padding 16
              div
                {} $ :style $ {} (:font-family ui/font-fancy) (:font-size 32) (:font-weight 100)
                <> $ str "|Hello! " $ decode-map-as
                  .unwrap-or (get user :name) |
                  , 'String
              space-y 16
              div
                {} $ :class-name css/row
                <> |Members:
                space-x 8
                keyed->
                  {} $ :class-name css/row
                  map-list-kv members $ fn (k username)
                    hint-fn $ Fn String String $ -> respo.schema/ChildPair
                    keyed-element k $ div
                      {} $ :style $ {} (:padding "|0 8px")
                        :border $ str "|1px solid " $ hsl 0 0 80
                        :border-radius |16px
                        :margin "|0 4px"
                      <> username
              space-y 48
              div ({})
                button
                  {} (:class-name css/button)
                    :on-click $ fn (_e _d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/UiOp $ -> Unit
                        -> Unit
                        :features :js-ffi
                      browser/location-replace! $ str
                          browser/location-host
                          , :origin
                        , |?time= $ shared/now-ms
                  <> |Refresh
                space-x 8
                button
                  {} (:class-name css/button)
                    :style $ {} (:color :red) (:border-color :red)
                    :on-click $ fn (_e dispatch!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/DomainOp $ -> Unit
                        -> Unit
                        :features :js-ffi
                      dispatch! $ app.schema/DomainOp :user/log-out
                      (browser/window-local-storage) .remove-item! $ :storage-key config/site
                      , &unit
                  <> "|Log out"
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (Map Tag Dynamic) (Map String String) (-> respo.schema/Component) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            respo-ui.core :refer $ hsl
            app.schema :as schema
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.core :refer $ defcomp keyed-> keyed-element <> span div button
            respo.comp.space :refer $ space-x space-y
            app.config :as config
            js-ffi.browser :as browser
            js-ffi.shared :as shared
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:port Number) (:title String) (:ws-host String) (:icon String) (:dev-ui String) (:release-ui String) (:cdn-url String) (:theme String) (:storage-key String) (:storage-file String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            Site :port 8009 :title "|Rebase Hell" :ws-host |localhost :icon |https://cdn.tiye.me/logo/rebase-hell.png :dev-ui |http://localhost:8100/main.css :release-ui |https://cdn.tiye.me/favored-fonts/main.css :cdn-url |https://cdn.tiye.me/rebase-hell/ :theme |#eeeeff :storage-key |rebase-hell-storage :storage-file |storage.edn
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.env $ %{} 'FileEntry
      :defs $ {} $ 'run-mode
        %{} 'CodeEntry (:doc |)
          :code $ quote $ def run-mode
            if
              =
                .unwrap-or (node/argv-at 2) |
                , |switch
              , :switch :server
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote Tag
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.env
          :require $ js-ffi.node :as node
    'app.manager $ %{} 'FileEntry
      :defs $ {}
        'CommandProcessHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait CommandProcessHost
            :pid $ JsNullish Number
            :stdout 'app.manager/CommandStreamHost
            :stderr 'app.manager/CommandStreamHost
            .on-exit! $ Fn app.manager/CommandProcessHost String
              Fn (JsNullish Number) (JsNullish String) (-> Unit)
              -> app.manager/CommandProcessHost
            .on-error! $ Fn app.manager/CommandProcessHost String
              Fn JsObject $ -> Unit
              -> app.manager/CommandProcessHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:on-error! |on) (:on-exit! |on)
          :schema $ quote Trait
        'CommandStreamHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait CommandStreamHost
            .on-data! $ Fn app.manager/CommandStreamHost String
              Fn String $ -> Unit
              -> app.manager/CommandStreamHost
            .set-encoding! $ Fn app.manager/CommandStreamHost String $ -> app.manager/CommandStreamHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} $ :on-data! |on
          :schema $ quote Trait
        'VersionPatternHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait VersionPatternHost
            .test? $ Fn app.manager/VersionPatternHost String $ -> Bool
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} $ :test? |test
          :schema $ quote Trait
        'add-tag! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-tag! (tag-version upstream host-kind main-branch d!)
            let
                has-npm-config? $ decode-map-as (fs/existsSync |package.json) Bool
                current $ cond
                  has-npm-config? $ read-package-version!
                  true |0.0.0
                use-current? $ or (= current tag-version) (current-version-marker? tag-version)
                target-version $ if use-current? current tag-version
                web-url $ match host-kind
                  :github $ str |https://github.com/ upstream |/releases/new?tag= target-version
                  _ $ str |https://github.com/ upstream |/releases/new?tag= target-version
              println "|host kind" host-kind |from current |to target-version
              if use-current?
                run-command! (str "|git tag " current "| && git push origin " current "| && echo " web-url) d! $ {}
                do
                  when has-npm-config? $ write-package-version! target-version
                  if has-npm-config?
                    run-command!
                      str "|git add . && git commit -m \"release " tag-version "|\" && git tag " tag-version "| && git push origin " main-branch "| " tag-version "| && echo " web-url
                      , d! $ {}
                    run-command! (str "|git tag " tag-version "| && git push origin " tag-version "| && echo " web-url) d! $ {}
              , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String Tag String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
            :features :io :js-ffi
        'apply-stash! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-stash! (d!)
            run-command! "|git stash apply" d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'command-output! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn command-output! (command)
            js-cast
              calcit.js/new js/Promise $ fn (resolve)
                hint-fn $ Fn
                  Fn String $ -> Unit
                  -> Unit
                  :features :js-ffi
                cp/exec command $ fn (err stdout stderr)
                  hint-fn $ Fn (JsNullish JsObject) String String $ -> Unit
                  resolve stdout
                  , &unit
                , &unit
              , 'js-ffi.shared/PromiseHost
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> shared/PromiseHost) (:features :js-ffi)
        'commit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn commit! (current message d!)
            cond
                .starts-with? current |release-
                d! $ app.schema/DomainOp :session/add-message $ {} (:text "|Can't commit to release branch!")
              (default-branch? current)
                d! $ app.schema/DomainOp :session/add-message $ {} (:text "|Can't commit to main branch!")
              true $ run-command!
                str "|git add . && \\\ngit commit -m " $ js/JSON.stringify message
                , d! $ {}
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
            :features :js-ffi
        'current-version-marker? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn current-version-marker? (text)
            let
                pattern $ js-cast (calcit.js/new js/RegExp |^\.{2,}$) 'app.manager/VersionPatternHost
              pattern .test? text
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Bool) (:features :js-ffi)
        'display-status! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn display-status! (d!)
            run-command! "|git status" d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'edit-with $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edit-with (command d!)
            run-command! (str command "| ./") d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'fetch-origin! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn fetch-origin! (d!)
            run-command! "|git fetch origin --prune" d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'finish-current! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn finish-current! (branch-name main-branch d!)
            run-command! (str "|git fetch --prune && git checkout " main-branch "| && git merge origin/" main-branch "| && git branch -d " branch-name) d! $ {} $ :on-finish
              fn ()
                hint-fn $ Fn $ -> Unit
                d! $ app.schema/EffectOp :effect/read-branches
            , &unit
          :examples $ []
          :schema $ quote $ Fn String String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'force-push! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn force-push! (branch d!)
            run-command! (str "|git push origin " branch "| -f") d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'get-upstream! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-upstream! ()
            let
                remote-url $ .trim $ contract/expect-string "|execSync upstream output"
                  cp/execSync "|git ls-remote --get-url origin" $ js-object $ :encoding |utf8
              grab-upstream remote-url
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> app.schema/Origin) (:features :js-ffi)
        'kill-process! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn kill-process! (pid)
            println $ colorize :red $ str "|kill " pid
            js/process.kill pid
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn Number (-> Unit) (:features :io :js-ffi)
        'listen-command-output! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn listen-command-output! (stream callback)
            if (js-present? stream)
              let
                  host $ js-cast stream 'app.manager/CommandStreamHost
                host .set-encoding! |utf8
                host .on-data! |data callback
              raise "|Command output stream is unavailable"
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (JsNullish CommandStreamHost)
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
        'new-branch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn new-branch! (branch-name d!)
            run-command! (str "|git checkout -b " branch-name) d! $ {} $ :on-finish
              fn ()
                hint-fn $ Fn $ -> Unit
                d! $ app.schema/EffectOp :effect/read-branches
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'process-log-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn process-log-op (kind text)
            let
                id $ decode-map-as (nanoid) 'String
                metadata $ {}
                  :time $ js/Date.now
                  :kind kind
              app.schema/DomainOp :process/log $ if (.blank? text)
                app.schema/ProcessLog :ignored $ merge metadata $ {} (:id id) (:text text)
                app.schema/ProcessLog :entry id text metadata
          :examples $ []
          :schema $ quote $ Fn Tag String (-> app.schema/DomainOp) (:features :js-ffi)
        'pull-current! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn pull-current! (d!)
            run-command! "|git pull" d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'push-current! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn push-current! (current d!)
            cond
                .starts-with? current |release-
                d! $ app.schema/DomainOp :session/add-message $ {} (:text "|Can't push to release branch!")
              (default-branch? current)
                d! $ app.schema/DomainOp :session/add-message $ {} (:text "|Can't push to main branch!")
              true $ run-command! (str "|git push origin " current) d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'read-branches! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-branches! (d!)
            let
                ch-branches $ command-output! "|git branch --format \"%(refname:short)\""
                ch-current $ command-output! "|git rev-parse --abbrev-ref HEAD"
                ch-remote $ command-output! "|git branch --remote --format \"%(refname:short)\""
              let
                  branches $ .to-set $ read-items
                    decode-map-as (calcit.js/js-await ch-branches) 'String
                  current $ .trim $ decode-map-as (calcit.js/js-await ch-current) 'String
                  remote-branches $ read-items $ decode-map-as (calcit.js/js-await ch-remote) 'String
                d! $ app.schema/DomainOp :repo/set-branches $ app.schema/Branches :branches branches :current current :remote-branches remote-branches :extra ({})
              , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
            :features :js-ffi
            :async
        'read-package-version! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-package-version! ()
            contract/expect-string |package.json.version $ contract/object-field |package.json
              js/JSON.parse $ fs/readFileSync |package.json |utf8
              , |version
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'rebase-master! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rebase-master! (main-branch d!)
            run-command! (str "|git rebase origin/" main-branch) d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'remove-branch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-branch! (branch d!)
            run-command! (str "|git branch -d " branch) d! $ {} $ :on-finish
              fn ()
                hint-fn $ Fn $ -> Unit
                d! $ app.schema/EffectOp :effect/read-branches
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'remove-remote! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-remote! (current d!)
            cond
                default-branch? current
                d! $ app.schema/DomainOp :session/add-message $ {} (:text "|Can't remove a main branch!")
              true $ run-command! (str "|git push origin :" current) d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'run-command! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-command! (command d! options)
            let
                proc $ js-cast
                  cp/exec command $ js-object $ :cwd js/process.env.CWD
                  , 'app.manager/CommandProcessHost
                stdout $ calcit.js/js-get proc :stdout
                stderr $ calcit.js/js-get proc :stderr
                pid $ .map
                  js-nullish->option $ calcit.js/js-get proc :pid
                  fn (value) (decode-map-as value 'Number)
              d! $ app.schema/DomainOp :process/start pid command
              listen-command-output! stdout $ fn (chunk)
                hint-fn $ Fn String $ -> Unit
                d! $ app.manager/process-log-op :log chunk
                , &unit
              listen-command-output! stderr $ fn (chunk)
                hint-fn $ Fn String $ -> Unit
                d! $ app.manager/process-log-op :error chunk
                , &unit
              proc .on-exit! |exit $ fn (event _)
                hint-fn $ Fn (JsNullish Number) (JsNullish String) (-> Unit)
                d! $ app.schema/DomainOp :process/finish pid
                match (get options :on-finish)
                  (:some on-finish) (on-finish)
                  (:none) &unit
                , &unit
              proc .on-error! |error $ fn (error)
                hint-fn $ Fn JsObject (-> Unit) (:features :js-ffi)
                js/console.error error
                , &unit
              , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            Map Tag $ Fn $ -> Unit
            -> Unit
            :features :js-ffi
        'run-stash! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-stash! (d!)
            run-command! "|git stash" d! $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'show-version $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn show-version (d!)
            let
                files $ decode-map-as
                  calcit.js/to-calcit-data $ fs/readdirSync |.
                  List String
                maybe-nimble $ first $ filter files
                  fn (x)
                    hint-fn $ Fn String $ -> Bool
                    .ends-with? x |.nimble
              cond
                  includes? files |package.json
                  run-command! "|cat package.json | grep \"\\\"version\"" d! $ {}
                (includes? files |release.edn)
                  run-command! "|cat release.edn | grep :version" d! $ {}
                (includes? files |calcit.cirru)
                  run-command! "|cat calcit.cirru | grep version" d! $ {}
                true $ match maybe-nimble
                  (:some file)
                    run-command! (str "|cat " file "| | grep version") d! $ {}
                  (:none) &unit
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
            :features :js-ffi
        'switch-branch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn switch-branch! (current branch-name d!)
            when (not= current branch-name)
              run-command! (str "|git checkout " branch-name) d! $ {} $ :on-finish
                fn ()
                  hint-fn $ Fn $ -> Unit
                  d! $ app.schema/DomainOp :repo/set-current branch-name
            , &unit
          :examples $ []
          :schema $ quote $ Fn String String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'switch-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn switch-path (new-path dispatch! sid) (js/process.chdir new-path)
            let
                upstream $ get-upstream!
              dispatch! (app.schema/DomainOp :repo/set-upstream upstream) |system
              dispatch! (app.schema/EffectOp :effect/read-branches) |system
              dispatch!
                app.schema/DomainOp :session/track-footprint new-path $ :upstream upstream
                , |system
              println "|Switching to" new-path
              dispatch!
                app.manager/process-log-op :log $ str "|Switched to: " new-path
                , sid
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp String (-> Unit) (:features :io :state)
            , String (-> Unit) (:features :io :js-ffi :state)
        'switch-remote-branch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn switch-remote-branch! (branch-name d!)
            run-command! (str "|git checkout " branch-name) d! $ {} $ :on-finish
              fn ()
                hint-fn $ Fn $ -> Unit
                d! $ app.schema/EffectOp :effect/read-branches
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'write-package-version! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-package-version! (version)
            let
                pkg $ contract/expect-object |package.json $ js/JSON.parse (fs/readFileSync |package.json |utf8)
              js/Object.assign pkg $ js-object $ :version version
              fs/writeFileSync |package.json $ str (js/JSON.stringify pkg nil 2) &newline
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.manager
          :require (|child_process :as cp) (|fs :as fs)
            app.util :refer $ read-items
            app.util :refer $ grab-upstream
            app.util.string :refer $ default-branch?
            app.util :refer $ pos?
            |nanoid :refer $ nanoid
            js-ffi.shared :as shared
            js-ffi.contract :as contract
            app.node.chalk :refer $ colorize
    'app.node.chalk $ %{} 'FileEntry
      :defs $ {}
        'ChalkHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ChalkHost
            .red $ Fn ChalkHost String $ -> String
            .blue $ Fn ChalkHost String $ -> String
            .yellow $ Fn ChalkHost String $ -> String
            .gray $ Fn ChalkHost String $ -> String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'colorize $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn colorize (color text)
            let
                host $ js-cast chalk 'app.node.chalk/ChalkHost
              match color
                :red $ host .red text
                :blue $ host .blue text
                :yellow $ host .yellow text
                :gray $ host .gray text
                _ $ raise "|Unsupported terminal color"
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn Tag String (-> String) (:features :js-ffi)
          :tests $ []
            %{} 'TestEntry
              :name |preserves-string-and-unicode-for-supported-colors
              :code $ quote $ assert= ([] true true true true)
                .map ([] :red :blue :yellow :gray)
                  fn (color)
                    let
                        input "|Calcit 类型😀"
                        output $ colorize color input
                      .includes? output input
              :tags $ #{} :js :node
            %{} 'TestEntry
              :name |rejects-unsupported-colors-with-original-message
              :code $ quote $ assert= "|Unsupported terminal color"
                try (colorize :unsupported |Calcit)
                  fn (message) message
              :tags $ #{} :js :node
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.node.chalk
          :require $ |chalk :default chalk
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Branches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Branches (:current String)
            :branches $ Set String
            :remote-branches $ List String
            :extra $ Map Tag Dynamic
          :examples $ []
          :schema $ quote StructDef
        'DomainOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum DomainOp (:session/connect) (:session/disconnect) (:session/remove-message String)
            :session/add-message $ Map Tag Dynamic
            :user/log-in $ List String
            :user/sign-up $ List String
            :user/log-out
            :router/change $ Map Tag Dynamic
            :repo/set-branches app.schema/Branches
            :repo/set-current String
            :repo/set-upstream app.schema/Origin
            :process/start (Option Number) String
            :process/finish $ Option Number
            :process/log app.schema/ProcessLog
            :process/clear-logs
            :session/track-footprint String String
            :session/drop-footprint String
          :examples $ []
          :schema $ quote EnumDef
        'EffectOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum EffectOp (:effect/persist) (:effect/read-branches) (:effect/switch-branch String) (:effect/switch-remote-branch String) (:effect/switch-path String) (:effect/new-branch String) (:effect/fetch-origin) (:effect/pull-current) (:effect/push-current) (:effect/finish-branch) (:effect/rm-remote) (:effect/rebase-master) (:effect/status) (:effect/stash) (:effect/stash-apply) (:effect/force-push) (:effect/remove-branch String) (:effect/commit String) (:effect/add-tag String) (:effect/show-version) (:effect/kill-process Number) (:effect/edit-with String) (:reel/reset) (:reel/merge)
          :examples $ []
          :schema $ quote EnumDef
        'LocalOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum LocalOp
            :states (List respo.schema/CoordKey) Dynamic
            :effect/connect
          :examples $ []
          :schema $ quote EnumDef
        'Origin $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Origin (:address String) (:upstream String) (:host-kind Tag)
          :examples $ []
          :schema $ quote StructDef
        'ProcessLog $ %{} 'CodeEntry
          :doc "|An ignored blank log retains its legacy payload. An entry holds a checked ID and text plus its original metadata."
          :code $ quote $ defenum ProcessLog
            :ignored $ Map Tag Dynamic
            :entry String String $ Map Tag Dynamic
          :examples $ []
          :schema $ quote EnumDef
        'RunningProcess $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RunningProcess
            :pid $ Option Number
            :command String
          :examples $ []
          :schema $ quote StructDef
        'ServerOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ServerOp DomainOp EffectOp
          :examples $ []
          :schema $ quote UnionDef
        'UiOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion UiOp LocalOp DomainOp EffectOp
          :examples $ []
          :schema $ quote UnionDef
        'ViewDispatch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def ViewDispatch
            :: :states ([]) nil
          :examples $ []
          :schema $ quote AnyEnum
        'branches-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn branches-to-wire (snapshot)
            -> (:extra snapshot)
              assoc :branches $ :branches snapshot
              assoc :current $ :current snapshot
              assoc :remote-branches $ :remote-branches snapshot
          :examples $ []
          :schema $ quote $ Fn Branches
            -> $ Map Tag Dynamic
          :tests $ [] $ %{} 'TestEntry (:name |legacy-branch-payload-preserves-extra-fields)
            :code $ quote $ let
                payload $ {}
                  :branches $ #{} |main
                  :current |main
                  :remote-branches $ [] |origin/main
                  :extra-info :preserved
                wire $ :: :repo/set-branches payload
                action $ .unwrap $ decode-domain-op wire
              assert= wire $ server-op-to-wire action
              assert= (Some action)
                decode-domain-op $ parse-cirru-edn $ format-cirru-edn wire
            :tags $ #{} :migration :unit
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            {}
              :sessions $ do session $ {}
              :users $ do user $ {}
              :repo $ {} (:upstream nil) (:host-kind :unknown)
                :branches $ #{}
                :current |main
                :remote-branches $ []
              :logs $ do log $ {}
              :process-status $ {}
              :footprints $ {}
          :examples $ []
          :schema $ quote Dynamic
        'decode-domain-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-domain-op (raw)
            cond
                not $ enum? raw
                raise "|Expected an Enum operation"
              (= (enum-definition raw) (Some DomainOp))
                Some $ decode-map-as raw 'app.schema/DomainOp
              true $ match raw
                (:session/connect)
                  Some $ DomainOp :session/connect
                (:session/disconnect)
                  Some $ DomainOp :session/disconnect
                (:session/remove-message data)
                  Some $ DomainOp :session/remove-message $ decode-map-as
                    .unwrap $ get
                      decode-map-as data $ Map Tag Dynamic
                      , :id
                    , 'String
                (:session/add-message data)
                  Some $ DomainOp :session/add-message $ decode-map-as data (Map Tag Dynamic)
                (:user/log-in data)
                  Some $ DomainOp :user/log-in $ decode-map-as data (List String)
                (:user/sign-up data)
                  Some $ DomainOp :user/sign-up $ decode-map-as data (List String)
                (:user/log-out)
                  Some $ DomainOp :user/log-out
                (:router/change data)
                  Some $ DomainOp :router/change $ decode-map-as data (Map Tag Dynamic)
                (:repo/set-branches data)
                  let
                      payload $ decode-map-as data $ Map Tag Dynamic
                      branches $ decode-map-as
                        .unwrap $ get payload :branches
                        Set String
                      current $ decode-map-as
                        .unwrap $ get payload :current
                        , String
                      remote-branches $ decode-map-as
                        .unwrap $ get payload :remote-branches
                        List String
                      extra $ dissoc payload :branches :current :remote-branches
                    Some $ DomainOp :repo/set-branches $ Branches :branches branches :current current :remote-branches remote-branches :extra extra
                (:repo/set-current data)
                  Some $ DomainOp :repo/set-current $ decode-map-as data 'String
                (:repo/set-upstream data)
                  Some $ let
                      payload $ decode-map-as data $ Map Tag Dynamic
                    DomainOp :repo/set-upstream $ Origin :address
                      decode-map-as
                        .unwrap $ get payload :address
                        , 'String
                      , :upstream
                        decode-map-as
                          .unwrap $ get payload :upstream
                          , 'String
                        , :host-kind $ decode-map-as
                          .unwrap $ get payload :host-kind
                          , 'Tag
                (:process/start data)
                  Some $ let
                      payload $ decode-map-as data $ Map Tag Dynamic
                      command $ decode-map-as
                        .unwrap-or (get payload :command) |
                        , 'String
                      pid $ match (get payload :pid)
                        (:none) None
                        (:some value)
                          if (nil? value) None $ Some $ decode-map-as value 'Number
                    DomainOp :process/start pid command
                (:process/finish data)
                  Some $ DomainOp :process/finish $ if (nil? data) None
                    Some $ decode-map-as data 'Number
                (:process/log data)
                  Some $ DomainOp :process/log $ app.schema/decode-process-log data
                (:process/clear-logs)
                  Some $ DomainOp :process/clear-logs
                (:session/track-footprint dirpath upstream)
                  Some $ DomainOp :session/track-footprint (decode-map-as dirpath 'String) (decode-map-as upstream 'String)
                (:session/drop-footprint data)
                  Some $ DomainOp :session/drop-footprint $ decode-map-as data 'String
                _ None
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option DomainOp
            :generics Input
            :open :decode
        'decode-process-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-process-log (raw)
            let
                payload $ decode-map-as raw $ Map Tag Dynamic
                text $ decode-map-as
                  .unwrap-or (get payload :text) |
                  , 'String
              if (.blank? text) (ProcessLog :ignored payload)
                ProcessLog :entry
                  decode-map-as
                    .unwrap $ get payload :id
                    , 'String
                  , text $ dissoc payload :id :text
          :examples $ []
          :schema $ quote $ Fn Input (-> ProcessLog) (:generics Input)
        'decode-server-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-server-op (raw)
            if (enum? raw)
              match raw
                (:effect/persist)
                  Some $ EffectOp :effect/persist
                (:effect/read-branches)
                  Some $ EffectOp :effect/read-branches
                (:effect/switch-branch data)
                  Some $ EffectOp :effect/switch-branch $ decode-map-as data 'String
                (:effect/switch-remote-branch data)
                  Some $ EffectOp :effect/switch-remote-branch $ decode-map-as data 'String
                (:effect/switch-path data)
                  Some $ EffectOp :effect/switch-path $ decode-map-as data 'String
                (:effect/new-branch data)
                  Some $ EffectOp :effect/new-branch $ decode-map-as data 'String
                (:effect/fetch-origin)
                  Some $ EffectOp :effect/fetch-origin
                (:effect/pull-current)
                  Some $ EffectOp :effect/pull-current
                (:effect/push-current)
                  Some $ EffectOp :effect/push-current
                (:effect/finish-branch)
                  Some $ EffectOp :effect/finish-branch
                (:effect/rm-remote)
                  Some $ EffectOp :effect/rm-remote
                (:effect/rebase-master)
                  Some $ EffectOp :effect/rebase-master
                (:effect/status)
                  Some $ EffectOp :effect/status
                (:effect/stash)
                  Some $ EffectOp :effect/stash
                (:effect/stash-apply)
                  Some $ EffectOp :effect/stash-apply
                (:effect/force-push)
                  Some $ EffectOp :effect/force-push
                (:effect/remove-branch data)
                  Some $ EffectOp :effect/remove-branch $ decode-map-as data 'String
                (:effect/commit data)
                  Some $ EffectOp :effect/commit $ decode-map-as data 'String
                (:effect/add-tag data)
                  Some $ EffectOp :effect/add-tag $ decode-map-as data 'String
                (:effect/show-version data)
                  Some $ EffectOp :effect/show-version
                (:effect/show-version)
                  Some $ EffectOp :effect/show-version
                (:effect/kill-process data)
                  Some $ EffectOp :effect/kill-process $ decode-map-as data 'Number
                (:effect/edit-with command)
                  Some $ EffectOp :effect/edit-with $ decode-map-as command 'String
                (:reel/reset)
                  Some $ EffectOp :reel/reset
                (:reel/merge)
                  Some $ EffectOp :reel/merge
                _ $ match (decode-domain-op raw)
                  (:none) None
                  (:some domain-op) (Some domain-op)
              raise "|Expected an Enum WebSocket action"
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option ServerOp
            :generics Input
            :open :decode
        'log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def log
            {} (:id nil) (:time nil) (:kind nil) (:text nil)
          :examples $ []
          :schema $ quote $ Map Tag Nil
        'message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def message
            {} (:id nil) (:text nil) (:kind nil)
          :examples $ []
          :schema $ quote $ Map Tag Nil
        'process-log-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn process-log-to-wire (event)
            match event
              (:ignored payload) payload
              (:entry id text metadata)
                merge metadata $ {} (:id id) (:text text)
          :examples $ []
          :schema $ quote $ Fn ProcessLog
            -> $ Map Tag Dynamic
        'read-process-status $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-process-status (raw)
            .filter-map-kv
              decode-map-as raw $ Map Dynamic String
              fn (pid command)
                hint-fn $ Fn Dynamic String $ ->
                  MapEntryDecision (Option Number) String
                MapEntryDecision :keep
                  if (nil? pid) None $ Some $ decode-map-as pid Number
                  , command
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Map (Option Number) String
            :generics T
            :open :decode
        'read-running-processes $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-running-processes (raw)
            map-list-kv (read-process-status raw)
              fn (pid command) (RunningProcess :pid pid :command command)
          :examples $ []
          :schema $ quote $ Fn T
            -> $ List RunningProcess
            :generics T
          :tests $ [] $ %{} 'TestEntry (:name |keeps-known-and-missing-process-ids)
            :code $ quote $ let
                status $ {} (12 |running) (nil |starting)
                rows $ read-running-processes $ parse-cirru-edn (format-cirru-edn status)
              assert= 2 $ .len rows
              assert=
                Some $ RunningProcess :pid (Some 12) :command |running
                find rows $ fn (row)
                  = (:command row) |running
              assert=
                Some $ RunningProcess :pid None :command |starting
                find rows $ fn (row)
                  = (:command row) |starting
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            {} (:name nil) (:title nil)
              :data $ {}
              :router nil
          :examples $ []
          :schema $ quote $ Map Tag Dynamic
        'server-op-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn server-op-to-wire (op)
            match op
              (app.schema/DomainOp action)
                match action
                  (:session/remove-message id)
                    :: :session/remove-message $ {} $ :id id
                  (:repo/set-upstream origin)
                    :: :repo/set-upstream $ &struct:to-map origin
                  (:repo/set-branches snapshot)
                    :: :repo/set-branches $ branches-to-wire snapshot
                  (:process/start pid command)
                    match pid
                      (:none)
                        :: :process/start $ {} (:pid nil) (:command command)
                      (:some value)
                        :: :process/start $ {} (:pid value) (:command command)
                  (:process/finish pid)
                    match pid
                      (:none) (:: :process/finish nil)
                      (:some value) (:: :process/finish value)
                  (:process/log event)
                    :: :process/log $ app.schema/process-log-to-wire event
                  _ $ ::
                    decode-map-as (&enum:nth action 0) 'Tag
                    , & $ &enum:params action
              (app.schema/EffectOp action)
                ::
                  decode-map-as (&enum:nth action 0) 'Tag
                  , & $ &enum:params action
          :examples $ []
          :schema $ quote $ Fn ServerOp (-> AnyEnum) (:open :reflect)
          :tests $ []
            %{} 'TestEntry (:name |preserves-legacy-action-wire)
              :code $ quote $ do
                assert= (:: :effect/new-branch |topic)
                  server-op-to-wire $ EffectOp :effect/new-branch |topic
                assert= (:: :process/finish nil)
                  server-op-to-wire $ DomainOp :process/finish None
                assert= (:: :process/finish 42)
                  server-op-to-wire $ DomainOp :process/finish $ Some 42
                assert=
                  Some $ EffectOp :effect/new-branch |topic
                  decode-server-op $ parse-cirru-edn $ format-cirru-edn
                    server-op-to-wire $ EffectOp :effect/new-branch |topic
                assert=
                  :: :session/remove-message $ {} $ :id |fixture-id
                  server-op-to-wire $ DomainOp :session/remove-message |fixture-id
                assert=
                  Some $ DomainOp :session/remove-message |fixture-id
                  decode-server-op $ parse-cirru-edn $ format-cirru-edn
                    server-op-to-wire $ DomainOp :session/remove-message |fixture-id
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |process-log-preserves-legacy-metadata)
              :code $ quote $ let
                  round-trip $ fn (payload)
                    hint-fn $ Fn (Map Tag Dynamic) (-> AnyEnum)
                    server-op-to-wire $ .unwrap $ decode-server-op
                      parse-cirru-edn $ format-cirru-edn $ :: :process/log payload
                  entry $ {} (:id |log-1) (:text "|完成") (:extra :preserved)
                  blank $ {} (:id 42) (:extra :ignored)
                assert= (:: :process/log entry) (round-trip entry)
                assert= (:: :process/log blank) (round-trip blank)
              :tags $ #{} :migration :unit
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            {} (:user-id nil) (:id nil) (:nickname nil)
              :router $ do router $ {} (:name :home) (:data nil) (:router nil)
              :messages $ do message $ {}
          :examples $ []
          :schema $ quote $ Map Tag Dynamic
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            {} (:name nil) (:id nil) (:nickname nil) (:avatar nil) (:password nil)
          :examples $ []
          :schema $ quote $ Map Tag Nil
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref
            Map String $ Map Tag Dynamic
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            do
              ; merge-local-edn! schema/database storage-file $ fn (found?)
                if found? (println "|Found local EDN data") (println "|Found no data")
              , schema/database
          :examples $ []
          :schema $ quote $ Ref (Map Tag Dynamic)
        '*loop-trigger $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *loop-trigger None
          :examples $ []
          :schema $ quote $ Ref (Option node/NodeTimerHost)
        '*proxied-dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *proxied-dispatch! dispatch!
          :examples $ []
          :schema $ quote $ Ref
            Fn schema/ServerOp String (-> Unit) (:features :io :js-ffi :state)
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref
            ReelState $ Map Tag Dynamic
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref
            ReelState $ Map Tag Dynamic
        'SignalProcessHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait SignalProcessHost
            .on-signal! $ Fn app.server/SignalProcessHost String
              Fn String (-> Unit) (:features :js-ffi)
              -> app.server/SignalProcessHost
            .chdir! $ Fn app.server/SignalProcessHost String $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:chdir! |chdir) (:on-signal! |on)
          :schema $ quote Trait
        'check-version! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn check-version! ()
            let
                pkg $ contract/expect-object "|CLI package.json" $ js/JSON.parse
                  node/read-text! $ node/path-join
                    node/path-dirname $ contract/expect-string |fileURLToPath $ fileURLToPath (contract/expect-string |import.meta.url js/import.meta.url)
                    , |../package.json
                version $ contract/expect-string "|CLI package.json.version" $ contract/object-field "|CLI package.json" pkg |version
                package-name $ contract/expect-string "|CLI package.json.name" $ contract/object-field "|CLI package.json" pkg |name
                pending $ latest-package-version package-name
              let
                  checked $ pending .then! $ fn (raw-version)
                    hint-fn $ Fn Dynamic (-> Unit) (:features :js-ffi)
                    let
                        npm-version $ decode-map-as raw-version 'String
                      if (= npm-version version) (println "|Running latest version" version)
                        println $ colorize :yellow $ str "|New version " npm-version "| available, current one is " version "| . Please upgrade!\n\nyarn global add @worktools/rebase-hell\n\n"
                    , &unit
                checked .catch! $ fn (err)
                  hint-fn $ Fn Dynamic (-> Unit) (:features :js-ffi)
                  js/console.error err
                  , &unit
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $ decode-map-as (nanoid) 'String
                op-time $ now-ms
                d! $ fn (op')
                  hint-fn $ Fn schema/ServerOp $ -> Unit
                  dispatch! op' sid
                  , &unit
                db $ decode-map-as (:db @*reel) (Map Tag Dynamic)
                current $ .unwrap-or
                  get-in db $ [] :repo :current
                  , nil
                upstream $ .unwrap-or
                  get-in db $ [] :repo :upstream
                  , nil
                host-kind $ .unwrap-or
                  get-in db $ [] :repo :host-kind
                  , nil
                main-branch $ detects-main $ decode-map-as
                  .unwrap-or
                    get-in db $ [] :repo :branches
                    #{}
                  Set String
              if config/dev? $ println |Dispatch! sid op
              try
                match op
                  (app.schema/DomainOp domain-op)
                    reset! *reel $ reel-reducer @*reel updater domain-op sid op-id op-time config/dev?
                  (app.schema/EffectOp effect-op)
                    match effect-op
                      (:effect/persist) &unit
                      (:effect/read-branches) (manager/read-branches! d!)
                      (:effect/switch-branch data)
                        manager/switch-branch! (decode-map-as current 'String) data d!
                      (:effect/switch-remote-branch data) (manager/switch-remote-branch! data d!)
                      (:effect/switch-path data) (manager/switch-path data dispatch! sid)
                      (:effect/new-branch data) (manager/new-branch! data d!)
                      (:effect/fetch-origin) (manager/fetch-origin! d!)
                      (:effect/pull-current) (manager/pull-current! d!)
                      (:effect/push-current)
                        manager/push-current! (decode-map-as current 'String) d!
                      (:effect/finish-branch)
                        manager/finish-current! (decode-map-as current 'String) main-branch d!
                      (:effect/rm-remote)
                        manager/remove-remote! (decode-map-as current 'String) d!
                      (:effect/rebase-master) (manager/rebase-master! main-branch d!)
                      (:effect/status) (manager/display-status! d!)
                      (:effect/stash) (manager/run-stash! d!)
                      (:effect/stash-apply) (manager/apply-stash! d!)
                      (:effect/force-push)
                        manager/force-push! (decode-map-as current 'String) d!
                      (:effect/remove-branch data) (manager/remove-branch! data d!)
                      (:effect/commit data)
                        manager/commit! (decode-map-as current 'String) data d!
                      (:effect/add-tag data)
                        manager/add-tag! data (decode-map-as upstream 'String) (decode-map-as host-kind 'Tag) main-branch d!
                      (:effect/show-version) (manager/show-version d!)
                      (:effect/kill-process data) (manager/kill-process! data)
                      (:effect/edit-with command) (manager/edit-with command d!)
                      (:reel/reset)
                        reset! *reel $ struct-with @*reel
                          :db $ :base @*reel
                          :records $ []
                      (:reel/merge)
                        reset! *reel $ struct-with @*reel
                          :base $ :db @*reel
                          :records $ []
                          :merged? true
                fn (error) (js/console.error "|Dispatch error:" error)
              , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn schema/ServerOp String (-> Unit) (:features :io :js-ffi :state)
        'editor-url $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn editor-url (port)
            str |https://r.tiye.me/worktools/rebase-hell/?port= $ if
              decode-map-as (js/isNaN port) 'Bool
              , | $ encode-uri-component (str port)
          :examples $ []
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> String) (:features :js-ffi)
        'find-git-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-git-path (dir) (; println "|searching dir:" dir)
            if
              node/file-exists? $ node/path-join dir |.git/
              Some dir
              if
                .includes? (.slice dir 1) |/
                recur $ node/path-dirname dir
                , None
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String
            -> $ Option String
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry
            :name |typed-path-search-preserves-ancestors-absence-and-git-marker-kind
            :code $ quote $ let
                root $ node/make-temp-dir! $ node/path-join (node/env-or |TMPDIR |/tmp) |rebase-path-test-
                marker $ node/path-join root |.git
                child $ node/path-join root |child
                nested $ node/path-join child |nested
                nested-marker $ node/path-join nested |.git
                leaf $ node/path-join nested |leaf
                absent $ node/path-basename root
              node/mkdir! marker
              node/mkdir! child
              node/mkdir! nested
              node/mkdir! leaf
              assert= (Some root) (find-git-path root)
              assert= (Some root) (find-git-path child)
              assert= (Some root) (find-git-path leaf)
              node/write-text! nested-marker |gitdir:unused
              assert= (Some root) (find-git-path leaf)
              node/unlink! nested-marker
              node/mkdir! nested-marker
              assert= (Some nested) (find-git-path leaf)
              assert= false $ node/file-exists? absent
              assert= None $ find-git-path absent
              node/rmdir! leaf
              node/rmdir! nested-marker
              node/rmdir! nested
              node/rmdir! child
              node/rmdir! marker
              node/rmdir! root
            :tags $ #{} :js :migration :node
        'latest-package-version $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn latest-package-version (package-name)
            js-cast (latest-version package-name) 'PromiseHost
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> PromiseHost) (:features :js-ffi)
        'listen-to-switching! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn listen-to-switching! ()
            let
                host $ js-cast js/process 'app.server/SignalProcessHost
              host .on-signal! |SIGHUP $ fn (_signal)
                hint-fn $ Fn String (-> Unit) (:features :js-ffi)
                let
                    new-path $ node/read-text! wd-file-path
                  host .chdir! new-path
                  let
                      upstream $ manager/get-upstream!
                    dispatch! (app.schema/DomainOp :repo/set-upstream upstream) |system
                    dispatch! (app.schema/EffectOp :effect/read-branches) |system
                    dispatch!
                      app.schema/DomainOp :session/track-footprint new-path $ :upstream upstream
                      , |system
                    println "|Switching to" new-path
                , &unit
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            if (= run-mode :switch) (main-switch!) (main-server!)
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'main-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main-server! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                port $ server-port
              run-server! port
              println $ str "|Server started. Open editor on " $ colorize :blue (editor-url port)
            render-loop! *loop-trigger
            ; js/process.on |SIGINT on-exit!
            ; repeat! 600 $ "#()" persist-db!
            let
                upstream $ manager/get-upstream!
              dispatch! (app.schema/DomainOp :repo/set-upstream upstream) |system
              dispatch!
                app.schema/DomainOp :session/track-footprint (node/cwd) (:upstream upstream)
                , |system
            listen-to-switching!
            check-version!
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'main-switch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main-switch! ()
            let
                port $ :port config/site
                previous-port $ let
                    raw-port $ cp/execSync $ str "|lsof -ti tcp:" port "| -sTCP:LISTEN"
                  .trim $ contract/expect-string "|lsof process ID" $ .!toString raw-port
              match
                find-git-path $ node/cwd
                (:none)
                  do
                    println $ colorize :red "|Missing .git/ folder, not a valid path!"
                    node/exit! 1
                (:some git-path)
                  do (fs/writeFileSync wd-file-path git-path)
                    cp/execSync $ str "|kill -13 " previous-port
                    let
                        upstream $ manager/get-upstream!
                      println "|Switching to" upstream |at git-path
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'read-wd-file-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-wd-file-path ()
            match (node/env-get |HOME)
              (:some home) (str home |/.config/rebase-hell-working-directory.text)
              (:none) (raise "|HOME is required for the working-directory file")
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> String)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated.") (clear-twig-caches!) (reset! *proxied-dispatch! dispatch!)
            reset! *reel $ refresh-reel @*reel @*initial-db replay-update
            match @*loop-trigger
              (:some handle) (node/clear-timeout! handle)
              (:none) &unit
            render-loop! *loop-trigger
            sync-clients! @*reader-reel
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! (*loop)
            when
              not $ identical? @*reader-reel @*reel
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            reset! *loop $ Some $ node/set-timeout!
              fn ()
                hint-fn $ Fn (-> Unit) (:features :io :js-ffi :state)
                render-loop! *loop
              , 200
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn
            Ref $ Option node/NodeTimerHost
            -> Unit
            :features :io :js-ffi :state
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            wss-serve! port $ {}
              :on-open $ fn (sid socket)
                hint-fn $ Fn String ws-edn.server/NodeWebSocketHost (-> Unit) (:features :io :js-ffi :state)
                @*proxied-dispatch! (app.schema/DomainOp :session/connect) sid
                println "|New client."
                , &unit
              :on-data $ fn (sid action)
                hint-fn $ Fn String Dynamic (-> Unit) (:features :io :js-ffi :state)
                try
                  match (app.schema/decode-server-op action)
                    (:some op) (@*proxied-dispatch! op sid)
                    (:none) (println "|Unknown op:" action)
                  fn (_) (println "|Invalid operation payload.")
                , &unit
              :on-close $ fn (sid event)
                hint-fn $ Fn String JsObject (-> Unit) (:features :io :js-ffi :state)
                println "|Client closed!"
                @*proxied-dispatch! (app.schema/DomainOp :session/disconnect) sid
                , &unit
              :on-error $ fn (error)
                hint-fn $ Fn JsObject (-> Unit) (:features :js-ffi)
                js/console.error error
                , &unit
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn Number (-> Unit) (:features :io :state)
        'server-port $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn server-port ()
            match (node/env-get |port)
              (:some value)
                decode-map-as (js/parseInt value) 'Number
              (:none) (:port config/site)
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            wss-each! $ fn (sid socket)
              hint-fn $ Fn String ws-edn.server/NodeWebSocketHost (-> Unit) (:features :js-ffi)
              let
                  db $ decode-map-as (:db reel) (Map Tag Dynamic)
                  records $ :records reel
                  session $ decode-map-as
                    .unwrap-or
                      get-in db $ [] :sessions sid
                      {}
                    Map Tag Dynamic
                  old-store $ get @*client-caches sid
                  new-store $ twig-container db session $ .len records
                  changes $ match old-store
                    (:some value)
                      diff-twig value new-store $ {} $ :key :id
                    (:none)
                      diff-twig nil new-store $ {} $ :key :id
                when config/dev? $ println $ colorize :gray
                  str "|Changes for " sid "|: " $ .len records
                if
                  not $ empty? changes
                  do
                    wss-send! sid $ {} (:kind :patch) (:data changes)
                    swap! *client-caches assoc sid new-store
              , &unit
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn
            ReelState $ Map Tag Dynamic
            -> Unit
            :features :io :js-ffi :state
        'wd-file-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def wd-file-path (read-wd-file-path)
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.updater :refer $ updater replay-update
            cumulo-reel.core :refer $ reel-reducer refresh-reel ReelState
            |fs :as fs
            |path :as path
            |util :as util
            |latest-version :default latest-version
            |child_process :as cp
            app.config :as config
            cumulo-util.file :refer $ write-mildly! get-backup-path! merge-local-edn!
            app.twig.container :refer $ twig-container
            recollect.diff :refer $ diff-twig
            recollect.twig :refer $ new-twig-loop! clear-twig-caches!
            ws-edn.server :refer $ wss-serve! wss-send! wss-each!
            app.manager :as manager
            app.env :refer $ run-mode
            app.util.string :refer $ detects-main
            app.util :refer $ pos?
            |url :refer $ fileURLToPath
            |path :refer $ dirname
            |nanoid :refer $ nanoid
            app.node.chalk :refer $ colorize
            js-ffi.node :as node
            js-ffi.shared :refer $ encode-uri-component now-ms PromiseHost
            js-ffi.contract :as contract
    'app.style $ %{} 'FileEntry
      :defs $ {} $ 'link
        %{} 'CodeEntry (:doc |)
          :code $ quote $ def link
            decode-map-as
              {} (:text-decoration :underline) (:cursor :pointer)
                :color $ hsl 240 80 80
                :font-family ui/font-fancy
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
    'app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'session-user-id $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn session-user-id (session)
            match (get session :user-id)
              (:none) None
              (:some raw)
                if (nil? raw) None $ Some $ decode-map-as raw 'String
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Option String
            :generics V
            :open :decode
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session record-count)
            let
                logged-in? $ .some? $ session-user-id session
                router $ decode-map-as
                  .unwrap-or (get session :router) ({})
                  Map Tag Dynamic
                sessions $ decode-map-as
                  .unwrap-or (get db :sessions) ({})
                  Map String $ Map Tag Dynamic
                base-data $ {} (:logged-in? logged-in?) (:session session) (:reel-length record-count)
              merge base-data
                {}
                  :router $ assoc router :data $ match
                    decode-map-as
                      .unwrap-or (get router :name) :unknown
                      , 'Tag
                    :home $ .unwrap-or (get db :pages) {}
                    :profile $ twig-members sessions $ decode-map-as
                      .unwrap-or (get db :users) ({})
                      Map String $ Map Tag Dynamic
                    _ $ {}
                  :count $ .len sessions
                  ; :color $ color/randomColor
                  :repo $ .unwrap-or (get db :repo) {}
                  :logs $ .unwrap-or (get db :logs) {}
                  :process-status $ .unwrap-or (get db :process-status) {}
                  :footprints $ .unwrap-or (get db :footprints) {}
                match (session-user-id session)
                  (:none)
                    {} $ :user nil
                  (:some user-id)
                    match
                      get-in db $ [] :users user-id
                      (:err _)
                        {} $ :user nil
                      (:ok user)
                        {} $ :user $ twig-user
                          decode-map-as user $ Map Tag Dynamic
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (Map Tag Dynamic) Number
            -> $ Map Tag Dynamic
        'twig-members $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-members (sessions users)
            .filter-map-kv sessions $ fn (sid session)
              hint-fn $ Fn String (Map Tag SessionValue)
                -> $ MapEntryDecision String String
              MapEntryDecision :keep sid $ match (session-user-id session)
                (:none) |
                (:some user-id)
                  match
                    get-in users $ [] user-id :name
                    (:ok raw) (decode-map-as raw String)
                    (:err _) |
          :examples $ []
          :schema $ quote $ Fn
            Map String $ Map Tag SessionValue
            Map String $ Map Tag UserValue
            -> $ Map String String
            :generics SessionValue UserValue
          :tests $ [] $ %{} 'TestEntry (:name |typed-members-preserve-guests-and-unicode-names)
            :code $ quote $ let
                sessions $ decode-map-as
                  {}
                    |guest $ {} $ :user-id nil
                    |named $ {} $ :user-id |u1
                    |missing-name $ {} $ :user-id |u2
                  Map String $ Map Tag Dynamic
                users $ decode-map-as
                  {}
                    |u1 $ {} $ :name "|中文 Ada"
                    |u2 $ {}
                  Map String $ Map Tag Dynamic
                result $ twig-members sessions users
              assert-type result $ Map String String
              assert=
                {} (|guest |) (|named "|中文 Ada") (|missing-name |)
                , result
              assert= ({})
                twig-members ({}) users
              assert= 3 $ .len sessions
            :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require
            app.twig.user :refer $ twig-user
            |randomcolor :as color
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user) (dissoc user :password)
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Map Tag V
            :generics V
          :tests $ [] $ %{} 'TestEntry (:name |strips-password-preserves-fields)
            :code $ quote $ let
                user $ {} (:name |Alice) (:password |secret) (:role |editor)
                view $ twig-user user
              assert-type view $ Map Tag String
              assert=
                {} (:name |Alice) (:role |editor)
                , view
              assert= false $ .contains-key? view :password
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user (:require)
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'replay-update $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn replay-update (db op sid op-id op-time)
            let
                typed-op $ app.schema/decode-domain-op op
                typed-sid $ decode-map-as sid 'String
                typed-op-id $ decode-map-as op-id 'String
                typed-op-time $ decode-map-as op-time 'Number
              match typed-op
                (:some action) (updater db action typed-sid typed-op-id typed-op-time)
                (:none)
                  do (println "|Unknown op:" op) db
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Op Sid OpId OpTime
            -> $ Map Tag Dynamic
            :generics Op Sid OpId OpTime
            :features :io
          :tests $ []
            %{} 'TestEntry
              :name |replays-the-published-history-contract-with-a-precise-database
              :code $ quote $ let
                  messages $ {}
                    |remove $ {} (:id |remove) (:text "|删除")
                    |keep $ {} (:id |keep) (:text "|保留")
                  db $ assert-type
                    {}
                      :sessions $ {} $ |session
                        {} $ :messages messages
                      :untouched :stable
                    Map Tag Dynamic
                  records $ [] $ []
                    :: :session/remove-message $ {} $ :id |remove
                    , |session |operation 1
                  reel $ cumulo-reel.core/ReelState :base db :db db :records records :merged? false
                  refreshed $ cumulo-reel.core/refresh-reel reel db replay-update
                assert= true $ .err? $ get-in (:db refreshed) ([] :sessions |session :messages |remove)
                assert=
                  Result :ok $ .unwrap $ get messages |keep
                  get-in (:db refreshed) ([] :sessions |session :messages |keep)
                assert= db $ :base refreshed
                assert= records $ :records refreshed
                assert= db $ :db reel
              :tags $ #{} :migration :unit
            %{} 'TestEntry
              :name |rejects-invalid-history-fields-without-changing-the-database
              :code $ quote $ let
                  db $ assert-type
                    {} $ :untouched :stable
                    Map Tag Dynamic
                  op $ :: :session/remove-message $ {} (:id |remove)
                calcit.test/is-throws $ replay-update db :not-an-enum |session |operation 1
                calcit.test/is-throws $ replay-update db op 42 |operation 1
                calcit.test/is-throws $ replay-update db op |session 42 1
                calcit.test/is-throws $ replay-update db op |session |operation |wrong-time
                assert= (Some :stable) (get db :untouched)
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |process-start-legacy-wire-and-typed-history)
              :code $ quote $ let
                  db $ {} $ :process-status ({})
                  action $ app.schema/DomainOp :process/start (Some 0) |build
                  wire $ app.schema/server-op-to-wire action
                assert=
                  :: :process/start $ {} (:pid 0) (:command |build)
                  , wire
                assert= (Some action)
                  app.schema/decode-server-op $ parse-cirru-edn $ format-cirru-edn wire
                assert= (Result :ok |build)
                  get-in (replay-update db action |session |operation 1) ([] :process-status 0)
                assert= (Result :ok |)
                  get-in
                    replay-update db
                      :: :process/start $ {}
                      , |session |operation 1
                    [] :process-status nil
                assert= (Result :ok |build)
                  get-in
                    replay-update db
                      :: :process/start $ {} (:pid nil) (:command |build)
                      , |session |operation 1
                    [] :process-status nil
              :tags $ #{} :migration :unit
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid)
              (:session/disconnect) (session/disconnect db sid)
              (:session/remove-message data) (session/remove-message db data sid)
              (:session/add-message data) (session/add-message db data sid op-id)
              (:user/log-in data) (user/log-in db data sid op-id)
              (:user/sign-up data) (user/sign-up db data sid op-id)
              (:user/log-out) (user/log-out db sid)
              (:router/change data) (router/change db data sid)
              (:repo/set-branches data) (repo/set-repo db data)
              (:repo/set-current data) (repo/set-current db data)
              (:repo/set-upstream data) (repo/set-upstream db data)
              (:process/start pid command) (process/start db pid command)
              (:process/finish data) (process/finish db data)
              (:process/log data) (process/log db data)
              (:process/clear-logs) (process/clear-logs db op-time)
              (:session/track-footprint dirpath upstream) (session/track-footprint db dirpath upstream)
              (:session/drop-footprint data) (session/drop-footprint db data)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) schema/DomainOp String String Number
            -> $ Map Tag Dynamic
            :features :io
          :tests $ []
            %{} 'TestEntry
              :name |remove-message-checks-the-map-payload-and-preserves-neighbors
              :code $ quote $ let
                  messages $ {}
                    |remove $ {} (:id |remove) (:text "|删除")
                    |keep $ {} (:id |keep) (:text "|保留")
                  db $ {}
                    :sessions $ {} $ |session
                      {} (:messages messages) (:extra 23)
                    :untouched :stable
                  result $ replay-update db
                    :: :session/remove-message $ {} $ :id |remove
                    , |session |operation 1
                assert= true $ .err? $ get-in result ([] :sessions |session :messages |remove)
                assert=
                  Result :ok $ .unwrap $ get messages |keep
                  get-in result $ [] :sessions |session :messages |keep
                assert= (Result :ok 23)
                  get-in result $ [] :sessions |session :extra
                assert= (Some :stable) (get result :untouched)
                assert= 2 $ .len messages
                assert= (Result :ok messages)
                  get-in db $ [] :sessions |session :messages
              :tags $ #{} :migration :unit
            %{} 'TestEntry
              :name |remove-message-rejects-malformed-payload-before-changing-data
              :code $ quote $ let
                  messages $ {} $ |keep
                    {} (:id |keep) (:text "|保留")
                  db $ {} $ :sessions
                    {} $ |session $ {} (:messages messages)
                calcit.test/is-throws $ replay-update db (:: :session/remove-message 42) |session |operation 1
                calcit.test/is-throws $ replay-update db
                  :: :session/remove-message $ {} $ :id 42
                  , |session |operation 1
                assert= (Result :ok messages)
                  get-in db $ [] :sessions |session :messages
              :tags $ #{} :migration :unit
            %{} 'TestEntry
              :name |open-operation-payloads-retain-existing-database-updates
              :code $ quote $ let
                  db $ {}
                    :sessions $ {} $ |session
                      {}
                        :messages $ {}
                        :router $ {}
                    :repo $ {} $ :extra 23
                    :logs $ {}
                    :process-status $ {}
                    :footprints $ {} $ |keep |owner/repo
                    :untouched :stable
                  message $ {} (:text "|你好") (:extra :preserved)
                  added $ replay-update db (:: :session/add-message message) |session |operation 1
                  router $ replay-update db
                    :: :router/change $ {} (:name :home) (:extra 23)
                    , |session |operation 1
                  branches $ replay-update db
                    :: :repo/set-branches $ {}
                      :branches $ #{} |main
                      :current |main
                      :remote-branches $ [] |origin/main
                    , |session |operation 1
                  upstream $ replay-update db
                    :: :repo/set-upstream $ {} (:upstream |owner/repo) (:host-kind :github) (:address |git@github.com:owner/repo.git)
                    , |session |operation 1
                  started $ replay-update db
                    :: :process/start $ {} (:pid 42) (:command |build)
                    , |session |operation 1
                  logged $ replay-update db
                    :: :process/log $ {} (:id |log) (:text "|完成") (:extra :preserved)
                    , |session |operation 1
                  tracked $ replay-update db (:: :session/track-footprint |new |other/repo) |session |operation 1
                  dropped $ replay-update db (:: :session/drop-footprint |keep) |session |operation 1
                assert=
                  Result :ok $ assoc message :id |operation
                  get-in added $ [] :sessions |session :messages |operation
                assert=
                  Result :ok $ {} (:name :home) (:extra 23)
                  get-in router $ [] :sessions |session :router
                assert= (Result :ok 23)
                  get-in branches $ [] :repo :extra
                assert=
                  Result :ok $ [] |origin/main
                  get-in branches $ [] :repo :remote-branches
                assert= (Result :ok |topic)
                  get-in
                    replay-update db (:: :repo/set-current |topic) |session |operation 1
                    [] :repo :current
                assert= (Result :ok |owner/repo)
                  get-in upstream $ [] :repo :upstream
                assert= (Result :ok |build)
                  get-in started $ [] :process-status 42
                assert= (Result :ok :preserved)
                  get-in logged $ [] :logs |log :extra
                assert= (Result :ok |other/repo)
                  get-in tracked $ [] :footprints |new
                assert= (Result :ok |owner/repo)
                  get-in tracked $ [] :footprints |keep
                assert= true $ .err? $ get-in dropped ([] :footprints |keep)
                assert= (Some :stable) (get added :untouched)
                assert=
                  Result :ok $ {}
                  get-in db $ [] :sessions |session :messages
              :tags $ #{} :migration :unit
            %{} 'TestEntry
              :name |open-operation-payloads-reject-incompatible-values-at-consumption
              :code $ quote $ let
                  db $ {}
                    :sessions $ {} $ |session
                      {} $ :messages $ {}
                    :repo $ {}
                    :logs $ {}
                    :process-status $ {}
                    :footprints $ {}
                calcit.test/is-throws $ replay-update db (:: :session/add-message 42) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :router/change 42) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :repo/set-branches 42) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :repo/set-current 42) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :repo/set-upstream 42) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :process/start 42) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :process/log 42) |session |operation 1
                calcit.test/is-throws $ replay-update db
                  :: :process/log $ {} $ :text |nonblank
                  , |session |operation 1
                assert= db $ replay-update db
                  :: :process/log $ {} (:id 42) (:text "|  ")
                  , |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :session/track-footprint 42 |owner/repo) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :session/track-footprint |path 42) |session |operation 1
                calcit.test/is-throws $ replay-update db (:: :session/drop-footprint 42) |session |operation 1
                assert=
                  Some $ {}
                  get db :footprints
              :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.repo :as repo) (app.updater.process :as process) (app.schema :as schema)
            respo-message.updater :refer $ update-messages
    'app.updater.process $ %{} 'FileEntry
      :defs $ {}
        'clear-logs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear-logs (db op-time)
            update db :logs $ fn (logs)
              hint-fn $ Fn Dynamic $ ->
                Map String $ Map Tag Dynamic
              .filter-kv
                decode-map-as logs $ Map String $ Map Tag Dynamic
                fn (id log)
                  hint-fn $ Fn String (Map Tag Dynamic) (-> Bool)
                  >
                    decode-map-as
                      .unwrap-or (get log :time) 0
                      , 'Number
                    - op-time 600
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Number
            -> $ Map Tag Dynamic
        'finish $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn finish (db pid)
            update db :process-status $ fn (status)
              hint-fn $ Fn Dynamic $ -> (Map Dynamic String)
              .filter-map-kv (app.schema/read-process-status status)
                fn (key command)
                  hint-fn $ Fn (Option Number) String $ -> (MapEntryDecision Dynamic String)
                  if (= pid key) (MapEntryDecision :drop)
                    match key
                      (:none) (MapEntryDecision :keep nil command)
                      (:some value) (MapEntryDecision :keep value command)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (Option Number)
            -> $ Map Tag Dynamic
          :tests $ [] $ %{} 'TestEntry (:name |removes-only-the-selected-legacy-process-key)
            :code $ quote $ let
                db $ {} $ :process-status
                  {} (0 |running) (nil |starting) (42 |other)
              assert=
                {} $ :process-status $ {} (nil |starting) (42 |other)
                finish db $ Some 0
              assert=
                {} $ :process-status $ {} (0 |running) (42 |other)
                finish db None
              assert= db $ finish db $ Some 99
            :tags $ #{} :migration :unit
        'log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log (db event)
            match event
              (:ignored _) db
              (:entry id _ _)
                assoc-in db ([] :logs id) (app.schema/process-log-to-wire event)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) app.schema/ProcessLog
            -> $ Map Tag Dynamic
        'start $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn start (db pid command)
            match pid
              (:none)
                assoc-in db ([] :process-status nil) command
              (:some value)
                assoc-in db ([] :process-status value) command
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (Option Number) String
            -> $ Map Tag Dynamic
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.process
    'app.updater.repo $ %{} 'FileEntry
      :defs $ {}
        'set-current $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-current (db current)
            assoc-in db ([] :repo :current) current
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            -> $ Map Tag Dynamic
        'set-repo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-repo (db op-data)
            update db :repo $ fn (repo)
              hint-fn $ Fn Dynamic $ -> (Map Tag Dynamic)
              merge
                decode-map-as repo $ Map Tag Dynamic
                app.schema/branches-to-wire op-data
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) app.schema/Branches
            -> $ Map Tag Dynamic
        'set-upstream $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-upstream (db origin)
            -> db
              assoc-in ([] :repo :upstream) (:upstream origin)
              assoc-in ([] :repo :host-kind) (:host-kind origin)
              assoc-in ([] :repo :address) (:address origin)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) app.schema/Origin
            -> $ Map Tag Dynamic
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.repo
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db op-data sid)
            let
                name $ decode-map-as
                  .unwrap $ get op-data :name
                  , 'Tag
              assoc-in db ([] :sessions sid :router) (assoc op-data :name name)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (Map Tag Dynamic) String
            -> $ Map Tag Dynamic
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'add-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-message (db op-data sid op-id)
            update-in db ([] :sessions sid :messages)
              fn (messages)
                hint-fn $ Fn (Option Dynamic)
                  -> $ Map String $ Map Tag Dynamic
                assoc
                  decode-map-as
                    .unwrap-or messages $ {}
                    Map String $ Map Tag Dynamic
                  , op-id $ merge op-data $ {} (:id op-id)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (Map Tag Dynamic) String String
            -> $ Map Tag Dynamic
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid)
            assoc-in db ([] :sessions sid)
              merge schema/session $ {} $ :id sid
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            -> $ Map Tag Dynamic
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid)
            update db :sessions $ fn (sessions)
              hint-fn $ Fn Dynamic $ ->
                Map String $ Map Tag Dynamic
              dissoc
                decode-map-as sessions $ Map String $ Map Tag Dynamic
                , sid
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            -> $ Map Tag Dynamic
        'drop-footprint $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn drop-footprint (db dirpath)
            update db :footprints $ fn (xs)
              hint-fn $ Fn Dynamic $ -> (Map String String)
              let
                  paths $ decode-map-as xs $ Map String String
                println |removing paths dirpath
                dissoc paths dirpath
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            -> $ Map Tag Dynamic
            :features :io
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db id sid)
            update-in db ([] :sessions sid :messages)
              fn (messages)
                hint-fn $ Fn (Option Dynamic)
                  -> $ Map String $ Map Tag Dynamic
                dissoc
                  decode-map-as
                    .unwrap-or messages $ {}
                    Map String $ Map Tag Dynamic
                  , id
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String String
            -> $ Map Tag Dynamic
        'track-footprint $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn track-footprint (db dirpath upstream)
            update db :footprints $ fn (xs)
              hint-fn $ Fn Dynamic $ -> (Map String String)
              assoc
                decode-map-as xs $ Map String String
                , dirpath upstream
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String String
            -> $ Map Tag Dynamic
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'find-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-user (db username)
            let
                users $ decode-map-as
                  .unwrap-or (get db :users) ({})
                  Map String $ Map Tag Dynamic
              find
                .to-list $ calcit.core/distinct-values users
                fn (user)
                  hint-fn $ Fn (Map Tag Dynamic) (-> Bool)
                  = username $ decode-map-as
                    .unwrap-or (get user :name) |
                    , 'String
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            -> $ Option $ Map Tag Dynamic
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db credentials sid op-id)
            let[] (username password) credentials $ let
                maybe-user $ find-user db username
                session $ decode-map-as
                  .unwrap-or
                    get-in db $ [] :sessions sid
                    {} $ :user-id nil
                  Map Tag Dynamic
              match maybe-user
                (:some user)
                  if
                    = (password-digest password)
                      decode-map-as
                        .unwrap-or (get user :password) |
                        , 'String
                    assoc-in db ([] :sessions sid)
                      assoc session :user-id $ decode-map-as
                        .unwrap $ get user :id
                        , 'String
                    session/add-message
                      assoc-in db ([] :sessions sid) session
                      {} $ :text $ str "|Wrong password for " username
                      , sid op-id
                (:none)
                  session/add-message
                    assoc-in db ([] :sessions sid) session
                    {} $ :text $ str "|No user named: " username
                    , sid op-id
          :examples $ []
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (Map Tag Dynamic) (List String) String String
            -> $ Map Tag Dynamic
            :features :js-ffi
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db sid)
            assoc-in db ([] :sessions sid :user-id) nil
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) String
            -> $ Map Tag Dynamic
        'password-digest $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn password-digest (password)
            decode-map-as (md5 password) 'String
          :examples $ []
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db credentials sid op-id)
            let[] (username password) credentials $ let
                maybe-user $ find-user db username
              match maybe-user
                (:some _user)
                  session/add-message db
                    {} $ :text $ str "|Name is taken: " username
                    , sid op-id
                (:none)
                  -> db
                    assoc-in ([] :sessions sid :user-id) op-id
                    assoc-in ([] :users op-id)
                      {} (:id op-id) (:name username) (:nickname username)
                        :password $ password-digest password
                        :avatar nil
          :examples $ []
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (Map Tag Dynamic) (List String) String String
            -> $ Map Tag Dynamic
            :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require (|md5 :default md5) (app.updater.session :as session)
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'grab-upstream $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn grab-upstream (url)
            cond
                .starts-with? url |git@
                Origin :address url :upstream
                  -> url (.trim) (.split |:) (.last) (.unwrap) (.replace |.git |)
                  , :host-kind $ if (.includes? url |github.com) :github :unknown
              (.starts-with? url |https://)
                Origin :address url :upstream
                  -> url .trim (.split |:) (.last) (.unwrap) (.replace |//github.com/ |) (.replace |.git |)
                  , :host-kind $ if (.includes? url |github.com) :github :unknown
              (.starts-with? url |ssh://)
                Origin :address url :upstream
                  -> url (.trim) (.slice 6) (.split |/) (.drop 1) (.join-string |/) (.replace |.git |)
                  , :host-kind $ if (.includes? url |github.com) :github :unknown
              true $ raise $ str "|Invalid url:" url
          :examples $ []
          :schema $ quote $ Fn String (-> Origin)
          :tests $ []
            %{} 'TestEntry (:name |git-scp)
              :code $ quote $ is= (Origin :address |git@github.com:jimengio/rebase-hell.git :upstream |jimengio/rebase-hell :host-kind :github) (grab-upstream |git@github.com:jimengio/rebase-hell.git)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |ssh-port)
              :code $ quote $ is=
                Origin :address |ssh://git@git.jimeng.io:2222/jimengio/jimeng-io.git :upstream |jimengio/jimeng-io :host-kind :unknown
                grab-upstream |ssh://git@git.jimeng.io:2222/jimengio/jimeng-io.git
              :tags $ #{} :unit
            %{} 'TestEntry (:name |https)
              :code $ quote $ is= (Origin :address |https://github.com/jimengio/rebase-hell.git :upstream |jimengio/rebase-hell :host-kind :github) (grab-upstream |https://github.com/jimengio/rebase-hell.git)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |reject-http)
              :code $ quote $ is-throws (grab-upstream |http://github.com/jimengio/rebase-hell.git)
              :tags $ #{} :unit
        'pos? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn pos? (x) (&> x 0)
          :examples $ []
          :schema $ quote $ Fn Number (-> Bool)
        'read-items $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-items (text)
            let
                trimmed $ .trim text
              if (= | trimmed) ([]) (.split trimmed &newline)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
          :require
            app.schema :refer $ Origin
            calcit.test :refer $ is= is-throws
    'app.util.string $ %{} 'FileEntry
      :defs $ {}
        'default-branch? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn default-branch? (x)
            or (= x |main) (= x |master) (= x |develop)
          :examples $ []
          :schema $ quote $ Fn String (-> Bool)
        'detects-main $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn detects-main (branches)
            if (contains? branches |main) |main $ if (contains? branches |develop) |develop |master
          :examples $ []
          :schema $ quote $ Fn (Set String) (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util.string
