//! Pre-defined static styles and design tokens for Respo UI.
//! Uses static CSS custom properties (`--respo-*`) so light/dark themes switch with zero runtime style recalculation.

///|
using @css {respo_style}

///|
using @node {static_style, static_global_style, static_theme_vars}

///|
pub let default_fonts : String = "Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Hind, 'Hiragino Sans GB', 'Microsoft YaHei', sans-serif"

///|
pub let code_fonts : String = "'JetBrains Mono', 'Source Code Pro', Menlo, 'Ubuntu Mono', Consolas, monospace"

///|
pub let fancy_fonts : String = "Josefin Sans, 'Helvetica Neue', Arial, sans-serif"

///|
pub let normal_fonts : String = "Hind, Helvetica, Arial, sans-serif"

///|
fn init {
  static_theme_vars("respo_theme_light", ":root", [
    ("--respo-bg", "#f8fafc"),
    ("--respo-surface", "#ffffff"),
    ("--respo-surface-subtle", "#f1f5f9"),
    ("--respo-text", "#0f172a"),
    ("--respo-text-muted", "#64748b"),
    ("--respo-border", "#cbd5e1"),
    ("--respo-border-strong", "#94a3b8"),
    ("--respo-primary", "#2563eb"),
    ("--respo-primary-hover", "#1d4ed8"),
    ("--respo-danger", "#dc2626"),
    ("--respo-danger-hover", "#b91c1c"),
    ("--respo-success", "#16a34a"),
    ("--respo-warning", "#d97706"),
    ("--respo-focus-ring", "rgba(37, 99, 235, 0.25)"),
    ("--respo-backdrop", "rgba(15, 23, 42, 0.5)"),
    ("--respo-shadow-sm", "0 1px 2px rgba(15, 23, 42, 0.06)"),
    (
      "--respo-shadow-lg", "0 20px 25px -5px rgba(15, 23, 42, 0.14), 0 8px 10px -6px rgba(15, 23, 42, 0.1)",
    ),
    ("--respo-radius", "6px"),
  ])
  static_theme_vars("respo_theme_dark", "[data-respo-theme=\"dark\"]", [
    ("--respo-bg", "#0f172a"),
    ("--respo-surface", "#1e293b"),
    ("--respo-surface-subtle", "#334155"),
    ("--respo-text", "#f1f5f9"),
    ("--respo-text-muted", "#94a3b8"),
    ("--respo-border", "#475569"),
    ("--respo-border-strong", "#64748b"),
    ("--respo-primary", "#3b82f6"),
    ("--respo-primary-hover", "#60a5fa"),
    ("--respo-danger", "#ef4444"),
    ("--respo-danger-hover", "#f87171"),
    ("--respo-success", "#22c55e"),
    ("--respo-warning", "#f59e0b"),
    ("--respo-focus-ring", "rgba(59, 130, 246, 0.35)"),
    ("--respo-backdrop", "rgba(2, 6, 23, 0.72)"),
    ("--respo-shadow-sm", "0 1px 2px rgba(0, 0, 0, 0.3)"),
    ("--respo-shadow-lg", "0 20px 30px -5px rgba(0, 0, 0, 0.5)"),
    ("--respo-radius", "6px"),
  ])
  static_global_style("respo_global_preset", [
    (
      "body",
      respo_style(
        margin=0 |> Px,
        overscroll_behavior_x=None,
        overscroll_behavior_y=None,
        background_color=Var("--respo-bg"),
        color=Var("--respo-text"),
      ),
    ),
    ("body *", respo_style(box_sizing=BorderBox)),
    ("::-webkit-scrollbar", respo_style(width=6 |> Px, height=6 |> Px)),
    ("::-webkit-scrollbar-track", respo_style(background_color=Transparent)),
    (
      "::-webkit-scrollbar-thumb",
      respo_style(background_color=Var("--respo-border"), border_radius=3),
    ),
    ("::-webkit-scrollbar-corner", respo_style(background_color=Transparent)),
    ("::-webkit-resizer", respo_style(background_color=Transparent)),
  ])
}

///|
pub let ui_global : String = static_style([
  (
    "&",
    respo_style(
      font_family=default_fonts,
      line_height=Em(1.6),
      font_size=14,
      color=Var("--respo-text"),
    ),
  ),
  ("& *", respo_style(box_sizing=BorderBox)),
])

///|
pub let ui_input : String = static_style([
  (
    "&",
    respo_style(
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      border_radius=6,
      background_color=Var("--respo-surface"),
      color=Var("--respo-text"),
      padding_top=6 |> Px,
      padding_right=10 |> Px,
      padding_bottom=6 |> Px,
      padding_left=10 |> Px,
      min_width=140 |> Px,
      font_size=14,
      line_height=1.5 |> Em,
      font_family=default_fonts,
      vertical_align=Middle,
      transition="border-color 150ms ease, box-shadow 150ms ease",
    ),
  ),
  (
    "&:hover:not(:disabled)",
    respo_style(border_color=Var("--respo-border-strong")),
  ),
  (
    "&:focus",
    respo_style(
      border_color=Var("--respo-primary"),
      box_shadow="0 0 0 3px var(--respo-focus-ring)",
      outline=None,
    ),
  ),
  (
    "&:disabled",
    respo_style(
      opacity=0.6,
      cursor=NotAllowed,
      background_color=Var("--respo-surface-subtle"),
    ),
  ),
])

///|
pub let ui_select : String = static_style([
  (
    "&",
    respo_style(
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      border_radius=6,
      background_color=Var("--respo-surface"),
      color=Var("--respo-text"),
      padding_top=6 |> Px,
      padding_right=10 |> Px,
      padding_bottom=6 |> Px,
      padding_left=10 |> Px,
      min_width=140 |> Px,
      font_size=14,
      line_height=1.5 |> Em,
      font_family=default_fonts,
      cursor=Pointer,
      transition="border-color 150ms ease, box-shadow 150ms ease",
    ),
  ),
  (
    "&:focus",
    respo_style(
      border_color=Var("--respo-primary"),
      box_shadow="0 0 0 3px var(--respo-focus-ring)",
      outline=None,
    ),
  ),
])

///|
pub let ui_button : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      justify_content=Center,
      gap=6 |> Px,
      background_color=Var("--respo-surface"),
      color=Var("--respo-text"),
      border_style=Solid,
      border_width=1 |> Px,
      border_color=Var("--respo-border"),
      min_width=72 |> Px,
      padding_top=6 |> Px,
      padding_right=14 |> Px,
      padding_bottom=6 |> Px,
      padding_left=14 |> Px,
      line_height=20 |> Px,
      border_radius=6,
      font_size=14,
      font_family=default_fonts,
      font_weight="500",
      cursor=Pointer,
      user_select=None,
      transition="background-color 150ms ease, border-color 150ms ease, transform 80ms ease",
      text_align=Center,
      box_shadow="var(--respo-shadow-sm)",
    ),
  ),
  (
    "&:hover:not(:disabled)",
    respo_style(
      background_color=Var("--respo-surface-subtle"),
      border_color=Var("--respo-border-strong"),
    ),
  ),
  ("&:active:not(:disabled)", respo_style(transform=Scale(0.98))),
  (
    "&:focus-visible",
    respo_style(outline=None, box_shadow="0 0 0 3px var(--respo-focus-ring)"),
  ),
  ("&:disabled", respo_style(opacity=0.5, cursor=NotAllowed)),
])

///|
pub let ui_button_primary : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      justify_content=Center,
      gap=6 |> Px,
      outline=None,
      color=White,
      background_color=Var("--respo-primary"),
      border=@css.CssBorder::new(width=1, style=Solid, color=Transparent),
      min_width=72 |> Px,
      padding_top=6 |> Px,
      padding_right=14 |> Px,
      padding_bottom=6 |> Px,
      padding_left=14 |> Px,
      line_height=20 |> Px,
      border_radius=6,
      font_size=14,
      font_family=default_fonts,
      font_weight="500",
      cursor=Pointer,
      user_select=None,
      transition="background-color 150ms ease, transform 80ms ease",
      text_align=Center,
      box_shadow="var(--respo-shadow-sm)",
    ),
  ),
  (
    "&:hover:not(:disabled)",
    respo_style(background_color=Var("--respo-primary-hover")),
  ),
  ("&:active:not(:disabled)", respo_style(transform=Scale(0.98))),
  (
    "&:focus-visible",
    respo_style(box_shadow="0 0 0 3px var(--respo-focus-ring)"),
  ),
  ("&:disabled", respo_style(opacity=0.5, cursor=NotAllowed)),
])

///|
pub let ui_button_danger : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      justify_content=Center,
      gap=6 |> Px,
      outline=None,
      color=White,
      background_color=Var("--respo-danger"),
      border=@css.CssBorder::new(width=1, style=Solid, color=Transparent),
      min_width=72 |> Px,
      padding_top=6 |> Px,
      padding_right=14 |> Px,
      padding_bottom=6 |> Px,
      padding_left=14 |> Px,
      line_height=20 |> Px,
      border_radius=6,
      font_size=14,
      font_family=default_fonts,
      font_weight="500",
      cursor=Pointer,
      user_select=None,
      transition="background-color 150ms ease, transform 80ms ease",
      text_align=Center,
      box_shadow="var(--respo-shadow-sm)",
    ),
  ),
  (
    "&:hover:not(:disabled)",
    respo_style(background_color=Var("--respo-danger-hover")),
  ),
  ("&:active:not(:disabled)", respo_style(transform=Scale(0.98))),
  (
    "&:focus-visible",
    respo_style(box_shadow="0 0 0 3px rgba(220, 38, 38, 0.3)"),
  ),
  ("&:disabled", respo_style(opacity=0.5, cursor=NotAllowed)),
])

///|
pub let ui_button_ghost : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      justify_content=Center,
      gap=6 |> Px,
      background_color=Var("--respo-surface-subtle"),
      color=Var("--respo-text"),
      border=@css.CssBorder::new(width=1, style=Solid, color=Transparent),
      padding_top=6 |> Px,
      padding_right=12 |> Px,
      padding_bottom=6 |> Px,
      padding_left=12 |> Px,
      line_height=20 |> Px,
      border_radius=6,
      font_size=14,
      font_family=default_fonts,
      font_weight="500",
      cursor=Pointer,
      user_select=None,
      transition="background-color 150ms ease, border-color 150ms ease, color 150ms ease",
    ),
  ),
  (
    "&:hover:not(:disabled)",
    respo_style(
      background_color=Var("--respo-surface"),
      border_color=Var("--respo-border"),
      color=Var("--respo-text"),
    ),
  ),
  ("&:disabled", respo_style(opacity=0.5, cursor=NotAllowed)),
])

///|
pub let ui_card : String = static_style([
  (
    "&",
    respo_style(
      background_color=Var("--respo-surface"),
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      border_radius=10,
      padding=16 |> Px,
      box_shadow="var(--respo-shadow-sm)",
    ),
  ),
])

///|
pub let ui_badge : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      padding_top=2 |> Px,
      padding_right=8 |> Px,
      padding_bottom=2 |> Px,
      padding_left=8 |> Px,
      border_radius=999,
      font_size=12,
      font_weight="500",
      background_color=Var("--respo-surface-subtle"),
      color=Var("--respo-text-muted"),
    ),
  ),
])

///|
pub let ui_divider : String = static_style([
  (
    "&",
    respo_style(
      border=@css.CssBorder::new(width=0, style=Solid, color=Transparent),
      border_top=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      margin_top=12 |> Px,
      margin_bottom=12 |> Px,
      width=100 |> Percent,
    ),
  ),
])

///|
/// layout items in column and center them with flexbox
pub let ui_center : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Column,
      justify_content=Center,
      align_items=Center,
    ),
  ),
])

///|
/// layout items in column with flexbox
pub let ui_column : String = static_style([
  ("&", respo_style(display=Flex, flex_direction=Column, align_items=Stretch)),
])

///|
/// layout items in column with flexbox, space around
pub let ui_column_dispersive : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Column,
      justify_content=SpaceAround,
      align_items=Center,
    ),
  ),
])

///|
/// layout items in column with flexbox, space evenly
pub let ui_column_evenly : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Column,
      justify_content=SpaceEvenly,
      align_items=Center,
    ),
  ),
])

///|
/// layout items in column with flexbox, space between
pub let ui_column_parted : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Column,
      justify_content=SpaceBetween,
      align_items=Stretch,
    ),
  ),
])

///|
/// expand item with flex:1
pub let ui_expand : String = static_style([("&", respo_style(flex=1))])

///|
/// full page with fixed position
pub let ui_fullscreen : String = static_style([
  (
    "&",
    respo_style(
      position=Fixed,
      left=0 |> Px,
      top=0 |> Px,
      width=100 |> Percent,
      height=100 |> Percent,
      overflow=Auto,
    ),
  ),
])

///|
/// monospace font for code
pub let ui_font_code : String = static_style([
  ("&", respo_style(font_family=code_fonts)),
])

///|
/// fancy font for title
pub let ui_font_fancy : String = static_style([
  ("&", respo_style(font_family=fancy_fonts)),
])

///|
/// normal font for text
pub let ui_font_normal : String = static_style([
  ("&", respo_style(font_family=normal_fonts)),
])

///|
pub let ui_textarea : String = static_style([
  (
    "&",
    respo_style(
      outline=None,
      font_size=14,
      font_family=default_fonts,
      background_color=Var("--respo-surface"),
      color=Var("--respo-text"),
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      border_radius=6,
      padding=8 |> Px,
      min_width=240 |> Px,
      min_height=80 |> Px,
      vertical_align=Top,
      resize=Vertical,
      transition="border-color 150ms ease, box-shadow 150ms ease",
    ),
  ),
  (
    "&:focus",
    respo_style(
      border_color=Var("--respo-primary"),
      box_shadow="0 0 0 3px var(--respo-focus-ring)",
      outline=None,
    ),
  ),
])

///|
pub let ui_link : String = static_style([
  (
    "&",
    respo_style(
      text_decoration=Underline,
      user_select=None,
      line_height=24 |> Px,
      display=InlineBlock,
      color=Var("--respo-primary"),
      cursor=Pointer,
      transition="color 150ms ease",
    ),
  ),
  ("&:hover", respo_style(color=Var("--respo-primary-hover"))),
])

///|
/// layout items in row with flexbox, items are stretched
pub let ui_row : String = static_style([
  ("&", respo_style(display=Flex, flex_direction=Row, align_items=Stretch)),
])

///|
/// layout items in row with wrapping
pub let ui_row_wrap : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      flex_wrap=Wrap,
      align_items=Center,
      gap=8 |> Px,
    ),
  ),
])

///|
/// layout items in row with flexbox, center them
pub let ui_row_center : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=Center,
      align_items=Center,
    ),
  ),
])

///|
/// layout items in row with flexbox, space around
pub let ui_row_dispersive : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=SpaceAround,
      align_items=Center,
    ),
  ),
])

///|
/// layout items in row with flexbox, space evenly
pub let ui_row_evenly : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=SpaceEvenly,
      align_items=Center,
    ),
  ),
])

///|
/// layout items in row with flexbox, vertically centered
pub let ui_row_middle : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=FlexStart,
      align_items=Center,
    ),
  ),
])

///|
/// layout items in row with flexbox, space between
pub let ui_row_parted : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=SpaceBetween,
      align_items=Center,
    ),
  ),
])

///|
/// common CSS resets marker class (global resets are registered via `static_global_style` in `init`)
pub let preset : String = "respo-preset"
