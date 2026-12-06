///|
/// Lightweight hidden placeholder element for conditional rendering.
pub fn[T, G] empty_node() -> RespoNode[T, G] {
  Element({
    name: "span",
    attrs: Map([("data-respo-empty", "true")]),
    event: Map([]),
    style: respo_style(display=None),
    children: [],
  })
}

///|
/// Conditional rendering helper (React `{cond && <Comp />}` style).
/// Returns `f()` when `cond` is true, or `empty_node()` otherwise.
pub fn[T, G] when_node(
  cond : Bool,
  render : () -> RespoNode[T, G],
) -> RespoNode[T, G] {
  if cond {
    render()
  } else {
    empty_node()
  }
}

///|
/// Optional rendering helper: renders `f(value)` if `Some(value)`, else `empty_node()`.
pub fn[T, G, V] maybe_node(
  opt : V?,
  render : (V) -> RespoNode[T, G],
) -> RespoNode[T, G] {
  match opt {
    Some(v) => render(v)
    None => empty_node()
  }
}

///|
/// Filters out `None` entries from an array of optional child nodes.
pub fn[T, G] compact_children(
  children : Array[RespoNode[T, G]?],
) -> Array[RespoNode[T, G]] {
  let out : Array[RespoNode[T, G]] = []
  for item in children {
    if item is Some(node) {
      out.push(node)
    }
  }
  out
}

///|
/// Creates any HTML element with explicitly keyed children for O(n) key-based diffing.
pub fn[T, G] create_list_element(
  name : String,
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[(RespoIndexKey, RespoNode[T, G])],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  Element({ name, attrs, event, style, children, })
}

///|
fn[T, G] simple_container(
  tag : String,
  class_name : String?,
  class_list : Array[String],
  attrs : Map[String, String],
  event : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ],
  style : RespoStyle,
  on_click : ((RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError)?,
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if on_click is Some(handler) {
    event.set(Click, handler)
  }
  Element({
    name: tag,
    attrs,
    event,
    style,
    children: children.mapi(fn(idx, child) {
      (RespoIndexKey(idx.to_string()), child)
    }),
  })
}

///|
pub fn[T, G] ul(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "ul",
    class_name,
    class_list,
    attrs,
    event,
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] ul_listed(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[(RespoIndexKey, RespoNode[T, G])],
) -> RespoNode[T, G] {
  create_list_element(
    "ul",
    class_name?,
    class_list~,
    attrs~,
    event~,
    style~,
    children,
  )
}

///|
pub fn[T, G] ol(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "ol",
    class_name,
    class_list,
    attrs,
    event,
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] ol_listed(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[(RespoIndexKey, RespoNode[T, G])],
) -> RespoNode[T, G] {
  create_list_element(
    "ol",
    class_name?,
    class_list~,
    attrs~,
    event~,
    style~,
    children,
  )
}

///|
pub fn[T, G] table(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "table",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] thead(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "thead",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] tbody(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "tbody",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] tbody_listed(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[(RespoIndexKey, RespoNode[T, G])],
) -> RespoNode[T, G] {
  create_list_element(
    "tbody",
    class_name?,
    class_list~,
    attrs~,
    style~,
    children,
  )
}

///|
pub fn[T, G] tfoot(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "tfoot",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] tr(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  on_click? : (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "tr", class_name, class_list, attrs, event, style, on_click, children,
  )
}

///|
pub fn[T, G] th(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "th",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] td(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "td",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] header(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "header",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] footer(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "footer",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] main_(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "main",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] nav(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "nav",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] section(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "section",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] article(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "article",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] aside(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  simple_container(
    "aside",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] details(
  class_name? : String,
  class_list~ : Array[String] = [],
  open? : Bool,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  if open is Some(o) {
    attrs.set("open", if o { "true" } else { "false" })
  }
  simple_container(
    "details",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] summary(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "summary",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] small(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "small",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] strong(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "strong",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] em(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "em",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] mark(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "mark",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}

///|
pub fn[T, G] del(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  simple_container(
    "del",
    class_name,
    class_list,
    attrs,
    Map([]),
    style,
    None,
    children,
  )
}
