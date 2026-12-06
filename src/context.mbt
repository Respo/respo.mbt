///|
let next_context_key_id : Ref[Int32] = Ref(1)

///|
fn[T] context_box(v : T) -> ObscureState = "%identity"

///|
fn[T] context_unbox(v : ObscureState) -> T = "%identity"

///|
/// Typed key for reading and providing immutable values in a `RespoContext`
/// (analogous to React's `createContext(defaultValue)`).
pub struct ContextKey[V] {
  id : Int32
  default_value : V
}

///|
pub fn[V] ContextKey::new(default_value : V) -> ContextKey[V] {
  let id = next_context_key_id.val
  next_context_key_id.val = id + 1
  { id, default_value, }
}

///|
/// Immutable, type-safe context map passed down component trees without prop-drilling.
pub struct RespoContext {
  priv entries : @immut/hashmap.HashMap[Int32, ObscureState]
}

///|
pub fn RespoContext::empty() -> RespoContext {
  { entries: @immut/hashmap.HashMap::empty(), }
}

///|
pub impl Default for RespoContext with fn default() -> RespoContext {
  RespoContext::empty()
}

///|
pub impl Eq for RespoContext with fn equal(
  self : RespoContext,
  other : RespoContext,
) -> Bool {
  if physical_equal(self, other) {
    return true
  }
  let self_arr = self.entries.to_array()
  let other_arr = other.entries.to_array()
  if self_arr.length() != other_arr.length() {
    return false
  }
  for k, v in self.entries {
    match other.entries.get(k) {
      Some(ov) => if !physical_equal(v, ov) { return false }
      None => return false
    }
  }
  true
}

///|
/// Returns a new `RespoContext` with `key` bound to `value` (immutable update).
pub fn[V] RespoContext::provide(
  self : RespoContext,
  key : ContextKey[V],
  value : V,
) -> RespoContext {
  { entries: self.entries.insert(key.id, context_box(value)), }
}

///|
/// Reads the value for `key`, falling back to `key.default_value` if not provided.
pub fn[V] RespoContext::read(self : RespoContext, key : ContextKey[V]) -> V {
  match self.entries.get(key.id) {
    Some(raw) => context_unbox(raw)
    None => key.default_value
  }
}

///|
/// Returns `true` if `key` has been explicitly provided in this context.
pub fn[V] RespoContext::has(self : RespoContext, key : ContextKey[V]) -> Bool {
  self.entries.get(key.id) is Some(_)
}

///|
/// Built-in theme mode backed by static CSS custom properties (`:root` / `[data-respo-theme="dark"]`).
#derive(Eq, ToJson, FromJson)
pub(all) enum RespoThemeMode {
  Light
  Dark
}

///|
pub impl Default for RespoThemeMode with fn default() -> RespoThemeMode {
  Light
}

///|
pub impl Show for RespoThemeMode with fn output(self, logger) {
  match self {
    Light => logger.write_string("light")
    Dark => logger.write_string("dark")
  }
}

///|
pub extend RespoThemeMode with Show::{to_string}

///|
/// Built-in context key for propagating `RespoThemeMode`.
pub let theme_context_key : ContextKey[RespoThemeMode] = ContextKey::new(Light)

///|
extern "js" fn js_set_document_theme(theme_name : String) -> Unit =
  #| (theme_name) => {
  #|   if (typeof document !== "undefined" && document && document.documentElement) {
  #|     document.documentElement.setAttribute("data-respo-theme", theme_name);
  #|   }
  #| }

///|
/// Applies `mode` to `document.documentElement[data-respo-theme]` so static theme CSS variables activate.
pub fn apply_theme_to_document(mode : RespoThemeMode) -> Unit {
  js_set_document_theme(mode.to_string())
}
