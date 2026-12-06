///|
using @node {static_style}

///|
using @css {respo_style}

///|
#derive(ToJson)
priv struct EffectFocus {
  show : Bool
}

///|
impl @node.RespoEffect for EffectFocus with fn updated(self, el) -> Unit {
  if self.show {
    focus_element(el, button_name)
  }
}

///|
fn focus_element(el : @dom_ffi.Node, name : String) -> Unit {
  let element = el.reinterpret_as_element().query_selector("." + name)
  if element is Some(element) {
    element.focus()
  }
}

///|
#derive(ToJson)
priv struct EffectModalFade {
  show : Bool
}

///|
impl @node.RespoEffect for EffectModalFade with fn before_update(self, el) {
  if !self.show {
    if el.first_child() is Some(target) {
      if el.owner_document() is Some(document) {
        if document.body() is Some(body) {
          let cloned = target.clone_node(deep=true)
          body.append_child(cloned)
          let window = @dom_ffi.window()
          let immediate_call = fn() {
            let style = cloned.style()
            style.set_property("transition-duration", "200ms")
            style.set_property("opacity", "0")
            if cloned.first_child() is Some(card) {
              let card_style = card.style()
              card_style.set_property("transition-duration", "200ms")
              card_style.set_property(
                "transform", "scale(0.95) translate(0px,-16px)",
              )
            }
          }
          let _ = window.set_timeout(immediate_call, 10)
          let delay_call = fn() { cloned.remove() }
          let _ = window.set_timeout(delay_call, 220)
        }
      }
    }
  }
}

///|
impl @node.RespoEffect for EffectModalFade with fn updated(self, el) {
  if self.show {
    if el.first_child() is Some(target) {
      let style = target.style()
      if target.first_child() is Some(card) {
        let card_style = card.style()
        style.set_property("opacity", "0")
        card_style.set_property("transform", "scale(0.95) translate(0px,-10px)")
        let call = fn() {
          style.set_property("transition-duration", "200ms")
          card_style.set_property("transition-duration", "200ms")
          style.set_property("opacity", "1")
          card_style.set_property("transform", "scale(1) translate(0px,0px)")
        }
        let window = @dom_ffi.window()
        let _ = window.set_timeout(call, 10)
      }
    }
  }
}

///|
#derive(ToJson)
priv struct EffectDrawerFade {
  show : Bool
}

///|
impl @node.RespoEffect for EffectDrawerFade with fn before_update(self, el) {
  if !self.show {
    if el.first_child() is Some(target) {
      if el.owner_document() is Some(document) {
        if document.body() is Some(body) {
          let cloned = target.clone_node(deep=true)
          body.append_child(cloned)
          let window = @dom_ffi.window()
          let immediate_call = fn() {
            let style = cloned.style()
            style.set_property("transition-duration", "220ms")
            style.set_property("opacity", "0")
            if cloned.first_child() is Some(card) {
              let card_style = card.style()
              card_style.set_property("transition-duration", "220ms")
              card_style.set_property("transform", "translate(100%,0px)")
            }
          }
          let _ = window.set_timeout(immediate_call, 10)
          let delay_call = fn() { cloned.remove() }
          let _ = window.set_timeout(delay_call, 240)
        }
      }
    }
  }
}

///|
impl @node.RespoEffect for EffectDrawerFade with fn updated(self, el) {
  if self.show {
    if el.first_child() is Some(target) {
      let style = target.style()
      if target.first_child() is Some(card) {
        let card_style = card.style()
        style.set_property("opacity", "0")
        card_style.set_property("transform", "translate(100%, 0px)")
        let call = fn() {
          style.set_property("transition-duration", "220ms")
          card_style.set_property("transition-duration", "220ms")
          style.set_property("opacity", "1")
          card_style.set_property("transform", "translate(0px,0px)")
        }
        let window = @dom_ffi.window()
        let _ = window.set_timeout(call, 10)
      }
    }
  }
}

///|
#derive(ToJson, Default)
priv struct EffectModalClose {}

///|
extern "js" fn raw_event_key(e : @dom_ffi.Event) -> String =
  #| (e) => (e && typeof e.key === 'string') ? e.key : ''

///|
impl @node.RespoEffect for EffectModalClose with fn mounted(_self, el) {
  let window = @dom_ffi.window()
  let listener : (@dom_ffi.Event) -> Unit = fn(event : @dom_ffi.Event) {
    if raw_event_key(event) == "Escape" {
      let init_dict = @dom_ffi.KeyboardEventInit::new()
      init_dict.set_key("Escape")
      init_dict.set_code("Escape")
      let new_event = @dom_ffi.KeyboardEvent::new_with_init_dict(
        "keydown", init_dict,
      )
      let _ = el.dispatch_event(new_event)
    }
  }
  window.reinterpret_as_event_target().add_event_listener("keydown", listener)
  el.to_js_object().set(temp_listener, @dom_ffi.v_to_js_obscure(listener))
}

///|
impl @node.RespoEffect for EffectModalClose with fn before_unmount(_self, el) {
  let el_obj = el.to_js_object()
  if el_obj.has(temp_listener) {
    let listener : (@dom_ffi.Event) -> Unit = @dom_ffi.js_obscure_to_v(
      el_obj.get(temp_listener),
    )
    let window = @dom_ffi.window()
    window
    .reinterpret_as_event_target()
    .remove_event_listener("keydown", listener)
    let _ = el_obj.delete(temp_listener)
  }
}

///|
let temp_listener : String = "__respo_esc_listener"

///|
/// Handle global Escape keydown event to close an open dialog.
pub fn[T, G] comp_esc_listener(
  _show : Bool,
  on_close~ : (@node.DispatchFn[T]) -> Unit,
) -> @node.RespoNode[T, G] {
  let effect_modal_close_data : EffectModalClose = Default::default()
  @node.RespoComponent::named(
    "esc-listener",
    effects=[effect_modal_close_data],
    input(value="", style=respo_style(display=None), on_keydown=fn(
      e,
      dispatch,
    ) {
      if e is Keyboard(key~, ..) && key == "Escape" {
        on_close(dispatch)
      }
    }),
  ).to_node()
}

///|
let css_backdrop : String = static_style([
  (
    "&",
    respo_style(
      background_color=Var("--respo-backdrop"),
      position=Fixed,
      z_index=999,
      padding=16 |> Px,
    ),
  ),
])

///|
let css_modal_card : String = static_style([
  (
    "&",
    respo_style(
      background_color=Var("--respo-surface"),
      color=Var("--respo-text"),
      max_width=520 |> Px,
      width=100 |> Percent,
      max_height=85 |> Vh,
      overflow=Auto,
      border_radius=10.0,
      border=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      box_shadow="var(--respo-shadow-lg)",
      margin=Auto,
      padding=20 |> Px,
    ),
  ),
])

///|
let css_drawer_card : String = static_style([
  (
    "&",
    respo_style(
      background_color=Var("--respo-surface"),
      color=Var("--respo-text"),
      max_width=Vw(90),
      width=420 |> Px,
      height=100 |> Vh,
      overflow=Auto,
      top=0 |> Px,
      right=0 |> Px,
      bottom=0 |> Px,
      position=Absolute,
      border_left=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
      box_shadow="-4px 0 24px 0 hsla(0, 0%, 0%, 0.18)",
      transform_property=["transform", "opacity"],
    ),
  ),
])

///|
let css_dialog_header : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=SpaceBetween,
      align_items=Center,
      padding_top=14 |> Px,
      padding_right=18 |> Px,
      padding_bottom=12 |> Px,
      padding_left=18 |> Px,
      border_bottom=@css.CssBorder::new(
        width=1,
        style=Solid,
        color=Var("--respo-border"),
      ),
    ),
  ),
])

///|
let css_dialog_title : String = static_style([
  ("&", respo_style(font_size=16, font_weight="600", color=Var("--respo-text"))),
])

///|
let css_dialog_close_btn : String = static_style([
  (
    "&",
    respo_style(
      display=InlineFlex,
      align_items=Center,
      justify_content=Center,
      width=28 |> Px,
      height=28 |> Px,
      border_radius=6,
      border=@css.CssBorder::new(width=0, style=Solid, color=Transparent),
      background_color=Transparent,
      color=Var("--respo-text-muted"),
      font_size=18,
      line_height=Px(18),
      cursor=Pointer,
      padding=0 |> Px,
      transition="background-color 150ms ease, color 150ms ease",
    ),
  ),
  (
    "&:hover",
    respo_style(
      background_color=Var("--respo-surface-subtle"),
      color=Var("--respo-text"),
    ),
  ),
])

///|
let css_dialog_body : String = static_style([
  ("&", respo_style(padding=18 |> Px, overflow=Auto, flex=1)),
])

///|
let css_dialog_footer : String = static_style([
  (
    "&",
    respo_style(
      display=Flex,
      flex_direction=Row,
      justify_content=FlexEnd,
      align_items=Center,
      gap=8 |> Px,
      margin_top=16 |> Px,
    ),
  ),
])

///|
let css_dialog_message : String = static_style([
  (
    "&",
    respo_style(font_size=14, line_height=Em(1.6), color=Var("--respo-text")),
  ),
])
