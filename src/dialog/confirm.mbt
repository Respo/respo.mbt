///|
using @respo {type RespoStatesTree}

///|
using @node {text_node}

///|
let confirm_next_tasks : Map[String, () -> Unit] = Map([])

///|
fn confirm_cursor_key(cursor : @node.RespoCursor[ConfirmPluginState]) -> String {
  cursor.cursor.join("/")
}

///|
/// Options for confirm dialog.
#derive(Default)
pub(all) struct ConfirmOptions {
  /// inline style for backdrop
  backdrop_style : @css.RespoStyle
  /// inline style for card
  card_style : @css.RespoStyle
  /// message to display
  text : String?
  /// text on confirm button
  button_text : String?
}

///|
let button_name : String = "dialog-button"

///|
fn[T, G] comp_confirm_modal(
  options : ConfirmOptions,
  show : Bool,
  on_confirm~ : (@node.DispatchFn[T]) -> Unit,
  on_close~ : (@node.DispatchFn[T]) -> Unit,
) -> @node.RespoNode[T, G] {
  let effect_focus_data : EffectFocus = { show, }
  let effect_modal_fade_data : EffectModalFade = { show, }
  @node.RespoComponent::named(
    "confirm-modal",
    div(style=respo_style(position=Absolute), [
      if show {
        div(
          class_list=[ui_fullscreen, ui_center, css_backdrop],
          style=options.backdrop_style,
          on_click=fn(e, dispatch) {
            if e is Click(original_event~, ..) {
              original_event.stop_propagation()
            }
            on_close(dispatch)
          },
          [
            div(
              class_list=[ui_column, ui_global, css_modal_card],
              style=options.card_style,
              on_click=fn(e, _dispatch) {
                if e is Click(original_event~, ..) {
                  original_event.stop_propagation()
                }
              },
              [
                div(class_name=css_dialog_message, [
                  options.text.unwrap_or("Are you sure you want to continue?")
                  |> text_node,
                ]),
                div(class_name=css_dialog_footer, [
                  button(
                    inner_text="Cancel",
                    type_="button",
                    class_name=ui_button,
                    on_click=fn(_e, dispatch) { on_close(dispatch) },
                  ),
                  button(
                    inner_text=options.button_text.unwrap_or("Confirm"),
                    type_="button",
                    class_list=[ui_button_primary, button_name],
                    on_click=fn(_e, dispatch) {
                      on_confirm(dispatch)
                      on_close(dispatch)
                    },
                  ),
                ]),
              ],
            ),
            comp_esc_listener(show, on_close~),
          ],
        )
      } else {
        span([])
      },
    ]),
    effects=[effect_focus_data, effect_modal_fade_data],
  ).to_node()
}

///|
#derive(Default, ToJson, FromJson)
struct ConfirmPluginState {
  show : Bool
  text : String?
}

///|
/// Popup a confirmation dialog; confirms to process next task.
pub(all) struct ConfirmPlugin[T] {
  state : ConfirmPluginState
  options : ConfirmOptions
  /// tracking content to display
  text : String?
  cursor : @node.RespoCursor[ConfirmPluginState]
  on_confirm : (@node.DispatchFn[T]) -> Unit
}

///|
pub fn[T : @node.RespoAction, G] ConfirmPlugin::render(
  self : ConfirmPlugin[T],
) -> @node.RespoNode[T, G] {
  let on_confirm = self.on_confirm
  let task_key = confirm_cursor_key(self.cursor)
  comp_confirm_modal(
    self.options,
    self.state.show,
    on_confirm=fn(dispatch) {
      on_confirm(dispatch)
      if confirm_next_tasks.get(task_key) is Some(task) {
        confirm_next_tasks.remove(task_key)
        task()
      }
      dispatch.set_state(self.cursor, { show: false, text: self.state.text, }) catch {
        e => @dom_ffi.error_log("error: \{e}")
      }
    },
    on_close=fn(dispatch) {
      confirm_next_tasks.remove(task_key)
      dispatch.set_state(self.cursor, { show: false, text: self.state.text, }) catch {
        e => @dom_ffi.error_log("error: \{e}")
      }
    },
  )
}

///|
pub fn[T : @node.RespoAction] ConfirmPlugin::show(
  self : ConfirmPlugin[T],
  dispatch : @node.DispatchFn[T],
  next_task : () -> Unit,
) -> Unit raise @node.RespoCommonError {
  confirm_next_tasks.set(confirm_cursor_key(self.cursor), next_task)
  dispatch.set_state(self.cursor, { show: true, text: self.state.text, })
}

///|
pub fn[T] ConfirmPlugin::new(
  states : RespoStatesTree,
  options : ConfirmOptions,
  on_confirm : (@node.DispatchFn[T]) -> Unit,
) -> ConfirmPlugin[T] {
  {
    state: states.cast_branch(),
    options,
    text: None,
    cursor: states.path(),
    on_confirm,
  }
}
