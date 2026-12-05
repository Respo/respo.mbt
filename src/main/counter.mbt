///|
using @respo_node {
  type RespoNode,
  type RespoEvent,
  type DispatchFn,
  type RespoCommonError,
  text_node,
  div,
  input,
  button,
  static_style,
  span,
  respo_attrs,
}

///|
using @css {respo_style}

///|
#derive(Default, ToJson, FromJson)
struct CounterState {
  counted : Int32
}

///|
fn clamp_font_size(counted : Int32) -> UInt32 {
  let raw = counted + 16
  if raw < 12 {
    12U
  } else if raw > 44 {
    44U
  } else {
    raw.reinterpret_as_uint()
  }
}

///|
fn comp_counter(
  states : RespoStatesTree,
  global_counted : Int32,
) -> RespoNode[ActionOp, GlobalEvent] {
  let ((state : CounterState), cursor) = states.local_pair()
  let counted = state.counted
  div(
    class_name=@respo.ui_card,
    attrs=respo_attrs(data=Map([("comp", "counter")])),
    [
      div(class_name=style_section_title, ["State Tree Counter" |> text_node]),
      div(class_name=@respo.ui_row_wrap, [
        button(
          inner_text="+1 Increment",
          type_="button",
          class_name=@respo.ui_button_primary,
          on_click=(e, dispatch) => {
            if e is Click(original_event~, ..) {
              original_event.prevent_default()
            }
            dispatch.run(Increment)
            dispatch.update_state(cursor, state, fn(s) {
              { counted: s.counted + 1, }
            })
          },
        ),
        button(
          inner_text="-1 Decrement",
          type_="button",
          class_name=@respo.ui_button,
          on_click=(_e, dispatch) => {
            dispatch.run(Decrement)
            dispatch.update_state(cursor, state, fn(s) {
              { counted: s.counted - 1, }
            })
          },
        ),
        button(
          inner_text="+2 Inc Twice",
          type_="button",
          class_name=@respo.ui_button,
          on_click=(_e, dispatch) => {
            dispatch.run(IncTwice)
            dispatch.update_state(cursor, state, fn(s) {
              { counted: s.counted + 2, }
            })
          },
        ),
        button(
          inner_text="Reset Local",
          type_="button",
          class_name=@respo.ui_button_ghost,
          on_click=(_e, dispatch) => dispatch.empty_state(cursor),
        ),
      ]),
      div(style=respo_style(margin_top=14 |> Px), [
        text_node(
          "Local count: \{counted}",
          style=respo_style(
            color=Var("--respo-primary"),
            font_family=@respo.code_fonts,
            font_size=clamp_font_size(counted),
            font_weight="600",
          ),
        ),
      ]),
      div(
        class_name=@respo.ui_row_wrap,
        style=respo_style(margin_top=10 |> Px),
        [
          span(class_name=@respo.ui_badge, inner_text="Local: \{counted}", []),
          span(
            class_name=@respo.ui_badge,
            inner_text="Global: \{global_counted}",
            [],
          ),
        ],
      ),
    ],
  )
}
