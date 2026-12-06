///|
test "diff_tree attrs, styles, and keyed children" {
  let old_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (@node.RespoIndexKey("a"), @node.div(attrs=@node.respo_attrs(id="a1"), [])),
    (@node.RespoIndexKey("b"), @node.div(style=@css.respo_style(color=Red), [])),
    (@node.RespoIndexKey("c"), @node.div([])),
  ])
  let new_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (@node.RespoIndexKey("a"), @node.div(attrs=@node.respo_attrs(id="a2"), [])),
    (
      @node.RespoIndexKey("b"),
      @node.div(style=@css.respo_style(color=Blue), []),
    ),
    (@node.RespoIndexKey("c"), @node.div([])),
    (@node.RespoIndexKey("d"), @node.div([])),
  ])
  let changes : Ref[Array[@node.DomChange[Unit, Unit]]] = Ref([])
  @node.diff_tree(
    new_tree,
    old_tree,
    @immut/vector.Vector::empty(),
    @immut/vector.Vector::empty(),
    changes,
  )
  assert_eq(changes.val.length(), 3)
  let summary = changes.val.map(fn(c) { c.to_string() }).join("\n")
  assert_eq(summary.contains("::modify-attrs"), true)
  assert_eq(summary.contains("::modify-style"), true)
  assert_eq(summary.contains("::append d"), true)
}

///|
test "diff_tree component rename preserves Component wrapper in ReplaceElement" {
  let old_comp : @node.RespoNode[Unit, Unit] = @node.RespoComponent::named(
    "old-comp",
    @node.div([]),
  ).to_node()
  let new_comp : @node.RespoNode[Unit, Unit] = @node.RespoComponent::named(
    "new-comp",
    @node.div([]),
  ).to_node()
  let changes : Ref[Array[@node.DomChange[Unit, Unit]]] = Ref([])
  @node.diff_tree(
    new_comp,
    old_comp,
    @immut/vector.Vector::empty(),
    @immut/vector.Vector::empty(),
    changes,
  )
  assert_eq(changes.val.length(), 1)
  assert_eq(changes.val[0].to_string().contains("(component new-comp"), true)
}

///|
test "diff_tree keyed removal beyond 3-item lookahead" {
  let old_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (@node.RespoIndexKey("k1"), @node.div([])),
    (@node.RespoIndexKey("k2"), @node.div([])),
    (@node.RespoIndexKey("k3"), @node.div([])),
    (@node.RespoIndexKey("k4"), @node.div([])),
    (@node.RespoIndexKey("k5"), @node.div([])),
    (@node.RespoIndexKey("k6"), @node.div([])),
  ])
  let new_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (@node.RespoIndexKey("k6"), @node.div([])),
  ])
  let changes : Ref[Array[@node.DomChange[Unit, Unit]]] = Ref([])
  @node.diff_tree(
    new_tree,
    old_tree,
    @immut/vector.Vector::empty(),
    @immut/vector.Vector::empty(),
    changes,
  )
  assert_eq(changes.val.length(), 1)
  let cirru = changes.val[0].to_string()
  assert_eq(cirru.contains("::remove-at 0"), true)
  assert_eq(cirru.contains("::prepend"), false)
  assert_eq(cirru.contains("::append"), false)
}

///|
test "diff_tree retained child after distant removal uses pre-mutation dom_path" {
  let old_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (@node.RespoIndexKey("a"), @node.div([])),
    (@node.RespoIndexKey("b"), @node.div([])),
    (@node.RespoIndexKey("c"), @node.div([])),
    (@node.RespoIndexKey("d"), @node.div([])),
    (@node.RespoIndexKey("e"), @node.div([])),
    (
      @node.RespoIndexKey("f"),
      @node.div(attrs=@node.respo_attrs(id="old-f"), []),
    ),
  ])
  let new_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (
      @node.RespoIndexKey("f"),
      @node.div(attrs=@node.respo_attrs(id="new-f"), []),
    ),
  ])
  let changes : Ref[Array[@node.DomChange[Unit, Unit]]] = Ref([])
  @node.diff_tree(
    new_tree,
    old_tree,
    @immut/vector.Vector::empty(),
    @immut/vector.Vector::empty(),
    changes,
  )
  // First change is ModifyAttrs on retained child f, which lives at index 5 in the pre-mutation DOM
  assert_eq(changes.val.length(), 2)
  assert_eq(changes.val[0].get_dom_path().to_array(), [5U])
}

///|
test "diff_tree retained child after distant insertion uses pre-mutation dom_path" {
  let old_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (
      @node.RespoIndexKey("x"),
      @node.div(attrs=@node.respo_attrs(id="old-x"), []),
    ),
  ])
  let new_tree : @node.RespoNode[Unit, Unit] = @node.div_listed([
    (@node.RespoIndexKey("a"), @node.div([])),
    (@node.RespoIndexKey("b"), @node.div([])),
    (@node.RespoIndexKey("c"), @node.div([])),
    (@node.RespoIndexKey("d"), @node.div([])),
    (
      @node.RespoIndexKey("x"),
      @node.div(attrs=@node.respo_attrs(id="new-x"), []),
    ),
  ])
  let changes : Ref[Array[@node.DomChange[Unit, Unit]]] = Ref([])
  @node.diff_tree(
    new_tree,
    old_tree,
    @immut/vector.Vector::empty(),
    @immut/vector.Vector::empty(),
    changes,
  )
  // Retained child x lives at index 0 in the pre-mutation DOM
  assert_eq(changes.val.length(), 2)
  assert_eq(changes.val[0].get_dom_path().to_array(), [0U])
}

///|
test "diff_tree same-name component root replacement schedules effect update for DomRef" {
  let dom_ref = @node.DomRef::new()
  let old_comp : @node.RespoNode[Unit, Unit] = @node.RespoComponent::named(
    "field",
    @node.input(value="a"),
    effect_boxes=[@node.bind_dom_ref(dom_ref)],
  ).to_node()
  let new_comp : @node.RespoNode[Unit, Unit] = @node.RespoComponent::named(
    "field",
    @node.textarea(value="a"),
    effect_boxes=[@node.bind_dom_ref(dom_ref)],
  ).to_node()
  let changes : Ref[Array[@node.DomChange[Unit, Unit]]] = Ref([])
  @node.diff_tree(
    new_comp,
    old_comp,
    @immut/vector.Vector::empty(),
    @immut/vector.Vector::empty(),
    changes,
  )
  let summary = changes.val.map(fn(c) { c.to_string() }).join("\n")
  assert_eq(summary.contains("::replace-element"), true)
  assert_eq(summary.contains("::effect ::updated"), true)
}
