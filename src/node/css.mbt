///|
let class_name_in_tags : @hashset.HashSet[String] = @hashset.HashSet([])

///|
/// Ordered registry of all static CSS entries `(id, css_text)` for SSR / static extraction.
let static_style_registry : Array[(String, String)] = []

///|
let static_style_tag_id : String = "respo-static-styles"

///|
extern "js" fn is_browser_dom_available() -> Bool =
  #| () => typeof document !== "undefined" && document !== null && document.head != null

///|
extern "js" fn preloaded_css_contains_id(id : String) -> Bool =
  #| (id) => {
  #|   if (typeof document === "undefined" || !document || !document.head) return false;
  #|   const sheets = document.querySelectorAll('style[data-respo-static="preloaded"]');
  #|   if (!sheets || sheets.length === 0) return false;
  #|   const marker = "/* " + id + " */";
  #|   for (let i = 0; i < sheets.length; i++) {
  #|     const text = sheets[i].textContent || "";
  #|     if (text.indexOf(marker) !== -1) return true;
  #|   }
  #|   return false;
  #| }

///|
extern "js" fn append_to_shared_style_tag(
  tag_id : String,
  css_text : String,
) -> Unit =
  #| (tag_id, css_text) => {
  #|   if (typeof document === "undefined" || !document || !document.head) return;
  #|   let el = document.getElementById(tag_id);
  #|   if (!el) {
  #|     el = document.createElement("style");
  #|     el.id = tag_id;
  #|     el.setAttribute("data-respo-static", "runtime");
  #|     document.head.appendChild(el);
  #|   }
  #|   el.appendChild(document.createTextNode(css_text + "\n"));
  #| }

///|
extern "js" fn replace_shared_style_tag(
  tag_id : String,
  css_text : String,
) -> Unit =
  #| (tag_id, css_text) => {
  #|   if (typeof document === "undefined" || !document || !document.head) return;
  #|   let el = document.getElementById(tag_id);
  #|   if (!el) {
  #|     el = document.createElement("style");
  #|     el.id = tag_id;
  #|     el.setAttribute("data-respo-static", "runtime");
  #|     document.head.appendChild(el);
  #|   }
  #|   el.textContent = css_text;
  #| }

///|
fn register_static_css(id : String, css_text : String) -> Unit {
  if class_name_in_tags.contains(id) {
    return
  }
  class_name_in_tags.insert(id)
  static_style_registry.push((id, css_text))
  if is_browser_dom_available() && !preloaded_css_contains_id(id) {
    append_to_shared_style_tag(static_style_tag_id, css_text)
  }
}

///|
/// Extracts all registered static CSS rules into a single stylesheet string.
/// Useful for build-time static CSS extraction, SSR, or DevTools inspection.
pub fn extract_static_css() -> String {
  let buf = StringBuilder()
  for idx, entry in static_style_registry {
    if idx > 0 {
      buf.write_string("\n")
    }
    buf.write_string("/* ")
    buf.write_string(entry.0)
    buf.write_string(" */\n")
    buf.write_string(entry.1)
  }
  buf.to_string()
}

///|
/// Flushes all registered static CSS rules into the single shared `<style id="respo-static-styles">` tag.
pub fn flush_static_styles() -> Unit {
  if is_browser_dom_available() {
    replace_shared_style_tag(static_style_tag_id, extract_static_css())
  }
}

///|
/// Returns the number of registered static CSS entries.
pub fn static_style_count() -> Int32 {
  static_style_registry.length()
}

///|
/// Generate a deterministic CSS class name from a SourceLoc.
/// Preferred format (JSON): `{"pkg":"tiye/respo/main","filename":"task.mbt","start_line":118,...}`
/// -> `tiye_respo_main_task_118`
fn gen_class_name_from_loc(loc : SourceLoc) -> String {
  let json_str = loc.to_json_string()
  let parsed : Json? = Some(@json.parse(json_str[:])) catch { _ => None }
  match parsed {
    Some(Object(obj)) =>
      match (obj.get("pkg"), obj.get("filename"), obj.get("start_line")) {
        (Some(String(pkg)), Some(String(filename)), Some(Number(start_line, ..))
        ) => {
          let pkg_clean = pkg
            .replace_all(old="/", new="_")
            .replace_all(old=".", new="_")
          let file_clean = filename
            .replace_all(old=".mbt", new="")
            .replace_all(old=".", new="_")
          let line = start_line.to_int().to_string()
          match obj.get("start_column") {
            Some(Number(start_col, ..)) =>
              pkg_clean +
              "_" +
              file_clean +
              "_" +
              line +
              "_" +
              start_col.to_int().to_string()
            _ => pkg_clean + "_" + file_clean + "_" + line
          }
        }
        _ => gen_class_name_from_loc_fallback(loc)
      }
    _ => gen_class_name_from_loc_fallback(loc)
  }
}

///|
/// Fallback for SourceLoc string format: `file.mbt:line:col-line:col@namespace/module`
fn gen_class_name_from_loc_fallback(loc : SourceLoc) -> String {
  let loc_str = loc.to_string()
  let parts : Array[_] = loc_str.split("@").collect()
  fn clean_file_part(s : StringView) -> String {
    s
    .split("/src/")
    .last()
    .unwrap()
    .replace_all(old="/", new="_")
    .replace_all(old=".mbt", new="_")
    .replace_all(old=":", new="_")
    .replace_all(old=".", new="_")
    .to_owned()
  }

  if parts.length() >= 2 {
    let file_part = parts[0]
    let ns_part = parts[1]
    let ns_clean = ns_part
      .replace_all(old="/", new="_")
      .replace_all(old=".", new="_")
    (ns_clean + "_" + clean_file_part(file_part)).to_owned()
  } else {
    clean_file_part(loc_str[:])
  }
}

///|
/// use `static_style` instead
#callsite(autofill(loc))
#deprecated
pub fn[U : Show] declare_static_style(
  rules : Array[(U, RespoStyle)],
  loc~ : SourceLoc,
) -> String {
  static_style(rules, loc~)
}

///|
/// Declare a static scoped CSS class registered once in the static stylesheet.
/// Both `&` and `$0` in selectors are replaced across all occurrences with `.<class_name>`.
#callsite(autofill(loc))
pub fn[U : Show] static_style(
  rules : Array[(U, RespoStyle)],
  loc~ : SourceLoc,
) -> String {
  let gen_name = gen_class_name_from_loc(loc)
  if !class_name_in_tags.contains(gen_name) {
    let buf = StringBuilder()
    for pair in rules {
      let (query, properties) = pair
      let selector = Show::to_string(query)
        .replace_all(old="$0", new="." + gen_name)
        .replace_all(old="&", new="." + gen_name)
      buf.write_string(selector)
      buf.write_string(" {\n")
      buf.write_string(properties.to_string())
      buf.write_string("\n}\n")
    }
    register_static_css(gen_name, buf.to_string())
  }
  gen_name
}

///|
/// use `contained_static_style` instead
#callsite(autofill(loc))
#deprecated
pub fn[U : Show] declare_contained_style(
  rules : Array[(String?, U, RespoStyle)],
  loc~ : SourceLoc,
) -> String {
  contained_static_style(rules, loc~)
}

///|
/// Declare a static scoped CSS class supporting `@media` / `@container` / `@supports` wrappers.
#callsite(autofill(loc))
pub fn[U : Show] contained_static_style(
  rules : Array[(String?, U, RespoStyle)],
  loc~ : SourceLoc,
) -> String {
  let gen_name = gen_class_name_from_loc(loc)
  if !class_name_in_tags.contains(gen_name) {
    let buf = StringBuilder()
    for pair in rules {
      let (container, query, properties) = pair
      let selector = Show::to_string(query)
        .replace_all(old="$0", new="." + gen_name)
        .replace_all(old="&", new="." + gen_name)
      let rule_style = selector + " {\n" + properties.to_string() + "\n}\n"
      if container is Some(container) {
        buf.write_string(container)
        buf.write_string(" {\n")
        buf.write_string(rule_style)
        buf.write_string("}\n")
      } else {
        buf.write_string(rule_style)
      }
    }
    register_static_css(gen_name, buf.to_string())
  }
  gen_name
}

///|
/// Register unscoped global static CSS rules (e.g., resets, scrollbars, `:root`).
/// Unlike `static_style`, this does not allocate a dummy component class name.
pub fn static_global_style(
  id : String,
  rules : Array[(String, RespoStyle)],
) -> Unit {
  if class_name_in_tags.contains(id) {
    return
  }
  let buf = StringBuilder()
  for pair in rules {
    let (selector, properties) = pair
    buf.write_string(selector)
    buf.write_string(" {\n")
    buf.write_string(properties.to_string())
    buf.write_string("\n}\n")
  }
  register_static_css(id, buf.to_string())
}

///|
/// Register static CSS custom properties (design tokens) under a selector such as `:root` or `[data-respo-theme="dark"]`.
pub fn static_theme_vars(
  id : String,
  selector : String,
  vars : Array[(String, String)],
) -> Unit {
  if class_name_in_tags.contains(id) {
    return
  }
  let buf = StringBuilder()
  buf.write_string(selector)
  buf.write_string(" {\n")
  for pair in vars {
    let (name, val) = pair
    buf.write_string("  ")
    if !name.has_prefix("--") {
      buf.write_string("--")
    }
    buf.write_string(name)
    buf.write_string(": ")
    buf.write_string(val)
    buf.write_string(";\n")
  }
  buf.write_string("}\n")
  register_static_css(id, buf.to_string())
}

///|
/// Register a static `@keyframes` animation once and return its name.
pub fn static_keyframes(
  name : String,
  frames : Array[(String, RespoStyle)],
) -> String {
  let id = "keyframes_" + name
  if !class_name_in_tags.contains(id) {
    let buf = StringBuilder()
    buf.write_string("@keyframes ")
    buf.write_string(name)
    buf.write_string(" {\n")
    for pair in frames {
      let (stop, properties) = pair
      buf.write_string("  ")
      buf.write_string(stop)
      buf.write_string(" { ")
      buf.write_string(properties.to_string())
      buf.write_string(" }\n")
    }
    buf.write_string("}\n")
    register_static_css(id, buf.to_string())
  }
  name
}

///|
/// Conditional class-name composition helper (similar to `clsx`).
pub fn cx(items : Array[(String, Bool)]) -> String {
  let parts : Array[String] = []
  for item in items {
    let (cls, active) = item
    let trimmed = cls.trim(char_set=" ").to_owned()
    if active && !trimmed.is_empty() {
      parts.push(trimmed)
    }
  }
  parts.join(" ")
}

///|
/// Join optional class names into a single space-separated class string.
pub fn class_names(items : Array[String?]) -> String {
  let parts : Array[String] = []
  for item in items {
    if item is Some(cls) {
      let trimmed = cls.trim(char_set=" ").to_owned()
      if !trimmed.is_empty() {
        parts.push(trimmed)
      }
    }
  }
  parts.join(" ")
}
