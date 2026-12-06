///|
pub(all) struct RespoComponent[T, G] {
  name : String
  effects : Array[RespoEffectBox]
  tree : RespoNode[T, G]
  /// 用于监听全局分发事件的处理函数（可选）
  listeners : ((G, DispatchFn[T]) -> Unit raise RespoCommonError)?
}

///|
pub impl[T, G] Eq for RespoComponent[T, G] with fn equal(
  self : RespoComponent[T, G],
  other : RespoComponent[T, G],
) -> Bool {
  if self.name != other.name {
    return false
  }
  if !(self.effects == other.effects) {
    return false
  }
  if !(self.tree == other.tree) {
    return false
  }
  // listeners 不参与比较，因为它们是函数
  true
}

///|
pub impl[T, G] Show for RespoComponent[T, G] with fn output(self, logger) {
  let ret = "(RespoComponent \{self.name})"
  logger.write_string(ret)
}

///|
pub extend RespoComponent with Show::{to_string}

///|
pub fn[T, G] RespoComponent::named(
  name : String,
  tree : RespoNode[T, G],
  effects~ : Array[&RespoEffect] = [],
  effect_boxes~ : Array[RespoEffectBox] = [],
  listeners~ : ((G, DispatchFn[T]) -> Unit raise RespoCommonError)? = None,
) -> RespoComponent[T, G] {
  let all_effects : Array[RespoEffectBox] = effects.map(fn(x) {
    x.build_effect()
  })
  for box in effect_boxes {
    all_effects.push(box)
  }
  { name, effects: all_effects, tree, listeners, }
}

///|
pub fn[T, G] RespoComponent::to_node(
  self : RespoComponent[T, G],
) -> RespoNode[T, G] {
  Component(self)
}

///|
pub fn[T, G] RespoComponent::to_cirru(self : RespoComponent[T, G]) -> Cirru {
  List([
    Leaf("component"),
    Leaf(self.name),
    // self.effects.to_cirru(), // TODO
    self.tree.to_cirru(),
  ])
}
