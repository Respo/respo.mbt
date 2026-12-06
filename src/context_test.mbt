///|
test "RespoContext provide, read, has, and immutability" {
  let key_locale : @respo.ContextKey[String] = @respo.ContextKey::new("en-US")
  let key_scale : @respo.ContextKey[Int32] = @respo.ContextKey::new(1)
  let ctx0 = @respo.RespoContext::empty()
  assert_eq(ctx0.has(key_locale), false)
  assert_eq(ctx0.read(key_locale), "en-US")
  assert_eq(ctx0.read(key_scale), 1)

  let ctx1 = ctx0.provide(key_locale, "zh-CN")
  assert_eq(ctx0.has(key_locale), false)
  assert_eq(ctx1.has(key_locale), true)
  assert_eq(ctx1.read(key_locale), "zh-CN")
  assert_eq(ctx1.read(key_scale), 1)

  let ctx2 = ctx1.provide(key_scale, 2)
  assert_eq(ctx2.read(key_locale), "zh-CN")
  assert_eq(ctx2.read(key_scale), 2)
  assert_eq(ctx1.read(key_scale), 1)
}

///|
test "comp_error_boundary catches RespoCommonError and renders fallback" {
  let ok_node : @node.RespoNode[Unit, Unit] = @respo.comp_error_boundary(
    fallback=fn(_err) { @node.text_node("fallback") },
    fn() { @node.text_node("ok") },
  )
  assert_eq(ok_node.to_cirru().to_string().contains("ok"), true)

  let err_node : @node.RespoNode[Unit, Unit] = @respo.comp_error_boundary(
    fallback=fn(err) { @node.text_node("caught:" + err.to_string()) },
    fn() raise @node.RespoCommonError { raise @node.RespoCommonError("boom") },
  )
  assert_eq(
    err_node.to_cirru().to_string().contains("caught:(RespoError boom)"),
    true,
  )
}
