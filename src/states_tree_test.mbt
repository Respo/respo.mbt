///|
#derive(Default, Eq, Debug, ToJson, FromJson)
priv struct TestCounterState {
  count : Int32
  label : String
}

///|
test "states tree pick, pick_path, set_in, and has_state" {
  let root : @respo.RespoStatesTree = Default::default()
  assert_eq(root.has_state(), false)
  let leaf = root.pick_path(["panel", "item-1"])
  assert_eq(leaf.cursor.to_array(), ["panel", "item-1"])
  assert_eq(leaf.has_state(), false)

  let (initial, _cursor) = leaf.local_pair_with(fn() {
    { count: 42, label: "init", }
  })
  assert_eq(initial, { count: 42, label: "init", })

  let updated_root = root.set_in({
    cursor: ["panel", "item-1"],
    data: None,
    backup: Some(ToJson::to_json({ count: 7, label: "saved", })),
  })
  let restored_leaf = updated_root.pick_path(["panel", "item-1"])
  assert_eq(restored_leaf.has_state(), true)
  let (restored, _) = restored_leaf.local_pair_with(fn() {
    { count: 42, label: "init", }
  })
  assert_eq(restored, { count: 7, label: "saved", })
}

///|
test "states tree remove_branch and prune_branches" {
  let root : @respo.RespoStatesTree = Default::default()
  let s1 = root.set_in({
    cursor: ["a"],
    data: None,
    backup: Some(Json::string("va")),
  })
  let s2 = s1.set_in({
    cursor: ["b"],
    data: None,
    backup: Some(Json::string("vb")),
  })
  let s3 = s2.set_in({
    cursor: ["c"],
    data: None,
    backup: Some(Json::string("vc")),
  })
  assert_eq(s3.pick("a").has_state(), true)
  assert_eq(s3.pick("b").has_state(), true)
  assert_eq(s3.pick("c").has_state(), true)

  let without_b = s3.remove_branch("b")
  assert_eq(without_b.pick("b").has_state(), false)
  assert_eq(without_b.pick("a").has_state(), true)

  let pruned = s3.prune_branches(["c"])
  assert_eq(pruned.pick("a").has_state(), false)
  assert_eq(pruned.pick("b").has_state(), false)
  assert_eq(pruned.pick("c").has_state(), true)
}
