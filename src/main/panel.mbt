///|
using @respo {type RespoStatesTree}

///|
using @respo_node {type RespoComponent, trait RespoEffect}

///|
#derive(Default, ToJson, FromJson)
struct PanelState {
  content : String
}

///|
#derive(Default, Eq, ToJson, FromJson)
struct PanelMount {}

///|
impl RespoEffect for PanelMount with fn before_update(_self, _el) {
  @respo.debug_log("panel before update")
}

///|
impl RespoEffect for PanelMount with fn updated(_self, _el) {
  @respo.debug_log("panel updated")
}

///|
extern "js" fn random_id() -> String =
  #| () => Math.random().toString(36).slice(2)

///|
fn comp_panel(states : RespoStatesTree) -> RespoNode[ActionOp, GlobalEvent] {
  let ((state : PanelState), cursor) = states.local_pair()
  let trimmed = state.content.trim(char_set=" ").to_owned()
  let on_input = fn(
    e : RespoEvent,
    dispatch : DispatchFn[ActionOp],
  ) -> Unit raise RespoCommonError {
    if e is Input(value~, ..) {
      dispatch.set_state(cursor, { content: value, })
    }
  }
  let submit_task = fn(
    dispatch : DispatchFn[ActionOp],
  ) -> Unit raise RespoCommonError {
    let text = state.content.trim(char_set=" ").to_owned()
    if !text.is_empty() {
      dispatch.run(AddTask(random_id(), text))
      dispatch.set_state(cursor, { content: "", })
    }
  }
  let effect_panel_mount_data : PanelMount = Default::default()
  RespoComponent::named(
    "panel",
    effects=[effect_panel_mount_data],
    div(class_name=@respo.ui_row_middle, style=respo_style(gap=8 |> Px), [
      input(
        class_name=@respo.ui_input,
        style=respo_style(flex=1),
        placeholder="Add a new task and press Enter...",
        value=state.content,
        on_input~,
        on_keydown=(e, dispatch) => {
          if e is Keyboard(key~, original_event~, ..) && key == "Enter" {
            original_event.prevent_default()
            submit_task(dispatch)
          }
        },
      ),
      button(
        class_name=@respo.ui_button_primary,
        type_="button",
        inner_text="Add Task",
        disabled=trimmed.is_empty(),
        on_click=(_e, dispatch) => submit_task(dispatch),
      ),
    ]),
  ).to_node()
}

///|
let memo_comp_panel : (RespoStatesTree) -> RespoNode[ActionOp, GlobalEvent] = @respo.memo_once1(
  comp_panel,
)
