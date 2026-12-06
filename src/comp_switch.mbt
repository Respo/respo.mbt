///|
/// Accessible toggle switch component styled with static CSS.
pub fn[T, G] comp_switch(
  checked~ : Bool,
  label? : String,
  aria_label? : String,
  disabled~ : Bool = false,
  on_toggle~ : (Bool, @node.DispatchFn[T]) -> Unit raise @node.RespoCommonError,
) -> @node.RespoNode[T, G] {
  let next_val = !checked
  let switch_attrs : Map[String, String] = Map([
    ("role", "switch"),
    ("aria-checked", if checked { "true" } else { "false" }),
  ])
  match aria_label {
    Some(name) => switch_attrs.set("aria-label", name)
    None => if label is None { switch_attrs.set("aria-label", "Toggle") }
  }
  @node.button(
    type_="button",
    disabled~,
    class_name=css_switch_wrapper,
    attrs=switch_attrs,
    on_click=(_e, dispatch) => if !disabled { on_toggle(next_val, dispatch) },
    children=@node.compact_children([
      Some(
        @node.span(
          class_name=@node.cx([
            (css_switch_track, true),
            (css_switch_track_checked, checked),
          ]),
          [
            @node.span(
              class_name=@node.cx([
                (css_switch_thumb, true),
                (css_switch_thumb_checked, checked),
              ]),
              [],
            ),
          ],
        ),
      ),
      match label {
        Some(text) =>
          Some(@node.span(class_name=css_switch_label, inner_text=text, []))
        None => None
      },
    ]),
  )
}

///|
let css_switch_wrapper : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      gap=8 |> Px,
      background_color=Transparent,
      border=@css.CssBorder::new(width=0, style=Solid, color=Transparent),
      padding=0 |> Px,
      cursor=Pointer,
      font_family=default_fonts,
      font_size=14,
      color=Var("--respo-text"),
      user_select=None,
    ),
  ),
  ("&:disabled", respo_style(opacity=0.5, cursor=NotAllowed)),
])

///|
let css_switch_track : String = static_style([
  (
    "&",
    respo_style(
      position=Relative,
      display=InlineBlock,
      width=40 |> Px,
      height=22 |> Px,
      border_radius=999,
      background_color=Var("--respo-border"),
      transition="background-color 180ms ease",
    ),
  ),
])

///|
let css_switch_track_checked : String = static_style([
  ("&", respo_style(background_color=Var("--respo-primary"))),
])

///|
let css_switch_thumb : String = static_style([
  (
    "&",
    respo_style(
      position=Absolute,
      top=2 |> Px,
      left=2 |> Px,
      width=18 |> Px,
      height=18 |> Px,
      border_radius=999,
      background_color=White,
      box_shadow="0 1px 3px rgba(0, 0, 0, 0.25)",
      transition="transform 180ms ease",
      transform=TranslateX(0),
    ),
  ),
])

///|
let css_switch_thumb_checked : String = static_style([
  ("&", respo_style(transform=TranslateX(18))),
])

///|
let css_switch_label : String = static_style([
  ("&", respo_style(color=Var("--respo-text"), font_size=14)),
])
