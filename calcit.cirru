
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |respo-markdown.calcit/ |alerts.calcit/ |respo-feather.calcit/ |cumulo-reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/UiOp
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :js) (:reload-fn 'app.server/reload!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |recollect/ |ws-edn.calcit/ |cumulo-util.calcit/ |cumulo-reel.calcit/
      :type-slots $ {}
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            app.util/as-states $ {} $ :states
              respo.schema/state-value $ {}
          :examples $ []
          :schema $ quote $ Ref respo.schema/States
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store
            assert-type None $ Option schema/DataMap
          :examples $ []
          :schema $ quote $ Ref (Option schema/DataMap)
        '*store-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store-twig (edn-diff/TwigVal :nil)
          :examples $ []
          :schema $ quote $ Ref edn-diff/TwigVal
        'ServerMessage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ServerMessage (:patch String) (:unknown)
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
                url-obj $
                  js-cast url-parse $ Fn String Bool $ -> app.client/UrlParseResult
                  browser/location-href
                  , true
                query $ url-obj :query
                port $ .unwrap-or
                  js-nullish->option $ query :port
                  str $ :port config/site
                host $ .unwrap-or
                  js-nullish->option $ query :host
                  :ws-host config/site
                opened $ fn (event)
                  fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                  simulate-login!
                  dispatch! $ app.schema/EffectOp :effect/read-branches
                  , &unit
                closed $ fn (event)
                  fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                  reset! *store-twig $ edn-diff/TwigVal :nil
                  set-store! None
                  js/console.error "|Lost connection!"
                  , &unit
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
                val $ if (enum? raw)
                  app.util/edn->val $ unsafe-coerce raw EdnValue
                  app.util/to-any raw
                message $ app.util/as-tag-map val
                kind $ match (get message :kind)
                  (:some k)
                    match (try-decode-map-as k 'Tag)
                      (:ok t) t
                      (:err _) :unknown
                  (:none) :unknown
              if (= kind :patch)
                match (get message :data)
                  (:some d)
                    match (try-decode-map-as d 'String)
                      (:ok s) (ServerMessage :patch s)
                      (:err _) (ServerMessage :unknown)
                  (:none) (ServerMessage :unknown)
                ServerMessage :unknown
          :examples $ []
          :schema $ quote $ Fn T (-> ServerMessage) (:generics T) (:features :erased-cache) (:open :decode)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            match op
              (app.schema/LocalOp action)
                match action
                  (:states cursor s)
                    do
                      reset! *states $ app.util/as-states $ update-state-tree @*states (prepend cursor :states) s
                      render-app!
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
            match raw
              (app.schema/LocalOp action) (dispatch! action)
              (app.schema/DomainOp action) (dispatch! action)
              (app.schema/EffectOp action) (dispatch! action)
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/UiOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            connect!
            on-page-touch $ fn ()
              fn-type $ Fn (-> Unit) (:features :js-ffi)
              match @*store
                (:none) (connect!)
                (:some _)
                  dispatch! $ app.schema/EffectOp :effect/read-branches
              , &unit
            browser/add-event-listener! |keydown $ fn (event)
              fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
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
              (:patch frame)
                match (edn-diff/parse-patch-frame frame)
                  (:ok changes)
                    let
                        next-twig $ edn-diff/patch-twig-val @*store-twig changes
                      when config/dev? $ js/console.log |Changes frame
                      reset! *store-twig next-twig
                      match next-twig
                        (:nil) (set-store! None)
                        _ $ set-store! $ Some
                          app.util/as-tag-map $ app.util/edn->val $ edn-diff/twig-val->edn next-twig
                  (:err msg) (println "|Invalid patch frame:" msg)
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
                not $ js-nullish? client-errors
                not $ js-nullish? server-errors
              (js-cast hud! (Fn String String (-> Unit)))
                , |error $ str client-errors &newline server-errors
              do
                  js-cast hud! $ Fn String String $ -> Unit
                  , |ok~ |Ok
                clear-cache!
                render-app!
                println "|Code updated."
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ let
                  states $ match
                    get @*states $ respo.schema/state-value :states
                    (:some s) (app.util/as-states s)
                    (:none)
                      assert-type ({}) respo.schema/States
                comp-container states @*store
              , dispatch-from-view!
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'set-store! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-store! (next-store)
            let
                old-upstream $ store-upstream @*store
                new-upstream $ store-upstream next-store
              reset! *store next-store
              when (not= new-upstream old-upstream)
                println "|switching to" $ .unwrap-or new-upstream |
                calcit.js/set! js/document.title $ match next-store
                  (:none) "|(offline)"
                  (:some _) (.unwrap-or new-upstream |)
              render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (Option schema/DataMap) (-> Unit) (:features :io :js-ffi :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ :storage-key config/site
              (:some raw)
                do (println "|Found storage.")
                  match
                    try-parse-cirru-edn-as raw $ List String
                    (:ok creds)
                      dispatch! $ app.schema/DomainOp :user/log-in creds
                    (:err msg) (println "|Invalid login storage:" msg)
              (:none) (println "|Found no storage.")
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'store-upstream $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn store-upstream (store)
            match store
              (:none) None
              (:some data)
                match
                  app.util/map-get-in data $ [] (app.util/to-any :repo) (app.util/to-any :upstream)
                  (:none) None
                  (:some value)
                    match (try-decode-map-as value 'String)
                      (:ok s) (Some s)
                      (:err _) None
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (Option schema/DataMap)
            -> $ Option String
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            respo.core :refer $ render-with! clear-cache! realize-ssr!
            respo.cursor :refer $ update-state-tree
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            recollect.edn-diff :as edn-diff
            cumulo-util.core :refer $ on-page-touch
            |url-parse :default url-parse
            |bottom-tip :default hud!
            |./calcit.build-errors :default client-errors
            |../js-out/calcit.build-errors :default server-errors
            js-ffi.browser :as browser
            respo.ffi.browser :as dom
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states maybe-store)
            match maybe-store
              (:none)
                div ({}) (comp-offline)
              (:some store)
                let
                    router $ match (get store :router)
                      (:some r) (app.util/as-tag-map r)
                      (:none)
                        assert-type ({}) schema/DataMap
                    router-data $ match (get router :data)
                      (:some d) d
                      (:none)
                        app.util/to-any $ {}
                    repo $ match (get store :repo)
                      (:some r) (app.util/as-tag-map r)
                      (:none)
                        assert-type ({}) schema/DataMap
                    logged-in? $ match (get store :logged-in?)
                      (:some b) (decode-map-as b 'Bool)
                      (:none) false
                    member-count $ match (get store :count)
                      (:some n) (decode-map-as n 'Number)
                      (:none) 0
                    router-name $ match (get router :name)
                      (:some n) (decode-map-as n 'Tag)
                      (:none) :unknown
                  div
                    {} $ :class-name $ str-spaced css/global css/fullscreen css/column
                    comp-navigation (>> states :nav) logged-in? member-count $ app.comp.navigation/read-navigation-origin repo
                    cond
                        = router-name :home
                        div ({})
                          comp-home (>> states :home) repo
                            match (get store :logs)
                              (:some l) (app.util/as-nested-map l)
                              (:none)
                                assert-type ({}) (Map String schema/DataMap)
                            app.schema/read-running-processes $ match (get store :process-status)
                              (:some ps) ps
                              (:none)
                                app.util/to-any $ {}
                            match (get store :footprints)
                              (:some f)
                                decode-map-as f $ Map String String
                              (:none)
                                assert-type ({}) (Map String String)
                      (= router-name :profile)
                        div ({})
                          comp-profile
                            match (get store :user)
                              (:some u) (app.util/as-tag-map u)
                              (:none)
                                assert-type ({}) schema/DataMap
                            decode-map-as router-data $ Map String String
                      true $ div ({})
                        <> $ str router
                    comp-status-color $ match (get store :color)
                      (:none) None
                      (:some raw)
                        match (try-decode-map-as raw 'String)
                          (:ok s) (Some s)
                          (:err _) None
                    if dev?
                      Some $ comp-inspect |Store store $ {} (:bottom 0) (:left 0) (:max-width |100%)
                      , None
                    comp-messages
                      match
                        app.util/map-get-in store $ [] (app.util/to-any :session) (app.util/to-any :messages)
                        (:some m) (app.util/as-nested-map m)
                        (:none)
                          assert-type ({}) (Map String schema/DataMap)
                      {}
                      fn (info d!)
                        fn-type $ Fn (Map Tag respo-message.schema/MessageField)
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ app.schema/DomainOp :session/remove-message $ decode-map-as
                          .unwrap $ get info :id
                          , 'String
                    if dev?
                      Some $ comp-reel
                        match (get store :reel-length)
                          (:some n) (decode-map-as n 'Number)
                          (:none) 0
                        {}
                      , None
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Option schema/DataMap) (-> respo.schema/Component) (:features :io :js-ffi :state)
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
                    fn-type $ Fn respo.schema/RespoEvent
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
                  size |24px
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
                  fn-type $ Fn respo.schema/Component $ ->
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
                raw $ js/String.prototype.match.call current $ calcit.js/new js/RegExp "|\\w+-\\d+(?=-)"
              if (js-nullish? raw) | $ let
                  parts $ decode-map-as (calcit.js/to-calcit-data raw) (List String)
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
                      :font-size |13px
                    {}
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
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
                    fn-type $ Fn respo.schema/RespoEvent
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
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:open :reflect)
                      -> Unit
                    .show commit-plugin d! $ fn (result)
                      fn-type $ Fn String $ -> Unit
                      if
                        not $ .blank? result
                        d! $ app.schema/EffectOp :effect/commit result
                      , &unit
                    , &unit
                  render-button |Commit false None
                .render commit-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States String (-> respo.schema/Component) (:features :io :state)
        'comp-footprints $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-footprints (footprints current)
            keyed->
              {} $ :style $ {} (:max-width 280)
              -> footprints map-entries
                .filter $ fn (entry)
                  fn-type $ Fn (MapEntry String String) (-> Bool)
                  not $ = (:value entry) current
                .sort-by $ fn (entry)
                  fn-type $ Fn (MapEntry String String) (-> String) (:features :js-ffi)
                  decode-map-as
                    .!toLowerCase $ :value entry
                    , 'String
                .map $ fn (entry)
                  fn-type $ Fn (MapEntry String String) (-> respo.schema/ChildPair) (:features :js-ffi)
                  let
                      k $ :key entry
                      v $ :value entry
                    keyed-element k $ div
                      {}
                        :class-name $ str-spaced css/row |hoverable css-footprint
                        :style $ {} $ :justify-content :flex-end
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn app.schema/UiOp (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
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
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn app.schema/UiOp (-> Unit) (:features :io :state)
                              -> Unit
                              :features :io :state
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
                  fn-type $ Fn respo.schema/ChildPair $ -> respo.schema/CoordKey
                  :key child
              assert= ([] |/a |/b |/z |/u) entry-keys
              assert= 5 $ .len input
            :tags $ #{} :js :migration :unit
        'comp-home $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-home (states repo logs status footprints)
            let
                current-branch $ match (get repo :current)
                  (:some v) (decode-map-as v 'String)
                  (:none) |
                branches $ match (get repo :branches)
                  (:some v)
                    decode-map-as v $ Set String
                  (:none) (#{})
                remote-branches $ ->
                  match (get repo :remote-branches)
                    (:some v)
                      decode-map-as v $ List String
                    (:none) ([])
                  filter $ fn (branch-path)
                    fn-type $ Fn String $ -> Bool
                    let
                        short-name $ .unwrap-or
                          last $ .split branch-path |/
                          , |
                      and
                        not $ contains? branches short-name
                        not= short-name |HEAD
                  sort &compare
                  map $ fn (branch)
                    fn-type $ Fn String $ -> (Map Tag String)
                    {} (:value branch) (:display branch)
                menu-branch $ use-modal-menu (>> states :remote-branches)
                  {} (:title |Demo)
                    :style $ {} $ :width 300
                    :items remote-branches
                    :on-result $ fn (result d!)
                      fn-type $ Fn (JsNullish respo-alerts.schema/MenuItem)
                        Fn app.schema/EffectOp $ -> Unit
                        -> Unit
                      match (js-nullish->option result)
                        (:none) &unit
                        (:some item)
                          match item $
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
                            fn-type $ Fn String $ -> respo.schema/ChildPair
                            keyed-component branch $ comp-branch branch current-branch false
                      space-y 4
                      div
                        {}
                          :style $ {} $ :padding-left 4
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op (-> Unit) (:open :reflect)
                              -> Unit
                            .show menu-branch d!
                            , &unit
                        <> "|Remote branches" css-remote
                      space-y 12
                      div $ {} $ :class-name css/expand
                      comp-footprints footprints $ match (get repo :upstream)
                        (:some v)
                          match (try-decode-map-as v 'String)
                            (:ok s) s
                            (:err _) |
                        (:none) |
                    comp-thin-divider
                    comp-operations (>> states :operations) current-branch
                comp-thin-divider
                comp-logs logs status
                .render menu-branch
          :examples $ []
          :schema $ quote $ Fn respo.schema/States app.schema/DataMap (Map String app.schema/DataMap) (List app.schema/RunningProcess) (Map String String) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-log-chunk $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-log-chunk (log)
            let
                text $ match (get log :text)
                  (:some t) (decode-map-as t 'String)
                  (:none) |
                kind $ match (get log :kind)
                  (:some k) (decode-map-as k 'Tag)
                  (:none) :unknown
                urls $ let
                    raw $ js/String.prototype.match.call text $ calcit.js/new js/RegExp |https?://\S+
                  if (js-nullish? raw) ([])
                    decode-map-as (calcit.js/to-calcit-data raw) (List String)
              div
                {} $ :style $ {} (:position :relative)
                pre $ {} (:class-name css-log) (:inner-text text)
                if-not (empty? urls)
                  Some $ keyed-> ({})
                    -> urls $ map $ fn (url)
                      fn-type $ Fn String $ -> respo.schema/ChildPair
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
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/UiOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        (js-cast copy! (Fn String (-> Unit)))
                          , text
                        , &unit
                  , None
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn app.schema/DataMap (-> respo.schema/Component) (:features :js-ffi)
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
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/UiOp (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    d! $ app.schema/EffectOp :effect/status
                space-x 16
                if
                  not $ empty? logs
                  Some $ button $ {} (:class-name css-button) (:inner-text |Clear)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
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
                          key $ match pid
                            (:some value) (str value)
                            (:none) |unknown-pid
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
                                  fn-type $ Fn respo.schema/RespoEvent
                                    Fn app.schema/UiOp (-> Unit) (:features :io :state)
                                    -> Unit
                                    :features :io :state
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
                    fn-type $ Fn (MapEntry String app.schema/DataMap) (-> Number)
                    let
                        item $ :value entry
                        time $ match (get item :time)
                          (:some t) (decode-map-as t 'Number)
                          (:none) 0
                      negate time
                  .map $ fn (entry)
                    fn-type $ Fn (MapEntry String app.schema/DataMap) (-> respo.schema/ChildPair)
                    let
                        id $ :key entry
                        log $ :value entry
                      keyed-component id $ comp-log-chunk log
          :examples $ []
          :schema $ quote $ Fn (Map String app.schema/DataMap) (List app.schema/RunningProcess) (-> respo.schema/Component) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry
            :name |typed-log-entries-retain-newest-first-and-numeric-status-key
            :code $ quote $ let
                logs $ {}
                  |old $ {} (:text "|旧日志") (:time 1) (:kind :stdout)
                  |new $ {} (:text "|新日志") (:time 2) (:kind :stdout)
                component $ comp-logs logs $ []
                  app.schema/RunningProcess :pid (Some 7) :command "|git status"
                children-of $ fn (maybe-node)
                  fn-type $ Fn (Option respo.schema/RenderNode)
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
                  fn-type $ Fn respo.schema/ChildPair $ -> respo.schema/CoordKey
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
                      fn-type $ Fn String $ -> String
                      if (.includes? x "| ") "|text with blanks is not a branch name!" |
              div
                {} $ :style $ {} (:display :inline-block)
                span
                  {} $ :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:open :reflect)
                      -> Unit
                    .show branch-plugin d! $ fn (result)
                      fn-type $ Fn String $ -> Unit
                      if
                        not $ .blank? result
                        d! $ app.schema/EffectOp :effect/new-branch result
                      , &unit
                    , &unit
                  render-button "|New Branch" false None
                  .render branch-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component) (:features :io :state)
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
          :schema $ quote $ Fn respo.schema/States String (-> respo.schema/Component) (:features :io :state)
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
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/read-branches
                space-x 24
                button $ {} (:class-name css-button) (:inner-text |Fetch)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/fetch-origin
                space-x 16
                button $ {} (:inner-text |Stash) (:class-name css-button)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/stash
                space-x 16
                button $ {} (:inner-text "|Stash Apply") (:class-name css-button)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/EffectOp $ -> Unit
                      -> Unit
                    d! $ app.schema/EffectOp :effect/stash-apply
                space-x 16
                button $ {} (:class-name css-button) (:inner-text |Tag)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:open :reflect)
                      -> Unit
                    d! $ app.schema/EffectOp :effect/show-version
                    .show tag-plugin d! $ fn (result)
                      fn-type $ Fn String $ -> Unit
                      if-not (.blank? result)
                        let
                            tag $ .trim result
                          when-not (.blank? tag)
                            d! $ app.schema/EffectOp :effect/add-tag tag
                      , &unit
                    , &unit
                .render tag-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component) (:features :io :js-ffi :state)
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
              |& $ merge ui/button $ {} (:border-radius |4px) (:min-width |48px) (:font-size |14px) (:line-height |28px) (:font-family ui/font-fancy)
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
              {} (:font-family ui/font-code) (:font-size |13px) (:line-height |20px)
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
                style $ if danger?
                  {} (:margin "|4px 4px") (:color |red) (:border-color |red)
                  {} $ :margin "|4px 4px"
              match action
                (:none)
                  button $ {} (:class-name css-button) (:inner-text text) (:style style)
                (:some op)
                  button $ {} (:class-name css-button) (:inner-text text) (:style style)
                    :on-click $ fn (_event dispatch!)
                      fn-type $ Fn respo.schema/RespoEvent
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
          :schema $ quote $ Fn respo.schema/States Bool Number app.schema/Origin (-> respo.schema/Component)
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
              {} (:height |48px) (:justify-content |space-between) (:padding "|0 16px") (:font-size |16px)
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
                <> $ str "|Hello! " $ match (get user :name)
                  (:some n) (decode-map-as n 'String)
                  (:none) |
              space-y 16
              div
                {} $ :class-name css/row
                <> |Members:
                space-x 8
                keyed->
                  {} $ :class-name css/row
                  map-list-kv members $ fn (k username)
                    fn-type $ Fn String String $ -> respo.schema/ChildPair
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
                      fn-type $ Fn respo.schema/RespoEvent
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
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/DomainOp $ -> Unit
                        -> Unit
                        :features :js-ffi
                      dispatch! $ app.schema/DomainOp :user/log-out
                      (browser/window-local-storage) .remove-item! $ :storage-key config/site
                      , &unit
                  <> "|Log out"
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn schema/DataMap (Map String String) (-> respo.schema/Component) (:features :js-ffi)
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
                fn-type $ Fn
                  Fn String $ -> Unit
                  -> Unit
                  :features :js-ffi
                cp/exec command $ fn (err stdout stderr)
                  fn-type $ Fn (JsNullish JsObject) String String $ -> Unit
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
                d! $ app.schema/DomainOp :session/add-message $ app.util/to-any-map
                  {} $ :text "|Can't commit to release branch!"
              (default-branch? current)
                d! $ app.schema/DomainOp :session/add-message $ app.util/to-any-map
                  {} $ :text "|Can't commit to main branch!"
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
                fn-type $ Fn $ -> Unit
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
                fn-type $ Fn $ -> Unit
                d! $ app.schema/EffectOp :effect/read-branches
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn app.schema/ServerOp $ -> Unit
            -> Unit
        'process-log-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn process-log-op (kind text)
            let
                id $
                  js-cast nanoid $ Fn $ -> String
                metadata $ app.util/to-any-map $ {}
                  :time $ js/Date.now
                  :kind kind
              app.schema/DomainOp :process/log $ if (.blank? text)
                app.schema/ProcessLog :ignored $ -> metadata
                  assoc :id $ app.util/to-any id
                  assoc :text $ app.util/to-any text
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
                d! $ app.schema/DomainOp :session/add-message $ app.util/to-any-map
                  {} $ :text "|Can't push to release branch!"
              (default-branch? current)
                d! $ app.schema/DomainOp :session/add-message $ app.util/to-any-map
                  {} $ :text "|Can't push to main branch!"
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
                fn-type $ Fn $ -> Unit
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
                d! $ app.schema/DomainOp :session/add-message $ app.util/to-any-map
                  {} $ :text "|Can't remove a main branch!"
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
                fn-type $ Fn String $ -> Unit
                d! $ app.manager/process-log-op :log chunk
                , &unit
              listen-command-output! stderr $ fn (chunk)
                fn-type $ Fn String $ -> Unit
                d! $ app.manager/process-log-op :error chunk
                , &unit
              proc .on-exit! |exit $ fn (event _)
                fn-type $ Fn (JsNullish Number) (JsNullish String) (-> Unit)
                d! $ app.schema/DomainOp :process/finish pid
                match (get options :on-finish)
                  (:some on-finish) (on-finish)
                  (:none) &unit
                , &unit
              proc .on-error! |error $ fn (error)
                fn-type $ Fn JsObject (-> Unit) (:features :js-ffi)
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
                    fn-type $ Fn String $ -> Bool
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
                  fn-type $ Fn $ -> Unit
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
                fn-type $ Fn $ -> Unit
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
            :extra $ Map Tag app.util/DataVal
          :examples $ []
          :schema $ quote StructDef
        'DataMap $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftype DataMap (Map Tag app.util/DataVal)
          :examples $ []
        'DomainOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum DomainOp (:session/connect) (:session/disconnect) (:session/remove-message String)
            :session/add-message $ Map Tag app.util/DataVal
            :user/log-in $ List String
            :user/sign-up $ List String
            :user/log-out
            :router/change $ Map Tag app.util/DataVal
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
            :states (List respo.schema/CoordKey) respo.schema/StateValue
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
            :ignored $ Map Tag app.util/DataVal
            :entry String String $ Map Tag app.util/DataVal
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
          :code $ quote $ defenum ViewDispatch (:unhandled)
          :examples $ []
          :schema $ quote EnumDef
        'branches-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn branches-to-wire (snapshot)
            -> (:extra snapshot)
              assoc :branches $ app.util/to-any $ :branches snapshot
              assoc :current $ app.util/to-any $ :current snapshot
              assoc :remote-branches $ app.util/to-any $ :remote-branches snapshot
          :examples $ []
          :schema $ quote $ Fn Branches (-> DataMap)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-branch-payload-preserves-extra-fields)
            :code $ quote $ let
                payload $ app.util/to-any-map $ {}
                  :branches $ #{} |main
                  :current |main
                  :remote-branches $ [] |origin/main
                  :extra-info :preserved
                wire $ [] (app.util/to-any :repo/set-branches) (app.util/to-any payload)
                action $ .unwrap $ decode-domain-op wire
              assert= wire $ server-op-to-wire action
              assert= (Some action)
                decode-domain-op $ .unwrap $ edn:parse (format-cirru-edn wire)
              , &unit
            :tags $ #{} :migration :unit
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            app.util/to-any-map $ {}
              :sessions $ do session $ {}
              :users $ do user $ {}
              :repo $ app.util/to-any-map $ {} (:upstream None) (:host-kind :unknown)
                :branches $ #{}
                :current |main
                :remote-branches $ []
              :logs $ do log $ {}
              :process-status $ {}
              :footprints $ {}
          :examples $ []
          :schema $ quote DataMap
        'decode-domain-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-domain-op (raw)
            if
              and (enum? raw)
                = (enum-definition raw) (Some DomainOp)
              Some $ unsafe-coerce raw DomainOp
              let
                  v $ if
                    and (enum? raw)
                      = (enum-definition raw) (Some EdnValue)
                    app.util/edn->val $ unsafe-coerce raw EdnValue
                    app.util/to-any raw
                match v
                  (List xs)
                    let
                        op-tag $ if (empty? xs) :unknown $ decode-map-as (&list:nth xs 0) 'Tag
                        arg1 $ if
                          > (count xs) 1
                          Some $ &list:nth xs 1
                          , None
                        arg2 $ if
                          > (count xs) 2
                          Some $ &list:nth xs 2
                          , None
                      cond
                          = op-tag :session/connect
                          Some $ DomainOp :session/connect
                        (= op-tag :session/disconnect)
                          Some $ DomainOp :session/disconnect
                        (= op-tag :session/remove-message)
                          let
                              m $ app.util/as-tag-map $ .unwrap arg1
                            Some $ DomainOp :session/remove-message $ decode-map-as
                              .unwrap $ get m :id
                              , 'String
                        (= op-tag :session/add-message)
                          Some $ DomainOp :session/add-message $ app.util/as-tag-map (.unwrap arg1)
                        (= op-tag :user/log-in)
                          Some $ DomainOp :user/log-in $ decode-map-as (.unwrap arg1) (List String)
                        (= op-tag :user/sign-up)
                          Some $ DomainOp :user/sign-up $ decode-map-as (.unwrap arg1) (List String)
                        (= op-tag :user/log-out)
                          Some $ DomainOp :user/log-out
                        (= op-tag :router/change)
                          Some $ DomainOp :router/change $ app.util/as-tag-map (.unwrap arg1)
                        (= op-tag :repo/set-branches)
                          let
                              payload $ app.util/as-tag-map $ .unwrap arg1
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
                        (= op-tag :repo/set-current)
                          Some $ DomainOp :repo/set-current $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :repo/set-upstream)
                          let
                              payload $ app.util/as-tag-map $ .unwrap arg1
                              address $ decode-map-as
                                .unwrap $ get payload :address
                                , 'String
                              upstream $ decode-map-as
                                .unwrap $ get payload :upstream
                                , 'String
                              host-kind $ decode-map-as
                                .unwrap $ get payload :host-kind
                                , 'Tag
                            Some $ DomainOp :repo/set-upstream $ Origin :address address :upstream upstream :host-kind host-kind
                        (= op-tag :process/start)
                          let
                              payload $ app.util/as-tag-map $ .unwrap arg1
                              command $ match (get payload :command)
                                (:some c) (decode-map-as c 'String)
                                (:none) |
                              pid $ match (get payload :pid)
                                (:none) None
                                (:some value)
                                  match value
                                    (Option opt)
                                      match opt
                                        (:some inner)
                                          match (try-decode-map-as inner 'Number)
                                            (:ok n) (Some n)
                                            (:err _) None
                                        (:none) None
                                    (Number n) (Some n)
                                    _ None
                            Some $ DomainOp :process/start pid command
                        (= op-tag :process/finish)
                          let
                              pid $ match arg1
                                (:none) None
                                (:some data)
                                  match data
                                    (Option opt)
                                      match opt
                                        (:some inner)
                                          match (try-decode-map-as inner 'Number)
                                            (:ok n) (Some n)
                                            (:err _) None
                                        (:none) None
                                    (Number n) (Some n)
                                    _ None
                            Some $ DomainOp :process/finish pid
                        (= op-tag :process/log)
                          Some $ DomainOp :process/log $ app.schema/decode-process-log (.unwrap arg1)
                        (= op-tag :process/clear-logs)
                          Some $ DomainOp :process/clear-logs
                        (= op-tag :session/track-footprint)
                          Some $ DomainOp :session/track-footprint
                            decode-map-as (.unwrap arg1) 'String
                            decode-map-as (.unwrap arg2) 'String
                        (= op-tag :session/drop-footprint)
                          Some $ DomainOp :session/drop-footprint $ decode-map-as (.unwrap arg1) 'String
                        true None
                  _ None
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option DomainOp
            :generics Input
            :features :erased-cache
            :open :decode
        'decode-process-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-process-log (raw)
            let
                payload $ app.util/as-tag-map raw
                text $ match (get payload :text)
                  (:some t) (decode-map-as t 'String)
                  (:none) |
              if (.blank? text) (ProcessLog :ignored payload)
                ProcessLog :entry
                  decode-map-as
                    .unwrap $ get payload :id
                    , 'String
                  , text $ dissoc payload :id :text
          :examples $ []
          :schema $ quote $ Fn Input (-> ProcessLog) (:generics Input) (:open :decode)
        'decode-server-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-server-op (raw)
            cond
                and (enum? raw)
                  = (enum-definition raw) (Some EffectOp)
                Some $ unsafe-coerce raw EffectOp
              (and (enum? raw) (= (enum-definition raw) (Some DomainOp)))
                Some $ unsafe-coerce raw DomainOp
              true $ let
                  v $ if
                    and (enum? raw)
                      = (enum-definition raw) (Some EdnValue)
                    app.util/edn->val $ unsafe-coerce raw EdnValue
                    app.util/to-any raw
                match v
                  (List xs)
                    let
                        op-tag $ if (empty? xs) :unknown $ decode-map-as (&list:nth xs 0) 'Tag
                        arg1 $ if
                          > (count xs) 1
                          Some $ &list:nth xs 1
                          , None
                      cond
                          = op-tag :effect/persist
                          Some $ EffectOp :effect/persist
                        (= op-tag :effect/read-branches)
                          Some $ EffectOp :effect/read-branches
                        (= op-tag :effect/switch-branch)
                          Some $ EffectOp :effect/switch-branch $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :effect/switch-remote-branch)
                          Some $ EffectOp :effect/switch-remote-branch $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :effect/switch-path)
                          Some $ EffectOp :effect/switch-path $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :effect/new-branch)
                          Some $ EffectOp :effect/new-branch $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :effect/fetch-origin)
                          Some $ EffectOp :effect/fetch-origin
                        (= op-tag :effect/pull-current)
                          Some $ EffectOp :effect/pull-current
                        (= op-tag :effect/push-current)
                          Some $ EffectOp :effect/push-current
                        (= op-tag :effect/finish-branch)
                          Some $ EffectOp :effect/finish-branch
                        (= op-tag :effect/rm-remote)
                          Some $ EffectOp :effect/rm-remote
                        (= op-tag :effect/rebase-master)
                          Some $ EffectOp :effect/rebase-master
                        (= op-tag :effect/status)
                          Some $ EffectOp :effect/status
                        (= op-tag :effect/stash)
                          Some $ EffectOp :effect/stash
                        (= op-tag :effect/stash-apply)
                          Some $ EffectOp :effect/stash-apply
                        (= op-tag :effect/force-push)
                          Some $ EffectOp :effect/force-push
                        (= op-tag :effect/remove-branch)
                          Some $ EffectOp :effect/remove-branch $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :effect/commit)
                          Some $ EffectOp :effect/commit $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :effect/add-tag)
                          Some $ EffectOp :effect/add-tag $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :effect/show-version)
                          Some $ EffectOp :effect/show-version
                        (= op-tag :effect/kill-process)
                          Some $ EffectOp :effect/kill-process $ decode-map-as (.unwrap arg1) 'Number
                        (= op-tag :effect/edit-with)
                          Some $ EffectOp :effect/edit-with $ decode-map-as (.unwrap arg1) 'String
                        (= op-tag :reel/reset)
                          Some $ EffectOp :reel/reset
                        (= op-tag :reel/merge)
                          Some $ EffectOp :reel/merge
                        true $ match (decode-domain-op v)
                          (:none) None
                          (:some domain-op) (Some domain-op)
                  _ $ raise "|Expected a WebSocket action"
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option ServerOp
            :generics Input
            :features :erased-cache
            :open :decode
        'log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def log
            app.util/to-any-map $ {} (:id None) (:time None) (:kind None) (:text None)
          :examples $ []
          :schema $ quote DataMap
        'message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def message
            app.util/to-any-map $ {} (:id None) (:text None) (:kind None)
          :examples $ []
          :schema $ quote DataMap
        'process-log-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn process-log-to-wire (event)
            match event
              (:ignored payload) payload
              (:entry id text metadata)
                -> metadata
                  assoc :id $ app.util/to-any id
                  assoc :text $ app.util/to-any text
          :examples $ []
          :schema $ quote $ Fn ProcessLog (-> DataMap)
        'read-process-status $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-process-status (raw)
            .filter-map-kv
              decode-map-as raw $ Map Dynamic String
              fn (pid command)
                fn-type $ Fn Dynamic String
                  -> $ MapEntryDecision (Option Number) String
                  :features :erased-cache
                  :open :decode
                MapEntryDecision :keep
                  if (enum? pid)
                    unsafe-coerce pid $ Option Number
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
                status $ {}
                    Some 12
                    , |running
                  None |starting
                rows $ read-running-processes status
              assert= 2 $ .len rows
              assert=
                Some $ RunningProcess :pid (Some 12) :command |running
                find rows $ fn (row)
                  = (:command row) |running
              assert=
                Some $ RunningProcess :pid None :command |starting
                find rows $ fn (row)
                  = (:command row) |starting
              , &unit
            :tags $ #{} :unit
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            app.util/to-any-map $ {} (:name None) (:title None)
              :data $ {}
              :router None
          :examples $ []
          :schema $ quote DataMap
        'server-op-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn server-op-to-wire (op)
            match op
              (app.schema/DomainOp action)
                match action
                  (:session/connect)
                    [] $ app.util/to-any :session/connect
                  (:session/disconnect)
                    [] $ app.util/to-any :session/disconnect
                  (:session/remove-message id)
                    [] (app.util/to-any :session/remove-message)
                      app.util/to-any $ app.util/to-any-map $ {} (:id id)
                  (:session/add-message data)
                    [] (app.util/to-any :session/add-message) (app.util/to-any data)
                  (:user/log-in data)
                    [] (app.util/to-any :user/log-in) (app.util/to-any data)
                  (:user/sign-up data)
                    [] (app.util/to-any :user/sign-up) (app.util/to-any data)
                  (:user/log-out)
                    [] $ app.util/to-any :user/log-out
                  (:router/change data)
                    [] (app.util/to-any :router/change) (app.util/to-any data)
                  (:repo/set-branches snapshot)
                    [] (app.util/to-any :repo/set-branches)
                      app.util/to-any $ branches-to-wire snapshot
                  (:repo/set-current branch)
                    [] (app.util/to-any :repo/set-current) (app.util/to-any branch)
                  (:repo/set-upstream origin)
                    [] (app.util/to-any :repo/set-upstream)
                      app.util/to-any $ app.util/to-any-map $ {}
                        :address $ :address origin
                        :upstream $ :upstream origin
                        :host-kind $ :host-kind origin
                  (:process/start pid command)
                    [] (app.util/to-any :process/start)
                      app.util/to-any $ match pid
                        (:none)
                          app.util/to-any-map $ {} $ :command command
                        (:some value)
                          app.util/to-any-map $ {} (:pid value) (:command command)
                  (:process/finish pid)
                    match pid
                      (:none)
                        [] $ app.util/to-any :process/finish
                      (:some value)
                        [] (app.util/to-any :process/finish) (app.util/to-any value)
                  (:process/log event)
                    [] (app.util/to-any :process/log)
                      app.util/to-any $ process-log-to-wire event
                  (:process/clear-logs)
                    [] $ app.util/to-any :process/clear-logs
                  (:session/track-footprint dirpath upstream)
                    [] (app.util/to-any :session/track-footprint) (app.util/to-any dirpath) (app.util/to-any upstream)
                  (:session/drop-footprint dirpath)
                    [] (app.util/to-any :session/drop-footprint) (app.util/to-any dirpath)
              (app.schema/EffectOp action)
                match action
                  (:effect/persist)
                    [] $ app.util/to-any :effect/persist
                  (:effect/read-branches)
                    [] $ app.util/to-any :effect/read-branches
                  (:effect/switch-branch b)
                    [] (app.util/to-any :effect/switch-branch) (app.util/to-any b)
                  (:effect/switch-remote-branch b)
                    [] (app.util/to-any :effect/switch-remote-branch) (app.util/to-any b)
                  (:effect/switch-path p)
                    [] (app.util/to-any :effect/switch-path) (app.util/to-any p)
                  (:effect/new-branch b)
                    [] (app.util/to-any :effect/new-branch) (app.util/to-any b)
                  (:effect/fetch-origin)
                    [] $ app.util/to-any :effect/fetch-origin
                  (:effect/pull-current)
                    [] $ app.util/to-any :effect/pull-current
                  (:effect/push-current)
                    [] $ app.util/to-any :effect/push-current
                  (:effect/finish-branch)
                    [] $ app.util/to-any :effect/finish-branch
                  (:effect/rm-remote)
                    [] $ app.util/to-any :effect/rm-remote
                  (:effect/rebase-master)
                    [] $ app.util/to-any :effect/rebase-master
                  (:effect/status)
                    [] $ app.util/to-any :effect/status
                  (:effect/stash)
                    [] $ app.util/to-any :effect/stash
                  (:effect/stash-apply)
                    [] $ app.util/to-any :effect/stash-apply
                  (:effect/force-push)
                    [] $ app.util/to-any :effect/force-push
                  (:effect/remove-branch b)
                    [] (app.util/to-any :effect/remove-branch) (app.util/to-any b)
                  (:effect/commit msg)
                    [] (app.util/to-any :effect/commit) (app.util/to-any msg)
                  (:effect/add-tag t)
                    [] (app.util/to-any :effect/add-tag) (app.util/to-any t)
                  (:effect/show-version)
                    [] $ app.util/to-any :effect/show-version
                  (:effect/kill-process pid)
                    [] (app.util/to-any :effect/kill-process) (app.util/to-any pid)
                  (:effect/edit-with cmd)
                    [] (app.util/to-any :effect/edit-with) (app.util/to-any cmd)
                  (:reel/reset)
                    [] $ app.util/to-any :reel/reset
                  (:reel/merge)
                    [] $ app.util/to-any :reel/merge
          :examples $ []
          :schema $ quote $ Fn ServerOp
            -> $ List app.util/DataVal
          :tests $ []
            %{} 'TestEntry (:name |preserves-legacy-action-wire)
              :code $ quote $ do
                assert=
                  [] (app.util/to-any :effect/new-branch) (app.util/to-any |topic)
                  server-op-to-wire $ EffectOp :effect/new-branch |topic
                assert=
                  [] $ app.util/to-any :process/finish
                  server-op-to-wire $ DomainOp :process/finish None
                assert=
                  [] (app.util/to-any :process/finish) (app.util/to-any 42)
                  server-op-to-wire $ DomainOp :process/finish $ Some 42
                assert=
                  Some $ EffectOp :effect/new-branch |topic
                  decode-server-op $ .unwrap $ edn:parse
                    format-cirru-edn $ server-op-to-wire $ EffectOp :effect/new-branch |topic
                assert=
                  Some $ DomainOp :session/remove-message |fixture-id
                  decode-server-op $ .unwrap $ edn:parse
                    format-cirru-edn $ server-op-to-wire $ DomainOp :session/remove-message |fixture-id
                , &unit
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |process-log-preserves-legacy-metadata)
              :code $ quote $ let
                  round-trip $ fn (payload)
                    fn-type $ Fn DataMap $ -> (List app.util/DataVal)
                    server-op-to-wire $ .unwrap $ decode-server-op
                      .unwrap $ edn:parse $ format-cirru-edn
                        [] (app.util/to-any :process/log) (app.util/to-any payload)
                  entry $ app.util/to-any-map $ {} (:id |log-1) (:text "|完成") (:extra :preserved)
                  blank $ app.util/to-any-map $ {} (:id 42) (:extra :ignored)
                assert=
                  [] (app.util/to-any :process/log) (app.util/to-any entry)
                  round-trip entry
                assert=
                  [] (app.util/to-any :process/log) (app.util/to-any blank)
                  round-trip blank
                , &unit
              :tags $ #{} :migration :unit
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            app.util/to-any-map $ {} (:user-id None) (:id None) (:nickname None)
              :router $ do router $ app.util/to-any-map
                {} (:name :home) (:data None) (:router None)
              :messages $ do message $ {}
          :examples $ []
          :schema $ quote DataMap
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            app.util/to-any-map $ {} (:name None) (:id None) (:nickname None) (:avatar None) (:password None)
          :examples $ []
          :schema $ quote DataMap
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map String edn-diff/TwigVal)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            do
              ; merge-local-edn! schema/database storage-file $ fn (found?)
                if found? (println "|Found local EDN data") (println "|Found no data")
              , schema/database
          :examples $ []
          :schema $ quote $ Ref schema/DataMap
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
          :schema $ quote $ Ref (ReelState schema/DataMap)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/DataMap)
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
                    node/path-dirname $
                      js-cast fileURLToPath $ Fn String $ -> String
                      contract/expect-string |import.meta.url js/import.meta.url
                    , |../package.json
                version $ contract/expect-string "|CLI package.json.version" $ contract/object-field "|CLI package.json" pkg |version
                package-name $ contract/expect-string "|CLI package.json.name" $ contract/object-field "|CLI package.json" pkg |name
                pending $ latest-package-version package-name
              let
                  checked $ js-cast
                    pending .then! $ fn (raw-version)
                      fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                      let
                          npm-version $ contract/expect-string |latest-version raw-version
                        if (= npm-version version) (println "|Running latest version" version)
                          println $ colorize :yellow $ str "|New version " npm-version "| available, current one is " version "| . Please upgrade!\n\nyarn global add @worktools/rebase-hell\n\n"
                      , &unit
                    , PromiseHost
                checked .catch! $ fn (err)
                  fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                  js/console.error err
                  , &unit
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $
                  js-cast nanoid $ Fn $ -> String
                op-time $ now-ms
                d! $ fn (op')
                  fn-type $ Fn schema/ServerOp $ -> Unit
                  dispatch! op' sid
                  , &unit
                db $ :db @*reel
                current $ match
                  app.util/map-get-in db $ [] (app.util/to-any :repo) (app.util/to-any :current)
                  (:some v) (decode-map-as v 'String)
                  (:none) |
                upstream $ match
                  app.util/map-get-in db $ [] (app.util/to-any :repo) (app.util/to-any :upstream)
                  (:some v)
                    match (try-decode-map-as v 'String)
                      (:ok s) s
                      (:err _) |
                  (:none) |
                host-kind $ match
                  app.util/map-get-in db $ [] (app.util/to-any :repo) (app.util/to-any :host-kind)
                  (:some v) (decode-map-as v 'Tag)
                  (:none) :unknown
                main-branch $ detects-main $ match
                  app.util/map-get-in db $ [] (app.util/to-any :repo) (app.util/to-any :branches)
                  (:some v)
                    decode-map-as v $ Set String
                  (:none) (#{})
              if config/dev? $ println |Dispatch! sid op
              match
                try-js $ match op
                  (app.schema/DomainOp domain-op)
                    do
                      reset! *reel $ reel-reducer @*reel updater domain-op sid op-id op-time config/dev?
                      , &unit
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
                        do
                          reset! *reel $ struct-with @*reel
                            :db $ :base @*reel
                            :records $ []
                          , &unit
                      (:reel/merge)
                        do
                          reset! *reel $ struct-with @*reel
                            :base $ :db @*reel
                            :records $ []
                            :merged? true
                          , &unit
                (:ok _) &unit
                (:err error) (js/console.error error)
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
            (js-cast latest-version (Fn String (-> PromiseHost)))
              , package-name
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> PromiseHost) (:features :js-ffi)
        'listen-to-switching! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn listen-to-switching! ()
            let
                host $ js-cast js/process 'app.server/SignalProcessHost
              host .on-signal! |SIGHUP $ fn (_signal)
                fn-type $ Fn String (-> Unit) (:features :js-ffi)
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
          :code $ quote $ defn reload! () (println "|Code updated.")
            reset! *client-caches $ {}
            reset! *proxied-dispatch! dispatch!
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
                fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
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
            let
                on-open $ fn (sid socket)
                  fn-type $ Fn String ws-edn.server/NodeWebSocketHost (-> Unit) (:features :io :js-ffi :state)
                  @*proxied-dispatch! (app.schema/DomainOp :session/connect) sid
                  println "|New client."
                  , &unit
                on-data $ fn (sid action)
                  fn-type $ Fn String EdnValue (-> Unit) (:features :io :js-ffi :state)
                  match
                    try-js $ do
                      match (app.schema/decode-server-op action)
                        (:some op) (@*proxied-dispatch! op sid)
                        (:none) (println "|Unknown op:" action)
                      , &unit
                    (:ok _) &unit
                    (:err _) (println "|Invalid operation payload.")
                  , &unit
                on-close $ fn (sid code)
                  fn-type $ Fn String Number (-> Unit) (:features :io :js-ffi :state)
                  println "|Client closed!"
                  @*proxied-dispatch! (app.schema/DomainOp :session/disconnect) sid
                  , &unit
                on-error $ fn (error)
                  fn-type $ Fn JsObject (-> Unit) (:features :js-ffi)
                  js/console.error error
                  , &unit
              ws-edn.server/wss-serve-typed! port
                ws-edn.server/ServerConfig :host None :cert None :key None :class-mapper $ {}
                ws-edn.server/ServerCallbacks :on-listening None :on-open (Some on-open) :on-data (Some on-data) :on-close (Some on-close) :on-error $ Some on-error
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn Number (-> Unit) (:features :io :js-ffi :state)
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
            let
                db $ :db reel
                records $ :records reel
                sids $ .to-list $ keys @ws-edn.server/*global-connections
              loop
                  remaining sids
                match (destruct-list remaining)
                  (:none) &unit
                  (:some sid rest-sids)
                    do
                      let
                          session $ match
                            app.util/map-get-in db $ [] (app.util/to-any :sessions) (app.util/to-any sid)
                            (:some s) (app.util/as-tag-map s)
                            (:none)
                              assert-type ({}) schema/DataMap
                          old-store $ get @*client-caches sid
                          new-store $ twig-container db session $ .len records
                          new-twig $ match
                            edn-diff/parse-twig-val $ format-cirru-edn new-store
                            (:ok tv) tv
                            (:err _) (edn-diff/TwigVal :nil)
                        match (edn-diff/diff-client-twig old-store new-twig)
                          (:some frame)
                            do
                              when config/dev? $ println $ colorize :gray
                                str "|Changes for " sid "|: " $ .len records
                              wss-send! sid $ {} (:kind :patch) (:data frame)
                              swap! *client-caches assoc sid new-twig
                          (:none) &unit
                      recur rest-sids
            , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (ReelState schema/DataMap) (-> Unit) (:features :io :js-ffi :state)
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
            recollect.edn-diff :as edn-diff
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
                match (try-decode-map-as raw 'String)
                  (:ok s) (Some s)
                  (:err _) None
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Option String
            :generics V
            :open :decode
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session record-count)
            let
                logged-in? $ .some? $ session-user-id session
                router $ match (get session :router)
                  (:some r) (app.util/as-tag-map r)
                  (:none)
                    assert-type ({}) app.schema/DataMap
                sessions $ match (get db :sessions)
                  (:some s) (app.util/as-nested-map s)
                  (:none)
                    assert-type ({}) (Map String app.schema/DataMap)
                router-name $ match (get router :name)
                  (:some n) (decode-map-as n 'Tag)
                  (:none) :unknown
                router-data $ if (= router-name :home)
                  .unwrap-or (get db :pages)
                    app.util/to-any $ {}
                  if (= router-name :profile)
                    app.util/to-any $ twig-members sessions $ match (get db :users)
                      (:some u) (app.util/as-nested-map u)
                      (:none)
                        assert-type ({}) (Map String app.schema/DataMap)
                    app.util/to-any $ {}
                user-val $ match (session-user-id session)
                  (:none) (app.util/to-any None)
                  (:some user-id)
                    match
                      app.util/map-get-in db $ [] (app.util/to-any :users) (app.util/to-any user-id)
                      (:none) (app.util/to-any None)
                      (:some u)
                        app.util/to-any $ twig-user $ app.util/as-tag-map u
              app.util/to-any-map $ {} (:logged-in? logged-in?) (:session session) (:reel-length record-count)
                :router $ assoc router :data router-data
                :count $ .len sessions
                :repo $ .unwrap-or (get db :repo)
                  app.util/to-any $ {}
                :logs $ .unwrap-or (get db :logs)
                  app.util/to-any $ {}
                :process-status $ .unwrap-or (get db :process-status)
                  app.util/to-any $ {}
                :footprints $ .unwrap-or (get db :footprints)
                  app.util/to-any $ {}
                :user user-val
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap app.schema/DataMap Number (-> app.schema/DataMap) (:open :decode)
        'twig-members $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-members (sessions users)
            .filter-map-kv sessions $ fn (sid session)
              fn-type $ Fn String (Map Tag SessionValue)
                -> $ MapEntryDecision String String
              MapEntryDecision :keep sid $ match (session-user-id session)
                (:none) |
                (:some user-id)
                  match (get users user-id)
                    (:some user-map)
                      match (get user-map :name)
                        (:some raw) (decode-map-as raw String)
                        (:none) |
                    (:none) |
          :examples $ []
          :schema $ quote $ Fn
            Map String $ Map Tag SessionValue
            Map String $ Map Tag UserValue
            -> $ Map String String
            :generics SessionValue UserValue
          :tests $ [] $ %{} 'TestEntry (:name |typed-members-preserve-guests-and-unicode-names)
            :code $ quote $ let
                sessions $ {}
                  |guest $ app.util/to-any-map $ {} (:user-id None)
                  |named $ app.util/to-any-map $ {} (:user-id |u1)
                  |missing-name $ app.util/to-any-map $ {} (:user-id |u2)
                users $ {}
                  |u1 $ app.util/to-any-map $ {} (:name "|中文 Ada")
                  |u2 $ app.util/to-any-map $ {}
                result $ twig-members sessions users
              assert-type result $ Map String String
              assert=
                {} (|guest |) (|named "|中文 Ada") (|missing-name |)
                , result
              assert= ({})
                twig-members ({}) users
              assert= 3 $ .len sessions
              , &unit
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
          :schema $ quote $ Fn schema/DataMap Op Sid OpId OpTime (-> schema/DataMap) (:generics Op Sid OpId OpTime) (:features :io)
          :tests $ []
            %{} 'TestEntry
              :name |replays-the-published-history-contract-with-a-precise-database
              :code $ quote $ let
                  keep-msg $ app.util/to-any-map $ {} (:id |keep) (:text "|保留")
                  remove-msg $ app.util/to-any-map $ {} (:id |remove) (:text "|删除")
                  messages $ {} (|remove remove-msg) (|keep keep-msg)
                  db $ app.util/to-any-map $ {}
                    :sessions $ {} $ |session
                      app.util/to-any-map $ {} $ :messages messages
                    :untouched :stable
                  op-edn $ .unwrap $ edn:parse
                    format-cirru-edn $ [] (app.util/to-any :session/remove-message)
                      app.util/to-any $ app.util/to-any-map $ {} (:id |remove)
                  records $ [] $ [] op-edn (EdnValue :string |session) (EdnValue :string |operation) (EdnValue :number 1)
                  reel $ cumulo-reel.core/ReelState :base db :db db :records records :merged? false
                  refreshed $ cumulo-reel.core/refresh-reel reel db replay-update
                assert= None $ app.util/map-get-in (:db refreshed)
                  [] (app.util/to-any :sessions) (app.util/to-any |session) (app.util/to-any :messages) (app.util/to-any |remove)
                assert=
                  Some $ app.util/to-any keep-msg
                  app.util/map-get-in (:db refreshed)
                    [] (app.util/to-any :sessions) (app.util/to-any |session) (app.util/to-any :messages) (app.util/to-any |keep)
                assert= db $ :base refreshed
                assert= records $ :records refreshed
                assert= db $ :db reel
                , &unit
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:expect-trap true)
              :name |rejects-invalid-history-fields-without-changing-the-database
              :code $ quote $ let
                  db $ app.util/to-any-map $ {} (:untouched :stable)
                  op $ [] (app.util/to-any :session/remove-message)
                    app.util/to-any $ app.util/to-any-map $ {} (:id |remove)
                replay-update db op 42 |operation 1
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |process-start-legacy-wire-and-typed-history)
              :code $ quote $ let
                  db $ app.util/to-any-map $ {}
                    :process-status $ {}
                  action $ app.schema/DomainOp :process/start (Some 0) |build
                  wire $ app.schema/server-op-to-wire action
                assert= (Some action)
                  app.schema/decode-server-op $ .unwrap $ edn:parse (format-cirru-edn wire)
                assert=
                  Some $ app.util/to-any |build
                  app.util/map-get-in (replay-update db action |session |operation 1)
                    [] (app.util/to-any :process-status)
                      app.util/to-any $ Some 0
                assert=
                  Some $ app.util/to-any |
                  app.util/map-get-in
                    replay-update db
                      [] (app.util/to-any :process/start)
                        app.util/to-any $ {}
                      , |session |operation 1
                    [] (app.util/to-any :process-status) (app.util/to-any None)
                , &unit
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
          :schema $ quote $ Fn schema/DataMap schema/DomainOp String String Number (-> schema/DataMap) (:features :io)
          :tests $ []
            %{} 'TestEntry
              :name |remove-message-checks-the-map-payload-and-preserves-neighbors
              :code $ quote $ let
                  keep-msg $ app.util/to-any-map $ {} (:id |keep) (:text "|保留")
                  remove-msg $ app.util/to-any-map $ {} (:id |remove) (:text "|删除")
                  messages $ {} (|remove remove-msg) (|keep keep-msg)
                  db $ app.util/to-any-map $ {}
                    :sessions $ {} $ |session
                      app.util/to-any-map $ {} (:messages messages) (:extra 23)
                    :untouched :stable
                  result $ replay-update db
                    [] (app.util/to-any :session/remove-message)
                      app.util/to-any $ app.util/to-any-map $ {} (:id |remove)
                    , |session |operation 1
                assert= None $ app.util/map-get-in result $ [] (app.util/to-any :sessions) (app.util/to-any |session) (app.util/to-any :messages) (app.util/to-any |remove)
                assert=
                  Some $ app.util/to-any keep-msg
                  app.util/map-get-in result $ [] (app.util/to-any :sessions) (app.util/to-any |session) (app.util/to-any :messages) (app.util/to-any |keep)
                assert=
                  Some $ app.util/to-any 23
                  app.util/map-get-in result $ [] (app.util/to-any :sessions) (app.util/to-any |session) (app.util/to-any :extra)
                assert=
                  Some $ app.util/to-any :stable
                  get result :untouched
                , &unit
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:expect-trap true)
              :name |remove-message-rejects-malformed-payload-before-changing-data
              :code $ quote $ let
                  messages $ {} $ |keep
                    app.util/to-any-map $ {} (:id |keep) (:text "|保留")
                  db $ app.util/to-any-map $ {}
                    :sessions $ {} $ |session
                      app.util/to-any-map $ {} $ :messages messages
                replay-update db
                  [] (app.util/to-any :session/remove-message)
                    app.util/to-any $ app.util/to-any-map $ {} (:id 42)
                  , |session |operation 1
              :tags $ #{} :migration :unit
            %{} 'TestEntry
              :name |open-operation-payloads-retain-existing-database-updates
              :code $ quote $ let
                  db $ app.util/to-any-map $ {}
                    :sessions $ {} $ |session
                      app.util/to-any-map $ {}
                        :messages $ {}
                        :router $ {}
                    :repo $ app.util/to-any-map $ {} (:extra 23)
                    :logs $ {}
                    :process-status $ {}
                    :footprints $ {} $ |keep |owner/repo
                    :untouched :stable
                  message $ app.util/to-any-map $ {} (:text "|你好") (:extra :preserved)
                  added $ replay-update db
                    [] (app.util/to-any :session/add-message) (app.util/to-any message)
                    , |session |operation 1
                  router $ replay-update db
                    [] (app.util/to-any :router/change)
                      app.util/to-any $ app.util/to-any-map $ {} (:name :home) (:extra 23)
                    , |session |operation 1
                  branches $ replay-update db
                    [] (app.util/to-any :repo/set-branches)
                      app.util/to-any $ app.util/to-any-map $ {}
                        :branches $ #{} |main
                        :current |main
                        :remote-branches $ [] |origin/main
                    , |session |operation 1
                  upstream $ replay-update db
                    [] (app.util/to-any :repo/set-upstream)
                      app.util/to-any $ app.util/to-any-map $ {} (:upstream |owner/repo) (:host-kind :github) (:address |git@github.com:owner/repo.git)
                    , |session |operation 1
                  started $ replay-update db
                    [] (app.util/to-any :process/start)
                      app.util/to-any $ app.util/to-any-map $ {} (:pid 42) (:command |build)
                    , |session |operation 1
                  logged $ replay-update db
                    [] (app.util/to-any :process/log)
                      app.util/to-any $ app.util/to-any-map $ {} (:id |log) (:text "|完成") (:extra :preserved)
                    , |session |operation 1
                  tracked $ replay-update db
                    [] (app.util/to-any :session/track-footprint) (app.util/to-any |new) (app.util/to-any |other/repo)
                    , |session |operation 1
                  dropped $ replay-update db
                    [] (app.util/to-any :session/drop-footprint) (app.util/to-any |keep)
                    , |session |operation 1
                assert=
                  Some $ app.util/to-any $ assoc message :id (app.util/to-any |operation)
                  app.util/map-get-in added $ [] (app.util/to-any :sessions) (app.util/to-any |session) (app.util/to-any :messages) (app.util/to-any |operation)
                assert=
                  Some $ app.util/to-any 23
                  app.util/map-get-in branches $ [] (app.util/to-any :repo) (app.util/to-any :extra)
                assert=
                  Some $ app.util/to-any |owner/repo
                  app.util/map-get-in upstream $ [] (app.util/to-any :repo) (app.util/to-any :upstream)
                assert=
                  Some $ app.util/to-any |build
                  app.util/map-get-in started $ [] (app.util/to-any :process-status)
                    app.util/to-any $ Some 42
                assert=
                  Some $ app.util/to-any :preserved
                  app.util/map-get-in logged $ [] (app.util/to-any :logs) (app.util/to-any |log) (app.util/to-any :extra)
                assert=
                  Some $ app.util/to-any |other/repo
                  app.util/map-get-in tracked $ [] (app.util/to-any :footprints) (app.util/to-any |new)
                assert= None $ app.util/map-get-in dropped $ [] (app.util/to-any :footprints) (app.util/to-any |keep)
                assert=
                  Some $ app.util/to-any :stable
                  get added :untouched
                , &unit
              :tags $ #{} :migration :unit
            %{} 'TestEntry
              :name |open-operation-payloads-reject-incompatible-values-at-consumption
              :code $ quote $ let
                  db $ app.util/to-any-map $ {}
                    :sessions $ {} $ |session
                      app.util/to-any-map $ {} $ :messages ({})
                    :repo $ {}
                    :logs $ {}
                    :process-status $ {}
                    :footprints $ {}
                assert= db $ replay-update db
                  [] (app.util/to-any :process/log)
                    app.util/to-any $ app.util/to-any-map $ {} (:id 42) (:text "|  ")
                  , |session |operation 1
                , &unit
              :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.repo :as repo) (app.updater.process :as process) (app.schema :as schema)
            respo-message.updater :refer $ update-messages
    'app.updater.process $ %{} 'FileEntry
      :defs $ {}
        'clear-logs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear-logs (db op-time)
            let
                logs $ match (get db :logs)
                  (:some l) (app.util/as-any-map l)
                  (:none)
                    assert-type ({}) (Map app.util/DataVal app.util/DataVal)
                kept $ .filter-kv logs $ fn (id raw-log)
                  fn-type $ Fn app.util/DataVal app.util/DataVal $ -> Bool
                  let
                      log-map $ app.util/as-tag-map raw-log
                      t $ match (get log-map :time)
                        (:some v) (decode-map-as v 'Number)
                        (:none) 0
                    > t $ - op-time 600
              assoc db :logs $ app.util/to-any kept
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap Number (-> app.schema/DataMap)
        'finish $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn finish (db pid)
            let
                status-opt $ get db :process-status
                filtered $ .filter-map-kv
                  app.schema/read-process-status $ match status-opt
                    (:some s) s
                    (:none)
                      app.util/to-any $ {}
                  fn (key command)
                    fn-type $ Fn (Option Number) String $ ->
                      MapEntryDecision (Option Number) String
                    if (= pid key) (MapEntryDecision :drop) (MapEntryDecision :keep key command)
              assoc db :process-status $ app.util/to-any filtered
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap (Option Number) (-> app.schema/DataMap)
          :tests $ [] $ %{} 'TestEntry (:name |removes-only-the-selected-legacy-process-key)
            :code $ quote $ let
                db $ app.util/to-any-map $ {}
                  :process-status $ {}
                      Some 0
                      , |running
                    None |starting
                    (Some 42) |other
              assert=
                app.util/to-any-map $ {} $ :process-status
                  {} (None |starting)
                    (Some 42) |other
                finish db $ Some 0
              assert=
                app.util/to-any-map $ {} $ :process-status
                  {}
                      Some 0
                      , |running
                    (Some 42) |other
                finish db None
              assert= db $ finish db $ Some 99
              , &unit
            :tags $ #{} :migration :unit
        'log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log (db event)
            match event
              (:ignored _) db
              (:entry id _ _)
                app.util/map-assoc-in db
                  [] (app.util/to-any :logs) (app.util/to-any id)
                  app.util/to-any $ app.schema/process-log-to-wire event
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap app.schema/ProcessLog (-> app.schema/DataMap)
        'start $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn start (db pid command)
            app.util/map-assoc-in db
              [] (app.util/to-any :process-status) (app.util/to-any pid)
              app.util/to-any command
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap (Option Number) String (-> app.schema/DataMap)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.process
    'app.updater.repo $ %{} 'FileEntry
      :defs $ {}
        'set-current $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-current (db current)
            app.util/map-assoc-in db
              [] (app.util/to-any :repo) (app.util/to-any :current)
              app.util/to-any current
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap String (-> app.schema/DataMap)
        'set-repo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-repo (db op-data)
            let
                repo $ match (get db :repo)
                  (:some r) (app.util/as-tag-map r)
                  (:none)
                    assert-type ({}) app.schema/DataMap
                merged $ merge repo $ app.schema/branches-to-wire op-data
              assoc db :repo $ app.util/to-any merged
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap app.schema/Branches (-> app.schema/DataMap)
        'set-upstream $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-upstream (db origin)
            -> db
              app.util/map-assoc-in
                [] (app.util/to-any :repo) (app.util/to-any :upstream)
                app.util/to-any $ :upstream origin
              app.util/map-assoc-in
                [] (app.util/to-any :repo) (app.util/to-any :host-kind)
                app.util/to-any $ :host-kind origin
              app.util/map-assoc-in
                [] (app.util/to-any :repo) (app.util/to-any :address)
                app.util/to-any $ :address origin
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap app.schema/Origin (-> app.schema/DataMap)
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
              app.util/map-assoc-in db
                [] (app.util/to-any :sessions) (app.util/to-any sid) (app.util/to-any :router)
                app.util/to-any $ assoc op-data :name $ app.util/to-any name
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap app.schema/DataMap String (-> app.schema/DataMap)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'add-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-message (db op-data sid op-id)
            app.util/map-update-in db
              [] (app.util/to-any :sessions) (app.util/to-any sid) (app.util/to-any :messages)
              fn (messages)
                fn-type $ Fn (Option app.util/DataVal) (-> app.util/DataVal)
                let
                    cur $ match messages
                      (:some m) (app.util/as-any-map m)
                      (:none)
                        assert-type ({}) (Map app.util/DataVal app.util/DataVal)
                    msg $ assoc op-data :id $ app.util/to-any op-id
                  app.util/to-any $ assoc cur (app.util/to-any op-id) (app.util/to-any msg)
          :examples $ []
          :schema $ quote $ Fn schema/DataMap schema/DataMap String String (-> schema/DataMap)
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid)
            app.util/map-assoc-in db
              [] (app.util/to-any :sessions) (app.util/to-any sid)
              app.util/to-any $ assoc schema/session :id $ app.util/to-any sid
          :examples $ []
          :schema $ quote $ Fn schema/DataMap String (-> schema/DataMap)
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid)
            let
                sessions $ match (get db :sessions)
                  (:some s) (app.util/as-any-map s)
                  (:none)
                    assert-type ({}) (Map app.util/DataVal app.util/DataVal)
              assoc db :sessions $ app.util/to-any $ dissoc sessions (app.util/to-any sid)
          :examples $ []
          :schema $ quote $ Fn schema/DataMap String (-> schema/DataMap)
        'drop-footprint $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn drop-footprint (db dirpath)
            let
                paths $ match (get db :footprints)
                  (:some xs)
                    decode-map-as xs $ Map String String
                  (:none)
                    assert-type ({}) (Map String String)
              println |removing paths dirpath
              assoc db :footprints $ app.util/to-any $ dissoc paths dirpath
          :examples $ []
          :schema $ quote $ Fn schema/DataMap String (-> schema/DataMap) (:features :io)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db id sid)
            app.util/map-update-in db
              [] (app.util/to-any :sessions) (app.util/to-any sid) (app.util/to-any :messages)
              fn (messages)
                fn-type $ Fn (Option app.util/DataVal) (-> app.util/DataVal)
                let
                    cur $ match messages
                      (:some m) (app.util/as-any-map m)
                      (:none)
                        assert-type ({}) (Map app.util/DataVal app.util/DataVal)
                  app.util/to-any $ dissoc cur $ app.util/to-any id
          :examples $ []
          :schema $ quote $ Fn schema/DataMap String String (-> schema/DataMap)
        'track-footprint $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn track-footprint (db dirpath upstream)
            let
                paths $ match (get db :footprints)
                  (:some xs)
                    decode-map-as xs $ Map String String
                  (:none)
                    assert-type ({}) (Map String String)
              assoc db :footprints $ app.util/to-any $ assoc paths dirpath upstream
          :examples $ []
          :schema $ quote $ Fn schema/DataMap String String (-> schema/DataMap)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'find-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-user (db username)
            let
                users $ match (get db :users)
                  (:some u) (app.util/as-any-map u)
                  (:none)
                    assert-type ({}) (Map app.util/DataVal app.util/DataVal)
              loop
                  pairs $ .to-list $ to-pairs users
                match (destruct-list pairs)
                  (:none) None
                  (:some pair rest-pairs)
                    let[] (_k raw-user) pair $ let
                        user $ app.util/as-tag-map raw-user
                        name $ match (get user :name)
                          (:some n) (decode-map-as n 'String)
                          (:none) |
                      if (= username name) (Some user) (recur rest-pairs)
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap String
            -> $ Option app.schema/DataMap
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db credentials sid op-id)
            let[] (username password) credentials $ let
                maybe-user $ find-user db username
                session $ match
                  app.util/map-get-in db $ [] (app.util/to-any :sessions) (app.util/to-any sid)
                  (:some s) (app.util/as-tag-map s)
                  (:none)
                    app.util/to-any-map $ {} $ :user-id None
              match maybe-user
                (:some user)
                  let
                      pw $ match (get user :password)
                        (:some p) (decode-map-as p 'String)
                        (:none) |
                    if
                      = (password-digest password) pw
                      app.util/map-assoc-in db
                        [] (app.util/to-any :sessions) (app.util/to-any sid)
                        app.util/to-any $ assoc session :user-id $ app.util/to-any
                          decode-map-as
                            .unwrap $ get user :id
                            , 'String
                      session/add-message
                        app.util/map-assoc-in db
                          [] (app.util/to-any :sessions) (app.util/to-any sid)
                          app.util/to-any session
                        app.util/to-any-map $ {} $ :text (str "|Wrong password for " username)
                        , sid op-id
                (:none)
                  session/add-message
                    app.util/map-assoc-in db
                      [] (app.util/to-any :sessions) (app.util/to-any sid)
                      app.util/to-any session
                    app.util/to-any-map $ {} $ :text (str "|No user named: " username)
                    , sid op-id
          :examples $ []
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn app.schema/DataMap (List String) String String (-> app.schema/DataMap) (:features :js-ffi)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db sid)
            app.util/map-assoc-in db
              [] (app.util/to-any :sessions) (app.util/to-any sid) (app.util/to-any :user-id)
              app.util/to-any None
          :examples $ []
          :schema $ quote $ Fn app.schema/DataMap String (-> app.schema/DataMap)
        'password-digest $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn password-digest (password)
            (js-cast md5 (Fn String (-> String)))
              , password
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
                    app.util/to-any-map $ {} $ :text (str "|Name is taken: " username)
                    , sid op-id
                (:none)
                  -> db
                    app.util/map-assoc-in
                      [] (app.util/to-any :sessions) (app.util/to-any sid) (app.util/to-any :user-id)
                      app.util/to-any op-id
                    app.util/map-assoc-in
                      [] (app.util/to-any :users) (app.util/to-any op-id)
                      app.util/to-any $ app.util/to-any-map $ {} (:id op-id) (:name username) (:nickname username)
                        :password $ password-digest password
                        :avatar None
          :examples $ []
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn app.schema/DataMap (List String) String String (-> app.schema/DataMap) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require (|md5 :default md5) (app.updater.session :as session)
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'DataVal $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion DataVal Bool Number String Tag Symbol (Option app.util/DataVal) (List app.util/DataVal) (Set app.util/DataVal) (Map app.util/DataVal app.util/DataVal)
          :examples $ []
          :schema $ quote UnionDef
        'as-any-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn as-any-map (v)
            if (map? v)
              unsafe-coerce v $ Map app.util/DataVal app.util/DataVal
              assert-type ({}) (Map DataVal DataVal)
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Map DataVal DataVal
            :generics T
            :features :erased-cache
            :open :decode
        'as-nested-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn as-nested-map (v)
            if (map? v)
              unsafe-coerce v $ Map String $ Map Tag app.util/DataVal
              assert-type ({})
                Map String $ Map Tag DataVal
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Map String $ Map Tag DataVal
            :generics T
            :features :erased-cache
            :open :decode
        'as-states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn as-states (v)
            if (map? v) (unsafe-coerce v respo.schema/States)
              assert-type ({}) respo.schema/States
          :examples $ []
          :schema $ quote $ Fn T (-> respo.schema/States) (:generics T) (:features :erased-cache) (:open :decode)
        'as-tag-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn as-tag-map (v)
            if (map? v)
              unsafe-coerce v $ Map Tag app.util/DataVal
              assert-type ({}) (Map Tag DataVal)
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Map Tag DataVal
            :generics T
            :features :erased-cache
            :open :decode
        'edn->val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->val (node)
            match node
              (:nil) (to-any None)
              (:bool b) (to-any b)
              (:number n) (to-any n)
              (:string s) (to-any s)
              (:tag t)
                to-any $ to-tag t
              (:symbol s) (to-any s)
              (:list xs)
                to-any $ map xs edn->val
              (:set xs)
                to-any $ foldl xs (#{})
                  fn (acc x)
                    include acc $ edn->val x
              (:map entries)
                to-any $ foldl (to-pairs entries)
                  assert-type ({}) (Map DataVal DataVal)
                  fn (acc entry)
                    let[] (k v) entry $ assoc acc (edn->val k) (edn->val v)
              _ $ to-any None
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> DataVal) (:features :erased-cache) (:open :decode)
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
        'map-assoc-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn map-assoc-in (m path val)
            match (destruct-list path)
              (:none) m
              (:some k rest-ks)
                let
                    cur $ as-any-map m
                  if (empty? rest-ks)
                    unsafe-coerce (assoc cur k val) (Map Tag app.util/DataVal)
                    let
                        child $ match (get cur k)
                          (:some c)
                            match c
                              (Map child-m) (as-tag-map child-m)
                              _ $ assert-type ({}) (Map Tag DataVal)
                          (:none)
                            assert-type ({}) (Map Tag DataVal)
                        updated $ map-assoc-in child rest-ks val
                      unsafe-coerce
                        assoc cur k $ to-any updated
                        Map Tag app.util/DataVal
          :examples $ []
          :schema $ quote $ Fn (Map Tag DataVal) (List DataVal) DataVal
            -> $ Map Tag DataVal
            :features :erased-cache
            :open :decode
        'map-get-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn map-get-in (m path)
            loop
                cur $ to-any m
                ks path
              match (destruct-list ks)
                (:none) (Some cur)
                (:some k rest-ks)
                  match cur
                    (Map next-m)
                      match
                        get (as-any-map next-m) k
                        (:some next-val) (recur next-val rest-ks)
                        (:none) None
                    _ None
          :examples $ []
          :schema $ quote $ Fn T (List DataVal)
            -> $ Option DataVal
            :generics T
            :open :decode
        'map-update-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn map-update-in (m path f)
            let
                old-val $ map-get-in m path
              map-assoc-in m path $ f old-val
          :examples $ []
          :schema $ quote $ Fn (Map Tag DataVal) (List DataVal)
            Fn (Option DataVal) (-> DataVal)
            -> $ Map Tag DataVal
            :open :decode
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
        'to-any $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn to-any (x) (unsafe-coerce x app.util/DataVal)
          :examples $ []
          :schema $ quote $ Fn T (-> DataVal) (:generics T) (:features :erased-cache) (:open :decode)
        'to-any-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn to-any-map (m)
            unsafe-coerce m $ Map Tag app.util/DataVal
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Map Tag DataVal
            :generics V
            :features :erased-cache
            :open :decode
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
