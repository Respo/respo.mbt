///|
/// `<form>` element with `on_submit` support.
pub fn[T, G] form(
  class_name? : String,
  class_list~ : Array[String] = [],
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  on_submit? : (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if on_submit is Some(handler) {
    event.set(Submit, handler)
  }
  Element({
    name: "form",
    attrs,
    event,
    style,
    children: children.mapi(fn(idx, child) {
      (RespoIndexKey(idx.to_string()), child)
    }),
  })
}

///|
/// `<label>` element with `html_for` support.
pub fn[T, G] label(
  class_name? : String,
  class_list~ : Array[String] = [],
  html_for? : String,
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  on_click? : (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if html_for is Some(target) {
    attrs.set("htmlFor", target)
  }
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  if on_click is Some(handler) {
    event.set(Click, handler)
  }
  Element({
    name: "label",
    attrs,
    event,
    style,
    children: children.mapi(fn(idx, child) {
      (RespoIndexKey(idx.to_string()), child)
    }),
  })
}

///|
/// `<select>` element with controlled `value` and `on_change` support.
pub fn[T, G] select(
  class_name? : String,
  class_list~ : Array[String] = [],
  value? : String,
  name? : String,
  id? : String,
  disabled? : Bool,
  multiple? : Bool,
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  on_change? : (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if value is Some(v) {
    attrs.set("value", v)
  }
  if name is Some(n) {
    attrs.set("name", n)
  }
  if id is Some(i) {
    attrs.set("id", i)
  }
  if disabled is Some(d) {
    attrs.set("disabled", if d { "true" } else { "false" })
  }
  if multiple is Some(m) {
    attrs.set("multiple", if m { "true" } else { "false" })
  }
  if on_change is Some(handler) {
    event.set(Change, handler)
  }
  Element({
    name: "select",
    attrs,
    event,
    style,
    children: children.mapi(fn(idx, child) {
      (RespoIndexKey(idx.to_string()), child)
    }),
  })
}

///|
/// Keyed `<select>` element for dynamic option lists.
pub fn[T, G] select_listed(
  class_name? : String,
  class_list~ : Array[String] = [],
  value? : String,
  disabled? : Bool,
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  on_change? : (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  children : Array[(RespoIndexKey, RespoNode[T, G])],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if value is Some(v) {
    attrs.set("value", v)
  }
  if disabled is Some(d) {
    attrs.set("disabled", if d { "true" } else { "false" })
  }
  if on_change is Some(handler) {
    event.set(Change, handler)
  }
  Element({ name: "select", attrs, event, style, children, })
}

///|
/// `<option>` element for use inside `<select>`.
pub fn[T, G] option(
  value~ : String,
  inner_text? : String,
  selected? : Bool,
  disabled? : Bool,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
) -> RespoNode[T, G] {
  attrs.set("value", value)
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  if selected is Some(s) {
    attrs.set("selected", if s { "true" } else { "false" })
  }
  if disabled is Some(d) {
    attrs.set("disabled", if d { "true" } else { "false" })
  }
  Element({ name: "option", attrs, event: Map([]), style, children: [], })
}

///|
/// Controlled checkbox `<input type="checkbox">` convenience helper.
/// Emits `RespoEvent::Check(checked~, value~, original_event~)` on `on_change`.
pub fn[T, G] checkbox(
  class_name? : String,
  class_list~ : Array[String] = [],
  checked~ : Bool,
  disabled? : Bool,
  id? : String,
  name? : String,
  value? : String,
  attrs~ : Map[String, String] = Map([]),
  event~ : Map[
    RespoEventType,
    (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
  ] = Map([]),
  style~ : RespoStyle = respo_style(),
  on_change? : (RespoEvent, DispatchFn[T]) -> Unit raise RespoCommonError,
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  attrs.set("type", "checkbox")
  attrs.set("checked", if checked { "true" } else { "false" })
  if disabled is Some(d) {
    attrs.set("disabled", if d { "true" } else { "false" })
  }
  if id is Some(i) {
    attrs.set("id", i)
  }
  if name is Some(n) {
    attrs.set("name", n)
  }
  if value is Some(v) {
    attrs.set("value", v)
  }
  if on_change is Some(handler) {
    event.set(Change, handler)
  }
  Element({ name: "input", attrs, event, style, children: [], })
}

///|
/// `<progress>` element.
pub fn[T, G] progress(
  class_name? : String,
  class_list~ : Array[String] = [],
  value? : Float,
  max? : Float,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if value is Some(v) {
    attrs.set("value", v.to_string())
  }
  if max is Some(m) {
    attrs.set("max", m.to_string())
  }
  Element({ name: "progress", attrs, event: Map([]), style, children: [], })
}

///|
/// `<fieldset>` element.
pub fn[T, G] fieldset(
  class_name? : String,
  class_list~ : Array[String] = [],
  disabled? : Bool,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children : Array[RespoNode[T, G]],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if disabled is Some(d) {
    attrs.set("disabled", if d { "true" } else { "false" })
  }
  Element({
    name: "fieldset",
    attrs,
    event: Map([]),
    style,
    children: children.mapi(fn(idx, child) {
      (RespoIndexKey(idx.to_string()), child)
    }),
  })
}

///|
/// `<legend>` element.
pub fn[T, G] legend(
  class_name? : String,
  class_list~ : Array[String] = [],
  inner_text? : String,
  attrs~ : Map[String, String] = Map([]),
  style~ : RespoStyle = respo_style(),
  children~ : Array[RespoNode[T, G]] = [],
) -> RespoNode[T, G] {
  if combile_classes(class_name, class_list) is Some(cls) {
    attrs.set("class", cls)
  }
  if inner_text is Some(txt) {
    attrs.set("innerText", txt)
  }
  Element({
    name: "legend",
    attrs,
    event: Map([]),
    style,
    children: children.mapi(fn(idx, child) {
      (RespoIndexKey(idx.to_string()), child)
    }),
  })
}
