///|
/// Wraps basic DOM event types with commonly-used properties extracted.
/// This provides a unified interface for handling different event types in Respo applications.
pub(all) enum RespoEvent {
  Click(
    client_x~ : Float,
    client_y~ : Float,
    original_event~ : @dom_ffi.MouseEvent,
  )
  Keyboard(
    key~ : String,
    key_code~ : UInt32,
    shift_key~ : Bool,
    ctrl_key~ : Bool,
    alt_key~ : Bool,
    meta_key~ : Bool,
    repeat~ : Bool,
    original_event~ : @dom_ffi.KeyboardEvent,
  )
  Input(value~ : String, original_event~ : @dom_ffi.InputEvent)
  Check(checked~ : Bool, value~ : String, original_event~ : @dom_ffi.Event)
  Submit(original_event~ : @dom_ffi.Event)
  Focus(@dom_ffi.FocusEvent)
  Blur(@dom_ffi.BlurEvent)
  Drag(
    client_x~ : Float,
    client_y~ : Float,
    data_transfer~ : @dom_ffi.DataTransfer?,
    original_event~ : @dom_ffi.DragEvent,
  )
  Wheel(
    delta_x~ : Float,
    delta_y~ : Float,
    delta_mode~ : Int32,
    original_event~ : @dom_ffi.WheelEvent,
  )
  Scroll(original_event~ : @dom_ffi.Event)
  Composition(data~ : String, original_event~ : @dom_ffi.Event)
}

///|
pub impl Show for RespoEvent with fn output(self, logger) {
  let ret = match self {
    Click(..) => "(Click)"
    Keyboard(..) => "(Keyboard)"
    Input(..) => "(Input)"
    Check(..) => "(Check)"
    Submit(..) => "(Submit)"
    Focus(_) => "(Focus)"
    Blur(_) => "(Blur)"
    Drag(..) => "(Drag)"
    Wheel(..) => "(Wheel)"
    Scroll(..) => "(Scroll)"
    Composition(..) => "(Composition)"
  }
  logger.write_string(ret)
}

///|
pub extend RespoEvent with Show::{to_string}

///|
/// Represents an event mark with its location in the virtual DOM tree.
/// Contains the coordinate path to the element, the event type, and the event data.
pub(all) struct RespoEventMark {
  coord : @immut/vector.Vector[RespoCoord]
  name : RespoEventType
  event_info : RespoEvent
}

///|
/// Defines the types of DOM events that can be handled in Respo.
/// Each variant corresponds to a specific browser event type.
#derive(Eq, Hash)
pub(all) enum RespoEventType {
  Click
  DblClick
  Change
  Submit
  Keydown
  Keyup
  Keypress
  Input
  Focus
  Blur
  MouseEnter
  MouseLeave
  MouseDown
  MouseUp
  MouseMove
  ContextMenu
  Wheel
  Scroll
  CompositionStart
  CompositionEnd
  DragStart
  DragEnd
  DragOver
  DragEnter
  DragLeave
  Drop
}

///|
pub impl Show for RespoEventType with fn output(self, logger) {
  let ret = match self {
    Click => "Click"
    DblClick => "DblClick"
    Change => "Change"
    Submit => "Submit"
    Keydown => "Keydown"
    Keyup => "Keyup"
    Keypress => "Keypress"
    Input => "Input"
    Focus => "Focus"
    Blur => "Blur"
    MouseEnter => "MouseEnter"
    MouseLeave => "MouseLeave"
    MouseDown => "MouseDown"
    MouseUp => "MouseUp"
    MouseMove => "MouseMove"
    ContextMenu => "ContextMenu"
    Wheel => "Wheel"
    Scroll => "Scroll"
    CompositionStart => "CompositionStart"
    CompositionEnd => "CompositionEnd"
    DragStart => "DragStart"
    DragEnd => "DragEnd"
    DragOver => "DragOver"
    DragEnter => "DragEnter"
    DragLeave => "DragLeave"
    Drop => "Drop"
  }
  logger.write_string(ret)
}

///|
pub extend RespoEventType with Show::{to_string}

///|
/// Returns the lowercase DOM event name used with `addEventListener`.
pub fn RespoEventType::dom_event_name(self : RespoEventType) -> String {
  match self {
    Click => "click"
    DblClick => "dblclick"
    Change => "change"
    Submit => "submit"
    Keydown => "keydown"
    Keyup => "keyup"
    Keypress => "keypress"
    Input => "input"
    Focus => "focus"
    Blur => "blur"
    MouseEnter => "mouseenter"
    MouseLeave => "mouseleave"
    MouseDown => "mousedown"
    MouseUp => "mouseup"
    MouseMove => "mousemove"
    ContextMenu => "contextmenu"
    Wheel => "wheel"
    Scroll => "scroll"
    CompositionStart => "compositionstart"
    CompositionEnd => "compositionend"
    DragStart => "dragstart"
    DragEnd => "dragend"
    DragOver => "dragover"
    DragEnter => "dragenter"
    DragLeave => "dragleave"
    Drop => "drop"
  }
}

///|
/// Converts a RespoEventType to its Cirru representation.
pub fn RespoEventType::to_cirru(self : RespoEventType) -> Cirru {
  match self {
    Click => Leaf(":click")
    DblClick => Leaf(":dbl-click")
    Change => Leaf(":change")
    Submit => Leaf(":submit")
    Keydown => Leaf(":keydown")
    Keyup => Leaf(":keyup")
    Keypress => Leaf(":keypress")
    Input => Leaf(":input")
    Focus => Leaf(":focus")
    Blur => Leaf(":blur")
    MouseEnter => Leaf(":mouse-enter")
    MouseLeave => Leaf(":mouse-leave")
    MouseDown => Leaf(":mouse-down")
    MouseUp => Leaf(":mouse-up")
    MouseMove => Leaf(":mouse-move")
    ContextMenu => Leaf(":context-menu")
    Wheel => Leaf(":wheel")
    Scroll => Leaf(":scroll")
    CompositionStart => Leaf(":composition-start")
    CompositionEnd => Leaf(":composition-end")
    DragStart => Leaf(":drag-start")
    DragEnd => Leaf(":drag-end")
    DragOver => Leaf(":drag-over")
    DragEnter => Leaf(":drag-enter")
    DragLeave => Leaf(":drag-leave")
    Drop => Leaf(":drop")
  }
}
