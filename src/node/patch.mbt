///|
pub fn[T, G] patch_tree(
  tree : RespoNode[T, G],
  old_tree : RespoNode[T, G],
  mount_target : @dom_ffi.Node,
  changes : Array[DomChange[T, G]],
  handle_event : (RespoEventMark) -> Unit raise RespoCommonError,
) -> Unit raise RespoCommonError {
  if mount_target.child_nodes().length() != 1 {
    raise RespoCommonError(
      "expected a single node under mount target, got: " +
      mount_target.child_nodes().length().to_string(),
    )
  }

  // handle BeforeUpdate before DOM changes
  for op in changes {
    match op {
      Effect(coord~, effect_type~, skip_indexes~, ..) =>
        if effect_type == BeforeUpdate {
          if mount_target.first_child() is Some(child) {
            let target = find_coord_dom_target(
              child,
              op.get_dom_path().to_array(),
            )
            let target_tree = load_coord_target_tree(tree, coord.to_array())
            match target_tree {
              Component(left) => {
                let { effects, .. } = left
                for idx, effect in effects.iter2() {
                  if !skip_indexes.contains(idx) {
                    let f = effect.handler
                    f(effect_type, target)
                  }
                }
              }
              _ =>
                @dom_ffi.warn_log(
                  "expected component for effects, got: \{target_tree}",
                )
            }
          } else {
            @dom_ffi.warn_log("target not found")
          }
        }
      _ => ()
    }
  }
  for op in changes {
    if mount_target.first_child() is Some(child) {
      let target = find_coord_dom_target(child, op.get_dom_path().to_array())
      match op {
        ModifyAttrs(set~, unset~, ..) => {
          let el = target.reinterpret_as_element()
          let tag_lower = el.tag_name().to_lower()
          for pair in set {
            let (k, v) = pair
            apply_dom_attr(el, tag_lower, k, v)
          }
          for k in unset {
            remove_dom_attr(el, tag_lower, k)
          }
        }
        ModifyStyle(set~, unset~, ..) => {
          let style = target.style()
          for s in unset {
            // CSSStyleDeclaration.removeProperty / setProperty expect kebab-case property names
            style.remove_property(s)
          }
          for pair in set {
            let (k, v) = pair
            style.set_property(k, v)
          }
        }
        ModifyEvent(add~, remove~, coord~, ..) => {
          let el = target.reinterpret_as_element()
          for k in remove {
            detach_event(el, k)
          }
          for k in add.iter() {
            attach_event(el, k, coord, handle_event)
          }
        }
        ReplaceElement(node~, coord~, ..) =>
          match target.parent_element() {
            Some(parent) => {
              let new_element = build_dom_tree(node, coord, handle_event)
              parent
              .reinterpret_as_node()
              .insert_before(new_element, Some(target))
              target.remove()
            }
            None =>
              raise RespoCommonError(
                "cannot replace element without parent at coord " +
                coord_path_to_cirru(coord).to_string(),
              )
          }
        ModifyChildren(operations~, coord~, ..) => {
          let base_tree = load_coord_target_tree(tree, coord.to_array())
          let old_base_tree = load_coord_target_tree(old_tree, coord.to_array())
          for op in operations {
            match op {
              Append(k, node) => {
                let next_coord = coord.push(Key(k))
                let new_element = build_dom_tree(node, next_coord, handle_event)
                target.append_child(new_element)
              }
              Prepend(k, node) => {
                let next_coord = coord.push(Key(k))
                let new_element = build_dom_tree(node, next_coord, handle_event)
                if target.child_nodes().is_empty() {
                  target.append_child(new_element)
                } else if target.first_child() is Some(base) {
                  target.insert_before(new_element, Some(base))
                } else {
                  target.append_child(new_element)
                }
              }
              RemoveAt(idx) => {
                let child = target
                  .children()
                  .get(idx.reinterpret_as_int())
                  .unwrap()
                target.remove_child(child.reinterpret_as_node())
              }
              InsertAfter(idx, k, node) => {
                let children = target.children()
                if idx >= children.length().reinterpret_as_uint() {
                  raise RespoCommonError(
                    "child to insert not found at " + idx.to_string(),
                  )
                } else {
                  let handler = handle_event
                  let next_coord = coord.push(Key(k))
                  let new_element = build_dom_tree(node, next_coord, handler)
                  match
                    (idx + 1).compare(children.length().reinterpret_as_uint()) {
                    -1 => {
                      let child = children
                        .get(idx.reinterpret_as_int() + 1)
                        .unwrap()
                      target.insert_before(
                        new_element,
                        Some(child.reinterpret_as_node()),
                      )
                    }
                    0 => target.append_child(new_element)
                    1 =>
                      raise RespoCommonError(
                        "out of bounds: " +
                        idx.to_string() +
                        " of " +
                        children.length().to_string() +
                        " at coord " +
                        coord_path_to_cirru(coord).to_string(),
                      )
                    _ => ()
                  }
                }
              }
              NestedEffect(
                nested_coord~,
                nested_dom_path~,
                effect_type~,
                skip_indexes~,
              ) => {
                let target_tree = if effect_type == BeforeUnmount {
                  load_coord_target_tree(
                    old_base_tree,
                    nested_coord.to_array()[:],
                  )
                } else {
                  load_coord_target_tree(base_tree, nested_coord.to_array()[:])
                }
                let nested_el = find_coord_dom_target(
                  target,
                  nested_dom_path.to_array(),
                )
                match target_tree {
                  Component({ effects, .. }) =>
                    for idx, effect in effects {
                      if !skip_indexes.contains(idx) {
                        let f = effect.handler
                        f(effect_type, nested_el)
                      }
                    }
                  _ =>
                    @dom_ffi.warn_log(
                      "expected component for effects, got: \{target_tree}",
                    )
                }
              }
            }
          }
        }
        Effect(coord~, effect_type~, skip_indexes~, ..) => {
          if effect_type == BeforeUpdate {
            continue
          }
          let target_tree = if effect_type == BeforeUnmount {
            load_coord_target_tree(old_tree, coord.to_array()[:])
          } else {
            load_coord_target_tree(tree, coord.to_array()[:])
          }
          match target_tree {
            Component({ effects, .. }) =>
              for idx, effect in effects {
                if !skip_indexes.contains(idx) {
                  let f = effect.handler
                  f(effect_type, target)
                }
              }
            _ =>
              @dom_ffi.warn_log(
                "expected component for effects, got: \{target_tree}",
              )
          }
        }
      }
    } else {
      @dom_ffi.warn_log("target not found")
    }
  }
}

///|
fn find_coord_dom_target(
  mount_target : @dom_ffi.Node,
  coord : Array[UInt32],
) -> @dom_ffi.Node raise RespoCommonError {
  let mut target = mount_target
  for idx in coord {
    let child = target.child_nodes().get(idx.reinterpret_as_int())
    if child is None {
      raise RespoCommonError("no child at index " + idx.to_string())
    }
    target = child.unwrap_or_error(
      RespoCommonError("does not find child at index: " + idx.to_string()),
    )
  }
  target
}

///|
extern "js" fn event_as_mouse(e : @dom_ffi.Event) -> @dom_ffi.MouseEvent =
  #| (e) => e

///|
extern "js" fn event_as_keyboard(e : @dom_ffi.Event) -> @dom_ffi.KeyboardEvent =
  #| (e) => e

///|
extern "js" fn event_as_input(e : @dom_ffi.Event) -> @dom_ffi.InputEvent =
  #| (e) => e

///|
extern "js" fn event_as_focus(e : @dom_ffi.Event) -> @dom_ffi.FocusEvent =
  #| (e) => e

///|
extern "js" fn event_as_blur(e : @dom_ffi.Event) -> @dom_ffi.BlurEvent =
  #| (e) => e

///|
extern "js" fn event_as_drag(e : @dom_ffi.Event) -> @dom_ffi.DragEvent =
  #| (e) => e

///|
extern "js" fn event_as_wheel(e : @dom_ffi.Event) -> @dom_ffi.WheelEvent =
  #| (e) => e

///|
extern "js" fn event_composition_data(e : @dom_ffi.Event) -> String =
  #| (e) => (e && typeof e.data === 'string') ? e.data : ''

///|
extern "js" fn input_element_type(el : @dom_ffi.Element) -> String =
  #| (el) => (el && typeof el.type === 'string') ? el.type.toLowerCase() : ''

///|
fn listener_storage_key(key : RespoEventType) -> String {
  "__respo_ev_" + key.dom_event_name()
}

///|
/// Detaches a previously attached Respo event listener from a DOM element.
pub fn detach_event(element : @dom_ffi.Element, key : RespoEventType) -> Unit {
  let obj = element.to_js_object()
  let storage_key = listener_storage_key(key)
  if obj.has(storage_key) {
    let prev : (@dom_ffi.Event) -> Unit = @dom_ffi.js_obscure_to_v(
      obj.get(storage_key),
    )
    element
    .reinterpret_as_event_target()
    .remove_event_listener(key.dom_event_name(), prev)
    let _ = obj.delete(storage_key)
  }
}

///|
/// Attaches a Respo event listener to any DOM element via EventTarget.
pub fn attach_event(
  element : @dom_ffi.Element,
  key : RespoEventType,
  coord : @immut/vector.Vector[RespoCoord],
  handle_event : (RespoEventMark) -> Unit raise RespoCommonError,
) -> Unit {
  // Ensure no duplicate listener remains on the same element + event type
  detach_event(element, key)
  let listener : (@dom_ffi.Event) -> Unit = fn(raw_event : @dom_ffi.Event) {
    let event_info : RespoEvent = match key {
      Click
      | DblClick
      | MouseEnter
      | MouseLeave
      | MouseDown
      | MouseUp
      | MouseMove
      | ContextMenu => {
        let e = event_as_mouse(raw_event)
        RespoEvent::Click(
          client_x=e.client_x(),
          client_y=e.client_y(),
          original_event=e,
        )
      }
      Keydown | Keyup | Keypress => {
        let e = event_as_keyboard(raw_event)
        RespoEvent::Keyboard(
          key=e.key(),
          key_code=e.key_code(),
          shift_key=e.shift_key(),
          ctrl_key=e.ctrl_key(),
          alt_key=e.alt_key(),
          meta_key=e.meta_key(),
          repeat=e.repeat(),
          original_event=e,
        )
      }
      Input => {
        let e = event_as_input(raw_event)
        let el = e.target()
        let value = match el.tag_name() {
          "INPUT" => el.reinterpret_as_html_input_element().value()
          "TEXTAREA" => el.reinterpret_as_html_textarea_element().value()
          "SELECT" => el.reinterpret_as_html_select_element().value()
          _ => el.text_content()
        }
        RespoEvent::Input(value~, original_event=e)
      }
      Change => {
        let e = event_as_input(raw_event)
        let el = e.target()
        let tag = el.tag_name()
        if tag == "INPUT" {
          let t = input_element_type(el)
          let input_el = el.reinterpret_as_html_input_element()
          if t == "checkbox" || t == "radio" {
            RespoEvent::Check(
              checked=input_el.checked(),
              value=input_el.value(),
              original_event=raw_event,
            )
          } else {
            RespoEvent::Input(value=input_el.value(), original_event=e)
          }
        } else if tag == "TEXTAREA" {
          RespoEvent::Input(
            value=el.reinterpret_as_html_textarea_element().value(),
            original_event=e,
          )
        } else if tag == "SELECT" {
          RespoEvent::Input(
            value=el.reinterpret_as_html_select_element().value(),
            original_event=e,
          )
        } else {
          RespoEvent::Input(value=el.text_content(), original_event=e)
        }
      }
      Submit => RespoEvent::Submit(original_event=raw_event)
      Focus => RespoEvent::Focus(event_as_focus(raw_event))
      Blur => RespoEvent::Blur(event_as_blur(raw_event))
      Wheel => {
        let e = event_as_wheel(raw_event)
        RespoEvent::Wheel(
          delta_x=e.delta_x(),
          delta_y=e.delta_y(),
          delta_mode=e.delta_mode(),
          original_event=e,
        )
      }
      Scroll => RespoEvent::Scroll(original_event=raw_event)
      CompositionStart | CompositionEnd =>
        RespoEvent::Composition(
          data=event_composition_data(raw_event),
          original_event=raw_event,
        )
      DragStart | DragEnd | DragOver | DragEnter | DragLeave | Drop => {
        let e = event_as_drag(raw_event)
        RespoEvent::Drag(
          client_x=e.client_x(),
          client_y=e.client_y(),
          data_transfer=e.data_transfer(),
          original_event=e,
        )
      }
    }
    handle_event({ coord, name: key, event_info, }) catch {
      e => @dom_ffi.error_log("handle \{key} event: " + e.to_string())
    }
  }
  element
  .reinterpret_as_event_target()
  .add_event_listener(key.dom_event_name(), listener)
  element
  .to_js_object()
  .set(listener_storage_key(key), @dom_ffi.v_to_js_obscure(listener))
}

///|
pub fn kabab_to_camel_case(s : String) -> String {
  let mut ret = ""
  let mut upper = false
  for c in s {
    if c == '-' {
      upper = true
    } else if upper {
      ret = ret + c.to_string().to_upper()
      upper = false
    } else {
      ret = ret + c.to_string()
    }
  }
  ret
}
