///|
#derive(Default, ToJson, FromJson)
struct PluginsDemoState {
  last_result : String
}

///|
fn comp_plugins_demo(
  states : RespoStatesTree,
) -> RespoNode[ActionOp, GlobalEvent] raise RespoCommonError {
  let ((demo_state : PluginsDemoState), demo_cursor) = states.local_pair()
  let toast_plugin : @dialog.ToastPlugin = @dialog.ToastPlugin::new(
    states.pick("toast"),
  )
  let alert_plugin = @dialog.AlertPlugin::new(
    states.pick("info"),
    {
      ..Default::default(),
      text: Some(
        "Respo Alert dialog with static CSS tokens and Escape support.",
      ),
    },
    fn(_dispatch : DispatchFn[ActionOp]) {
      @respo.debug_log("user has read the alert")
    },
  )
  let confirm_plugin = @dialog.ConfirmPlugin::new(
    states.pick("confirm"),
    {
      ..Default::default(),
      text: Some("Proceed with this confirmed action?"),
      button_text: Some("Yes, Confirm"),
    },
    fn(dispatch : DispatchFn[ActionOp]) {
      dispatch.set_state(demo_cursor, { last_result: "Confirmed action!", }) catch {
        _ => ()
      }
    },
  )
  let prompt_plugin = @dialog.PromptPlugin::new(
    states.pick("prompt"),
    {
      ..Default::default(),
      text: Some("Enter a short note (length 3~20):"),
      initial_value: Some("hello"),
      validator: Some(
        @dialog.PromptValidator::new(fn(text) {
          if text.length() < 3 {
            Err("Too short (minimum 3 characters)")
          } else if text.length() > 20 {
            Err("Too long (maximum 20 characters)")
          } else {
            Ok(())
          }
        }),
      ),
      multilines: true,
    },
    (content, dispatch : DispatchFn[ActionOp]) => {
      dispatch.set_state(demo_cursor, {
        last_result: "Prompt submitted: " + content,
      })
      toast_plugin.show(dispatch, "Submitted: " + content, tone=@dialog.Success)
    },
  )
  let modal_plugin = @dialog.ModalPlugin::new(states.pick("modal"), {
    ..Default::default(),
    title: Some("Custom Modal"),
    render: @dialog.ModalRenderer::new(fn(close_modal) {
      div([
        div(
          style=respo_style(
            color=Var("--respo-text-muted"),
            margin_bottom=14 |> Px,
          ),
          [
            "Custom modal body with crisp header, × close button, backdrop click, and Escape key support."
            |> text_node,
          ],
        ),
        div(class_name=@respo.ui_row_parted, [
          span([]),
          button(
            inner_text="Close Modal",
            type_="button",
            class_name=@respo.ui_button_primary,
            on_click=(_e, dispatch) => close_modal(dispatch),
          ),
        ]),
      ])
    }),
  })
  let drawer_plugin = @dialog.DrawerPlugin::new(states.pick("drawer"), {
    ..Default::default(),
    title: Some("Custom Drawer"),
    render: @dialog.DrawerRenderer::new(fn(close_drawer) {
      div([
        div(
          style=respo_style(
            color=Var("--respo-text-muted"),
            margin_bottom=14 |> Px,
          ),
          [
            "Slide-in drawer panel with sticky header, Escape close, and theme-aware static styling."
            |> text_node,
          ],
        ),
        button(
          inner_text="Close Drawer",
          type_="button",
          class_name=@respo.ui_button,
          on_click=(_e, dispatch) => close_drawer(dispatch),
        ),
      ])
    }),
  })
  div(class_name=@respo.ui_card, [
    div(class_name=style_section_title, ["Dialogs & Toast Plugins" |> text_node]),
    div(class_name=@respo.ui_row_wrap, [
      button(inner_text="Alert", type_="button", class_name=@respo.ui_button, on_click=(
        _e,
        dispatch,
      ) => alert_plugin.show(dispatch, None)),
      button(
        inner_text="Confirm",
        type_="button",
        class_name=@respo.ui_button,
        on_click=(_e, dispatch) => confirm_plugin.show(dispatch, fn() { () }),
      ),
      button(
        inner_text="Prompt (Multiline)",
        type_="button",
        class_name=@respo.ui_button,
        on_click=(_e, dispatch) => {
          prompt_plugin.show(dispatch, fn(_content) { () })
        },
      ),
      button(
        inner_text="Custom Modal",
        type_="button",
        class_name=@respo.ui_button_primary,
        on_click=(_e, dispatch) => modal_plugin.show(dispatch),
      ),
      button(
        inner_text="Custom Drawer",
        type_="button",
        class_name=@respo.ui_button_danger,
        on_click=(_e, dispatch) => drawer_plugin.show(dispatch),
      ),
    ]),
    div(class_name=@respo.ui_row_wrap, style=respo_style(margin_top=12 |> Px), [
      button(
        inner_text="Toast: Success",
        type_="button",
        class_name=@respo.ui_button_ghost,
        on_click=(_e, dispatch) => {
          toast_plugin.show(
            dispatch,
            "Saved changes successfully!",
            tone=@dialog.Success,
          )
        },
      ),
      button(
        inner_text="Toast: Warning",
        type_="button",
        class_name=@respo.ui_button_ghost,
        on_click=(_e, dispatch) => {
          toast_plugin.show(
            dispatch,
            "Heads up: check your input.",
            tone=@dialog.Warning,
          )
        },
      ),
      button(
        inner_text="Toast: Error",
        type_="button",
        class_name=@respo.ui_button_ghost,
        on_click=(_e, dispatch) => {
          toast_plugin.show(
            dispatch,
            "Something went wrong.",
            tone=@dialog.Error,
          )
        },
      ),
    ]),
    @respo_node.when_node(!demo_state.last_result.is_empty(), fn() {
      div(
        style=respo_style(
          margin_top=12 |> Px,
          padding=8 |> Px,
          border_radius=6,
          background_color=Var("--respo-surface-subtle"),
          font_size=13,
        ),
        [demo_state.last_result |> text_node],
      )
    }),
    alert_plugin.render(),
    confirm_plugin.render(),
    prompt_plugin.render(),
    modal_plugin.render(),
    drawer_plugin.render(),
    toast_plugin.render(),
  ])
}
