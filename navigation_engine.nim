
import std/[heapqueue, tables, hashes, math, options]

type
  Vector2i* = object
    x*, y*: int

  NavigationNode* = object
    position*: Vector2i
    traversalCost*: float64
    accessible*: bool

  SearchState* = object
    position*: Vector2i
    gScore*: float64
    hScore*: float64
    parent*: Option[Vector2i]

  NavigationGraph* = object
    nodes*: Table[Vector2i, NavigationNode]
    adjacency*: Table[Vector2i, seq[Vector2i]]

  PathfindingContext* = object
    frontier*: HeapQueue[SearchState]
    visited*: Table[Vector2i, float64]
    predecessors*: Table[Vector2i, Vector2i]
    heuristicWeight*: float64
    iterations*: uint64

proc hash*(v: Vector2i): Hash =
  result = !$((hash(v.x) !& hash(v.y)))

proc `<`*(a, b: SearchState): bool =
  let
    fA = a.gScore + a.hScore
    fB = b.gScore + b.hScore

  if abs(fA - fB) < 1e-9:
    return a.hScore < b.hScore

  return fA < fB

proc heuristic(a, b: Vector2i): float64 =
  let
    dx = float64(abs(a.x - b.x))
    dy = float64(abs(a.y - b.y))

  max(dx, dy) + (sqrt(2.0) - 1.0) * min(dx, dy)

proc initialiseSearch*(
    origin, destination: Vector2i,
    weight: float64 = 1.0
): PathfindingContext =

  result = PathfindingContext(
    frontier: initHeapQueue[SearchState](),
    visited: initTable[Vector2i, float64](),
    predecessors: initTable[Vector2i, Vector2i](),
    heuristicWeight: weight,
    iterations: 0
  )

  result.frontier.push SearchState(
    position: origin,
    gScore: 0.0,
    hScore: heuristic(origin, destination) * weight,
    parent: none(Vector2i)
  )

  result.visited[origin] = 0.0

proc expandFrontier*(
    ctx: var PathfindingContext,
    graph: NavigationGraph,
    destination: Vector2i
): Option[SearchState] =

  if ctx.frontier.len == 0:
    return none(SearchState)

  let current = ctx.frontier.pop()
  inc ctx.iterations

  if current.position == destination:
    return some(current)

  for neighbour in graph.adjacency.getOrDefault(
      current.position):

    if not graph.nodes.hasKey(neighbour):
      continue

    let node = graph.nodes[neighbour]

    if not node.accessible:
      continue

    let tentativeScore =
      current.gScore +
      heuristic(current.position, neighbour) *
      node.traversalCost

    if tentativeScore >= ctx.visited.getOrDefault(
        neighbour, Inf):
      continue

    ctx.visited[neighbour] = tentativeScore
    ctx.predecessors[neighbour] = current.position

    ctx.frontier.push SearchState(
      position: neighbour,
      gScore: tentativeScore,
      hScore: heuristic(neighbour, destination) *
              ctx.heuristicWeight,
      parent: some(current.position)
    )

  return none(SearchState)

# TODO: Bidirectional frontier synchronisation
# TODO: Dynamic traversal-cost invalidation
# TODO: Hierarchical navigation partitioning
# TODO: Incremental path reconstruction
# TODO: Adaptive heuristic convergence testing
