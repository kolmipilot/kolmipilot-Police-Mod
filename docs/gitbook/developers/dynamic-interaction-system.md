# Dynamic Interaction System

> [!NOTE]
> The full technical specification for the state-machine-driven civilian & suspect interaction system is maintained in [`DynamicInteractionSystem.md`](../../../DynamicInteractionSystem.md) at the repository root.

## Goals & Lifecycle Summary

The `kolmip_dialogue` addon implements the system.

- **Server authority:** the server keeps the session, the profile and the state. The client receives stringtable keys, known facts and the choices that are allowed now.
- **States:** `created`, `pre_dialogue_check`, `pre_dialogue_flight`, `initial_contact`, `awaiting_identity`, `identity_provided`, `database_check`, `wanted_revealed`, `cooperative`, `uncooperative`, `compliant`, `flight`, `hostile_escalation` and `ended`. `setStateServer` rejects a change that is not in the transition table.
- **Data:** answers, transitions and scenario questions are in `initDialogueDataServer`. Add questions with `kolmip_dialogue_fnc_registerScenarioServer`. See [Dynamic Interventions](../mission-makers/dynamic-interventions.md).
- **Cleanup:** a session ends when somebody dies, disappears or walks away. The memory of the person stays on the unit.
