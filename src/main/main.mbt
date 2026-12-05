///|
using @respo_node {contained_static_style}

///|
let app_store_key : String = "demo_respo_store"

///|
fn view(
  store : Store,
) -> RespoNode[ActionOp, GlobalEvent] raise RespoCommonError {
  let states = store.get_states()
  let ctx = @respo.RespoContext::empty().provide(
    @respo.theme_context_key,
    store.theme,
  )
  let is_dark = store.theme == @respo.Dark
  div(class_list=[@respo.ui_global, @respo.preset, style_page], [
    div(class_name=style_container, [
      @respo_node.header(class_name=style_header, [
        div([
          @respo_node.h1(
            style=respo_style(margin=0 |> Px, font_size=22, font_weight="700"),
            ["Respo.mbt Showcase" |> text_node],
          ),
          div(
            style=respo_style(font_size=13, color=Var("--respo-text-muted")),
            [
              "Immutable state-tree VDOM • Static CSS-in-JS • MoonBit 1.0"
              |> text_node,
            ],
          ),
        ]),
        @respo.comp_switch(
          checked=is_dark,
          label=if is_dark { "Dark Mode" } else { "Light Mode" },
          on_toggle=(_next, dispatch) => dispatch.run(ToggleTheme),
        ),
      ]),
      @respo.comp_tabs(states.pick("main-tabs"), [
        {
          key: "overview",
          label: "Counter & Todos",
          render: fn() {
            div(class_name=@respo.ui_column, style=respo_style(gap=16 |> Px), [
              comp_counter(states.pick("counter"), store.counted),
              comp_todolist(states.pick("todolist"), store.tasks),
            ])
          },
        },
        {
          key: "dialogs",
          label: "Dialogs & Shortcuts",
          render: () => {
            div(class_name=@respo.ui_column, style=respo_style(gap=16 |> Px), [
              comp_plugins_demo(states.pick("plugins-demo")),
              comp_shortcut_demo(states.pick("shortcut-demo")),
            ])
          },
        },
        {
          key: "forms",
          label: "Forms & Error Boundary",
          render: fn() {
            div(class_name=@respo.ui_column, style=respo_style(gap=16 |> Px), [
              comp_form_showcase(states.pick("form-demo"), ctx),
              comp_error_boundary_demo(states.pick("error-demo")),
            ])
          },
        },
        {
          key: "css",
          label: "Static CSS Inspector",
          render: fn() { comp_static_css_inspector() },
        },
      ]),
    ]),
  ])
}

///|
fn main {
  let window = @dom_ffi.window()
  let mount_target = window
    .document()
    .query_selector(".app")
    .unwrap()
    .reinterpret_as_node()
  let initial_store : Store = @respo.try_load_storage(app_store_key)
  @respo.apply_theme_to_document(initial_store.theme)
  let app : @respo.RespoApp[Store] = {
    store: Ref(initial_store),
    mount_target,
    storage_key: app_store_key,
  }
  app.backup_model_beforeunload()
  let action_dispatch = fn(op : ActionOp) raise RespoCommonError {
    if false {
      raise RespoCommonError("unreachable")
    }
    app.store.val = app.store.val.update(op)
    @respo.mark_need_rerender()
  }
  let dispatch_global = app.render_loop_with_global(
    () => view(app.store.val),
    action_dispatch,
  )
  add_keydown_listener(window.document(), fn(event) {
    let key = event.key()
    let ctrl = event.ctrl_key()
    let meta = event.meta_key()
    if (ctrl || meta) && (key == "k" || key == "K") {
      event.prevent_default()
    }
    dispatch_global(KeyPress(key, ctrl, meta))
  })
}

///|
/// Add keyboard event listener to Document
pub extern "js" fn add_keydown_listener(
  doc : @dom_ffi.Document,
  f : (@dom_ffi.KeyboardEvent) -> Unit,
) -> Unit =
  #| (doc, f) => { doc.addEventListener('keydown', f) }

///|
let style_page : String = static_style([
  (
    "&",
    respo_style(
      min_height=100 |> Vh,
      background_color=Var("--respo-bg"),
      color=Var("--respo-text"),
      padding=24 |> Px,
    ),
  ),
])

///|
let style_container : String = contained_static_style([
  (
    None,
    "&",
    respo_style(
      max_width=860 |> Px,
      margin_left=Auto,
      margin_right=Auto,
      display=Flex,
      flex_direction=Column,
      gap=18 |> Px,
    ),
  ),
  (
    Some("@media only screen and (max-width: 600px)"),
    "&",
    respo_style(gap=12 |> Px),
  ),
])

///|
let style_header : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=SpaceBetween,
      align_items=Center,
      flex_wrap=Wrap,
      gap=12 |> Px,
      padding_bottom=12 |> Px,
      border_bottom=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
    ),
  ),
])

///|
let style_section_title : String = static_style([
  (
    "&",
    respo_style(
      font_size=16,
      font_weight="600",
      margin_bottom=12 |> Px,
      color=Var("--respo-text"),
    ),
  ),
])
