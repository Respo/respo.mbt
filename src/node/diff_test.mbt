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
