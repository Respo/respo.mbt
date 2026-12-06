///|
/// A single tab entry for `comp_tabs`.
pub(all) struct TabItem[T, G] {
  key : String
  label : String
  render : () -> @node.RespoNode[T, G] raise @node.RespoCommonError
}

///|
#derive(Default, Eq, ToJson, FromJson)
struct TabsState {
  active_key : String
}

///|
/// State-tree backed tab bar + content panel component.
pub fn[T : @node.RespoAction, G] comp_tabs(
  states : RespoStatesTree,
  items : Array[TabItem[T, G]],
  default_key? : String,
  class_name? : String,
  style~ : @css.RespoStyle = @css.respo_style(),
) -> @node.RespoNode[T, G] raise @node.RespoCommonError {
  let fallback_key = match default_key {
    Some(k) => k
    None => if items.is_empty() { "" } else { items[0].key }
  }
  let ((state : TabsState), cursor) = states.local_pair_with(fn() {
    { active_key: fallback_key, }
  })
  let mut has_stored_key = false
  if !state.active_key.is_empty() {
    for item in items {
      if item.key == state.active_key {
        has_stored_key = true
        break
      }
    }
  }
  let current_key = if has_stored_key { state.active_key } else { fallback_key }
  let id_prefix = "respo-tabs-" + states.cursor.to_array().join("-")
  let tab_buttons : Array[@node.RespoNode[T, G]] = []
  let mut active_panel : @node.RespoNode[T, G] = @node.empty_node()
  for item in items {
    let item_key = item.key
    let is_active = item_key == current_key
    if is_active {
      active_panel = (item.render)()
    }
    let tab_id = id_prefix + "-tab-" + item_key
    let panel_id = id_prefix + "-panel-" + item_key
    tab_buttons.push(
      @node.button(
        inner_text=item.label,
        type_="button",
        attrs=Map([
          ("id", tab_id),
          ("role", "tab"),
          ("aria-selected", if is_active { "true" } else { "false" }),
          ("aria-controls", panel_id),
          ("tabindex", if is_active { "0" } else { "-1" }),
        ]),
        class_name=@node.cx([
          (css_tab_button, true),
          (css_tab_button_active, is_active),
        ]),
        on_click=(_e, dispatch) => {
          dispatch.set_state(cursor, { active_key: item_key, })
        },
      ),
    )
  }
  let active_tab_id = id_prefix + "-tab-" + current_key
  let active_panel_id = id_prefix + "-panel-" + current_key
  @node.div(
    class_list=match class_name {
      Some(c) => [css_tabs_root, c]
      None => [css_tabs_root]
    },
    style~,
    [
      @node.div(
        class_name=css_tabs_bar,
        attrs=Map([("role", "tablist")]),
        tab_buttons,
      ),
      @node.div(
        class_name=css_tabs_panel,
        attrs=Map([
          ("id", active_panel_id),
          ("role", "tabpanel"),
          ("aria-labelledby", active_tab_id),
        ]),
        [active_panel],
      ),
    ],
  )
}

///|
let css_tabs_root : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Column,
      gap=12 |> Px,
      width=100 |> Percent,
    ),
  ),
])

///|
let css_tabs_bar : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      flex_wrap=Wrap,
      gap=4 |> Px,
      border_bottom=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      padding_bottom=0 |> Px,
    ),
  ),
])

///|
let css_tab_button : String = static_style([
  (
    "&",
    respo_style(
      background_color=Transparent,
      color=Var("--respo-text-muted"),
      border=@css.CssBorder::new(width=0, style=Solid, color=Transparent),
      border_bottom=@css.CssBorder::new(width=2, style=Solid, color=Transparent),
      padding_top=8 |> Px,
      padding_right=14 |> Px,
      padding_bottom=8 |> Px,
      padding_left=14 |> Px,
      font_size=14,
      font_family=default_fonts,
      font_weight="500",
      cursor=Pointer,
      user_select=None,
      margin_bottom=-1 |> Px,
      transition="color 150ms ease, border-color 150ms ease",
    ),
  ),
  ("&:hover", respo_style(color=Var("--respo-text"))),
])

///|
let css_tab_button_active : String = static_style([
  (
    "&",
    respo_style(
      color=Var("--respo-primary"),
      border_bottom=@css.CssBorder::new(
        width=2,
        style=Solid,
        color=Var("--respo-primary"),
      ),
    ),
  ),
])

///|
let css_tabs_panel : String = static_style([
  ("&", respo_style(padding_top=4 |> Px)),
])
