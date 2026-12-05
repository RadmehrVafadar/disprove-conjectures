import Hunt.Graph

namespace GraphChecks
open Hunt Hunt.Graph

private def tetrahedra : Graph := ⟨8,
  [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3),(4,5),(4,6),(4,7),(5,6),(5,7),(6,7)]⟩

private def joined : Graph := {tetrahedra with edges := (0,4) :: tetrahedra.edges}
private def rotation := [[1,3,2,4],[0,2,3],[1,0,3],[2,0,1],
  [0,5,7,6],[4,6,7],[5,4,7],[6,4,5]]

example : tetrahedra.connected = false := by native_decide

-- The catalog allows disconnected nontrivial cubic planar graphs.
example : tetrahedra.cubicPlanar := by
  refine ⟨?_, ?_, ?_, Or.inr ⟨joined, rotation, rfl, ?_, ?_, ?_, ?_⟩⟩ <;> native_decide

end GraphChecks
