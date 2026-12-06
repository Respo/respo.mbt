///|
/// Error boundary component (analogous to React's ErrorBoundary).
/// Catches `RespoCommonError` raised while rendering a subtree and renders `fallback(err)` instead.
pub fn[T, G] comp_error_boundary(
  name~ : String = "error-boundary",
  fallback~ : (@node.RespoCommonError) -> @node.RespoNode[T, G],
  render : () -> @node.RespoNode[T, G] raise @node.RespoCommonError,
) -> @node.RespoNode[T, G] {
  let content = render() catch { err => fallback(err) }
  @node.RespoComponent::named(name, content).to_node()
}
