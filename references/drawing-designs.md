---
kind: process
status: active
---

# Draw wireframes and PlantUML diagrams

Use a drawing when placement, focus, or a sequence of events is easier to review visually. Keep editable source in the project. Use the project's diagram location, or `docs/diagrams/` when it has no existing convention.

| Question | Artifact and route |
| --- | --- |
| What fits on screen, and where do controls or panes go? | Start with [PlantUML Salt wireframes](salt-wireframes.md) for pane sketches and screen composites. Use plain SVG for precise placement and a local HTML/CSS prototype for responsive behavior. |
| Where does a person or operation branch, retry, or hand off? | Use the existing `choosing-diagrams` guidance and a PlantUML activity diagram. |
| In what order do people, clients, and services exchange messages? | Use `identifying-sequences` when it is installed, or the `choosing-diagrams` guidance, and a PlantUML sequence diagram. Put the participants and messages in time order. Show responses and the branch or retry that changes the outcome. [PlantUML sequences](https://plantuml.com/sequence-diagram) |
| Which system or module owns behavior? | Use `c4-pictures` for the relevant C4 view. When the repository first needs an inventory of its existing pictures, use `scanning-pictures` if it is installed. |

## Draw a wireframe the implementer can use

1. Label the task and state. Draw the region hierarchy, primary action, selected item, and focus indicator where they matter. Use realistic labels and align controls on a simple grid.
2. For a layout change, show the wide and compact states side by side. Annotate what moves, how the user returns, and what state survives. Show a failure or empty state if it changes the design decision.
3. Give SVG a `viewBox`, readable text, and a title and description. Use editable text and shapes. Keep shortcuts and relationship notes near the affected controls.
4. Render locally and open the output. Check legibility at the intended size, clipping, overlap, contrast, and whether the drawing matches the action and focus trace. For example, `rsvg-convert wireframe.svg -o /tmp/wireframe.png` renders a review preview. The official Excalidraw CLI is an optional export route for existing Excalidraw sources. [Excalidraw CLI](https://github.com/excalidraw/cli)

## Render the PlantUML document

Follow the project's existing picture skills, includes, and output format. Use local files or bundled standard-library includes. Where the project has no format preference, run `plantuml -tsvg picture.puml`. Open the rendered diagram and check labels, arrow order, scope, and contrast. Document what the diagram shows and link it alongside its source. If a picture describes a proposal, identify it as such and name the behavior it is intended to explain.
