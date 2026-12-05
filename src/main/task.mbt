///|
#derive(Hash, Eq, ToJson, FromJson, Default)
struct TaskState {
  draft : String
  internel : @respo.StateRef[String]
}

///|
#derive(Hash, Eq, Default, ToJson, FromJson)
struct TaskUpdateEffect {
  task : Task
}

///|
impl RespoEffect for TaskUpdateEffect with fn updated(_self, _el) {
  @respo.debug_log("task updated")
}

///|
fn comp_task(
  states : RespoStatesTree,
  task : Task,
) -> RespoNode[ActionOp, GlobalEvent] {
  let task_id = task.id
  let ((state : TaskState), cursor) = states.local_pair()
  let on_toggle = fn(
    _e : RespoEvent,
    dispatch : DispatchFn[ActionOp],
  ) -> Unit raise RespoCommonError {
    dispatch.run(ToggleTask(task_id))
  }
  let on_input = fn(
    e : RespoEvent,
    dispatch : DispatchFn[ActionOp],
  ) -> Unit raise RespoCommonError {
    if e is Input(value~, ..) {
      dispatch.set_state(cursor, {
        draft: value,
        internel: @respo.StateRef::new(""),
      })
    }
  }
  let tid = task_id
  let on_remove = fn(
    _e : RespoEvent,
    dispatch : DispatchFn[ActionOp],
  ) -> Unit raise RespoCommonError {
    dispatch.run(RemoveTask(tid))
  }
  let on_update = fn(
    dispatch : DispatchFn[ActionOp],
  ) -> Unit raise RespoCommonError {
    let trimmed = state.draft.trim(char_set=" ").to_owned()
    if !trimmed.is_empty() {
      dispatch.run(UpdateTask(tid, trimmed))
      dispatch.empty_state(cursor)
    }
  }
  let effect_state : TaskUpdateEffect = { task, }
  RespoComponent::named(
    "task",
    effects=[effect_state],
    div(class_list=[@respo.ui_row_middle, style_task_container], [
      @respo_node.checkbox(
        checked=task.done,
        on_change=on_toggle,
        style=respo_style(width=18 |> Px, height=18 |> Px, cursor=Pointer),
      ),
      div(
        class_name=style_task_text,
        style=if task.done {
          respo_style(
            text_decoration=LineThrough,
            color=Var("--respo-text-muted"),
          )
        } else {
          respo_style(text_decoration=None, color=Var("--respo-text"))
        },
        attrs=respo_attrs(inner_text=task.content),
        [],
      ),
      input(
        class_name=@respo.ui_input,
        value=state.draft,
        placeholder="Rename task...",
        on_input~,
        on_keydown=(e, dispatch) => {
          if e is Keyboard(key~, original_event~, ..) && key == "Enter" {
            original_event.prevent_default()
            on_update(dispatch)
          }
        },
      ),
      button(
        inner_text="Update",
        type_="button",
        class_name=@respo.ui_button,
        disabled=state.draft.trim(char_set=" ").to_owned().is_empty(),
        on_click=(_e, dispatch) => on_update(dispatch),
      ),
      button(
        inner_text="×",
        type_="button",
        class_name=style_remove_button,
        attrs=Map([("aria-label", "Remove task")]),
        on_click=on_remove,
      ),
    ]),
  ).to_node()
}

///|
let style_task_container : String = static_style([
  (
    "&",
    respo_style(
      gap=10 |> Px,
      padding=10 |> Px,
      margin_top=8 |> Px,
      border_radius=8,
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      background_color=Var("--respo-surface-subtle"),
    ),
  ),
])

///|
let style_task_text : String = static_style([
  ("&", respo_style(flex=1, font_size=14, word_break=BreakWord)),
])

///|
let style_remove_button : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      justify_content=Center,
      width=28 |> Px,
      height=28 |> Px,
      border_radius=6,
      border=@css.CssBorder::new(width=0, style=Solid, color=Transparent),
      background_color=Transparent,
      color=Var("--respo-text-muted"),
      font_size=18,
      cursor=Pointer,
      padding=0 |> Px,
      transition="background-color 150ms ease, color 150ms ease",
    ),
  ),
  (
    "&:hover",
    respo_style(
      color=Var("--respo-danger"),
      background_color=Var("--respo-surface"),
    ),
  ),
])
