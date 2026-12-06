///|
/// Global events that can be listened to by components
enum GlobalEvent {
  Placeholder
  KeyPress(String, Bool, Bool, @dom_ffi.KeyboardEvent)
}

///|
impl Default for GlobalEvent with fn default() -> GlobalEvent {
  Placeholder
}

///|
pub impl Show for GlobalEvent with fn output(self, logger) {
  match self {
    Placeholder => logger.write_string("Placeholder")
    KeyPress(key, ctrl, meta, _ev) =>
      logger.write_string("KeyPress(\{key}, ctrl=\{ctrl}, meta=\{meta})")
  }
}

///|
/// Store is immutable, use record update syntax to create new store
#derive(Eq)
struct Store {
  counted : Int32
  tasks : @immut/vector.Vector[Task]
  theme : @respo.RespoThemeMode
  states : RespoStatesTree
}

///|
impl Default for Store with fn default() -> Store {
  {
    counted: 0,
    tasks: @immut/vector.Vector::empty(),
    theme: @respo.Light,
    states: Default::default(),
  }
}

///|
impl ToJson for Store with fn to_json(self) {
  {
    "counted": ToJson::to_json(self.counted),
    "tasks": ToJson::to_json(self.tasks.to_array()),
    "theme": ToJson::to_json(self.theme),
    "states": ToJson::to_json(self.states),
  }
}

///|
impl @json.FromJson for Store with fn from_json(json, path) {
  let obj = match json {
    Object(obj) => obj
    _ => raise @json.JsonDecodeError((path, "expected object"))
  }
  let counted : Int32 = match obj.get("counted") {
    Some(v) => @json.from_json(v, path~)
    None => 0
  }
  let tasks_arr : Array[Task] = match obj.get("tasks") {
    Some(v) => @json.from_json(v, path~)
    None => []
  }
  let theme : @respo.RespoThemeMode = match obj.get("theme") {
    Some(v) => @json.from_json(v, path~) catch { _ => @respo.Light }
    None => @respo.Light
  }
  let states : RespoStatesTree = match obj.get("states") {
    Some(v) => @json.from_json(v, path~)
    None => Default::default()
  }
  { counted, tasks: @immut/vector.from_array(tasks_arr), theme, states, }
}

///|
/// Task is immutable, use record update syntax to create new task
#derive(Default, Eq, Hash, ToJson, FromJson)
struct Task {
  id : String
  done : Bool
  content : String
  time : Double
}

///|
#derive(Eq, ToJson)
enum ActionOp {
  Noop
  StatesChange(@respo.RespoUpdateState)
  Increment
  Decrement
  IncTwice
  ToggleTheme
  AddTask(String, String)
  RemoveTask(String)
  UpdateTask(String, String)
  ToggleTask(String)
}

///|
impl Default for ActionOp with fn default() -> ActionOp {
  Noop
}

///|
impl @respo_node.RespoAction for ActionOp with fn build_states_action(
  cursor,
  a,
  j,
) {
  StatesChange({
    cursor,
    data: if a is Some(a) {
      Some(@dom_ffi.js_obscure_to_v(a))
    } else {
      None
    },
    backup: j,
  })
}

///|
pub impl Show for ActionOp with fn output(self, logger) {
  let ret = match self {
    Noop => "Noop"
    StatesChange(state) =>
      "StatesChange(" + ToJson::to_json(state).stringify() + ")"
    Increment => "Increment"
    Decrement => "Decrement"
    IncTwice => "IncTwice"
    ToggleTheme => "ToggleTheme"
    AddTask(id, content) => "AddTask(" + id + ", " + content + ")"
    RemoveTask(id) => "RemoveTask(" + id + ")"
    UpdateTask(id, content) => "UpdateTask(" + id + ", " + content + ")"
    ToggleTask(id) => "ToggleTask(" + id + ")"
  }
  logger.write_string(ret)
}

///|
fn Store::get_states(self : Store) -> @respo.RespoStatesTree {
  self.states
}

///|
/// Immutable update: returns a new Store with the action applied
fn Store::update(self : Store, op : ActionOp) -> Store {
  match op {
    Increment => { ..self, counted: self.counted + 1, }
    Decrement => { ..self, counted: self.counted - 1, }
    IncTwice => { ..self, counted: self.counted + 2, }
    ToggleTheme => {
      let next_theme : @respo.RespoThemeMode = match self.theme {
        @respo.Light => @respo.Dark
        @respo.Dark => @respo.Light
      }
      @respo.apply_theme_to_document(next_theme)
      { ..self, theme: next_theme, }
    }
    StatesChange(change) => { ..self, states: self.states.set_in(change), }
    AddTask(id, content) => {
      let task : Task = {
        id,
        done: false,
        content,
        time: @dom_ffi.window().performance().now().to_double(),
      }
      { ..self, tasks: self.tasks.push(task), }
    }
    RemoveTask(id) => {
      let new_tasks = @immut/vector.from_iter(
        self.tasks.iter().filter(fn(task) { task.id != id }),
      )
      { ..self, tasks: new_tasks, }
    }
    UpdateTask(id, content) => {
      let new_tasks = self.tasks.map(fn(task) {
        if task.id == id {
          { ..task, content, }
        } else {
          task
        }
      })
      { ..self, tasks: new_tasks, }
    }
    ToggleTask(id) => {
      let new_tasks = self.tasks.map(fn(task) {
        if task.id == id {
          { ..task, done: !task.done, }
        } else {
          task
        }
      })
      { ..self, tasks: new_tasks, }
    }
    Noop => self
  }
}
