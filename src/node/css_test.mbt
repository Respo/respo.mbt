///|
test "static_style works outside browser and expands multiple & selectors" {
  let cls = @node.static_style([
    ("&", @css.respo_style(padding=8 |> Px)),
    ("&:hover, &:focus", @css.respo_style(opacity=0.8)),
  ])
  assert_eq(cls.is_empty(), false)
  let css = @node.extract_static_css()
  assert_eq(css.contains("." + cls + ":hover, ." + cls + ":focus"), true)
  assert_eq(@node.static_style_count() > 0, true)
}

///|
test "static_global_style, static_theme_vars, static_keyframes, and cx" {
  @node.static_global_style("test_global_reset", [
    ("html", @css.respo_style(margin=0 |> Px)),
  ])
  @node.static_theme_vars("test_theme_tokens", ":root", [
    ("--test-accent", "#123456"),
    ("test-radius", "8px"),
  ])
  let anim = @node.static_keyframes("test_fade_in", [
    ("from", @css.respo_style(opacity=0.0)),
    ("to", @css.respo_style(opacity=1.0)),
  ])
  assert_eq(anim, "test_fade_in")
  let css = @node.extract_static_css()
  assert_eq(css.contains("html {"), true)
  assert_eq(css.contains("--test-accent: #123456;"), true)
  assert_eq(css.contains("--test-radius: 8px;"), true)
  assert_eq(css.contains("@keyframes test_fade_in"), true)

  assert_eq(@node.cx([("a", true), ("b", false), ("c", true)]), "a c")
  assert_eq(
    @node.class_names([Some("x"), None, Some("  y  "), Some("")]),
    "x y",
  )
}

///|
test "two static_style calls on the same line produce distinct class names" {
  let (c1, c2) = (
    @node.static_style([("&", @css.respo_style(padding=4 |> Px))]),
    @node.static_style([("&", @css.respo_style(padding=8 |> Px))]),
  )
  assert_not_eq(c1, c2)
}
