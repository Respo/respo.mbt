///|
/// Visual tone for `ToastPlugin`.
#derive(Eq, ToJson, FromJson)
pub(all) enum ToastTone {
  Info
  Success
  Warning
  Error
}

///|
pub impl Default for ToastTone with fn default() -> ToastTone {
  Info
}

///|
/// Options for `ToastPlugin`.
pub(all) struct ToastOptions {
  duration_ms : UInt32
}

///|
pub impl Default for ToastOptions with fn default() -> ToastOptions {
  { duration_ms: 3000U, }
}

///|
#derive(Default, ToJson, FromJson)
struct ToastPluginState {
  show : Bool
  message : String
  tone : ToastTone
}

///|
let active_toast_timers : Map[String, Int32] = Map([])

///|
fn toast_cursor_key(cursor : @node.RespoCursor[ToastPluginState]) -> String {
  cursor.cursor.join("/")
}

///|
/// State-tree backed floating toast notification plugin.
pub(all) struct ToastPlugin {
  state : ToastPluginState
  options : ToastOptions
  cursor : @node.RespoCursor[ToastPluginState]
}

///|
pub fn ToastPlugin::new(
  states : RespoStatesTree,
  options~ : ToastOptions = Default::default(),
) -> ToastPlugin {
  { state: states.cast_branch(), options, cursor: states.path(), }
}

///|
pub fn[T : @node.RespoAction] ToastPlugin::show(
  self : ToastPlugin,
  dispatch : @node.DispatchFn[T],
  message : String,
  tone~ : ToastTone = Info,
) -> Unit raise @node.RespoCommonError {
  let timer_key = toast_cursor_key(self.cursor)
  if active_toast_timers.get(timer_key) is Some(tid) {
    @dom_ffi.clear_timeout(tid)
    active_toast_timers.remove(timer_key)
  }
  dispatch.set_state(self.cursor, { show: true, message, tone, })
  if self.options.duration_ms > 0U {
    let cursor = self.cursor
    let tid = @dom_ffi.set_timeout(
      fn() {
        active_toast_timers.remove(timer_key)
        dispatch.set_state(cursor, { show: false, message, tone, }) catch {
          e => @dom_ffi.error_log("toast auto-close: " + e.to_string())
        }
      },
      self.options.duration_ms,
    )
    active_toast_timers.set(timer_key, tid)
  }
}

///|
pub fn[T : @node.RespoAction] ToastPlugin::close(
  self : ToastPlugin,
  dispatch : @node.DispatchFn[T],
) -> Unit raise @node.RespoCommonError {
  let timer_key = toast_cursor_key(self.cursor)
  if active_toast_timers.get(timer_key) is Some(tid) {
    @dom_ffi.clear_timeout(tid)
    active_toast_timers.remove(timer_key)
  }
  dispatch.set_state(self.cursor, { ..self.state, show: false, })
}

///|
pub fn[T : @node.RespoAction, G] ToastPlugin::render(
  self : ToastPlugin,
) -> @node.RespoNode[T, G] {
  if !self.state.show {
    return @node.empty_node()
  }
  let tone_class = match self.state.tone {
    Info => css_toast_info
    Success => css_toast_success
    Warning => css_toast_warning
    Error => css_toast_error
  }
  div(class_list=[ui_global, css_toast_container], [
    div(
      class_list=[css_toast_card, tone_class],
      attrs=Map([("role", "status")]),
      [
        span(inner_text=self.state.message, []),
        button(
          inner_text="×",
          type_="button",
          class_name=css_dialog_close_btn,
          attrs=Map([("aria-label", "Dismiss")]),
          on_click=(_e, dispatch) => self.close(dispatch),
        ),
      ],
    ),
  ])
}

///|
let toast_slide_in : String = @node.static_keyframes("respo_toast_slide_in", [
  ("from", respo_style(opacity=0.0, transform=TranslateY(12))),
  ("to", respo_style(opacity=1.0, transform=TranslateY(0))),
])

///|
let css_toast_container : String = static_style([
  (
    "&",
    respo_style(
      position=Fixed,
      bottom=24 |> Px,
      right=24 |> Px,
      z_index=1100,
      max_width=380 |> Px,
    ),
  ),
])

///|
let css_toast_card : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      align_items=Center,
      justify_content=SpaceBetween,
      gap=12 |> Px,
      background_color=Var("--respo-surface"),
      color=Var("--respo-text"),
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      border_left=@css.CssBorder::new(
        width=4,
        style=Solid,
        color=Var("--respo-primary"),
      ),
      border_radius=8,
      padding_top=10 |> Px,
      padding_right=12 |> Px,
      padding_bottom=10 |> Px,
      padding_left=14 |> Px,
      box_shadow="var(--respo-shadow-lg)",
      animation_name=toast_slide_in,
      animation_duration=Ms(180),
      animation_fill_mode=Forwards,
    ),
  ),
])

///|
let css_toast_info : String = static_style([
  ("&", respo_style(border_left_color=Var("--respo-primary"))),
])

///|
let css_toast_success : String = static_style([
  ("&", respo_style(border_left_color=Var("--respo-success"))),
])

///|
let css_toast_warning : String = static_style([
  ("&", respo_style(border_left_color=Var("--respo-warning"))),
])

///|
let css_toast_error : String = static_style([
  ("&", respo_style(border_left_color=Var("--respo-danger"))),
])
