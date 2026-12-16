# Pets

An ASCII cat in a panel. Open it from the puzzle button in the activity bar, or **Show Pets** in the command palette.

- It walks along the bottom of the panel, and naps after 20 seconds left alone.
- Click it and it purrs; click anywhere else and it wakes.
- Left and Right walk it while the panel has the focus; Escape goes back to the text.

Its code (`src/pet.zig`) runs in swala's WebAssembly sandbox: it can only draw in its own panel.
