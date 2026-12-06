///|
/// State for shortcut demo component
#derive(Default, ToJson, FromJson)
struct ShortcutDemoState {
  message : String
  triggered : Bool
}

///|
/// Component that demonstrates global keyboard shortcut listening.
/// Press Ctrl+K or Cmd+K to trigger the demo (won't fire when typing bare 'k').
fn comp_shortcut_demo(
  states : RespoStatesTree,
) -> RespoNode[ActionOp, GlobalEvent] {
  let ((state : ShortcutDemoState), cursor) = states.local_pair()
  let tree = div(class_name=@respo.ui_card, [
    div(class_name=style_section_title, ["Global Shortcut Demo" |> text_node]),
    div(
      class_name=if state.triggered {
        style_shortcut_message_active
      } else {
        style_shortcut_message_inactive
      },
      [
        if state.message == "" {
          "Press Ctrl+K (or Cmd+K on Mac) to trigger..." |> text_node
        } else {
          state.message |> text_node
        },
      ],
    ),
    div(class_name=style_shortcut_hint, [
      "Powered by RespoApp::render_loop_with_global and component-level global listeners."
      |> text_node,
    ]),
  ])
  @respo_node.RespoComponent::named(
    "shortcut-demo",
    tree,
    listeners=Some(fn(event : GlobalEvent, dispatch : DispatchFn[ActionOp]) {
      match event {
        KeyPress(key, ctrl, meta, original_event) =>
          if (ctrl || meta) && (key == "k" || key == "K") {
            original_event.prevent_default()
            dispatch.set_state(cursor, {
              message: "Shortcut triggered! (Ctrl/Cmd + \{key})",
              triggered: true,
            }) catch {
              e =>
                @dom_ffi.error_log(
                  "[shortcut-demo] Failed to update state: \{e}",
                )
            }
            let _ = @dom_ffi.set_timeout(
              fn() {
                dispatch.set_state(cursor, { message: "", triggered: false, }) catch {
                  _ => ()
                }
              },
              1500,
            )
          }
        _ => ()
      }
    }),
  ).to_node()
}

///|
let style_shortcut_message_active : String = static_style([
  (
    "&",
    respo_style(
      color=Var("--respo-success"),
      font_size=14,
      font_weight="500",
      padding=10 |> Px,
      background_color=Var("--respo-surface-subtle"),
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-success"),
      ),
      border_radius=6,
    ),
  ),
])

///|
let style_shortcut_message_inactive : String = static_style([
  (
    "&",
    respo_style(
      color=Var("--respo-text-muted"),
      font_size=14,
      padding=10 |> Px,
      background_color=Var("--respo-surface-subtle"),
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      border_radius=6,
    ),
  ),
])

///|
let style_shortcut_hint : String = static_style([
  (
    "&",
    respo_style(
      margin_top=8 |> Px,
      font_size=12,
      color=Var("--respo-text-muted"),
    ),
  ),
])
