///|
using @node {div, span, button, respo_attrs, input, textarea}

///|
let ui_global : String = @respo.ui_global

///|
let ui_center : String = @respo.ui_center

///|
let ui_column : String = @respo.ui_column

///|
let ui_fullscreen : String = @respo.ui_fullscreen

///|
let ui_button : String = @respo.ui_button

///|
let ui_button_primary : String = @respo.ui_button_primary

///|
/// The options for alert modal.
#derive(Default)
pub(all) struct AlertOptions {
  /// inline style for backdrop
  backdrop_style : @css.RespoStyle
  /// inline style for card
  card_style : @css.RespoStyle
  /// message of the alert modal, defaults to `Alert!`
  text : String?
  /// text on button
  button_text : String?
}

///|
fn[T, G] comp_alert_modal(
  options~ : AlertOptions,
  show~ : Bool,
  on_read~ : (@node.DispatchFn[T]) -> Unit,
  on_close~ : (@node.DispatchFn[T]) -> Unit,
) -> @node.RespoNode[T, G] {
  let effect_focus_data : EffectFocus = { show, }
  let effect_modal_fade_data : EffectModalFade = { show, }
  @node.RespoComponent::named(
    "alert-modal",
    effects=[effect_focus_data, effect_modal_fade_data],
    div(style=respo_style(position=Absolute), [
      if show {
        div(
          class_list=[ui_fullscreen, ui_center, css_backdrop],
          style=options.backdrop_style,
          on_click=(e, dispatch) => {
            if e is Click(original_event~, ..) {
              original_event.stop_propagation()
            }
            on_close(dispatch)
          },
          [
            div(
              class_list=[ui_column, ui_global, css_modal_card],
              style=options.card_style,
              on_click=(e, _dispatch) => {
                if e is Click(original_event~, ..) {
                  original_event.stop_propagation()
                }
              },
              [
                div(class_name=css_dialog_message, [
                  span(inner_text=options.text.unwrap_or("Alert!"), []),
                ]),
                div(class_name=css_dialog_footer, [
                  button(
                    inner_text=options.button_text.unwrap_or("OK"),
                    type_="button",
                    class_list=[ui_button_primary, button_name],
                    on_click=(_e, dispatch) => {
                      on_read(dispatch)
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
        span(
          attrs={
            let t = respo_attrs()
            t.set("data-name", "placeholder")
            t
          },
          [],
        )
      },
    ]),
  ).to_node()
}

///|
#derive(Default, ToJson, FromJson)
struct AlertPluginState {
  show : Bool
  text : String?
}

///|
/// Abstraction for Alert modal: displays a message until acknowledged.
pub(all) struct AlertPlugin[T] {
  state : AlertPluginState
  options : AlertOptions
  /// tracking content to display
  text : String?
  cursor : @node.RespoCursor[AlertPluginState]
  on_read : (@node.DispatchFn[T]) -> Unit
}

///|
pub fn[T : @node.RespoAction, G] AlertPlugin::render(
  self : AlertPlugin[T],
) -> @node.RespoNode[T, G] {
  let on_read = self.on_read
  let state = self.state
  let options : AlertOptions = {
    ..self.options,
    text: match state.text {
      Some(v) => Some(v)
      None => self.options.text
    },
  }
  comp_alert_modal(
    options~,
    show=self.state.show,
    on_read=fn(dispatch) {
      let st = state
      on_read(dispatch)
      dispatch.set_state(self.cursor, { show: false, text: st.text, }) catch {
        e => @dom_ffi.error_log("error: " + e.to_string())
      }
    },
    on_close=fn(dispatch) {
      let st = state
      dispatch.set_state(self.cursor, { show: false, text: st.text, }) catch {
        e => @dom_ffi.error_log("error: " + e.to_string())
      }
    },
  )
}

///|
pub fn[T : @node.RespoAction] AlertPlugin::show(
  self : AlertPlugin[T],
  dispatch : @node.DispatchFn[T],
  text : String?,
) -> Unit raise @node.RespoCommonError {
  dispatch.set_state(self.cursor, { show: true, text, })
}

///|
pub fn[T : @node.RespoAction] AlertPlugin::close(
  self : AlertPlugin[T],
  dispatch : @node.DispatchFn[T],
) -> Unit {
  dispatch.set_state(self.cursor, { show: false, text: self.text, }) catch {
    e => @dom_ffi.error_log("error: " + e.to_string())
  }
}

///|
pub fn[T] AlertPlugin::new(
  states : RespoStatesTree,
  options : AlertOptions,
  on_read : (@node.DispatchFn[T]) -> Unit,
) -> AlertPlugin[T] {
  {
    state: states.cast_branch(),
    options,
    text: None,
    cursor: states.path(),
    on_read,
  }
}
