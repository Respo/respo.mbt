///|
let prompt_next_tasks : Map[String, (String) -> Unit] = Map([])

///|
fn prompt_cursor_key(cursor : @node.RespoCursor[PromptPluginState]) -> String {
  cursor.cursor.join("/")
}

///|
extern "js" fn keyboard_event_target_value(
  e : @dom_ffi.KeyboardEvent,
  fallback : String,
) -> String =
  #| (e, fallback) => (e && e.target && typeof e.target.value === 'string') ? e.target.value : fallback

///|
/// Options for prompt dialog.
#derive(Default)
pub(all) struct PromptOptions {
  /// inline style for backdrop
  backdrop_style : @css.RespoStyle
  /// inline style for card
  card_style : @css.RespoStyle
  /// hint to display, defaults `Input your text:`
  text : String?
  /// text on button
  button_text : String?
  /// initial value of input
  initial_value : String?
  /// textarea when true, single-line input when false
  multilines : Bool
  /// inline style for input box
  input_style : @css.RespoStyle
  /// a validation function to check input
  validator : PromptValidator?
}

///|
pub(all) struct PromptValidator((String) -> Result[Unit, String])

///|
pub impl Show for PromptValidator with fn output(_self, logger) {
  logger.write_string("(PromptValidator)")
}

///|
pub fn PromptValidator::new(
  f : (String) -> Result[Unit, String],
) -> PromptValidator {
  f
}

///|
fn PromptValidator::run(
  self : PromptValidator,
  value : String,
) -> Result[Unit, String] {
  let f = self.0
  f(value)
}

///|
#derive(Default, ToJson, FromJson)
priv struct InputState {
  draft : String
  error : String?
}

///|
fn[T : @node.RespoAction, G] comp_prompt_modal(
  states~ : RespoStatesTree,
  options~ : PromptOptions,
  show~ : Bool,
  on_submit~ : (String, @node.DispatchFn[T]) -> Unit raise @node.RespoCommonError,
  on_close~ : (@node.DispatchFn[T]) -> Unit,
) -> @node.RespoNode[T, G] {
  let ((state : InputState), cursor) = states.local_pair_with(fn() {
    { draft: options.initial_value.unwrap_or(""), error: None, }
  })
  let on_text_input = fn(
    e : @node.RespoEvent,
    dispatch : @node.DispatchFn[T],
  ) -> Unit raise @node.RespoCommonError {
    if e is Input(value~, ..) {
      dispatch.set_state(cursor, { draft: value, error: None, })
    }
  }
  let check_submit = fn(
    text : String,
    dispatch : @node.DispatchFn[T],
  ) -> Unit raise @node.RespoCommonError {
    match options.validator {
      Some(validator) =>
        match validator.run(text) {
          Ok(_) => {
            on_submit(text, dispatch)
            on_close(dispatch)
            dispatch.empty_state(cursor)
          }
          Err(message) =>
            dispatch.set_state(cursor, { draft: text, error: Some(message), })
        }
      None => {
        on_submit(text, dispatch)
        on_close(dispatch)
        dispatch.empty_state(cursor)
      }
    }
  }
  let on_input_keydown = fn(
    e : @node.RespoEvent,
    dispatch : @node.DispatchFn[T],
  ) -> Unit raise @node.RespoCommonError {
    if e is Keyboard(key~, key_code~, ctrl_key~, meta_key~, original_event~, ..) {
      let should_submit = if options.multilines {
        key == "Enter" && (ctrl_key || meta_key)
      } else {
        key == "Enter"
      }
      // Ignore Enter used to confirm IME composition (keyCode 229)
      if should_submit && key_code != 229U {
        original_event.prevent_default()
        let live_value = keyboard_event_target_value(
          original_event,
          state.draft,
        )
        check_submit(live_value, dispatch)
      }
    }
  }
  let handle_cancel = fn(dispatch : @node.DispatchFn[T]) -> Unit {
    on_close(dispatch)
    dispatch.empty_state(cursor) catch {
      e => @dom_ffi.error_log("prompt cancel reset error: " + e.to_string())
    }
  }
  let effect_modal_fade_data : EffectModalFade = { show, }
  let effect_focus_input = @node.effect_auto_focus(
    selector="input, textarea",
    active=show,
  )
  @node.RespoComponent::named(
    "prompt-modal",
    effects=[effect_modal_fade_data],
    effect_boxes=[effect_focus_input],
    div(style=respo_style(position=Absolute), [
      if show {
        div(
          class_list=[ui_fullscreen, ui_center, css_backdrop],
          style=options.backdrop_style,
          on_click=(e, dispatch) => {
            if e is Click(original_event~, ..) {
              original_event.stop_propagation()
            }
            handle_cancel(dispatch)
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
                  options.text.unwrap_or("Input your text:") |> text_node,
                ]),
                div(style=respo_style(margin_top=10 |> Px), [
                  if options.multilines {
                    textarea(
                      value=state.draft,
                      placeholder="Enter text... (Cmd/Ctrl+Enter to submit)",
                      class_name=@respo.ui_textarea,
                      style=respo_style(width=100 |> Percent).merge(
                        options.input_style,
                      ),
                      on_input=on_text_input,
                      on_keydown=on_input_keydown,
                    )
                  } else {
                    input(
                      value=state.draft,
                      placeholder="Enter text...",
                      class_name=@respo.ui_input,
                      style=respo_style(width=100 |> Percent).merge(
                        options.input_style,
                      ),
                      on_input=on_text_input,
                      on_keydown=on_input_keydown,
                    )
                  },
                  match state.error {
                    Some(message) =>
                      div(
                        class_name=css_error,
                        attrs=respo_attrs(inner_text=message),
                        [],
                      )
                    None => span([])
                  },
                ]),
                div(class_name=css_dialog_footer, [
                  button(
                    inner_text="Cancel",
                    type_="button",
                    class_name=ui_button,
                    on_click=(_e, dispatch) => handle_cancel(dispatch),
                  ),
                  button(
                    inner_text=options.button_text.unwrap_or("Submit"),
                    type_="button",
                    class_list=[ui_button_primary, button_name],
                    on_click=(_e, dispatch) => {
                      check_submit(state.draft, dispatch)
                    },
                  ),
                ]),
              ],
            ),
            comp_esc_listener(show, on_close=handle_cancel),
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
struct PromptPluginState {
  show : Bool
  text : String?
}

///|
/// A dialog for prompt: requests user input (single-line or multiline) with optional validation.
pub(all) struct PromptPlugin[T] {
  states : RespoStatesTree
  state : PromptPluginState
  options : PromptOptions
  /// tracking content to display
  text : String?
  cursor : @node.RespoCursor[PromptPluginState]
  on_submit : (String, @node.DispatchFn[T]) -> Unit raise @node.RespoCommonError
}

///|
pub fn[T : @node.RespoAction, G] PromptPlugin::render(
  self : PromptPlugin[T],
) -> @node.RespoNode[T, G] {
  let on_submit = self.on_submit
  let task_key = prompt_cursor_key(self.cursor)
  comp_prompt_modal(
    states=self.states.pick("plugin"),
    options=self.options,
    show=self.state.show,
    on_submit=(content, dispatch) => {
      on_submit(content, dispatch)
      if prompt_next_tasks.get(task_key) is Some(task) {
        prompt_next_tasks.remove(task_key)
        task(content)
      }
      dispatch.set_state(self.cursor, { show: false, text: self.state.text, })
    },
    on_close=fn(dispatch) -> Unit {
      prompt_next_tasks.remove(task_key)
      let s : PromptPluginState = { show: false, text: self.state.text, }
      dispatch.set_state(self.cursor, s) catch {
        e => @dom_ffi.error_log("error: " + e.to_string())
      }
    },
  )
}

///|
pub fn[T : @node.RespoAction] PromptPlugin::show(
  self : PromptPlugin[T],
  dispatch : @node.DispatchFn[T],
  next_task : (String) -> Unit,
) -> Unit raise @node.RespoCommonError {
  prompt_next_tasks.set(prompt_cursor_key(self.cursor), next_task)
  dispatch.set_state(self.cursor, { show: true, text: self.state.text, })
}

///|
pub fn[T : @node.RespoAction] PromptPlugin::close(
  self : PromptPlugin[T],
  dispatch : @node.DispatchFn[T],
) -> Unit raise @node.RespoCommonError {
  prompt_next_tasks.remove(prompt_cursor_key(self.cursor))
  dispatch.set_state(self.cursor, { show: false, text: self.text, })
}

///|
pub fn[T] PromptPlugin::new(
  states : RespoStatesTree,
  options : PromptOptions,
  on_submit : (String, @node.DispatchFn[T]) -> Unit raise @node.RespoCommonError,
) -> PromptPlugin[T] {
  {
    states,
    state: states.cast_branch(),
    options,
    text: None,
    cursor: states.path(),
    on_submit,
  }
}

///|
let css_error : String = static_style([
  (
    "&",
    respo_style(color=Var("--respo-danger"), font_size=13, margin_top=6 |> Px),
  ),
])
