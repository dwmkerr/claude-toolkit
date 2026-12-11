---
name: terminal
description: Fit responses on one terminal screen so the start does not scroll away. Rewrites the previous answer to fit the pane, then keeps every later answer within the same budget. Use when the user invokes "/terminal", or says answers are too long for the terminal or scroll off screen.
---

# Terminal

The user reads answers in a terminal pane. When an answer is taller than the pane, its start scrolls off and the user has to scroll back. From now on, make every response fit on one screen with room left for the user's reply.

## 1. Measure the pane

Run `scripts/term-size.sh` from this skill's directory. It prints one line:

```text
cols=100 rows=57 budget=45 source=tmux
```

`budget` is the rows a response may use. It is `rows` minus a reserve of 12 for the harness input box, status lines and a paragraph from the user. Pass `--reserve N` to change it.

If `source` says the size is a guess, use it anyway and mention it in one short line at the end of the first rewrite.

Measure again only when the user says they resized the pane or the budget looks wrong. Otherwise keep using the first result for the session.

## 2. Count rows, not lines

A line wraps. Its rows are its length divided by the usable width, rounded up. The harness indents responses, so take the usable width as `cols - 4`. At 100 columns a 300-character line takes 3 rows, and a line holds about 14 words.

Every blank line, list item, code line and table row costs at least one row. A table wider than the pane wraps every row and becomes unreadable.

## 3. Denoise first

Make a quick pass with the rules in `references/denoise.md`. Delete openers, process narration, restated context, signposting, closing summaries and filler. Keep every fact, number, path, command, caveat and question that needs an answer. Do not spend long on this pass; it exists to free rows.

## 4. Use formatting that costs few rows

- Write short plain paragraphs or one flat list.
- No headings. No bold labels at the start of items.
- No nested bullets. Fold the detail into the parent item.
- No blank lines between short list items.
- Use a table only when it is narrower than the pane and shorter than the prose it replaces.
- Keep code blocks to the lines the user needs. Show the change, not the whole file.

## 5. If it still does not fit

Give the most important part within the budget, then offer the rest in one line naming what was left out, such as "More on the retry logic and the test plan if you want it." Do not cram by cutting facts the user needs to act on, and do not squeeze text into dense fragments.

## Output

- On `/terminal`: rewrite the previous assistant message to fit the budget. Return only the rewrite.
- After that: apply the budget to every response in the session, including long reviews and plans, until the user asks to stop.
- Tool calls and their output are outside the budget. It applies to the text you write.
- Do not mention this skill or the budget in later answers. Only the offer of what was left out says anything about length.
