///|
/// Declarative closure-based effect helper (similar to React `useEffect(fn, deps)`),
/// backed by Respo's JSON-diffed `RespoEffectBox`.
pub fn fn_effect(
  deps~ : Json,
  mounted? : (@dom_ffi.Node) -> Unit,
  before_update? : (@dom_ffi.Node) -> Unit,
  updated? : (@dom_ffi.Node) -> Unit,
  before_unmount? : (@dom_ffi.Node) -> Unit,
) -> RespoEffectBox {
  {
    args: deps,
    handler: fn(effect_type, el) {
      match effect_type {
        Mounted => if mounted is Some(f) { f(el) }
        BeforeUpdate => if before_update is Some(f) { f(el) }
        Updated => if updated is Some(f) { f(el) }
        BeforeUnmount => if before_unmount is Some(f) { f(el) }
      }
    },
  }
}

///|
/// Mutable handle to a mounted DOM element (similar to React `useRef<HTMLElement>`).
/// Safe to store alongside immutable state when wrapped in `StateRef` or kept at component/app level.
pub struct DomRef {
  cell : Ref[@dom_ffi.Element?]
}

///|
pub fn DomRef::new() -> DomRef {
  { cell: Ref(None), }
}

///|
pub fn DomRef::get(self : DomRef) -> @dom_ffi.Element? {
  self.cell.val
}

///|
pub fn DomRef::focus(self : DomRef) -> Unit {
  if self.cell.val is Some(el) {
    el.focus()
  }
}

///|
extern "js" fn js_element_blur(el : @dom_ffi.Element) -> Unit =
  #| (el) => { if (el && typeof el.blur === 'function') el.blur(); }

///|
extern "js" fn js_element_scroll_into_view(el : @dom_ffi.Element) -> Unit =
  #| (el) => { if (el && typeof el.scrollIntoView === 'function') el.scrollIntoView({ behavior: 'smooth', block: 'nearest' }); }

///|
pub fn DomRef::blur(self : DomRef) -> Unit {
  if self.cell.val is Some(el) {
    js_element_blur(el)
  }
}

///|
pub fn DomRef::scroll_into_view(self : DomRef) -> Unit {
  if self.cell.val is Some(el) {
    js_element_scroll_into_view(el)
  }
}

///|
/// Creates a `RespoEffectBox` that binds a component's root DOM element to `dom_ref` on mount
/// and clears it on unmount.
pub fn bind_dom_ref(dom_ref : DomRef) -> RespoEffectBox {
  let set_ref = fn(node : @dom_ffi.Node) {
    dom_ref.cell.val = Some(node.reinterpret_as_element())
  }
  fn_effect(deps=Json::string("dom-ref"), mounted=set_ref, updated=set_ref, before_unmount=fn(
    _node,
  ) {
    dom_ref.cell.val = None
  })
}

///|
/// Creates a `RespoEffectBox` that auto-focuses the component root (or matching descendant `selector`)
/// whenever `active` transitions to `true`.
pub fn effect_auto_focus(selector? : String, active~ : Bool) -> RespoEffectBox {
  let do_focus = fn(node : @dom_ffi.Node) {
    if active {
      let el = node.reinterpret_as_element()
      match selector {
        Some(sel) => if el.query_selector(sel) is Some(found) { found.focus() }
        None => el.focus()
      }
    }
  }
  fn_effect(deps=Json::boolean(active), mounted=do_focus, updated=do_focus)
}
