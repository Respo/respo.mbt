///|
using @respo_node {type RespoIndexKey}

///|
#derive(Default, Eq, ToJson, FromJson)
struct TodolistState {
  hide_done : Bool
}

///|
fn comp_todolist(
  states : RespoStatesTree,
  tasks : @immut/vector.Vector[Task],
) -> RespoNode[ActionOp, GlobalEvent] {
  let ((state : TodolistState), cursor) = states.local_pair()
  let children : Array[(RespoIndexKey, RespoNode[ActionOp, GlobalEvent])] = []
  let mut done_count : Int32 = 0
  for task in tasks {
    if task.done {
      done_count += 1
    }
    if state.hide_done && task.done {
      continue
    }
    children.push(
      (RespoIndexKey(task.id), comp_task(states.pick(task.id), task)),
    )
  }
  div(class_name=@respo.ui_card, [
    div(
      class_name=@respo.ui_row_parted,
      style=respo_style(margin_bottom=12 |> Px),
      [
        div(class_name=@respo.ui_row_middle, style=respo_style(gap=8 |> Px), [
          span(
            class_name=style_section_title,
            style=respo_style(margin_bottom=0 |> Px),
            inner_text="Todo List",
            [],
          ),
          span(
            class_name=@respo.ui_badge,
            inner_text="\{done_count}/\{tasks.length()} done",
            [],
          ),
        ]),
        @respo.comp_switch(checked=state.hide_done, label="Hide completed", on_toggle=(
          next_val,
          dispatch,
        ) => dispatch.set_state(cursor, { hide_done: next_val, })),
      ],
    ),
    memo_comp_panel(states.pick("panel")),
    if children.is_empty() {
      div(
        style=respo_style(
          padding=20 |> Px,
          text_align=Center,
          color=Var("--respo-text-muted"),
        ),
        ["No tasks to display. Add one above!" |> text_node],
      )
    } else {
      @respo_node.div_listed(children)
    },
  ])
}
