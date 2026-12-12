# Adding puzzle content

Edit `assets/data/puzzle_pack.json`. The runtime loads and validates the shipped JSON pack at startup, while the embedded Dart set provides a fallback if an asset cannot be read.

Each item uses this shape:

```json
{
  "id": "pack_001",
  "title": "A New Discovery",
  "letters": "PLANET",
  "difficulty": 2,
  "words": ["PLANET", "PLANE", "PLANT", "PANEL", "PLATE", "NEAT"]
}
```

Rules:

- `id` must be unique across the pack.
- `letters` should contain 4–8 uppercase A–Z letters for this starter UI.
- Every answer must be at least 3 letters.
- Each answer must be formable from the letter multiset. A letter may not be used more times than it appears in `letters`.
- Do not include duplicate answers in the same puzzle.
- Use familiar, editorially checked words. Avoid proper names, offensive terms and obscure abbreviations unless the pack clearly explains its theme.
- Keep answers varied in length so the board feels rewarding.
- Test the pack with `flutter test` after changing it.

The loader rejects puzzles with malformed or unformable answers. It does not independently verify that a string is a real dictionary word; editorial vocabulary review is still required.
