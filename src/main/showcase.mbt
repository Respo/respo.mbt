///|
#derive(Default, Eq, ToJson, FromJson)
struct FormDemoState {
  role : String
  newsletter : Bool
  notifications : Bool
  submitted_summary : String
}

///|
fn comp_form_showcase(
  states : RespoStatesTree,
  ctx : @respo.RespoContext,
) -> RespoNode[ActionOp, GlobalEvent] {
  let ((state : FormDemoState), cursor) = states.local_pair_with(fn() {
    {
      role: "developer",
      newsletter: true,
      notifications: false,
      submitted_summary: "",
    }
  })
  let latest_state : Ref[FormDemoState] = Ref(state)
  let current_theme = ctx.read(@respo.theme_context_key)
  div(class_name=@respo.ui_card, [
    div(class_name=style_section_title, [
      "Form Controls, Context & Progress" |> text_node,
    ]),
    @respo_node.form(
      on_submit=(e, dispatch) => {
        if e is Submit(original_event~) {
          original_event.prevent_default()
        }
        let s = latest_state.val
        let next : FormDemoState = {
          ..s,
          submitted_summary: "Role=\{s.role}, Newsletter=\{s.newsletter}, Alerts=\{s.notifications}, Theme=\{current_theme}",
        }
        latest_state.val = next
        dispatch.set_state(cursor, next)
      },
      [
        div(class_name=@respo.ui_column, style=respo_style(gap=12 |> Px), [
          div(
            class_name=@respo.ui_row_middle,
            style=respo_style(gap=10 |> Px),
            [
              @respo_node.label(
                html_for="demo-role-select",
                inner_text="Role:",
                [],
              ),
              @respo_node.select(
                id="demo-role-select",
                class_name=@respo.ui_select,
                value=state.role,
                on_change=(e, dispatch) => {
                  if e is Input(value~, ..) {
                    let next : FormDemoState = {
                      ..latest_state.val,
                      role: value,
                    }
                    latest_state.val = next
                    dispatch.set_state(cursor, next)
                  }
                },
                [
                  @respo_node.option(value="developer", inner_text="Developer"),
                  @respo_node.option(value="designer", inner_text="Designer"),
                  @respo_node.option(
                    value="maintainer",
                    inner_text="Maintainer",
                  ),
                ],
              ),
              span(
                class_name=@respo.ui_badge,
                inner_text="Context theme: \{current_theme}",
                [],
              ),
            ],
          ),
          div(class_name=@respo.ui_row_wrap, [
            @respo_node.label(
              class_name=@respo.ui_row_middle,
              style=respo_style(gap=6 |> Px, cursor=Pointer),
              [
                @respo_node.checkbox(checked=state.newsletter, on_change=(
                  e,
                  dispatch,
                ) => {
                  if e is Check(checked~, ..) {
                    let next : FormDemoState = {
                      ..latest_state.val,
                      newsletter: checked,
                    }
                    latest_state.val = next
                    dispatch.set_state(cursor, next)
                  }
                }),
                "Subscribe to newsletter" |> text_node,
              ],
            ),
            @respo.comp_switch(
              checked=state.notifications,
              label="Enable notifications",
              on_toggle=(next_val, dispatch) => {
                let next : FormDemoState = {
                  ..latest_state.val,
                  notifications: next_val,
                }
                latest_state.val = next
                dispatch.set_state(cursor, next)
              },
            ),
          ]),
          div(
            class_name=@respo.ui_row_middle,
            style=respo_style(gap=10 |> Px),
            [
              span(
                style=respo_style(font_size=13, color=Var("--respo-text-muted")),
                inner_text="Completion:",
                [],
              ),
              @respo_node.progress(
                value=(if state.newsletter { 50.0 } else { 0.0 }) +
                  (if state.notifications { 50.0 } else { 0.0 }),
                max=100.0,
              ),
            ],
          ),
          div([
            button(
              inner_text="Submit Form",
              type_="submit",
              class_name=@respo.ui_button_primary,
            ),
          ]),
          @respo_node.when_node(!state.submitted_summary.is_empty(), fn() {
            div(
              style=respo_style(
                padding=8 |> Px,
                border_radius=6,
                background_color=Var("--respo-surface-subtle"),
                font_family=@respo.code_fonts,
                font_size=12,
              ),
              [state.submitted_summary |> text_node],
            )
          }),
        ]),
      ],
    ),
  ])
}

///|
#derive(Default, Eq, ToJson, FromJson)
struct ErrorDemoState {
  should_fail : Bool
}

///|
fn comp_error_boundary_demo(
  states : RespoStatesTree,
) -> RespoNode[ActionOp, GlobalEvent] {
  let ((state : ErrorDemoState), cursor) = states.local_pair()
  div(class_name=@respo.ui_card, [
    div(class_name=@respo.ui_row_parted, [
      div(
        class_name=style_section_title,
        style=respo_style(margin_bottom=0 |> Px),
        ["Error Boundary Demo" |> text_node],
      ),
      button(
        inner_text=if state.should_fail {
          "Recover Subtree"
        } else {
          "Trigger Render Error"
        },
        type_="button",
        class_name=if state.should_fail {
          @respo.ui_button_primary
        } else {
          @respo.ui_button_danger
        },
        on_click=(_e, dispatch) => {
          dispatch.set_state(cursor, { should_fail: !state.should_fail, })
        },
      ),
    ]),
    div(style=respo_style(margin_top=12 |> Px), [
      @respo.comp_error_boundary(
        fallback=fn(err) {
          div(
            style=respo_style(
              padding=12 |> Px,
              border_radius=6,
              border=@css.CssBorder::new(
                width=1,
                style=Solid,
                color=Var("--respo-danger"),
              ),
              color=Var("--respo-danger"),
            ),
            ["Caught by ErrorBoundary: \{err}" |> text_node],
          )
        },
        fn() raise RespoCommonError {
          if state.should_fail {
            raise RespoCommonError("Simulated component render failure")
          }
          div(
            style=respo_style(
              padding=12 |> Px,
              border_radius=6,
              background_color=Var("--respo-surface-subtle"),
            ),
            ["Subtree rendered cleanly without errors." |> text_node],
          )
        },
      ),
    ]),
  ])
}

///|
fn comp_static_css_inspector() -> RespoNode[ActionOp, GlobalEvent] {
  let css_text = @respo_node.extract_static_css()
  let count = @respo_node.static_style_count()
  div(class_name=@respo.ui_card, [
    div(
      class_name=@respo.ui_row_parted,
      style=respo_style(margin_bottom=10 |> Px),
      [
        span(
          class_name=style_section_title,
          style=respo_style(margin_bottom=0 |> Px),
          inner_text="Static CSS-in-JS Inspector",
          [],
        ),
        span(
          class_name=@respo.ui_badge,
          inner_text="\{count} registered static rules (1 <style> tag)",
          [],
        ),
      ],
    ),
    @respo_node.pre(class_name=style_css_preview, inner_text=css_text),
  ])
}

///|
let style_css_preview : String = static_style([
  (
    "&",
    respo_style(
      max_height=280 |> Px,
      overflow=Auto,
      padding=12 |> Px,
      margin=0 |> Px,
      border_radius=6,
      background_color=Var("--respo-surface-subtle"),
      color=Var("--respo-text"),
      font_family=@respo.code_fonts,
      font_size=12,
      line_height=Em(1.5),
    ),
  ),
])
